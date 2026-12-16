import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/localization/app_strings.dart';
import '../../core/location/geolocator_tracking_provider.dart';
import '../../core/location/tracking_result.dart';

class LiveTripMapCard extends StatelessWidget {
  const LiveTripMapCard({
    super.key,
    required this.strings,
    this.bottomSpacing = 0,
    this.tileProvider,
  });

  final AppStrings strings;
  final double bottomSpacing;

  /// Overridable tile source. Defaults to the network provider in production;
  /// tests inject an offline provider to avoid real OpenStreetMap requests.
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<TrackingPoint>>(
      valueListenable: appTrackingService.activeRouteNotifier,
      builder: (context, foregroundPoints, _) {
        return ValueListenableBuilder<List<TrackingPoint>>(
          valueListenable: appAutoDetectionService.activeRouteNotifier,
          builder: (context, autoPoints, _) {
            final points = autoPoints.isNotEmpty
                ? autoPoints
                : foregroundPoints;
            final route = points
                .map((p) => _safeLatLng(p.latitude, p.longitude))
                .nonNulls
                .toList(growable: false);

            if (route.isEmpty) return const SizedBox.shrink();

            final content = _LiveTripMapContent(
              strings: strings,
              route: route,
              tileProvider: tileProvider,
            );
            if (bottomSpacing <= 0) return content;
            return Column(
              children: [
                content,
                SizedBox(height: bottomSpacing),
              ],
            );
          },
        );
      },
    );
  }

  static LatLng? _safeLatLng(double latitude, double longitude) {
    if (!latitude.isFinite || !longitude.isFinite) return null;
    if (latitude < -90 || latitude > 90) return null;
    if (longitude < -180 || longitude > 180) return null;
    return LatLng(latitude, longitude);
  }
}

/// One map for the whole trip: new points only redraw the line and the
/// marker. The camera follows the trip until the user moves the map, then
/// stays where the user left it until they ask to follow the trip again.
class _LiveTripMapContent extends StatefulWidget {
  const _LiveTripMapContent({
    required this.strings,
    required this.route,
    this.tileProvider,
  });

  final AppStrings strings;
  final List<LatLng> route;
  final TileProvider? tileProvider;

  @override
  State<_LiveTripMapContent> createState() => _LiveTripMapContentState();
}

class _LiveTripMapContentState extends State<_LiveTripMapContent> {
  static const double _closeZoom = 16;

  final MapController _mapController = MapController();

  // Made once for the map's life. A tile layer closes only the provider it
  // holds last, so a fresh network provider on every point would leave its
  // HTTP client open each time.
  late final TileProvider _tileProvider =
      widget.tileProvider ?? NetworkTileProvider();

  bool _followingTrip = true;

  @override
  void didUpdateWidget(_LiveTripMapContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_followingTrip) _showRoute();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// The view the map opens with: the whole route, or the only point.
  void _showRoute() {
    final route = widget.route;
    if (route.length >= 2) {
      _mapController.fitCamera(_routeFit(route));
    } else {
      _mapController.move(route.last, _closeZoom);
    }
  }

  static CameraFit _routeFit(List<LatLng> route) => CameraFit.coordinates(
    coordinates: route,
    padding: const EdgeInsets.all(48),
    maxZoom: _closeZoom,
  );

  void _handlePositionChanged(MapCamera camera, bool hasGesture) {
    // Moves made here (following, the first fit) come without a gesture.
    if (!hasGesture || !_followingTrip) return;
    setState(() => _followingTrip = false);
  }

  void _followTripAgain() {
    setState(() => _followingTrip = true);
    _showRoute();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final strings = widget.strings;
    final route = widget.route;
    final current = route.last;
    final hasPolyline =
        route.length >= 2 && !_samePoint(route.first, route.last);

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(Icons.map_outlined, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  strings.liveTripMap,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 240,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: current,
                initialZoom: _closeZoom,
                initialCameraFit: route.length >= 2 ? _routeFit(route) : null,
                interactionOptions: const InteractionOptions(
                  flags:
                      InteractiveFlag.pinchZoom |
                      InteractiveFlag.drag |
                      InteractiveFlag.doubleTapZoom,
                ),
                onPositionChanged: _handlePositionChanged,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'app.routemint',
                  tileProvider: _tileProvider,
                ),
                PolylineLayer(
                  polylines: [
                    if (hasPolyline)
                      Polyline(
                        points: route,
                        color: cs.primary,
                        strokeWidth: 4,
                      ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: current,
                      width: 34,
                      height: 34,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: cs.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: cs.surface, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.navigation,
                          size: 18,
                          color: cs.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
                if (!_followingTrip)
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: ElevatedButton.icon(
                        onPressed: _followTripAgain,
                        icon: const Icon(Icons.my_location),
                        label: Text(strings.followTrip),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static bool _samePoint(LatLng start, LatLng end) =>
      start.latitude == end.latitude && start.longitude == end.longitude;
}
