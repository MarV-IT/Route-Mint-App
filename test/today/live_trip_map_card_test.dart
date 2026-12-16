import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:route_mint_app/app/app.dart';
import 'package:route_mint_app/core/localization/app_strings.dart';
import 'package:route_mint_app/core/location/geolocator_tracking_provider.dart';
import 'package:route_mint_app/core/location/tracking_result.dart';
import 'package:route_mint_app/features/today/live_trip_map_card.dart';

/// Serves a 1x1 transparent PNG for every tile so widget tests never reach
/// the real OpenStreetMap servers.
class _OfflineTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_transparentPixel);
  }
}

final Uint8List _transparentPixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAAXNSR0IArs4c6QAA'
  'AARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAALSURBVBhXY2AA'
  'AgAABQABqtXIUQAAAABJRU5ErkJggg==',
);

/// A point on one street running east, [second]s into the trip.
TrackingPoint _point(double longitude, int second) => TrackingPoint(
  latitude: 40,
  longitude: longitude,
  accuracyMeters: 5,
  timestamp: DateTime.utc(2026, 1, 1, 12, 0, second),
);

LatLng _at(TrackingPoint point) => LatLng(point.latitude, point.longitude);

void main() {
  final strings = AppStrings(AppLanguage.english);
  // The route of a trip started by hand. The service is one for the whole
  // process, so every test empties the route again.
  final route = appTrackingService.activeRouteNotifier;
  tearDown(() => route.value = const []);

  final start = _point(-105, 0);
  final next = _point(-104.999, 3);
  final later = _point(-104.998, 6);
  // About 2.5 km east: off the screen while the map shows the first points.
  final farAway = _point(-104.97, 9);

  Future<void> pumpCard(
    WidgetTester tester, {
    TileProvider? tileProvider,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              LiveTripMapCard(
                strings: strings,
                tileProvider: tileProvider ?? _OfflineTileProvider(),
              ),
            ],
          ),
        ),
      ),
    );
    // The map fits the route right after its first frame.
    await tester.pump();
  }

  /// The GPS sends the route so far. Two frames, so that a camera move made
  /// after the first one is on screen too.
  Future<void> receive(WidgetTester tester, List<TrackingPoint> points) async {
    route.value = points;
    await tester.pump();
    await tester.pump();
  }

  MapCamera cameraOf(WidgetTester tester) =>
      MapCamera.of(tester.element(find.byType(MarkerLayer)));

  bool shows(WidgetTester tester, TrackingPoint point) =>
      cameraOf(tester).visibleBounds.contains(_at(point));

  Future<void> panMap(WidgetTester tester) async {
    // To the right, so the map looks west, away from the points to come.
    await tester.drag(find.byType(FlutterMap), const Offset(200, 0));
    await tester.pump();
  }

  testWidgets('new points redraw the route on the same map', (tester) async {
    route.value = [start];
    await pumpCard(tester);
    final map = tester.state(find.byType(FlutterMap));

    await receive(tester, [start, next]);
    await receive(tester, [start, next, later]);

    expect(tester.state(find.byType(FlutterMap)), same(map));
    final line = tester
        .widget<PolylineLayer>(find.byType(PolylineLayer))
        .polylines
        .single;
    expect(line.points, [_at(start), _at(next), _at(later)]);
    final marker = tester
        .widget<MarkerLayer>(find.byType(MarkerLayer))
        .markers
        .single;
    expect(marker.point, _at(later));
  });

  testWidgets('the map follows the trip while nobody touches it', (
    tester,
  ) async {
    route.value = [start, next];
    await pumpCard(tester);
    expect(shows(tester, farAway), isFalse);

    await receive(tester, [start, next, farAway]);

    for (final point in [start, next, farAway]) {
      expect(shows(tester, point), isTrue);
    }
  });

  testWidgets('a pan by the user stays when the next point arrives', (
    tester,
  ) async {
    route.value = [start, next];
    await pumpCard(tester);
    final fitted = cameraOf(tester);

    await panMap(tester);
    final panned = cameraOf(tester);
    expect(panned.center, isNot(fitted.center));

    await receive(tester, [start, next, later]);

    expect(cameraOf(tester).center, panned.center);
    expect(cameraOf(tester).zoom, panned.zoom);

    // With the follow button showing, the map still moves under the finger.
    expect(find.text(strings.followTrip), findsOneWidget);
    await panMap(tester);
    expect(cameraOf(tester).center, isNot(panned.center));
  });

  testWidgets('a pinch zoom by the user stays when the next point arrives', (
    tester,
  ) async {
    route.value = [start, next];
    await pumpCard(tester);
    final fitted = cameraOf(tester);

    final middle = tester.getCenter(find.byType(FlutterMap));
    final left = await tester.startGesture(middle - const Offset(30, 0));
    final right = await tester.startGesture(middle + const Offset(30, 0));
    for (var step = 0; step < 6; step++) {
      await left.moveBy(const Offset(-15, 0));
      await right.moveBy(const Offset(15, 0));
      await tester.pump();
    }
    await left.up();
    await right.up();
    await tester.pump();
    final zoomed = cameraOf(tester);
    expect(zoomed.zoom, greaterThan(fitted.zoom));

    await receive(tester, [start, next, later]);

    expect(cameraOf(tester).zoom, zoomed.zoom);
    expect(cameraOf(tester).center, zoomed.center);
  });

  testWidgets('after a move, a button brings the map back to the trip', (
    tester,
  ) async {
    route.value = [start, next];
    await pumpCard(tester);
    expect(find.text(strings.followTrip), findsNothing);

    await panMap(tester);
    expect(find.text(strings.followTrip), findsOneWidget);
    await receive(tester, [start, next, farAway]);
    expect(shows(tester, farAway), isFalse);

    await tester.tap(find.text(strings.followTrip));
    await tester.pump();

    expect(find.text(strings.followTrip), findsNothing);
    for (final point in [start, next, farAway]) {
      expect(shows(tester, point), isTrue);
    }

    // It follows again: the next point moves the map once more.
    final fartherStill = _point(-104.94, 12);
    await receive(tester, [start, next, farAway, fartherStill]);
    expect(shows(tester, fartherStill), isTrue);
  });

  testWidgets('with one point, following centres the map on it', (
    tester,
  ) async {
    route.value = [start];
    await pumpCard(tester);
    await panMap(tester);
    expect(cameraOf(tester).center, isNot(_at(start)));

    await tester.tap(find.text(strings.followTrip));
    await tester.pump();

    expect(cameraOf(tester).center, _at(start));
    expect(cameraOf(tester).zoom, 16);
  });

  testWidgets('the map keeps the tile source it started with', (tester) async {
    // In the app every rebuild would bring a new network source, each with
    // its own connection, and the map closes only the last one it holds.
    final first = _OfflineTileProvider();
    route.value = [start];
    await pumpCard(tester, tileProvider: first);

    route.value = [start, next];
    await pumpCard(tester, tileProvider: _OfflineTileProvider());

    final tiles = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(tiles.tileProvider, same(first));
  });

  test('the follow button has its own text in every language', () {
    final texts = {
      for (final language in AppLanguage.values)
        AppStrings(language).followTrip,
    };
    expect(texts, hasLength(AppLanguage.values.length));
    expect(texts, everyElement(isNotEmpty));
  });
}
