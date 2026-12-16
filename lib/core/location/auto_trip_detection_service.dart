import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'tracking_result.dart';
import '../../features/trips/models/trip.dart';
import '../../features/trips/services/trip_service.dart';
import '../../features/work_mode/services/work_mode_service.dart';
import '../notifications/trip_notification_service.dart';
import '../storage/account_data_store.dart';
import 'reverse_geocoding_service.dart';
import 'trip_recovery_store.dart';

enum AutoDetectionState { idle, monitoring, tracking }

enum AutoStopOutcome { stopped, tripSaved, noMovement }

typedef AutoTripStreamFactory = Stream<TrackingPoint> Function();
typedef AutoTripPositionProvider = Future<TrackingPoint?> Function();

class AutoTripDetectionService {
  AutoTripDetectionService({
    required AutoTripStreamFactory monitoringStreamFactory,
    AutoTripPositionProvider? initialPositionProvider,
    TripService? tripService,
  }) : _monitoringStreamFactory = monitoringStreamFactory,
       _initialPositionProvider = initialPositionProvider,
       _tripServiceOverride = tripService;

  final AutoTripStreamFactory _monitoringStreamFactory;
  final AutoTripPositionProvider? _initialPositionProvider;

  // ── Detection thresholds ────────────────────────────────────────────────
  static const double _maxAccuracyMeters =
      TrackingResult.defaultMaxAccuracyMeters;
  static const double _startMaxAccuracyMeters = 75;

  // Start detection: a trip starts after enough displacement, enough
  // cumulative movement, or two consecutive vehicle-speed samples.
  static const int _startWindowSeconds = 180; // 3-min rolling window
  static const double _startDisplacementMeters = 250; // A: first→last in window
  static const int _startOutsideAnchorPoints = 2;
  static const double _startTotalMovementMeters =
      350; // B: cumulative path in window
  static const double _startSpeedKmh = 15.0; // C: instant speed trigger
  static const int _startConsecutivePoints = 3; // N consecutive fast points
  // These were set for positions about eight seconds apart, and detection
  // still looks at no more of them than that. Looking at every one, a wrong
  // position for a few seconds would be enough to start a trip.
  static const Duration _startPointSpacing = Duration(seconds: 7);

  // Stop detection: save the active trip after 3 minutes without meaningful
  // movement, then resume monitoring for the next trip.
  static const int _stopTimeoutSeconds = 180; // 3-min idle → stop
  static const double _stopMovementThresholdMeters =
      100; // meaningful move resets idle
  // A jump away from where the car was that comes straight back within this
  // time was a wrong position or a few of them. Otherwise each would start
  // the three minutes over while the car stands.
  static const int _moveConfirmSeconds = 15;

  static const double _minimumAutoTripDistanceKm = 0.5;
  static const double _autoRouteSegmentMeters = 30;
  static const double _liveMapSegmentMeters = 75;
  static const int _stationaryRouteFreezeSeconds = 45;

  // Runtime caps and polling. The position stream is silent while the phone
  // stands still. Without the polled positions a parked car's trip would not
  // end in time.
  static const int _maxTrackingPoints = 2000;
  static const int _positionPollingSeconds = 8;
  // Monitoring buffer trimmed by time: keep last (window + 1 min headroom).
  static const int _windowRetentionSeconds = _startWindowSeconds + 60;

  // ── Reactive state ──────────────────────────────────────────────────────
  final ValueNotifier<AutoDetectionState> stateNotifier = ValueNotifier(
    AutoDetectionState.idle,
  );
  final ValueNotifier<List<TrackingPoint>> activeRouteNotifier = ValueNotifier(
    const [],
  );

  AutoDetectionState get state => stateNotifier.value;
  bool get isMonitoring => state != AutoDetectionState.idle;
  bool get isTripActive => state == AutoDetectionState.tracking;

  // Fires after each successful trip save so the UI can reload the trip list.
  VoidCallback? onTripSaved;

  // ── Monitoring phase ────────────────────────────────────────────────────
  StreamSubscription<TrackingPoint>? _subscription;
  Timer? _positionPollingTimer;
  bool _isPollingPosition = false;
  int _session = 0;
  Future<void>? _starting;
  Future<AutoStopOutcome>? _stopping;
  Future<bool>? _finishingTrip;
  Future<bool>? _recovering;
  bool _changingAccount = false;
  // Every position of the last few minutes, for the start of the trip, and the
  // ones among them that detection looked at.
  final List<TrackingPoint> _monitoringBuffer = [];
  final List<TrackingPoint> _startPoints = [];
  int _consecutiveSpeedCount = 0;
  // The last position looked at. While the car stands, not all are recorded.
  TrackingPoint? _lastPosition;

  // ── Tracking phase ──────────────────────────────────────────────────────
  final List<TrackingPoint> _trackingPoints = [];
  DateTime? _lastMovementTime;
  TrackingPoint? _lastMovementPoint;
  // Until the last moves are confirmed: where and since when the car was
  // before them, when the first of them came, and the positions since then
  // that wait for it, because the car had stood.
  TrackingPoint? _movedFrom;
  DateTime? _movedFromTime;
  DateTime? _movedAt;
  bool _holdingMoves = false;
  final List<TrackingPoint> _sinceMove = [];
  int _tripRawPointCount = 0;
  int _tripDroppedPointCount = 0;
  // Distance that thinning straightened out of _trackingPoints, and when the
  // trip actually began.
  double _carriedDistanceKm = 0;
  DateTime? _tripStartedAt;
  // The longest wait for a position so far, and up to the last recorded one.
  int _maxGapSeconds = 0;
  int _tripMaxGapSeconds = 0;
  DateTime? _lastCheckpointAt;

  // ── Services ────────────────────────────────────────────────────────────
  final TripService? _tripServiceOverride;
  final _geocodingService = ReverseGeocodingService();
  _AutoTripAccount? _account;

  _AutoTripAccount _captureAccount() => _AutoTripAccount(
    AccountDataStore.current,
    tripService: _tripServiceOverride,
  );

  // ── Public API ──────────────────────────────────────────────────────────

  Future<void> startMonitoring() async {
    if (_changingAccount) return;
    final requestedScope = AccountDataStore.current;
    final stopping = _stopping;
    if (stopping != null) await stopping;
    if (_changingAccount ||
        !identical(requestedScope, AccountDataStore.current)) {
      return;
    }
    final starting = _starting;
    if (starting != null) return starting;
    if (state != AutoDetectionState.idle) return;

    final operation = _startMonitoring();
    _starting = operation;
    try {
      await operation;
    } finally {
      if (identical(_starting, operation)) _starting = null;
    }
  }

  Future<void> _startMonitoring() async {
    final account = _captureAccount();
    _account = account;
    _resetAll();
    final session = ++_session;
    stateNotifier.value = AutoDetectionState.monitoring;
    try {
      _subscription = _monitoringStreamFactory().listen(
        (point) {
          if (session == _session) _onPositionPoint(point);
        },
        onError: (Object error, StackTrace stackTrace) {
          if (kDebugMode) {
            debugPrint('[AutoDetection] location stream failed: $error');
          }
          unawaited(_handleStreamEnd(session));
        },
        onDone: () => unawaited(_handleStreamEnd(session)),
      );
    } catch (_) {
      stateNotifier.value = AutoDetectionState.idle;
      rethrow;
    }
    await _addInitialMonitoringPoint(session);
    if (session != _session || !isMonitoring) return;
    _startPositionPolling();
    if (kDebugMode) {
      debugPrint('[AutoDetection] monitoring started — instance=$hashCode');
    }
    await account.recoveryStore.setMonitoring(true);
    if (session != _session || !isMonitoring) return;
    await TripNotificationService.instance.showAutoDetectionState(active: true);
  }

  Future<void> _handleStreamEnd(int session) async {
    if (session != _session || !isMonitoring) return;
    try {
      await stopMonitoring();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[AutoDetection] saving interrupted stream failed: $error');
      }
    }
  }

  /// Saves a trip that was still being recorded when the app last stopped.
  ///
  /// Detection keeps the active trip in memory, so an OS kill during a long
  /// block used to lose it silently. Call this on startup to finish it.
  /// Returns true when such a trip was found and saved.
  Future<bool> recoverInterruptedTrip() {
    if (_changingAccount || isMonitoring) return Future.value(false);
    return _recovering ??= _recoverInterruptedTrip(
      _captureAccount(),
    ).whenComplete(() => _recovering = null);
  }

  Future<bool> _recoverInterruptedTrip(_AutoTripAccount account) async {
    final interrupted = await account.recoveryStore.loadCheckpoint();
    if (interrupted == null) return false;

    final result = TrackingResult.fromPoints(
      interrupted.points,
      maxAccuracyMeters: _maxAccuracyMeters,
      minimumDistanceKm: _minimumAutoTripDistanceKm,
      minimumSegmentDistanceMeters: _autoRouteSegmentMeters,
      rawPointCountOverride: interrupted.rawPointCount,
      droppedPointCountOverride: interrupted.droppedPointCount,
      carriedDistanceKm: interrupted.carriedDistanceKm,
      startedAtOverride: interrupted.startedAt,
    );
    if (result == null) {
      await account.recoveryStore.clearCheckpoint(
        startedAt: interrupted.startedAt,
      );
      if (kDebugMode) {
        debugPrint('[AutoDetection] interrupted trip too short to save');
      }
      return false;
    }

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] recovering interrupted trip — '
        '${result.distanceKm.toStringAsFixed(2)} km',
      );
    }
    final saved = await _saveTripFromResult(result, account);
    await account.recoveryStore.clearCheckpoint(
      startedAt: interrupted.startedAt,
    );
    return saved;
  }

  /// Whether detection was running when the app last stopped.
  Future<bool> wasMonitoringBeforeRestart() =>
      _captureAccount().recoveryStore.wasMonitoring();

  /// Stops the old session before another account becomes visible.
  /// [completeAccountChange] releases the start gate after scope activation.
  Future<void> prepareForAccountChange() async {
    _changingAccount = true;
    onTripSaved = null;
    await stopMonitoring();
    final recovering = _recovering;
    if (recovering != null) await recovering;
    final finishing = _finishingTrip;
    if (finishing != null) await finishing;
    _account = null;
    _resetAll();
  }

  void completeAccountChange() => _changingAccount = false;

  /// Stops monitoring (and finalises any active trip).
  ///
  /// [resumable] is for a stop the user did not ask for. Detection stays
  /// marked as running, so the app can bring it back by itself, the way it
  /// does after a restart.
  Future<AutoStopOutcome> stopMonitoring({bool resumable = false}) {
    return _stopping ??= _stopMonitoring(
      resumable: resumable,
    ).whenComplete(() => _stopping = null);
  }

  Future<AutoStopOutcome> _stopMonitoring({required bool resumable}) async {
    if (state == AutoDetectionState.idle) return AutoStopOutcome.stopped;

    final account = _account ?? _captureAccount();
    final wasTracking = state == AutoDetectionState.tracking;
    ++_session;
    _starting = null;

    // Flip state first so stale stream callbacks are ignored.
    stateNotifier.value = AutoDetectionState.idle;

    final sub = _subscription;
    _subscription = null;
    _stopPositionPolling();
    await sub?.cancel();
    await account.recoveryStore.setMonitoring(resumable);
    final finishingTrip = _finishingTrip;
    final alreadySaved = finishingTrip != null && await finishingTrip;

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] stopMonitoring — wasTracking=$wasTracking, '
        'trackingPoints=${_trackingPoints.length}',
      );
    }

    await TripNotificationService.instance.showAutoDetectionState(
      active: false,
    );

    if (!wasTracking) {
      final saved = await _finishTrip(fromMonitoringBuffer: true);
      _resetAll();
      return saved || alreadySaved
          ? AutoStopOutcome.tripSaved
          : AutoStopOutcome.noMovement;
    }

    // A jump just before this that has not come back yet is left out, as a
    // wrong position most likely: the car does not jump when it drives off.
    final saved = await _finishTrip();
    _resetAll();
    return saved ? AutoStopOutcome.tripSaved : AutoStopOutcome.noMovement;
  }

  // ── Monitoring stream handler ───────────────────────────────────────────

  void _onPositionPoint(TrackingPoint point) {
    final last = _lastPosition;
    if (last != null && !point.isDueAfter(last)) {
      // While the car stands its positions are not recorded, and one of them
      // may carry the phone's clock, which can be ahead of the satellites'.
      // It must not hold up the positions after it.
      final recorded = _trackingPoints.lastOrNull;
      if (recorded == null ||
          !point.isDueAfter(recorded) ||
          !last.isDueAfter(point)) {
        return;
      }
    }
    switch (state) {
      case AutoDetectionState.monitoring:
        _onMonitoringPoint(point);
      case AutoDetectionState.tracking:
        _onTrackingPoint(point);
      case AutoDetectionState.idle:
        return;
    }
  }

  void _onMonitoringPoint(TrackingPoint point) {
    if (state != AutoDetectionState.monitoring) return;

    if (!point.isAccurateEnough(_maxAccuracyMeters)) {
      if (kDebugMode) {
        debugPrint(
          '[AutoDetection] monitoring point rejected — '
          'accuracy=${point.accuracyMeters.toStringAsFixed(1)} m '
          '(max=$_maxAccuracyMeters m)',
        );
      }
      return;
    }

    _lastPosition = point;
    _monitoringBuffer.add(point);

    // Time-based trim: keep only the last (window + headroom) seconds.
    // This replaces the old count-based cap which was far too small for
    // fast movement with distanceFilter=10.
    final cutoff = point.timestamp.subtract(
      const Duration(seconds: _windowRetentionSeconds),
    );
    _monitoringBuffer.removeWhere((p) => p.timestamp.isBefore(cutoff));

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] monitoring point — '
        'buffer=${_monitoringBuffer.length} pts, '
        'accuracy=${point.accuracyMeters.toStringAsFixed(1)} m, '
        'ts=${point.timestamp.toIso8601String()}',
      );
    }

    final lookedAt = _startPoints.lastOrNull;
    if (lookedAt != null && !point.isDueAfter(lookedAt, _startPointSpacing)) {
      return;
    }
    _startPoints
      ..add(point)
      ..removeWhere((p) => p.timestamp.isBefore(cutoff));
    if (_shouldStartTrip(point)) {
      _transitionToTracking();
    }
  }

  bool _shouldStartTrip(TrackingPoint latest) {
    final windowCutoff = latest.timestamp.subtract(
      const Duration(seconds: _startWindowSeconds),
    );
    final window = _startPoints
        .where((p) => !p.timestamp.isBefore(windowCutoff))
        .toList(growable: false);
    final startQualityWindow = window
        .where((p) => p.accuracyMeters <= _startMaxAccuracyMeters)
        .toList(growable: false);

    if (startQualityWindow.length < 2) {
      if (kDebugMode) {
        debugPrint(
          '[AutoDetection] shouldStart: window too small '
          '(${startQualityWindow.length} start-quality pts in last '
          '${_startWindowSeconds}s)',
        );
      }
      return false;
    }

    final firstPoint = startQualityWindow.first;
    if (!_hasLeftStartAnchor(startQualityWindow, firstPoint)) {
      if (kDebugMode) {
        debugPrint('[AutoDetection] shouldStart: still inside start anchor');
      }
      _consecutiveSpeedCount = 0;
      return false;
    }

    // Condition A: displacement first→last >= _startDisplacementMeters
    final displacementM =
        TrackingResult.distanceBetweenKm(firstPoint, startQualityWindow.last) *
        1000;
    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] shouldStart A: displacement='
        '${displacementM.toStringAsFixed(0)} m '
        '(threshold=${_startDisplacementMeters.toStringAsFixed(0)} m)',
      );
    }
    if (displacementM >= _startDisplacementMeters) {
      if (kDebugMode) debugPrint('[AutoDetection] start trigger: displacement');
      return true;
    }

    // Condition B: cumulative path >= _startTotalMovementMeters
    final totalM =
        TrackingResult.calculateDistanceKm(startQualityWindow) * 1000;
    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] shouldStart B: total movement='
        '${totalM.toStringAsFixed(0)} m '
        '(threshold=${_startTotalMovementMeters.toStringAsFixed(0)} m)',
      );
    }
    if (totalM >= _startTotalMovementMeters) {
      if (kDebugMode) {
        debugPrint('[AutoDetection] start trigger: total movement');
      }
      return true;
    }

    // Condition C: speed >= _startSpeedKmh for N consecutive point pairs.
    // Use inMilliseconds to avoid zero-rounding on sub-second intervals.
    if (startQualityWindow.length >= 2) {
      final prev = startQualityWindow[startQualityWindow.length - 2];
      final current = startQualityWindow.last;
      final dtMs = current.timestamp.difference(prev.timestamp).inMilliseconds;
      if (dtMs > 0) {
        final km = TrackingResult.distanceBetweenKm(prev, current);
        final kmh = km / (dtMs / 3600000.0);
        if (kDebugMode) {
          debugPrint(
            '[AutoDetection] shouldStart C: speed='
            '${kmh.toStringAsFixed(1)} km/h '
            '(threshold=$_startSpeedKmh, '
            'consecutive=$_consecutiveSpeedCount/$_startConsecutivePoints)',
          );
        }
        if (kmh >= _startSpeedKmh) {
          _consecutiveSpeedCount++;
          if (_consecutiveSpeedCount >= _startConsecutivePoints) {
            if (kDebugMode) debugPrint('[AutoDetection] start trigger: speed');
            return true;
          }
        } else {
          _consecutiveSpeedCount = 0;
        }
      }
    }

    return false;
  }

  bool _hasLeftStartAnchor(List<TrackingPoint> window, TrackingPoint anchor) {
    var outsideCount = 0;
    for (final point in window) {
      final meters = TrackingResult.distanceBetweenKm(anchor, point) * 1000;
      if (meters >= _startDisplacementMeters) {
        outsideCount++;
      }
    }
    return outsideCount >= _startOutsideAnchorPoints;
  }

  Future<void> _addInitialMonitoringPoint(int session) async {
    final provider = _initialPositionProvider;
    if (provider == null || state != AutoDetectionState.monitoring) return;

    try {
      final point = await provider();
      if (point == null ||
          session != _session ||
          state != AutoDetectionState.monitoring) {
        return;
      }
      _onPositionPoint(point);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AutoDetection] initial getCurrentPosition failed: $e');
      }
    }
  }

  // ── Tracking stream handler ─────────────────────────────────────────────

  void _startPositionPolling() {
    if (_initialPositionProvider == null || _positionPollingTimer != null) {
      return;
    }

    _positionPollingTimer = Timer.periodic(
      const Duration(seconds: _positionPollingSeconds),
      (_) => _pollCurrentPosition(),
    );
  }

  void _stopPositionPolling() {
    _positionPollingTimer?.cancel();
    _positionPollingTimer = null;
    _isPollingPosition = false;
  }

  Future<void> _pollCurrentPosition() async {
    final provider = _initialPositionProvider;
    if (provider == null ||
        state == AutoDetectionState.idle ||
        _isPollingPosition) {
      return;
    }

    _isPollingPosition = true;
    final session = _session;
    try {
      final point = await provider();
      if (point == null ||
          session != _session ||
          state == AutoDetectionState.idle) {
        return;
      }
      _onPositionPoint(point);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AutoDetection] polling getCurrentPosition failed: $e');
      }
    } finally {
      if (session == _session) _isPollingPosition = false;
    }
  }

  void _onTrackingPoint(TrackingPoint point) {
    if (state != AutoDetectionState.tracking) return;
    _tripRawPointCount++;

    if (!point.isAccurateEnough(_maxAccuracyMeters)) {
      _tripDroppedPointCount++;
      if (kDebugMode) {
        debugPrint(
          '[AutoDetection] tracking point rejected — '
          'accuracy=${point.accuracyMeters.toStringAsFixed(1)} m',
        );
      }
      return;
    }

    // Jumps that come straight back to where the car was were wrong
    // positions. The car has made the others, once one of them is a while old.
    final from = _movedFrom;
    final movedAt = _movedAt;
    var backFromRecordedMove = false;
    if (from != null &&
        TrackingResult.distanceBetweenKm(from, point) * 1000 <
            _stopMovementThresholdMeters) {
      if (kDebugMode) {
        debugPrint(
          '[AutoDetection] wrong move ignored — '
          '${_sinceMove.length} positions left out',
        );
      }
      backFromRecordedMove = !_holdingMoves;
      _lastMovementPoint = from;
      _lastMovementTime = _movedFromTime;
      _clearMoves();
    } else if (movedAt != null &&
        point.timestamp.difference(movedAt).inSeconds >= _moveConfirmSeconds) {
      _confirmMoves();
    }

    final last = _lastPosition;
    if (last != null) {
      _maxGapSeconds = math.max(
        _maxGapSeconds,
        point.timestamp.difference(last.timestamp).inSeconds,
      );
    }
    _lastPosition = point;
    // A car gets that far from its last position only at speed. A phone at
    // rest does when it reports a wrong position.
    final jumped =
        last != null &&
        TrackingResult.distanceBetweenKm(last, point) * 1000 >=
            _stopMovementThresholdMeters;

    final prev = _lastMovementPoint;
    final prevTime = _lastMovementTime;
    if (prev == null || prevTime == null) {
      _lastMovementTime = point.timestamp;
      _lastMovementPoint = point;
      _keepTrackingPoint(point);
      return;
    }

    final meters = TrackingResult.distanceBetweenKm(prev, point) * 1000;
    final idleSec = point.timestamp.difference(prevTime).inSeconds;
    if (meters >= _stopMovementThresholdMeters) {
      if (_movedAt == null && jumped) {
        _movedFrom = prev;
        _movedFromTime = prevTime;
        _movedAt = point.timestamp;
        // Once the car has stood, its route waits for the move to be real.
        _holdingMoves = idleSec >= _stationaryRouteFreezeSeconds;
      }
      _lastMovementTime = point.timestamp;
      _lastMovementPoint = point;
      _keepTrackingPoint(point);
      if (kDebugMode) {
        debugPrint(
          '[AutoDetection] idle timer reset — '
          'moved ${meters.toStringAsFixed(0)} m',
        );
      }
      return;
    }

    if (idleSec < _stationaryRouteFreezeSeconds) {
      _keepTrackingPoint(point);
      if (kDebugMode) {
        debugPrint(
          '[AutoDetection] stationary for ${idleSec}s '
          '(timeout=${_stopTimeoutSeconds}s, '
          'last move=${meters.toStringAsFixed(0)} m)',
        );
      }
      return;
    }
    // The wrong positions just recorded need the way back in the route, which
    // leaves them out of the distance then. Not one from after the trip,
    // when the phone had no position for minutes.
    if (backFromRecordedMove && idleSec < _stopTimeoutSeconds) {
      _recordTrackingPoint(point);
    }
    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] stationary GPS drift suppressed - '
        'idle=${idleSec}s, drift=${meters.toStringAsFixed(0)} m',
      );
    }
    if (idleSec >= _stopTimeoutSeconds) {
      if (kDebugMode) {
        debugPrint(
          '[AutoDetection] stop condition met - '
          'idle for ${idleSec}s',
        );
      }
      _autoStopTrip(); // fire-and-forget; state guard prevents re-entry
    }
  }

  /// Records [point] now, or once the move before it is confirmed.
  void _keepTrackingPoint(TrackingPoint point) {
    if (_movedAt != null && _holdingMoves) {
      _sinceMove.add(point);
    } else {
      _recordTrackingPoint(point);
    }
  }

  void _confirmMoves() {
    final waiting = List<TrackingPoint>.of(_sinceMove);
    _clearMoves();
    waiting.forEach(_recordTrackingPoint);
  }

  void _clearMoves() {
    _movedFrom = null;
    _movedFromTime = null;
    _movedAt = null;
    _holdingMoves = false;
    _sinceMove.clear();
  }

  void _recordTrackingPoint(TrackingPoint point) {
    _trackingPoints.add(point);
    _tripMaxGapSeconds = _maxGapSeconds;
    if (_trackingPoints.length > _maxTrackingPoints) {
      _makeRoomForPoints();
    }
    _publishActiveRoute();
    unawaited(_checkpointIfDue());

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] tracking point — '
        'count=${_trackingPoints.length}, '
        'accuracy=${point.accuracyMeters.toStringAsFixed(1)} m',
      );
    }
  }

  /// Thins the route once the buffer is full, banking the distance this
  /// straightens away.
  ///
  /// Dropping the oldest points instead would leave the trip without its
  /// start: the address and the map would begin somewhere along the way.
  void _makeRoomForPoints() {
    _carriedDistanceKm += TrackingResult.thinOut(
      _trackingPoints,
      minimumSegmentDistanceMeters: _autoRouteSegmentMeters,
    );

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] thinned to ${_trackingPoints.length} points — '
        'carried=${_carriedDistanceKm.toStringAsFixed(2)} km',
      );
    }
  }

  Future<void> _checkpointIfDue() async {
    final startedAt = _tripStartedAt;
    if (startedAt == null || state != AutoDetectionState.tracking) return;

    final now = DateTime.now();
    final last = _lastCheckpointAt;
    if (last != null &&
        now.difference(last) < TripRecoveryStore.checkpointInterval) {
      return;
    }
    _lastCheckpointAt = now;

    final account = _account;
    if (account == null) return;
    await account.recoveryStore.saveCheckpoint(
      points: List<TrackingPoint>.from(_trackingPoints),
      carriedDistanceKm: _carriedDistanceKm,
      startedAt: startedAt,
      rawPointCount: _tripRawPointCount,
      droppedPointCount: _tripDroppedPointCount,
    );
  }

  // ── State transitions ───────────────────────────────────────────────────

  void _transitionToTracking() {
    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] transitioning to tracking — '
        'seeding ${_monitoringBuffer.length} monitoring points',
      );
    }

    // Seed active trip from the monitoring window so the route starts from
    // when movement was first detected, not from the threshold-fire point.
    _trackingPoints
      ..clear()
      ..addAll(_monitoringBuffer);
    _tripRawPointCount = _trackingPoints.length;
    _tripDroppedPointCount = 0;
    _maxGapSeconds = TrackingResult.largestGapSeconds(_trackingPoints);
    _tripMaxGapSeconds = _maxGapSeconds;
    _carriedDistanceKm = 0;
    _lastCheckpointAt = null;
    _tripStartedAt = _trackingPoints.isNotEmpty
        ? _trackingPoints.first.timestamp
        : DateTime.now();
    _publishActiveRoute();
    _lastMovementPoint = _trackingPoints.isNotEmpty
        ? _trackingPoints.last
        : null;
    _lastMovementTime = _lastMovementPoint?.timestamp ?? DateTime.now();
    _clearMoves();

    stateNotifier.value = AutoDetectionState.tracking;
    unawaited(_checkpointIfDue());

    // Keep the existing foreground location stream alive. Starting a new
    // location foreground service while the screen is off can be throttled by
    // Android, which may cut the route short mid-trip.

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] tracking active — '
        '${_trackingPoints.length} initial points',
      );
    }
  }

  Future<void> _autoStopTrip() async {
    if (state != AutoDetectionState.tracking) return;

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] auto-stop — '
        '${_trackingPoints.length} tracking points',
      );
    }

    // Flip to monitoring first to block re-entry from additional GPS points.
    stateNotifier.value = AutoDetectionState.monitoring;
    _resetMonitoringBuffers();
    final operation = _finishTrip();
    _finishingTrip = operation;
    try {
      await operation;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[AutoDetection] auto-stop save failed: $error');
      }
    } finally {
      if (identical(_finishingTrip, operation)) _finishingTrip = null;
    }
  }

  // ── Trip persistence ────────────────────────────────────────────────────

  /// Returns true if a trip meeting the minimum distance threshold was saved.
  Future<bool> _finishTrip({bool fromMonitoringBuffer = false}) async {
    final account = _account ?? _captureAccount();
    final sourcePoints = fromMonitoringBuffer
        ? _monitoringBuffer
        : _trackingPoints;
    final points = List<TrackingPoint>.from(sourcePoints);
    final carriedDistanceKm = fromMonitoringBuffer ? 0.0 : _carriedDistanceKm;
    final startedAt = fromMonitoringBuffer ? null : _tripStartedAt;
    final rawPointCount = fromMonitoringBuffer
        ? points.length
        : _tripRawPointCount;
    final droppedPointCount = fromMonitoringBuffer ? 0 : _tripDroppedPointCount;
    final maxGapSeconds = fromMonitoringBuffer ? null : _tripMaxGapSeconds;
    _trackingPoints.clear();
    _carriedDistanceKm = 0;
    _tripStartedAt = null;
    _lastCheckpointAt = null;
    activeRouteNotifier.value = const [];
    // Keep a final recovery copy until the trip has been persisted.
    final checkpointStart = startedAt ?? points.firstOrNull?.timestamp;
    if (checkpointStart != null) {
      await account.recoveryStore.saveCheckpoint(
        points: points,
        carriedDistanceKm: carriedDistanceKm,
        startedAt: checkpointStart,
        rawPointCount: rawPointCount,
        droppedPointCount: droppedPointCount,
      );
    }

    if (kDebugMode) {
      debugPrint('[AutoDetection] _finishTrip — ${points.length} points');
    }

    final result = TrackingResult.fromPoints(
      points,
      maxAccuracyMeters: _maxAccuracyMeters,
      minimumDistanceKm: _minimumAutoTripDistanceKm,
      minimumSegmentDistanceMeters: _autoRouteSegmentMeters,
      rawPointCountOverride: rawPointCount,
      droppedPointCountOverride: droppedPointCount,
      carriedDistanceKm: carriedDistanceKm,
      startedAtOverride: startedAt,
      maxGapSecondsOverride: maxGapSeconds,
    );

    if (result == null) {
      if (checkpointStart != null) {
        await account.recoveryStore.clearCheckpoint(startedAt: checkpointStart);
      }
      if (kDebugMode) {
        if (points.isEmpty) {
          debugPrint('[AutoDetection] result=null — no accurate points');
        } else if (points.length < 2) {
          debugPrint(
            '[AutoDetection] result=null — '
            'too few points (${points.length})',
          );
        } else {
          final distM = TrackingResult.calculateDistanceKm(points) * 1000;
          debugPrint(
            '[AutoDetection] result=null — '
            'distance=${distM.toStringAsFixed(0)} m below minimum '
            '(${(_minimumAutoTripDistanceKm * 1000).toStringAsFixed(0)} m)',
          );
        }
      }
      return false;
    }

    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] result dist='
        '${result.distanceKm.toStringAsFixed(3)} km, '
        'points=${result.points.length}',
      );
    }

    final saved = await _saveTripFromResult(result, account);
    await account.recoveryStore.clearCheckpoint(startedAt: checkpointStart);
    return saved;
  }

  /// Writes a finished [TrackingResult] into the trip log for review.
  Future<bool> _saveTripFromResult(
    TrackingResult result,
    _AutoTripAccount account,
  ) async {
    final start = result.points.first;
    final end = result.points.last;

    final addresses = await Future.wait([
      _reverseGeocodeSafely(start.latitude, start.longitude),
      _reverseGeocodeSafely(end.latitude, end.longitude),
    ]);

    // A restart between saving and checkpoint cleanup must not add the trip
    // or its odometer distance twice.
    final tripId = 'auto_${result.startedAt.microsecondsSinceEpoch}';
    final workSettings = await account.workModeService.loadSettings();
    final matchedShift = account.workModeService.matchingShiftAt(
      workSettings,
      result.startedAt,
    );
    if (kDebugMode) {
      debugPrint(
        '[AutoDetection] saving trip id=$tripId '
        'from=${addresses[0]} to=${addresses[1]}',
      );
    }

    await account.tripService.addTrip(
      Trip(
        id: tripId,
        from: addresses[0] ?? 'Detected start',
        to: addresses[1] ?? 'Detected end',
        distance: result.distanceKm,
        category: matchedShift == null ? 'personal' : 'business',
        date: result.startedAt.toLocal(),
        platformName: matchedShift?.platformName,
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
              (p) => TripRoutePoint(
                latitude: p.latitude,
                longitude: p.longitude,
                timestamp: p.timestamp.toLocal(),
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
    if (!_changingAccount &&
        identical(account.scope, AccountDataStore.current)) {
      await TripNotificationService.instance.showTripSavedForReview(
        distanceKm: result.distanceKm,
      );
    }

    if (kDebugMode) {
      debugPrint('[AutoDetection] trip saved id=$tripId');
    }
    if (!_changingAccount &&
        identical(account.scope, AccountDataStore.current)) {
      onTripSaved?.call();
    }
    return true;
  }

  // ── Reset helpers ───────────────────────────────────────────────────────

  void _resetMonitoringBuffers() {
    _monitoringBuffer.clear();
    _startPoints.clear();
    _consecutiveSpeedCount = 0;
    _lastPosition = null;
  }

  void _resetAll() {
    _carriedDistanceKm = 0;
    _tripStartedAt = null;
    _lastCheckpointAt = null;
    _resetMonitoringBuffers();
    _trackingPoints.clear();
    activeRouteNotifier.value = const [];
    _lastMovementTime = null;
    _lastMovementPoint = null;
    _clearMoves();
    _tripRawPointCount = 0;
    _tripDroppedPointCount = 0;
  }

  void _publishActiveRoute() {
    final visibleRoute = TrackingResult.simplifyRoutePoints(
      _trackingPoints,
      minimumSegmentDistanceMeters: _liveMapSegmentMeters,
    );
    activeRouteNotifier.value = List<TrackingPoint>.unmodifiable(visibleRoute);
  }

  Future<String?> _reverseGeocodeSafely(
    double latitude,
    double longitude,
  ) async {
    try {
      return await _geocodingService.reverseGeocode(latitude, longitude);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AutoDetection] reverse geocoding failed: $e');
      }
      return null;
    }
  }
}

/// Immutable dependencies carried through geocoding, disk writes and cleanup.
class _AutoTripAccount {
  _AutoTripAccount(this.scope, {TripService? tripService})
    : tripService = tripService ?? TripService(scope: scope),
      workModeService = WorkModeService(scope: scope),
      recoveryStore = TripRecoveryStore(scope: scope);

  final AccountDataScope scope;
  final TripService tripService;
  final WorkModeService workModeService;
  final TripRecoveryStore recoveryStore;
}
