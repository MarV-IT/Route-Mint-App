import 'dart:async';
import 'dart:io';
import 'dart:ui' show ChannelBuffers, channelBuffers;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
// The plugin's own code for each phone. It comes with geolocator.
// ignore: depend_on_referenced_packages
import 'package:geolocator_android/geolocator_android.dart'
    show GeolocatorAndroid;
// ignore: depend_on_referenced_packages
import 'package:geolocator_apple/geolocator_apple.dart' show GeolocatorApple;
import 'package:route_mint_app/core/location/auto_trip_detection_service.dart';
import 'package:route_mint_app/core/location/foreground_trip_tracking_service.dart';
import 'package:route_mint_app/core/location/geolocator_tracking_provider.dart';
import 'package:route_mint_app/core/location/trip_recovery_store.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the location plugin: keeps the settings the app asks with and
/// sends what the test tells it to.
class _FakeGeolocator extends GeolocatorPlatform {
  final settings = <LocationSettings?>[];
  final updates = StreamController<Position>.broadcast(sync: true);

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) {
    settings.add(locationSettings);
    return updates.stream;
  }
}

/// The permissions the app's own Android manifest asks for.
Set<String> _manifestPermissions() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync().replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');
  final name = RegExp(r'android:name="([^"]+)"');
  return {
    for (final tag in RegExp(r'<uses-permission\s[^>]*>').allMatches(manifest))
      if (!tag[0]!.contains('tools:node="remove"'))
        name.firstMatch(tag[0]!)![1]!,
  };
}

/// The phone [seconds] after the start, on a straight road at 50 km/h.
Position _position(int seconds) => Position(
  latitude: 40 + seconds * 0.000125,
  longitude: -105,
  timestamp: DateTime.utc(2026, 9, 15, 12).add(Duration(seconds: seconds)),
  accuracy: 8,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 14,
  speedAccuracy: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GeolocatorPlatform original;
  late _FakeGeolocator plugin;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    TripRecoveryStore.resetForTesting();
    original = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = plugin = _FakeGeolocator();
    // Every test starts with what Flutter itself keeps for a late listener.
    for (final phone in ['android', 'apple']) {
      channelBuffers.resize(
        'flutter.baseflow.com/geolocator_updates_$phone',
        ChannelBuffers.kDefaultBufferSize,
      );
    }
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    GeolocatorPlatform.instance = original;
    await plugin.updates.close();
  });

  /// What the plugin is asked for by a trip and by automatic detection.
  List<LocationSettings?> settingsOn(TargetPlatform phone) {
    debugDefaultTargetPlatformOverride = phone;
    geolocatorTrackingStream();
    geolocatorMonitoringStream();
    return plugin.settings;
  }

  // Android refuses a wake lock to an app without WAKE_LOCK, and the plugin
  // does not add that permission. By then it has already switched on GPS and
  // shown its notification, and Flutter's Android side drops the stream: the
  // app's stream stays open without a position, and Stop no longer reaches
  // the plugin. 1.0.4 (15) was like that.
  test('Android has the permission for every lock the app asks for', () {
    final permissions = _manifestPermissions();

    final services = [
      for (final settings in settingsOn(TargetPlatform.android))
        (settings! as AndroidSettings).foregroundNotificationConfig!,
    ];
    expect(services.map((service) => service.notificationTitle), [
      'MarV Route is tracking your trip',
      'MarV Route is watching for trips',
    ]);
    expect(
      permissions,
      containsAll([
        'android.permission.FOREGROUND_SERVICE',
        'android.permission.FOREGROUND_SERVICE_LOCATION',
      ]),
    );
    for (final service in services) {
      if (service.enableWakeLock || service.enableWifiLock) {
        expect(
          permissions,
          contains('android.permission.WAKE_LOCK'),
          reason: '"${service.notificationTitle}" asks for a lock',
        );
      }
    }
  });

  // The owner's rule: a trip that is being recorded gets a position every
  // three seconds. Automatic trips are recorded from detection's stream.
  test('Android is asked for a position every three seconds', () {
    final settings = settingsOn(TargetPlatform.android);

    expect(settings, hasLength(2));
    for (final android in settings.cast<AndroidSettings>()) {
      expect(android.intervalDuration, const Duration(seconds: 3));
    }
  });

  test('iPhone keeps recording while the screen is locked', () {
    for (final settings in settingsOn(TargetPlatform.iOS)) {
      final apple = settings! as AppleSettings;
      expect(apple.allowBackgroundLocationUpdates, isTrue);
      expect(apple.pauseLocationUpdatesAutomatically, isFalse);
    }
    // Without this entry the plugin leaves out the first of the two.
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      matches(
        RegExp(
          r'<key>UIBackgroundModes</key>\s*<array>(?:(?!</array>)[\s\S])*'
          r'<string>location</string>',
        ),
      ),
    );
  });

  test('the position stream ends with a trip and with detection', () async {
    final trip = ForegroundTripTrackingService(
      pointStreamFactory: geolocatorTrackingStream,
    );
    await trip.startTracking();
    expect(plugin.updates.hasListener, isTrue);
    await trip.stopTracking();
    expect(plugin.updates.hasListener, isFalse);

    final detection = AutoTripDetectionService(
      monitoringStreamFactory: geolocatorMonitoringStream,
    );
    await detection.startMonitoring();
    expect(plugin.updates.hasListener, isTrue);
    await detection.stopMonitoring();
    expect(plugin.updates.hasListener, isFalse);
  });

  // Flutter keeps a position that comes too late for one trip and starts the
  // next one with it: at the old place, and hours too early.
  for (final (phone, name, realPlugin) in [
    (TargetPlatform.android, 'android', GeolocatorAndroid.new),
    (TargetPlatform.iOS, 'apple', GeolocatorApple.new),
  ]) {
    test('the next trip gets no position of the last one, $name', () async {
      debugDefaultTargetPlatformOverride = phone;
      GeolocatorPlatform.instance = realPlugin();
      final channel = MethodChannel(
        'flutter.baseflow.com/geolocator_updates_$name',
      );
      final calls = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            ..setMockMethodCallHandler(channel, (call) async {
              calls.add(call.method);
              return null;
            });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      void send(Position position) => channelBuffers.push(
        channel.name,
        const StandardMethodCodec().encodeSuccessEnvelope(position.toJson()),
        (_) {},
      );

      final service = ForegroundTripTrackingService(
        pointStreamFactory: geolocatorTrackingStream,
      );
      await service.startTracking();
      await pumpEventQueue();
      send(_position(0));
      send(_position(80));
      await pumpEventQueue();
      final stopping = service.stopTracking();
      send(_position(82));
      expect((await stopping).$1!.endedAt, _position(80).timestamp);
      await pumpEventQueue();
      expect(calls, ['listen', 'cancel']);

      await service.startTracking();
      await pumpEventQueue();
      send(_position(36000));
      send(_position(36080));
      await pumpEventQueue();
      final (next, _) = await service.stopTracking();
      expect(next!.startedAt, _position(36000).timestamp);
    });
  }

  test('a trip goes on after location was switched off and on', () async {
    final service = ForegroundTripTrackingService(
      pointStreamFactory: geolocatorTrackingStream,
    );
    await service.startTracking();
    plugin.updates.add(_position(0));
    plugin.updates.addError(const LocationServiceDisabledException());
    expect(service.isTracking, isTrue);
    plugin.updates.add(_position(120));

    final (result, _) = await service.stopTracking();
    expect(result!.endedAt, _position(120).timestamp);
    expect(result.maxGapSeconds, 120);
  });

  test('detection goes on after location was switched off and on', () async {
    final service = AutoTripDetectionService(
      monitoringStreamFactory: geolocatorMonitoringStream,
    );
    await service.startMonitoring();
    plugin.updates.addError(const LocationServiceDisabledException());
    await Future<void>.delayed(Duration.zero);
    expect(service.state, AutoDetectionState.monitoring);
    for (var second = 0; second <= 60; second += 3) {
      plugin.updates.add(_position(second));
    }
    expect(service.state, AutoDetectionState.tracking);

    await service.stopMonitoring();
  });

  test('a withdrawn location permission still ends the trip', () async {
    final service = ForegroundTripTrackingService(
      pointStreamFactory: geolocatorTrackingStream,
    );
    await service.startTracking();
    plugin.updates.add(_position(0));
    plugin.updates.addError(const PermissionDeniedException('withdrawn'));
    expect(service.isTracking, isFalse);
    expect(service.hasPendingTripNotifier.value, isTrue);
    expect(plugin.updates.hasListener, isFalse);

    await service.stopTracking();
  });
}
