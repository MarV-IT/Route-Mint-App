import 'dart:math' as math;

enum TrackingFailureReason {
  /// GPS stream produced zero points that passed the accuracy filter.
  noAccuratePoints,

  /// Only one accurate point was collected — need at least two.
  tooFewPoints,

  /// Enough accurate points, but the total distance is below the minimum.
  distanceTooShort,
}

class TrackingPoint {
  const TrackingPoint({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.timestamp,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime timestamp;

  bool isAccurateEnough(double maxAccuracyMeters) =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180 &&
      accuracyMeters.isFinite &&
      accuracyMeters >= 0 &&
      accuracyMeters <= maxAccuracyMeters;

  /// A trip records a position every three seconds. iPhones report one every
  /// second, and Android can send them closer together than asked, so the
  /// ones in between are left out. The limit is a little under three seconds,
  /// so that a position that comes a fraction of a second early still counts.
  static const Duration recordingSpacing = Duration(milliseconds: 2500);

  /// Whether this point comes at least [spacing] after [previous]. One that the
  /// phone sends late or twice does not.
  bool isDueAfter(
    TrackingPoint previous, [
    Duration spacing = recordingSpacing,
  ]) => timestamp.difference(previous.timestamp) >= spacing;

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'accuracyMeters': accuracyMeters,
    'timestamp': timestamp.toIso8601String(),
  };

  static TrackingPoint? fromJson(Map<String, dynamic> json) {
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    final accuracy = json['accuracyMeters'];
    final rawTimestamp = json['timestamp'];
    final timestamp = rawTimestamp is String
        ? DateTime.tryParse(rawTimestamp)
        : null;
    if (latitude is! num || longitude is! num || timestamp == null) {
      return null;
    }
    return TrackingPoint(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      accuracyMeters: accuracy is num ? accuracy.toDouble() : double.infinity,
      timestamp: timestamp,
    );
  }
}

class TrackingResult {
  const TrackingResult({
    required this.points,
    required this.distanceKm,
    required this.startedAt,
    required this.endedAt,
    required this.rawPointCount,
    required this.validPointCount,
    required this.droppedPointCount,
    required this.averageAccuracyMeters,
    required this.maxGapSeconds,
  });

  final List<TrackingPoint> points;
  final double distanceKm;
  final DateTime startedAt;
  final DateTime endedAt;
  final int rawPointCount;
  final int validPointCount;
  final int droppedPointCount;
  final double averageAccuracyMeters;
  final int maxGapSeconds;

  // 200 m gives reliable results on real devices; tighter values reject
  // too many points when the phone uses network/cell-tower positioning.
  static const double defaultMaxAccuracyMeters = 200;
  static const double defaultMinimumDistanceKm = 0.2;
  // Ignore tiny GPS jitter while keeping dense enough points to follow turns.
  // The route simplifier also collapses short back-and-forth drift while parked.
  static const double defaultMinimumSegmentDistanceMeters = 5;
  static const double _maxDriftMeters = 50;
  // Two positions about eight seconds apart that are closer together than this
  // come from a phone at rest. A car gets further even at 10 km/h. Positions
  // closer in time say nothing: in three seconds a car at 20 km/h covers less.
  static const double _maxRestMeters = 20;
  static const Duration _restTime = Duration(seconds: 7);

  static TrackingResult? fromPoints(
    Iterable<TrackingPoint> points, {
    double maxAccuracyMeters = defaultMaxAccuracyMeters,
    double minimumDistanceKm = defaultMinimumDistanceKm,
    double minimumSegmentDistanceMeters = defaultMinimumSegmentDistanceMeters,
    int? rawPointCountOverride,
    int? droppedPointCountOverride,
    // Distance that [points] no longer shows, because [thinOut] straightened
    // a long route to cap memory use.
    double carriedDistanceKm = 0,
    DateTime? startedAtOverride,
    // The gaps in a route thinned by [thinOut] say nothing about GPS.
    int? maxGapSecondsOverride,
  }) {
    final rawPoints = points.toList(growable: false);
    final validPoints = rawPoints
        .where((point) => point.isAccurateEnough(maxAccuracyMeters))
        .toList(growable: false);

    if (validPoints.length < 2) {
      return null;
    }

    final routePoints = simplifyRoutePoints(
      validPoints,
      minimumSegmentDistanceMeters: minimumSegmentDistanceMeters,
    );
    if (routePoints.length < 2) {
      return null;
    }

    final distanceKm = calculateDistanceKm(routePoints) + carriedDistanceKm;
    if (distanceKm < minimumDistanceKm) {
      return null;
    }

    return TrackingResult(
      points: routePoints,
      distanceKm: distanceKm,
      startedAt: startedAtOverride ?? validPoints.first.timestamp,
      endedAt: validPoints.last.timestamp,
      rawPointCount: rawPointCountOverride ?? rawPoints.length,
      validPointCount: validPoints.length,
      droppedPointCount:
          droppedPointCountOverride ?? rawPoints.length - validPoints.length,
      averageAccuracyMeters: _averageAccuracy(validPoints),
      maxGapSeconds: maxGapSecondsOverride ?? largestGapSeconds(validPoints),
    );
  }

  static List<TrackingPoint> simplifyRoutePoints(
    List<TrackingPoint> points, {
    double minimumSegmentDistanceMeters = defaultMinimumSegmentDistanceMeters,
  }) {
    if (points.length < 2) {
      return points;
    }

    final simplified = <TrackingPoint>[points.first];
    final takenBack = <TrackingPoint>[];
    // The last position at least [_restTime] before the current one.
    var earlier = 0;
    for (var i = 1; i < points.length; i++) {
      final point = points[i];
      while (earlier + 1 < i &&
          point.timestamp.difference(points[earlier + 1].timestamp) >=
              _restTime) {
        earlier++;
      }
      final segmentMeters = distanceBetweenKm(simplified.last, point) * 1000;
      if (segmentMeters < minimumSegmentDistanceMeters) {
        // A parked phone can jump from place to place and back again. It rests
        // at each of them, and a car on its way back does not.
        if (distanceBetweenKm(points[earlier], point) * 1000 < _maxRestMeters) {
          takenBack.clear();
        }
        continue;
      }

      if (simplified.length >= 2) {
        final previousAnchor = simplified[simplified.length - 2];
        final backtrackMeters = distanceBetweenKm(previousAnchor, point) * 1000;
        if (backtrackMeters < minimumSegmentDistanceMeters) {
          takenBack.add(simplified.removeLast());
          // The turning point alone may be a wrong position, and the places
          // after it drift. Further back than that, the car is returning along
          // the same road, and both ways count.
          if (takenBack.length < 2 ||
              distanceBetweenKm(takenBack[1], point) * 1000 < _maxDriftMeters) {
            continue;
          }
          simplified.addAll(takenBack.reversed);
        }
      }

      takenBack.clear();
      simplified.add(point);
    }
    return List<TrackingPoint>.unmodifiable(simplified);
  }

  /// Makes room in a route that has reached its limit. At least half of the
  /// points go, evenly over the whole trip: the first one has to stay, because
  /// it gives the trip its start address. Returns the distance in km that this
  /// straightens away, for the caller to add to the final mileage.
  static double thinOut(
    List<TrackingPoint> points, {
    required double minimumSegmentDistanceMeters,
  }) {
    if (points.length < 3) return 0;
    double length() => calculateDistanceKm(
      points,
      minimumSegmentDistanceMeters: minimumSegmentDistanceMeters,
    );

    final before = length();
    final last = points.last;
    var kept = points.first;
    final duration = last.timestamp.difference(kept.timestamp);
    final spacing = duration ~/ (points.length ~/ 2);
    points.retainWhere((point) {
      final keep =
          identical(point, kept) ||
          identical(point, last) ||
          point.timestamp.difference(kept.timestamp) >= spacing;
      if (keep) kept = point;
      return keep;
    });
    return before - length();
  }

  static double calculateDistanceKm(
    List<TrackingPoint> points, {
    double minimumSegmentDistanceMeters = 0,
  }) {
    final routePoints = simplifyRoutePoints(
      points,
      minimumSegmentDistanceMeters: minimumSegmentDistanceMeters,
    );
    if (routePoints.length < 2) {
      return 0;
    }

    var distanceKm = 0.0;
    for (var i = 1; i < routePoints.length; i++) {
      distanceKm += distanceBetweenKm(routePoints[i - 1], routePoints[i]);
    }
    return distanceKm;
  }

  static double distanceBetweenKm(TrackingPoint start, TrackingPoint end) {
    const earthRadiusKm = 6371.0088;
    final lat1 = _degreesToRadians(start.latitude);
    final lat2 = _degreesToRadians(end.latitude);
    final deltaLat = _degreesToRadians(end.latitude - start.latitude);
    final deltaLon = _degreesToRadians(end.longitude - start.longitude);

    final a =
        math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(deltaLon / 2) *
            math.sin(deltaLon / 2);
    final boundedA = a.clamp(0.0, 1.0);
    final c = 2 * math.atan2(math.sqrt(boundedA), math.sqrt(1 - boundedA));

    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) => degrees * math.pi / 180;

  static double _averageAccuracy(List<TrackingPoint> points) {
    if (points.isEmpty) return 0;
    final total = points.fold<double>(
      0,
      (sum, point) => sum + point.accuracyMeters,
    );
    return total / points.length;
  }

  static int largestGapSeconds(List<TrackingPoint> points) {
    if (points.length < 2) return 0;
    var maxGap = 0;
    for (var i = 1; i < points.length; i++) {
      final gap = points[i].timestamp
          .difference(points[i - 1].timestamp)
          .inSeconds
          .abs();
      if (gap > maxGap) maxGap = gap;
    }
    return maxGap;
  }
}
