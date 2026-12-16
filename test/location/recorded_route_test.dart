import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_mint_app/core/location/auto_trip_detection_service.dart';
import 'package:route_mint_app/core/location/foreground_trip_tracking_service.dart';
import 'package:route_mint_app/core/location/tracking_result.dart';
import 'package:route_mint_app/core/location/trip_recovery_store.dart';
import 'package:route_mint_app/core/storage/account_data_store.dart';
import 'package:route_mint_app/features/trips/models/trip.dart';
import 'package:route_mint_app/features/trips/services/trip_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

TrackingPoint _point(int second, double latitude, double longitude) =>
    TrackingPoint(
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: 8,
      timestamp: DateTime.utc(2026, 9, 15, 12).add(Duration(seconds: second)),
    );

/// A winding road at about 50 km/h, or slower with a smaller [northward] step
/// a second. The phone reports its position [every] so many seconds, as
/// Android does when asked by the app, except for [gapSeconds] after
/// [gapAfter].
List<TrackingPoint> _drive({
  required Duration length,
  int every = 3,
  double northward = 0.000125,
  Duration gapAfter = Duration.zero,
  int gapSeconds = 0,
}) => [
  for (var second = 0; second <= length.inSeconds; second += every)
    if (second <= gapAfter.inSeconds ||
        second >= gapAfter.inSeconds + gapSeconds)
      _point(
        second,
        40 + second * northward,
        -105 + 0.0006 * math.sin(second / 8),
      ),
];

class _FailingTrips extends TripService {
  @override
  Future<void> addTrip(Trip trip) async => throw StateError('Disk full');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Every position is printed in debug mode.
  final originalDebugPrint = debugPrint;
  setUp(() {
    debugPrint = (message, {wrapWidth}) {};
    SharedPreferences.setMockInitialValues({});
    AccountDataStore.resetForTesting();
    TripRecoveryStore.resetForTesting();
  });
  tearDown(() => debugPrint = originalDebugPrint);

  Future<TrackingResult> recordByHand(List<TrackingPoint> drive) async {
    final gps = StreamController<TrackingPoint>(sync: true);
    addTearDown(gps.close);
    final service = ForegroundTripTrackingService(
      pointStreamFactory: () => gps.stream,
    );
    await service.startTracking();
    drive.forEach(gps.add);
    return (await service.stopTracking()).$1!;
  }

  Future<List<Trip>> recordAutomatically(List<TrackingPoint> drive) async {
    final gps = StreamController<TrackingPoint>(sync: true);
    addTearDown(gps.close);
    final service = AutoTripDetectionService(
      monitoringStreamFactory: () => gps.stream,
    );
    await service.startMonitoring();
    drive.forEach(gps.add);
    await service.stopMonitoring();
    return (await TripService().loadTrips())
      ..sort((a, b) => a.startTime!.compareTo(b.startTime!));
  }

  // The owner's rule: a trip that is being recorded gets one position every
  // three seconds. An iPhone reports one a second, Android one every three
  // seconds, and the app asks for one by itself as well.
  group('a position every three seconds is recorded', () {
    for (final every in [1, 3]) {
      test('from a phone that reports every $every s', () async {
        final drive = _drive(length: const Duration(hours: 1), every: every);
        final manual = await recordByHand(drive);
        final automatic = (await recordAutomatically(drive)).single;

        expect(manual.maxGapSeconds, 3);
        expect(manual.rawPointCount, 1201);
        expect(manual.droppedPointCount, 0);
        final details = automatic.trackingDiagnostics!;
        expect(details.maxGapSeconds, 3);
        expect(details.rawPointCount, 1201);
      });
    }

    // Android does not keep exactly to the three seconds it is asked for.
    test('from a phone that reports a little early now and then', () async {
      final drive = [
        for (final (i, point) in _drive(
          length: const Duration(minutes: 10),
        ).indexed)
          TrackingPoint(
            latitude: point.latitude,
            longitude: point.longitude,
            accuracyMeters: point.accuracyMeters,
            timestamp: point.timestamp.subtract(
              Duration(milliseconds: i.isOdd ? 200 : 0),
            ),
          ),
      ];
      final manual = await recordByHand(drive);
      final automatic = (await recordAutomatically(drive)).single;

      expect(manual.maxGapSeconds, 3);
      expect(manual.rawPointCount, 201);
      final details = automatic.trackingDiagnostics!;
      expect(details.maxGapSeconds, 3);
      expect(details.rawPointCount, 201);
    });

    // Detection keeps none of the parked car's positions in its route, and
    // still takes them no oftener, until the trip ends three minutes after
    // the car stopped: 201 on the way and 58 to 60 after it.
    test('while the car stands as well', () async {
      final drive = [
        for (var second = 0; second <= 1000; second++)
          _point(second, 40 + math.min(second, 600) * 0.000125, -105),
      ];
      final manual = await recordByHand(drive);
      final automatic = (await recordAutomatically(drive)).single;

      expect(manual.maxGapSeconds, 3);
      expect(manual.rawPointCount, 334);
      final details = automatic.trackingDiagnostics!;
      expect(details.maxGapSeconds, 3);
      expect(details.rawPointCount, inInclusiveRange(259, 261));
    });

    test('when the app asks for positions too', () async {
      final gps = StreamController<TrackingPoint>.broadcast(sync: true);
      addTearDown(gps.close);
      var second = 0;
      TrackingPoint now() => _point(second, 40 + second * 0.000125, -105);
      Future<TrackingPoint> ask() async => now();

      final manual = ForegroundTripTrackingService(
        pointStreamFactory: () => gps.stream,
        initialPositionProvider: ask,
      );
      final automatic = AutoTripDetectionService(
        monitoringStreamFactory: () => gps.stream,
        initialPositionProvider: ask,
      );
      final polls = <void Function()>[];
      await runZoned(
        () async {
          await manual.startTracking();
          await automatic.startMonitoring();
        },
        zoneSpecification: ZoneSpecification(
          createPeriodicTimer: (_, parent, zone, period, callback) {
            expect(period, const Duration(seconds: 8));
            final timer = parent.createTimer(
              zone,
              const Duration(days: 1),
              () {},
            );
            polls.add(() => callback(timer));
            return timer;
          },
        ),
      );
      expect(polls, hasLength(2));
      for (; second <= 600; second++) {
        if (second % 3 == 0) gps.add(now());
        if (second % 8 == 0) {
          for (final poll in polls) {
            poll();
          }
          await pumpEventQueue();
        }
      }
      final result = (await manual.stopTracking()).$1!;
      await automatic.stopMonitoring();
      final trip = (await TripService().loadTrips()).single;

      // Every one that the phone sent from 0 to 600 s, none of the answers in
      // between, and by hand the place of Stop.
      expect(result.rawPointCount, 202);
      expect(result.maxGapSeconds, 3);
      expect(trip.trackingDiagnostics!.rawPointCount, 201);
      expect(trip.trackingDiagnostics!.maxGapSeconds, 3);
    });

    test('and the place of Stop right after it', () async {
      final gps = StreamController<TrackingPoint>(sync: true);
      addTearDown(gps.close);
      final service = ForegroundTripTrackingService(
        pointStreamFactory: () => gps.stream,
        stopPositionProvider: () async => _point(82, 40.0103, -105),
      );
      await service.startTracking();
      gps
        ..add(_point(0, 40, -105))
        ..add(_point(80, 40.01, -105));
      final result = (await service.stopTracking()).$1!;

      expect(result.points.last.latitude, 40.0103);
    });

    // The phone's first position can come in before the one the app asked
    // for at the start.
    test('and the place of the start only when it is due', () async {
      final gps = StreamController<TrackingPoint>(sync: true);
      addTearDown(gps.close);
      final start = Completer<TrackingPoint?>();
      final service = ForegroundTripTrackingService(
        pointStreamFactory: () => gps.stream,
        initialPositionProvider: () => start.future,
        stopPositionProvider: () async => null,
      );
      final started = service.startTracking();
      await pumpEventQueue();
      gps.add(_point(0, 40, -105));
      start.complete(_point(1, 40, -105));
      expect(await started, isTrue);
      for (var second = 3; second <= 60; second += 3) {
        gps.add(_point(second, 40 + second * 0.000125, -105));
      }
      final result = (await service.stopTracking()).$1!;

      expect(result.rawPointCount, 21);
      expect(result.maxGapSeconds, 3);
    });

    test('also when useless and late ones come in between', () async {
      final drive = [
        for (final (i, point) in _drive(
          length: const Duration(minutes: 10),
        ).indexed) ...[
          TrackingPoint(
            latitude: 41,
            longitude: -105,
            accuracyMeters: 3000,
            timestamp: point.timestamp.subtract(
              const Duration(milliseconds: 500),
            ),
          ),
          if (i > 10) _point(3 * i - 30, 41, -105),
          point,
        ],
      ];
      final result = await recordByHand(drive);
      expect(result.validPointCount, 201);
      expect(result.droppedPointCount, 201);
      final trip = (await recordAutomatically(drive)).single;
      expect(trip.trackingDiagnostics!.validPointCount, 201);
    });

    test('but not a place from before the last one', () async {
      final gps = StreamController<TrackingPoint>(sync: true);
      addTearDown(gps.close);
      final service = ForegroundTripTrackingService(
        pointStreamFactory: () => gps.stream,
        stopPositionProvider: () async => _point(40, 40.005, -105),
      );
      await service.startTracking();
      gps
        ..add(_point(0, 40, -105))
        ..add(_point(80, 40.01, -105));
      final result = (await service.stopTracking()).$1!;

      expect(result.points.last.latitude, 40.01);
      expect(result.distanceKm, closeTo(1.112, 0.001));
    });
  });

  test('a wrong position for a few seconds starts no trip', () async {
    final gps = StreamController<TrackingPoint>(sync: true);
    addTearDown(gps.close);
    final service = AutoTripDetectionService(
      monitoringStreamFactory: () => gps.stream,
    );
    await service.startMonitoring();
    for (var second = 0; second <= 120; second += 3) {
      final wrong = second >= 60 && second < 66;
      gps.add(_point(second, wrong ? 40.006 : 40, -105));
      expect(service.state, AutoDetectionState.monitoring);
    }
    await service.stopMonitoring();
  });

  // A parked car's trip ends after three minutes. A wrong position away from
  // it must not start those minutes over.
  test('a wrong position for a few seconds prolongs no trip', () async {
    final gps = StreamController<TrackingPoint>(sync: true);
    addTearDown(gps.close);
    final service = AutoTripDetectionService(
      monitoringStreamFactory: () => gps.stream,
    );
    await service.startMonitoring();
    for (var second = 0; second <= 800; second += 3) {
      final wrong = second >= 699 && second <= 705;
      gps.add(
        _point(
          second,
          40 + math.min(second, 600) * 0.000125,
          wrong ? -105.002 : -105,
        ),
      );
      if (second == 600) expect(service.state, AutoDetectionState.tracking);
    }
    expect(service.state, AutoDetectionState.monitoring);
    await service.stopMonitoring();
    final trip = (await TripService().loadTrips()).single;
    expect(trip.distance, closeTo(8.34, 0.1));
  });

  // The owner's rule: with detection on, a trip ends three minutes after the
  // car stopped. A parked phone reports a position when the app asks for one,
  // about every eight seconds, and now and then a wrong one.
  group('a parked car', () {
    const step = 0.000125, east = 0.000163, parkedAt = 40 + 600 * step;
    List<TrackingPoint> parked({
      int until = 1000,
      Set<int> wrongAt = const {},
    }) => [
      for (var second = 0; second <= 600; second += 3)
        _point(second, 40 + second * step, -105),
      for (var second = 608; second <= until; second += 8)
        _point(second, parkedAt, wrongAt.contains(second) ? -105.002 : -105),
    ];

    /// The second of the position with which detection ended the trip.
    Future<int?> endOfTrip(List<TrackingPoint> drive) async {
      final gps = StreamController<TrackingPoint>(sync: true);
      addTearDown(gps.close);
      final service = AutoTripDetectionService(
        monitoringStreamFactory: () => gps.stream,
      );
      await service.startMonitoring();
      var tracking = false;
      int? ended;
      for (final point in drive) {
        gps.add(point);
        if (service.state == AutoDetectionState.tracking) {
          tracking = true;
        } else if (tracking) {
          ended ??= point.timestamp.difference(drive.first.timestamp).inSeconds;
        }
      }
      await service.stopMonitoring();
      return ended;
    }

    test('ends its trip three minutes after it stopped', () async {
      expect(await endOfTrip(parked()), inInclusiveRange(770, 790));
    });

    test('ends it on time with wrong positions in between', () async {
      final onTime = await endOfTrip(parked());
      expect(await endOfTrip(parked(wrongAt: {632, 704, 768})), onTime);
    });

    test('ends it on time after two wrong positions in a row', () async {
      final onTime = await endOfTrip(parked());
      expect(
        await endOfTrip([
          for (final point in parked(wrongAt: {704, 712}))
            if (point.timestamp == _point(712, 0, 0).timestamp)
              _point(712, parkedAt, -104.998)
            else
              point,
        ]),
        onTime,
      );
    });

    // Without positions the trip cannot end. The next one comes in the
    // morning, from where the car stood.
    for (final wrongAt in [632, 704]) {
      test('ends it before a night without positions, '
          'after a wrong one at $wrongAt s', () async {
        final trip = (await recordAutomatically([
          ...parked(until: wrongAt, wrongAt: {wrongAt}),
          _point(36000, parkedAt, -105),
        ])).single;
        expect(
          trip.endTime!.difference(trip.startTime!),
          lessThan(const Duration(minutes: 15)),
        );
        expect(trip.trackingDiagnostics!.maxGapSeconds, lessThan(90));
      });
    }

    test('keeps wrong positions out of the trip', () async {
      final trip = (await recordAutomatically(
        parked(wrongAt: {632, 704, 768}),
      )).single;
      expect(trip.endLongitude, -105);
      expect(trip.distance, closeTo(600 * step * 111.195, 0.02));
      // The trip ends when the car stopped, give or take the 45 s in which
      // the app still counts a car in a jam as on its way.
      expect(
        trip.endTime!.difference(trip.startTime!).inSeconds,
        inInclusiveRange(600, 645),
      );
    });

    // Leaving, a car can get far before the phone has a position again.
    test('keeps a way without positions before a night without them', () async {
      final far = parkedAt + 24 * step;
      final trip = (await recordAutomatically([
        ...parked(until: 696),
        _point(760, far, -105),
        _point(36000, far, -105),
      ])).single;
      expect(trip.endLatitude, far);
      expect(trip.trackingDiagnostics!.maxGapSeconds, 64);
    });

    test(
      'leaves a wrong position at the end of a trip out of the next',
      () async {
        late StreamController<TrackingPoint> gps;
        final service = AutoTripDetectionService(
          monitoringStreamFactory: () =>
              (gps = StreamController(sync: true)).stream,
        );
        await service.startMonitoring();
        parked(until: 720, wrongAt: {720}).forEach(gps.add);
        await service.stopMonitoring();
        await gps.close();

        await service.startMonitoring();
        for (var second = 900; second <= 1500; second += 3) {
          gps.add(_point(second, parkedAt + (second - 900) * step, -105));
        }
        await service.stopMonitoring();
        await gps.close();

        final trips = await TripService().loadTrips();
        expect(trips, hasLength(2));
        for (final trip in trips) {
          expect(
            trip.routePoints.map((point) => point.longitude),
            everyElement(-105),
          );
        }
      },
    );

    // Leaving round the block, the car passes the place it stood again.
    test('keeps a way round the block', () async {
      final block = [
        for (var i = 1; i <= 5; i++) (0, i),
        for (var i = 1; i <= 5; i++) (i, 5),
        for (var i = 4; i >= 0; i--) (5, i),
        for (var i = 4; i >= 0; i--) (i, 0),
      ];
      final drive = [
        ...parked(until: 720),
        for (final (i, (north, eastward)) in block.indexed)
          _point(
            723 + 3 * i,
            parkedAt + 3 * north * step,
            -105 + 3 * eastward * east,
          ),
        for (var second = 783; second <= 1083; second += 3)
          _point(second, parkedAt + (second - 780) * step, -105),
      ];
      var road = 0.0;
      for (var i = 1; i < drive.length; i++) {
        road += TrackingResult.distanceBetweenKm(drive[i - 1], drive[i]);
      }

      final trip = (await recordAutomatically(drive)).single;
      expect(trip.distance, closeTo(road, 0.02));
    });

    test('keeps the way it leaves by', () async {
      final spot = _point(720, parkedAt, -105);
      final corner = _point(729, parkedAt, -105 + 9 * east);
      final end = _point(1029, parkedAt + 300 * step, corner.longitude);
      final drive = [
        ...parked(until: 720),
        for (var second = 723; second <= 729; second += 3)
          _point(second, parkedAt, -105 + (second - 720) * east),
        for (var second = 732; second <= 1029; second += 3)
          _point(second, parkedAt + (second - 729) * step, corner.longitude),
      ];
      final road =
          TrackingResult.distanceBetweenKm(drive.first, spot) +
          TrackingResult.distanceBetweenKm(spot, corner) +
          TrackingResult.distanceBetweenKm(corner, end);

      final trip = (await recordAutomatically(drive)).single;
      expect(trip.distance, closeTo(road, 0.02));
    });

    // Driving off, a car gets a little further from its last position each
    // time. Out of a car park the way may pass where it came by again, here
    // a few seconds after it got 100 m away from there.
    test('keeps the way out past where it came by', () async {
      final way = [
        (0, 1), (0, 2), (0, 3), // east
        (-1, 3), (-2, 3), // south
        for (var i = 2; i >= -100; i--) (-2, i), // west
      ];
      final drive = [
        ...parked(until: 750),
        for (final (i, (north, eastward)) in way.indexed)
          _point(
            753 + 3 * i,
            parkedAt + 3 * north * step,
            -105 + 3 * eastward * east,
          ),
      ];
      var road = 0.0;
      for (var i = 1; i < drive.length; i++) {
        road += TrackingResult.distanceBetweenKm(drive[i - 1], drive[i]);
      }

      final trip = (await recordAutomatically(drive)).single;
      expect(trip.distance, closeTo(road, 0.02));
    });

    test(
      'leaves out a wrong position just before detection is switched off',
      () async {
        final trip = (await recordAutomatically(
          parked(until: 720, wrongAt: {720}),
        )).single;
        expect(trip.endLongitude, -105);
        expect(trip.distance, closeTo(600 * step * 111.195, 0.02));
      },
    );

    // Out of a garage the phone can have no position until the car is round
    // the corner. Round the block, the car then passes where it stood.
    test('keeps a way round the block that starts without positions', () async {
      final block = [
        for (var i = 1; i <= 5; i++) (i, 4),
        for (var i = 3; i >= 0; i--) (5, i),
        for (var i = 4; i >= -10; i--) (i, 0),
      ];
      final drive = [
        ...parked(until: 736),
        _point(760, parkedAt, -105 + 12 * east),
        for (final (i, (north, eastward)) in block.indexed)
          _point(
            763 + 3 * i,
            parkedAt + 3 * north * step,
            -105 + 3 * eastward * east,
          ),
        for (var second = 838; second <= 1100; second += 8)
          _point(second, parkedAt - 30 * step, -105),
      ];
      var road = 0.0;
      for (var i = 1; i < drive.length; i++) {
        road += TrackingResult.distanceBetweenKm(drive[i - 1], drive[i]);
      }

      final trip = (await recordAutomatically(drive)).single;
      expect(trip.distance, closeTo(road, 0.02));
    });
  });

  // The phone has no position in a tunnel, and the car is far on when it has
  // one again. That is the way the car went, also when detection is switched
  // off a few seconds later.
  test('a trip keeps the way out of a tunnel up to its end', () async {
    final drive = _drive(
      length: const Duration(minutes: 10),
      gapAfter: const Duration(seconds: 570),
      gapSeconds: 21,
    );
    final trip = (await recordAutomatically(drive)).single;
    expect(trip.endLatitude, drive.last.latitude);
  });

  // The phone's clock can have been wrong the last time.
  test('detection starts afresh when it is switched on again', () async {
    late StreamController<TrackingPoint> gps;
    final service = AutoTripDetectionService(
      monitoringStreamFactory: () =>
          (gps = StreamController(sync: true)).stream,
    );
    await service.startMonitoring();
    gps.add(_point(36000, 40, -105));
    await service.stopMonitoring();
    await gps.close();

    await service.startMonitoring();
    _drive(length: const Duration(minutes: 2)).forEach(gps.add);
    expect(service.state, AutoDetectionState.tracking);
    await service.stopMonitoring();
    await gps.close();
  });

  // Positions that do not come from the satellites carry the phone's clock.
  test(
    'a position dated ahead while the car stands holds up no other',
    () async {
      const north = 0.000125, east = 0.000163, stop = 40 + 600 * north;
      final drive = [
        for (var second = 0; second <= 1000; second += 3)
          if (second < 600)
            _point(second, 40 + second * north, -105)
          else if (second < 660)
            _point(second == 630 ? 730 : second, stop, -105)
          else if (second < 700)
            _point(second, stop, -105 + (second - 660) * east)
          else
            _point(second, stop + (second - 700) * north, -105 + 40 * east),
      ];
      final road = 940 * north * 111.195;

      final trip = (await recordAutomatically(drive)).single;
      expect(trip.distance, closeTo(road, road * 0.01));
    },
  );

  // Standing still, the phone now and then reports a place beside the road.
  test('stray positions at red lights add no distance', () async {
    var latitude = 40.0;
    final drive = [
      for (var second = 0; second <= 600; second += 3)
        if (second % 100 < 60)
          _point(second, latitude += 2 * 0.000125, -105)
        else
          _point(second, latitude, second % 100 ~/ 8 == 10 ? -105.001 : -105),
    ];
    final road = (latitude - 40) * 111.195;

    final manual = await recordByHand(drive);
    expect(manual.distanceKm, closeTo(road, road * 0.02));
    final trip = (await recordAutomatically(drive)).single;
    expect(trip.distance, closeTo(road, road * 0.02));
  });

  // A parked car's position drifts off and comes back by the same places, a
  // single wrong one does so at any distance, and some phones jump between a
  // few places and rest at each. Everything else is a drive to a dead end and
  // back.
  const byHand = 5.0, automatic = 30.0;
  group('there and back by the same places', () {
    for (final (what, minimum, metres, isDrive) in [
      ('drift', byHand, [11, 22, 33, 44, 55], false),
      ('a wrong position', byHand, [500], false),
      ('a wrong position amid drift', byHand, [40, 500], false),
      ('a phone that jumps', automatic, [12, 80, 92, 160, 172], false),
      ('a short side road', byHand, [11, 22, 33, 44, 55, 66], true),
      ('a side road', byHand, [100, 200], true),
      (
        'a slow side road',
        automatic,
        [for (var i = 1; i < 11; i++) 22 * i],
        true,
      ),
    ]) {
      test('$what ${isDrive ? 'counts' : 'adds no distance'}', () {
        final places = [0, ...metres, ...metres.reversed.skip(1), 0];
        final km = TrackingResult.calculateDistanceKm([
          for (final (i, place) in places.indexed)
            _point(8 * i, 40 + place / 111195, -105),
        ], minimumSegmentDistanceMeters: minimum);

        expect(km, closeTo(isDrive ? 2 * metres.last / 1000 : 0, 0.0001));
      });
    }

    // Three seconds apart, the positions of a car at 9 km/h are as close
    // together as those of a phone at rest.
    test('a slow side road counts with a position every 3 s', () {
      final places = [for (var i = 0; i <= 28; i++) 7.6 * i];
      final km = TrackingResult.calculateDistanceKm([
        for (final (i, place) in [
          ...places,
          ...places.reversed.skip(1),
        ].indexed)
          _point(3 * i, 40 + place / 111195, -105),
      ], minimumSegmentDistanceMeters: automatic);

      expect(km, closeTo(2 * places.last / 1000, 0.0001));
    });

    test('a phone that jumps adds no distance with a position every 3 s', () {
      final places = [0, 12, 80, 92, 160, 172];
      final km = TrackingResult.calculateDistanceKm([
        for (final (i, place) in [
          for (final place in [...places, ...places.reversed.skip(1)])
            for (var rest = 0; rest < 4; rest++) place,
        ].indexed)
          _point(3 * i, 40 + place / 111195, -105),
      ], minimumSegmentDistanceMeters: automatic);

      expect(km, 0);
    });

    test('a second wrong position adds no distance either', () {
      final km = TrackingResult.calculateDistanceKm([
        for (final (i, place) in [0, 500, 0, 100, 600, 100, 200].indexed)
          _point(8 * i, 40 + place / 111195, -105),
      ], minimumSegmentDistanceMeters: byHand);

      expect(km, closeTo(0.2, 0.0001));
    });
  });

  // A drop-off without parking. Where the positions on the way back fall
  // compared to those on the way out depends on the second of the turn.
  group('the way back along the same road counts', () {
    for (final turn in [600, 601, 602]) {
      test('after a turn at $turn s', () async {
        final drive = [
          for (var second = 0; second <= 2 * turn; second += 3)
            _point(
              second,
              40 + math.min(second, 2 * turn - second) * 0.000125,
              second <= turn ? -105 : -105.00005, // the other lane
            ),
        ];
        final bothWays = 2 * turn * 0.000125 * 111.195;

        final manual = await recordByHand(drive);
        expect(manual.distanceKm, closeTo(bothWays, bothWays * 0.02));
        final times = [for (final point in manual.points) point.timestamp];
        expect(times, [...times]..sort());
        final trips = await recordAutomatically(drive);
        expect(
          trips.fold<double>(0, (km, trip) => km + trip.distance),
          closeTo(bothWays, bothWays * 0.02),
        );
      });
    }
  });

  // Only a car that has stood waits for its moves to be confirmed. While it
  // drives, the way to a turn and back is recorded at once.
  test('a turn back while driving counts in full', () async {
    final drive = [
      for (var second = 0; second <= 480; second += 3)
        _point(
          second,
          40 + math.min(second, 480 - second) * 0.000125,
          second <= 240 ? -105 : -105.00005,
        ),
    ];
    final trip = (await recordAutomatically(drive)).single;
    expect(trip.distance, closeTo(480 * 0.000125 * 111.195, 0.02));
  });

  // The points in memory are capped. The address a trip started from is looked
  // up from the first one, so it has to be the real start.
  group('a trip longer than the point limit', () {
    test('keeps its start, its way and its distance by hand', () async {
      final drive = _drive(length: const Duration(hours: 5));
      final result = await recordByHand(drive);

      expect(result.points.first.timestamp, drive.first.timestamp);
      expect(
        drive.last.timestamp.difference(result.points.last.timestamp),
        lessThan(const Duration(seconds: 9)),
      );
      expect(result.points.length, inInclusiveRange(400, 1000));
      expect(TrackingResult.largestGapSeconds(result.points), lessThan(90));
      final uncapped = TrackingResult.fromPoints(drive)!;
      expect(result.distanceKm, closeTo(uncapped.distanceKm, 0.05));
    });

    test('keeps its start and its distance with detection', () async {
      // Long enough to reach the limit twice.
      final drive = _drive(length: const Duration(hours: 8));
      final trip = (await recordAutomatically(drive)).single;

      expect(trip.startLatitude, drive.first.latitude);
      expect(trip.startLongitude, drive.first.longitude);
      expect(trip.routePoints.first.latitude, drive.first.latitude);
      expect(trip.endLatitude, closeTo(drive.last.latitude, 0.002));
      expect(trip.routePoints.length, lessThanOrEqualTo(2000));
      final uncapped = TrackingResult.fromPoints(
        drive,
        minimumSegmentDistanceMeters: 30,
      )!;
      expect(trip.distance, closeTo(uncapped.distanceKm, 0.05));
    });

    // Thinning measures the bends it straightens with the segment length of
    // the trip's own mileage. In slow traffic a wrong one would show.
    test('keeps its distance in slow traffic', () async {
      final town = _drive(length: const Duration(hours: 8), northward: 0.00003);
      final manual = await recordByHand(town);
      final trip = (await recordAutomatically(town)).single;

      for (final (km, segment) in [
        (manual.distanceKm, byHand),
        (trip.distance, automatic),
      ]) {
        final uncapped = TrackingResult.fromPoints(
          town,
          minimumSegmentDistanceMeters: segment,
        )!;
        expect(km, closeTo(uncapped.distanceKm, 0.05));
      }
    });

    test('is recovered whole after saving it failed', () async {
      final drive = _drive(length: const Duration(hours: 6));
      final gps = StreamController<TrackingPoint>(sync: true);
      addTearDown(gps.close);
      final service = AutoTripDetectionService(
        monitoringStreamFactory: () => gps.stream,
        tripService: _FailingTrips(),
      );
      await service.startMonitoring();
      drive.forEach(gps.add);
      await expectLater(service.stopMonitoring(), throwsStateError);

      final next = AutoTripDetectionService(
        monitoringStreamFactory: () => const Stream.empty(),
      );
      expect(await next.recoverInterruptedTrip(), isTrue);
      final trip = (await TripService().loadTrips()).single;
      expect(trip.startLatitude, drive.first.latitude);
      final uncapped = TrackingResult.fromPoints(
        drive,
        minimumSegmentDistanceMeters: 30,
      )!;
      expect(trip.distance, closeTo(uncapped.distanceKm, 0.05));
    });

    test('leaves a route of one or two points alone', () {
      for (final route in [
        [_point(0, 40, -105)],
        [_point(0, 40, -105), _point(8, 40.001, -105)],
      ]) {
        final points = [...route];
        final km = TrackingResult.thinOut(
          points,
          minimumSegmentDistanceMeters: byHand,
        );

        expect(km, 0);
        expect(points, route);
      }
    });

    test('keeps every second point', () {
      final drive = _drive(length: const Duration(seconds: 8000), every: 8);
      final points = [...drive];
      TrackingResult.thinOut(points, minimumSegmentDistanceMeters: 5);

      expect(points, [for (var i = 0; i < drive.length; i += 2) drive[i]]);
    });

    // Otherwise the list would grow past its limit and be thinned again at
    // every position.
    test('loses half of its points when they came unevenly too', () {
      final points = [
        for (final (second, point) in _drive(
          length: const Duration(seconds: 8000),
          every: 1,
        ).indexed)
          if (const [0, 7, 14].contains(second % 24)) point,
      ];
      final half = points.length ~/ 2;
      TrackingResult.thinOut(points, minimumSegmentDistanceMeters: 5);

      expect(points.length, lessThanOrEqualTo(half + 1));
    });
  });

  // Trip details call more than 90 seconds without a position a GPS problem.
  group('the largest gap', () {
    test('is not a gap made by the point limit', () async {
      final drive = _drive(length: const Duration(hours: 5));
      expect((await recordByHand(drive)).maxGapSeconds, 3);
      final trip = (await recordAutomatically(drive)).single;
      expect(trip.trackingDiagnostics!.maxGapSeconds, 3);
    });

    test('is still reported when it was early in a long trip', () async {
      final drive = _drive(
        length: const Duration(hours: 6),
        gapAfter: const Duration(minutes: 5),
        gapSeconds: 99,
      );
      expect((await recordByHand(drive)).maxGapSeconds, 99);
      final trip = (await recordAutomatically(drive)).single;
      expect(trip.trackingDiagnostics!.maxGapSeconds, 99);
    });

    // The route leaves out what a standing car reports.
    test('is not a stop of two and a half minutes', () async {
      final trip = (await recordAutomatically([
        for (var second = 0; second <= 1350; second += 3)
          _point(
            second,
            40 + (second - (second - 600).clamp(0, 150)) * 0.000125,
            -105,
          ),
      ])).single;
      expect(trip.trackingDiagnostics!.maxGapSeconds, 3);
    });

    test('is not the night in a garage after the trip', () async {
      final drive = _drive(length: const Duration(minutes: 10));
      final trip = (await recordAutomatically([
        ...drive,
        _point(36000, drive.last.latitude, drive.last.longitude),
      ])).single;
      expect(trip.trackingDiagnostics!.maxGapSeconds, 3);
    });

    test('counts from before detection noticed the trip', () async {
      final drive = _drive(
        length: const Duration(minutes: 10),
        gapAfter: const Duration(seconds: 9),
        gapSeconds: 51,
      );
      final trip = (await recordAutomatically(drive)).single;
      expect(trip.trackingDiagnostics!.maxGapSeconds, 51);
    });

    test('does not move on to the next trip', () async {
      late StreamController<TrackingPoint> gps;
      final service = ForegroundTripTrackingService(
        pointStreamFactory: () => (gps = StreamController(sync: true)).stream,
      );
      final first = _drive(
        length: const Duration(minutes: 10),
        gapAfter: const Duration(minutes: 1),
        gapSeconds: 60,
      );
      final gaps = <int>[];
      for (final drive in [
        first,
        _drive(length: const Duration(minutes: 10)),
      ]) {
        await service.startTracking();
        drive.forEach(gps.add);
        gaps.add((await service.stopTracking()).$1!.maxGapSeconds);
        await gps.close();
      }
      expect(gaps, [60, 3]);

      // Detection ends the first trip by itself after three minutes parked.
      final parkedAt = first.last;
      final next = [
        for (var second = 603; second < 1000; second += 3)
          _point(second, parkedAt.latitude, parkedAt.longitude),
        for (var second = 1002; second <= 1600; second += 3)
          _point(
            second,
            parkedAt.latitude + (second - 1002) * 0.000125,
            parkedAt.longitude,
          ),
      ];
      final trips = await recordAutomatically([...first, ...next]);
      expect(trips.map((trip) => trip.trackingDiagnostics!.maxGapSeconds), [
        60,
        3,
      ]);
    });
  });
}
