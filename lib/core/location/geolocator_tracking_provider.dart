import 'dart:ui' show channelBuffers;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:geolocator/geolocator.dart';
import '../../features/trips/models/trip.dart';
import '../../features/trips/services/trip_service.dart';
import '../../features/work_mode/services/work_mode_service.dart';
import '../storage/account_data_store.dart';
import 'auto_trip_detection_service.dart';
import 'foreground_trip_tracking_service.dart';
import 'tracking_result.dart';

// App-level singleton wired to the device GPS.
final ForegroundTripTrackingService appTrackingService =
    ForegroundTripTrackingService(
      pointStreamFactory: geolocatorTrackingStream,
      initialPositionProvider: _geolocatorCurrentPosition,
      stopPositionProvider: _geolocatorCurrentPosition,
    );

final AutoTripDetectionService appAutoDetectionService =
    AutoTripDetectionService(
      monitoringStreamFactory: geolocatorMonitoringStream,
      initialPositionProvider: _geolocatorCurrentPosition,
    );

/// Called before changing the active account or deleting its local data.
/// Both start gates close synchronously, and all final writes keep the scope
/// captured when the route began. No geocoding is needed to preserve the trip.
Future<void> prepareTrackingForAccountChange({
  ForegroundTripTrackingService? trackingService,
  AutoTripDetectionService? autoDetectionService,
}) async {
  final manual = trackingService ?? appTrackingService;
  final automatic = autoDetectionService ?? appAutoDetectionService;
  final owner = manual.ownerScope ?? AccountDataStore.current;
  final stoppingManual = manual.prepareForAccountChange();
  await Future.wait([
    automatic.prepareForAccountChange(),
    () async {
      final (result, _) = await stoppingManual;
      if (result == null) return;
      final start = result.points.first;
      final end = result.points.last;
      final workMode = WorkModeService(scope: owner);
      final workSettings = await workMode.loadSettings();
      final shift = workMode.matchingShiftAt(workSettings, result.startedAt);
      await TripService(scope: owner).addTrip(
        Trip(
          // The Stop button uses this same ID so simultaneous stop/logout
          // saves update one route instead of incrementing mileage twice.
          id: 'manual_${result.startedAt.microsecondsSinceEpoch}',
          from: 'Detected start',
          to: 'Detected end',
          distance: result.distanceKm,
          category: shift == null ? 'personal' : 'business',
          date: result.startedAt.toLocal(),
          platformName: shift?.platformName,
          detectionMode: TripDetectionMode.automatic,
          reviewStatus: TripReviewStatus.needsReview,
          startTime: result.startedAt.toLocal(),
          endTime: result.endedAt.toLocal(),
          startLatitude: start.latitude,
          startLongitude: start.longitude,
          endLatitude: end.latitude,
          endLongitude: end.longitude,
          routePoints: result.points
              .map(
                (point) => TripRoutePoint(
                  latitude: point.latitude,
                  longitude: point.longitude,
                  timestamp: point.timestamp.toLocal(),
                ),
              )
              .toList(growable: false),
          trackingDiagnostics: TripTrackingDiagnostics(
            rawPointCount: result.rawPointCount,
            validPointCount: result.validPointCount,
            droppedPointCount: result.droppedPointCount,
            averageAccuracyMeters: result.averageAccuracyMeters,
            maxGapSeconds: result.maxGapSeconds,
            durationSeconds: result.endedAt
                .difference(result.startedAt)
                .inSeconds,
          ),
        ),
      );
      manual.acknowledgeAccountChangeTrip(result);
    }(),
  ]);
}

/// Release the gates after the coordinator activates the next account scope.
void completeTrackingAccountChange({
  ForegroundTripTrackingService? trackingService,
  AutoTripDetectionService? autoDetectionService,
}) {
  (trackingService ?? appTrackingService).completeAccountChange();
  (autoDetectionService ?? appAutoDetectionService).completeAccountChange();
}

Future<TrackingPoint?> _geolocatorCurrentPosition() async {
  final pos = await Geolocator.getCurrentPosition(
    locationSettings: _currentPositionSettings(),
  );
  return TrackingPoint(
    latitude: pos.latitude,
    longitude: pos.longitude,
    accuracyMeters: pos.accuracy,
    timestamp: pos.timestamp,
  );
}

LocationSettings _currentPositionSettings() {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return AndroidSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 0,
      timeLimit: const Duration(seconds: 15),
    );
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return AppleSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      timeLimit: const Duration(seconds: 15),
    );
  }
  return const LocationSettings(
    accuracy: LocationAccuracy.bestForNavigation,
    timeLimit: Duration(seconds: 15),
  );
}

/// Background updates require the `location` UIBackgroundModes entry in
/// Info.plist; without it iOS terminates the stream when the app is
/// backgrounded (and CoreLocation rejects allowBackgroundLocationUpdates).
AppleSettings _appleStreamSettings({required int distanceFilter}) =>
    AppleSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: distanceFilter,
      activityType: ActivityType.automotiveNavigation,
      allowBackgroundLocationUpdates: true,
      showBackgroundLocationIndicator: true,
      pauseLocationUpdatesAutomatically: false,
    );

/// Positions from the plugin as points of a trip.
///
/// When location is switched off in the phone's settings, the Android plugin
/// reports an error. Once location is back on, positions come again: with
/// Google services from the same request, otherwise because the app asks for
/// one every eight seconds. That is a pause, not the end of the trip.
Stream<TrackingPoint> _trackingPoints(LocationSettings settings) {
  // A position can still be on its way when a trip is stopped. Flutter would
  // keep it and hand it to the next trip as its first point, hours later.
  for (final phone in ['android', 'apple']) {
    channelBuffers.resize('flutter.baseflow.com/geolocator_updates_$phone', 0);
  }
  return Geolocator.getPositionStream(locationSettings: settings)
      .handleError(
        (Object _) {},
        test: (error) => error is LocationServiceDisabledException,
      )
      .map(
        (pos) => TrackingPoint(
          latitude: pos.latitude,
          longitude: pos.longitude,
          accuracyMeters: pos.accuracy,
          timestamp: pos.timestamp,
        ),
      );
}

Stream<TrackingPoint> geolocatorMonitoringStream() {
  final LocationSettings settings;
  if (defaultTargetPlatform == TargetPlatform.android) {
    settings = AndroidSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5,
      intervalDuration: const Duration(seconds: 3),
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'MarV Route is watching for trips',
        notificationText:
            'Trip detection is active. A notification is shown while monitoring.',
        // Android wakes the phone for each position by itself. Asking for a
        // lock without the WAKE_LOCK permission stops the plugin halfway: GPS
        // and this notification are on, but no position reaches the app and
        // nothing can switch them off again.
        enableWakeLock: false,
        setOngoing: true,
      ),
    );
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    settings = _appleStreamSettings(distanceFilter: 5);
  } else {
    settings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
  }
  return _trackingPoints(settings);
}

Stream<TrackingPoint> geolocatorTrackingStream() {
  final LocationSettings settings;
  if (defaultTargetPlatform == TargetPlatform.android) {
    // AndroidSettings starts a foreground service so tracking continues
    // while the screen is off. The notification is dismissed automatically
    // when the stream subscription is cancelled (Stop Tracking).
    settings = AndroidSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 3,
      // A trip records a position every three seconds, as detection does.
      intervalDuration: const Duration(seconds: 3),
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'MarV Route is tracking your trip',
        notificationText: 'Tracking continues while your screen is off.',
        enableWakeLock: false, // as in geolocatorMonitoringStream
        setOngoing: true,
      ),
    );
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    settings = _appleStreamSettings(distanceFilter: 3);
  } else {
    settings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
  }
  return _trackingPoints(settings);
}
