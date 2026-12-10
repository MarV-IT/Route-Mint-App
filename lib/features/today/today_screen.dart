import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/backup/cloud_backup_service.dart';
import '../../core/device/battery_optimization_service.dart';
import '../../core/localization/app_strings.dart';
import '../../core/location/geolocator_tracking_provider.dart';
import '../../core/location/location_permission_service.dart';
import '../../core/location/reverse_geocoding_service.dart';
import '../../core/location/tracking_result.dart';
import '../../core/notifications/trip_notification_service.dart';
import '../../core/preferences/user_preferences.dart';
import '../../core/storage/account_data_store.dart';
import '../../core/subscription/entitlement_service.dart';
import '../../core/subscription/pro_feature_gate.dart';
import '../../core/tax/tax_service.dart';
import '../../shared/utils/distance_utils.dart';
import '../../shared/utils/number_input.dart';
import '../../shared/widgets/quick_actions_card.dart';
import '../../shared/widgets/summary_card.dart';
import '../../app/app.dart';
import '../trips/models/trip.dart';
import '../trips/services/trip_service.dart';
import '../trips/trip_deduction.dart';
import '../work_mode/services/work_mode_service.dart';
import 'auto_detection_card.dart';
import 'brake_pad_card.dart';
import 'deduction_card.dart';
import 'foreground_tracking_card.dart';
import 'live_trip_map_card.dart';
import 'location_disclosure.dart';
import 'odometer_reminder.dart';
import 'oil_change_card.dart';
import '../../core/help/help_catalog.dart';
import '../../shared/widgets/help_hint.dart';

enum _DashboardPeriod { today, thisWeek, thisMonth, thisYear }

const _useCompactHomeHeader = true;

class _SetupChecklistCard extends StatelessWidget {
  const _SetupChecklistCard({
    required this.strings,
    required this.countryDone,
    required this.vehicleDone,
    required this.autoDetectionDone,
    required this.workShiftDone,
    required this.cloudBackupDone,
    required this.autoDetectionNeedsPro,
    required this.cloudBackupNeedsPro,
  });

  final AppStrings strings;
  final bool countryDone;
  final bool vehicleDone;
  final bool autoDetectionDone;
  final bool workShiftDone;
  final bool cloudBackupDone;

  /// The step cannot be done on the user's current plan; it is marked Pro.
  final bool autoDetectionNeedsPro;
  final bool cloudBackupNeedsPro;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = [
      (strings.checklistChooseCountry, countryDone, false),
      (strings.checklistAddVehicle, vehicleDone, false),
      (
        strings.checklistEnableAutoDetection,
        autoDetectionDone,
        autoDetectionNeedsPro,
      ),
      (strings.checklistAddWorkShift, workShiftDone, false),
      (strings.checklistCloudBackup, cloudBackupDone, cloudBackupNeedsPro),
    ];

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.checklist_outlined, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.setupChecklist,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final item in items) ...[
              _ChecklistRow(
                strings: strings,
                label: item.$1,
                isDone: item.$2,
                needsPro: item.$3,
              ),
              if (item != items.last) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.strings,
    required this.label,
    required this.isDone,
    required this.needsPro,
  });

  final AppStrings strings;
  final String label;
  final bool isDone;
  final bool needsPro;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          isDone ? Icons.check_box : Icons.check_box_outline_blank,
          size: 22,
          color: isDone ? cs.primary : cs.onSurfaceVariant,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        if (needsPro) ...[const SizedBox(width: 8), ProBadge(strings: strings)],
      ],
    );
  }
}

class _WeeklyOdometerReminderCard extends StatelessWidget {
  const _WeeklyOdometerReminderCard({
    required this.strings,
    required this.unit,
    required this.controller,
    required this.onSave,
  });

  final AppStrings strings;
  final AppUnit unit;
  final TextEditingController controller;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.speed_outlined, color: cs.onTertiaryContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.weeklyOdometerReminder,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: cs.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              strings.weeklyOdometerReminderMessage,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onTertiaryContainer),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.currentOdometer,
                suffixText: unitLabel(unit),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: onSave,
                icon: const Icon(Icons.check),
                label: Text(strings.updateOdometer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewInboxCard extends StatelessWidget {
  const _ReviewInboxCard({
    required this.strings,
    required this.count,
    required this.onReviewTrips,
  });

  final AppStrings strings;
  final int count;
  final VoidCallback onReviewTrips;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  color: cs.onSecondaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.tripsNeedReviewCount(count),
                        softWrap: true,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: cs.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.reviewDetectedTripsBeforeExport,
                        softWrap: true,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: cs.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonal(
                onPressed: onReviewTrips,
                child: Text(
                  strings.reviewTrips,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactProFeatureCard extends StatelessWidget {
  const _CompactProFeatureCard({
    required this.strings,
    required this.title,
    required this.icon,
  });

  final AppStrings strings;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.secondaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openGoProScreen(context, strings),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: cs.onSecondaryContainer),
                  const Spacer(),
                  Icon(
                    Icons.workspace_premium_outlined,
                    size: 18,
                    color: cs.onSecondaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: cs.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.goPro,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.onSecondaryContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackingSetupWarningCard extends StatelessWidget {
  const _TrackingSetupWarningCard({
    required this.strings,
    required this.onCheckPermissions,
  });

  final AppStrings strings;
  final VoidCallback onCheckPermissions;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_outlined, color: cs.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.trackingSetupWarningTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: cs.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.trackingSetupWarningBody,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: cs.onErrorContainer),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: onCheckPermissions,
                    icon: const Icon(Icons.health_and_safety_outlined),
                    label: Text(strings.checkPermissions),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FuelLogShortcutCard extends StatelessWidget {
  const _FuelLogShortcutCard({
    required this.strings,
    required this.onOpenFuelLog,
  });

  final AppStrings strings;
  final VoidCallback onOpenFuelLog;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onOpenFuelLog,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.local_gas_station_outlined,
                  color: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.fuelLog,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.addFuel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class TodayScreen extends StatefulWidget {
  final AppStrings strings;
  final AppUnit unit;
  final UserPreferences preferences;
  final ValueChanged<UserPreferences> onPreferencesChanged;
  final Future<void> Function() onPreferencesRefresh;
  final VoidCallback onStartTrip;
  final VoidCallback onAddManually;
  final VoidCallback onAddExpense;
  final VoidCallback onReviewTrips;
  final Future<void> Function() onCheckPermissions;
  final VoidCallback onOpenFuelLog;

  /// Defaults to the real service; tests pass one that needs no Firebase.
  final CloudBackupService? cloudBackupService;

  const TodayScreen({
    super.key,
    required this.strings,
    required this.unit,
    required this.preferences,
    required this.onPreferencesChanged,
    required this.onPreferencesRefresh,
    required this.onStartTrip,
    required this.onAddManually,
    required this.onAddExpense,
    required this.onReviewTrips,
    required this.onCheckPermissions,
    required this.onOpenFuelLog,
    this.cloudBackupService,
  });

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> with WidgetsBindingObserver {
  final _taxService = TaxService();
  final _tripService = TripService();
  final _workModeService = WorkModeService();
  late final CloudBackupService _cloudBackupService =
      widget.cloudBackupService ?? CloudBackupService();
  final _batteryService = BatteryOptimizationService();
  final _permissionService = LocationPermissionService();
  final _geocodingService = ReverseGeocodingService();
  late final TextEditingController _odometerReminderController;

  _DashboardPeriod _period = _DashboardPeriod.today;
  List<Trip> _periodTrips = [];
  double _totalDistance = 0;
  double _businessDistance = 0;
  double _taxPeriod = 0;
  int _needsReviewCount = 0;
  bool _hasWorkShift = false;
  bool _hasCloudBackup = false;
  bool _trackingActionBusy = false;
  bool? _notificationsEnabled;
  bool? _batteryUnrestricted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _odometerReminderController = TextEditingController(
      text: _odometerDisplayText(widget.preferences.vehicleOdometerKm),
    );
    _loadTrips();
    _loadSetupChecklistState();
    _enforceProEntitlements();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _odometerReminderController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Permissions and battery settings are changed in Android settings, so
    // re-check them whenever the user comes back to the app.
    if (state == AppLifecycleState.resumed) {
      _refreshPermissionStatus();
    }
  }

  @override
  void didUpdateWidget(TodayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preferences.country != widget.preferences.country) {
      setState(() {
        _taxPeriod = _taxService.calculateTaxForTrips(
          businessDistances(_periodTrips),
          widget.preferences.country,
        );
      });
    }
    if (oldWidget.preferences != widget.preferences) {
      if (oldWidget.preferences.vehicleOdometerKm !=
          widget.preferences.vehicleOdometerKm) {
        _odometerReminderController.text = _odometerDisplayText(
          widget.preferences.vehicleOdometerKm,
        );
      }
      _loadSetupChecklistState();
      _enforceProEntitlements();
    }
  }

  /// Automatic detection does not keep running without Pro. The setting is
  /// the user's and stays as it is: Pro can be missing for a moment, for
  /// example at launch before the store has answered.
  void _enforceProEntitlements() {
    if (EntitlementService(widget.preferences).canUseAutoDetection) return;
    // Called while building, and stopping makes other widgets rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) => _pauseAutoDetection());
  }

  Future<void> _pauseAutoDetection() async {
    if (!mounted ||
        EntitlementService(widget.preferences).canUseAutoDetection ||
        !appAutoDetectionService.isMonitoring) {
      return;
    }
    // Resumable, so the app can bring detection back when Pro returns.
    await appAutoDetectionService.stopMonitoring(resumable: true);
  }

  /// Starting detection on Home is what switches the feature on for this
  /// account: the setup list, the reliability warning and the restart after
  /// an app kill all read this setting, and no other screen can change it.
  void _rememberAutoDetectionOn() {
    if (!mounted || widget.preferences.autoTripDetectionEnabled) return;
    widget.onPreferencesChanged(
      widget.preferences.copyWith(autoTripDetectionEnabled: true),
    );
  }

  String _odometerDisplayText(double? km) {
    if (km == null) return '';
    return fromKilometers(km, widget.unit).toStringAsFixed(0);
  }

  Future<void> _loadSetupChecklistState() async {
    final workSettings = await _workModeService.loadSettings();
    final hasCloudBackup = await _cloudBackupService.hasCloudBackup();
    final notifications = await TripNotificationService.instance
        .areNotificationsEnabled();
    final battery = await _batteryService.isIgnoringBatteryOptimizations();
    if (!mounted) return;

    setState(() {
      _hasWorkShift = workSettings.shifts.isNotEmpty;
      _hasCloudBackup = hasCloudBackup;
      _notificationsEnabled = notifications;
      _batteryUnrestricted = battery;
    });
  }

  /// Re-checks only the tracking-reliability bits (notifications + battery),
  /// so the setup warning card reacts without re-querying the cloud backup.
  Future<void> _refreshPermissionStatus() async {
    final notifications = await TripNotificationService.instance
        .areNotificationsEnabled();
    final battery = await _batteryService.isIgnoringBatteryOptimizations();
    if (!mounted) return;

    setState(() {
      _notificationsEnabled = notifications;
      _batteryUnrestricted = battery;
    });
  }

  Future<void> _openPermissionCheck() async {
    await widget.onCheckPermissions();
    if (!mounted) return;
    await _refreshPermissionStatus();
  }

  bool get _countryChecklistDone => widget.preferences.onboardingCompleted;

  bool get _vehicleChecklistDone =>
      widget.preferences.vehicleDescription != null;

  /// The two steps that need Pro count only for someone who has it. Without
  /// Pro they cannot be done, and the card would stay on Home for ever; when
  /// Pro arrives the card comes back with them.
  bool get _setupChecklistComplete {
    final entitlements = EntitlementService(widget.preferences);
    return _countryChecklistDone &&
        _vehicleChecklistDone &&
        _hasWorkShift &&
        (!entitlements.canUseAutoDetection ||
            widget.preferences.autoTripDetectionEnabled) &&
        (!entitlements.canUseCloudBackup || _hasCloudBackup);
  }

  // The setting outlives Pro, but the warning is about detection that runs.
  bool get _shouldShowTrackingSetupWarning =>
      EntitlementService(widget.preferences).canUseAutoDetection &&
      widget.preferences.autoTripDetectionEnabled &&
      (_notificationsEnabled == false || _batteryUnrestricted == false);

  bool get _isWeeklyOdometerReminderDue => isWeeklyOdometerReminderDue(
    now: DateTime.now(),
    lastUpdate: widget.preferences.lastOdometerUpdateAt,
  );

  Future<void> _saveWeeklyOdometer() async {
    final value = parseDecimalInput(_odometerReminderController.text);
    if (value == null || value < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.odometerCannotBeNegative)),
      );
      return;
    }

    final updated = widget.preferences.copyWith(
      vehicleOdometerKm: toKilometers(value, widget.unit),
      lastOdometerUpdateAt: DateTime.now(),
    );
    widget.onPreferencesChanged(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(widget.strings.odometerUpdated)));
  }

  bool _isInPeriod(DateTime tripDate) {
    final now = DateTime.now();
    switch (_period) {
      case _DashboardPeriod.today:
        return tripDate.year == now.year &&
            tripDate.month == now.month &&
            tripDate.day == now.day;
      case _DashboardPeriod.thisWeek:
        final weekStart = DateTime(
          now.year,
          now.month,
          now.day - (now.weekday - 1),
        );
        final dayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
        return !tripDate.isBefore(weekStart) && !tripDate.isAfter(dayEnd);
      case _DashboardPeriod.thisMonth:
        return tripDate.year == now.year && tripDate.month == now.month;
      case _DashboardPeriod.thisYear:
        return tripDate.year == now.year;
    }
  }

  Future<void> _loadTrips() async {
    final allTrips = await _tripService.loadTrips();
    final periodTrips = allTrips
        .where((trip) => _isInPeriod(trip.date))
        .toList();

    double total = 0;
    double business = 0;

    for (final trip in periodTrips) {
      total += trip.distance;
      if (trip.category == 'business') {
        business += trip.distance;
      }
    }

    final needsReview = allTrips
        .where((t) => t.reviewStatus == TripReviewStatus.needsReview)
        .length;

    if (!mounted) return;

    setState(() {
      _periodTrips = periodTrips;
      _totalDistance = total;
      _businessDistance = business;
      _taxPeriod = _taxService.calculateTaxForTrips(
        businessDistances(periodTrips),
        widget.preferences.country,
      );
      _needsReviewCount = needsReview;
    });
  }

  void _handleTripSaved() {
    _loadTrips();
    widget.onPreferencesRefresh();
  }

  Future<void> _handleQuickStartTrip() async {
    if (_trackingActionBusy) return;

    final isTracking = appTrackingService.isTrackingNotifier.value;
    if (isTracking || appTrackingService.hasPendingTripNotifier.value) {
      await _stopQuickTrip();
    } else {
      await _startQuickTrip();
    }
  }

  Future<void> _startQuickTrip() async {
    final scope = AccountDataStore.current;
    setState(() => _trackingActionBusy = true);
    try {
      final status = await requestLocationWithDisclosure(
        context,
        strings: widget.strings,
        permissionService: _permissionService,
      );
      if (!mounted || !identical(scope, AccountDataStore.current)) return;

      switch (status) {
        case LocationPermissionStatus.granted:
          await TripNotificationService.instance.requestPermission();
          if (!mounted || !identical(scope, AccountDataStore.current)) return;
          final started = await appTrackingService.startTracking();
          if (!started && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(widget.strings.trackingError)),
            );
          }
        case LocationPermissionStatus.denied:
        case LocationPermissionStatus.permanentlyDenied:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.strings.locationPermissionRequired)),
          );
        case LocationPermissionStatus.serviceDisabled:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.strings.locationServicesDisabled)),
          );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(widget.strings.trackingError)));
    } finally {
      if (mounted) setState(() => _trackingActionBusy = false);
    }
  }

  Future<void> _stopQuickTrip() async {
    setState(() => _trackingActionBusy = true);
    try {
      final (result, reason) = await appTrackingService.stopTracking();
      if (result == null) {
        if (!mounted) return;
        final msg = switch (reason) {
          TrackingFailureReason.noAccuratePoints =>
            widget.strings.noGpsPointsRecorded,
          TrackingFailureReason.tooFewPoints =>
            widget.strings.notEnoughMovementDetected,
          TrackingFailureReason.distanceTooShort =>
            widget.strings.notEnoughMovementDetected,
          null => widget.strings.notEnoughMovementDetected,
        };
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
        return;
      }

      final start = result.points.first;
      final end = result.points.last;
      final addresses = await Future.wait([
        _reverseGeocodeSafely(start.latitude, start.longitude),
        _reverseGeocodeSafely(end.latitude, end.longitude),
      ]);
      final workSettings = await _workModeService.loadSettings();
      final platformName = _workModeService
          .matchingShiftAt(workSettings, result.startedAt)
          ?.platformName;

      await _tripService.addTrip(
        _buildTrackedTrip(
          result: result,
          from: addresses[0],
          to: addresses[1],
          platformName: platformName,
        ),
      );
      await TripNotificationService.instance.showTripSavedForReview(
        distanceKm: result.distanceKm,
      );

      _handleTripSaved();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.strings.detectedTripSavedForReview)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(widget.strings.trackingError)));
    } finally {
      if (mounted) setState(() => _trackingActionBusy = false);
    }
  }

  Trip _buildTrackedTrip({
    required TrackingResult result,
    required String? from,
    required String? to,
    required String? platformName,
  }) {
    final start = result.points.first;
    final end = result.points.last;
    return Trip(
      id: 'manual_${result.startedAt.microsecondsSinceEpoch}',
      from: from ?? widget.strings.detectedStart,
      to: to ?? widget.strings.detectedEnd,
      distance: result.distanceKm,
      category: platformName == null ? 'personal' : 'business',
      date: result.startedAt.toLocal(),
      platformName: platformName,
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
        durationSeconds: result.endedAt.difference(result.startedAt).inSeconds,
      ),
    );
  }

  Future<String?> _reverseGeocodeSafely(
    double latitude,
    double longitude,
  ) async {
    try {
      return await _geocodingService.reverseGeocode(latitude, longitude);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[TodayQuickTracking] reverse geocoding failed: $e');
      }
      return null;
    }
  }

  String get _mileageLabel {
    final s = widget.strings;
    return switch (_period) {
      _DashboardPeriod.today => s.mileageToday,
      _DashboardPeriod.thisWeek => s.mileageThisWeek,
      _DashboardPeriod.thisMonth => s.mileageThisMonth,
      _DashboardPeriod.thisYear => s.mileageThisYear,
    };
  }

  String get _taxLabel {
    final s = widget.strings;
    return switch (_period) {
      _DashboardPeriod.today => s.estimatedDeductionToday,
      _DashboardPeriod.thisWeek => s.estimatedDeductionThisWeek,
      _DashboardPeriod.thisMonth => s.estimatedDeductionThisMonth,
      _DashboardPeriod.thisYear => s.estimatedDeductionThisYear,
    };
  }

  String _chipLabel(_DashboardPeriod p) {
    final s = widget.strings;
    return switch (p) {
      _DashboardPeriod.today => s.todayPeriod,
      _DashboardPeriod.thisWeek => s.thisWeek,
      _DashboardPeriod.thisMonth => s.thisMonth,
      _DashboardPeriod.thisYear => s.thisYear,
    };
  }

  Widget _trackingHeader(EntitlementService entitlements) {
    return IntrinsicHeight(
      child: entitlements.canUseAutoDetection
          ? AutoDetectionCard(
              strings: widget.strings,
              onTripSaved: _handleTripSaved,
              onDetectionStarted: _rememberAutoDetectionOn,
              compact: true,
            )
          : _CompactProFeatureCard(
              strings: widget.strings,
              title: widget.strings.proAutoDetection,
              icon: Icons.radar_outlined,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entitlements = EntitlementService(widget.preferences);
    final businessCount = _periodTrips
        .where((t) => t.category == 'business')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.strings.home),
        actions: const [HelpHint(HelpTopic.home)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_useCompactHomeHeader) ...[
            _trackingHeader(entitlements),
            const SizedBox(height: 12),
            if (_shouldShowTrackingSetupWarning) ...[
              _TrackingSetupWarningCard(
                strings: widget.strings,
                onCheckPermissions: _openPermissionCheck,
              ),
              const SizedBox(height: 12),
            ],
            LiveTripMapCard(strings: widget.strings, bottomSpacing: 12),
            ListenableBuilder(
              listenable: Listenable.merge([
                appTrackingService.isTrackingNotifier,
                appTrackingService.hasPendingTripNotifier,
              ]),
              builder: (context, _) {
                return QuickActionsCard(
                  strings: widget.strings,
                  onStartTrip: _handleQuickStartTrip,
                  onAddManually: widget.onAddManually,
                  onAddExpense: widget.onAddExpense,
                  isTripTracking: appTrackingService.isTracking,
                  hasPendingTrip:
                      appTrackingService.hasPendingTripNotifier.value,
                  isStartTripBusy: _trackingActionBusy,
                );
              },
            ),
            const SizedBox(height: 12),
            _FuelLogShortcutCard(
              strings: widget.strings,
              onOpenFuelLog: widget.onOpenFuelLog,
            ),
            const SizedBox(height: 12),
          ],
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < _DashboardPeriod.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  FilterChip(
                    label: Text(_chipLabel(_DashboardPeriod.values[i])),
                    selected: _period == _DashboardPeriod.values[i],
                    onSelected: (_) {
                      setState(() => _period = _DashboardPeriod.values[i]);
                      _loadTrips();
                    },
                  ),
                ],
              ],
            ),
          ),
          if (!_setupChecklistComplete) ...[
            const SizedBox(height: 12),
            _SetupChecklistCard(
              strings: widget.strings,
              countryDone: _countryChecklistDone,
              vehicleDone: _vehicleChecklistDone,
              autoDetectionDone: widget.preferences.autoTripDetectionEnabled,
              workShiftDone: _hasWorkShift,
              cloudBackupDone: _hasCloudBackup,
              autoDetectionNeedsPro: !entitlements.canUseAutoDetection,
              cloudBackupNeedsPro: !entitlements.canUseCloudBackup,
            ),
          ],
          if (_isWeeklyOdometerReminderDue) ...[
            const SizedBox(height: 12),
            _WeeklyOdometerReminderCard(
              strings: widget.strings,
              unit: widget.unit,
              controller: _odometerReminderController,
              onSave: _saveWeeklyOdometer,
            ),
          ],
          if (_needsReviewCount > 0) ...[
            const SizedBox(height: 12),
            _ReviewInboxCard(
              strings: widget.strings,
              count: _needsReviewCount,
              onReviewTrips: widget.onReviewTrips,
            ),
          ],
          const SizedBox(height: 12),
          SummaryCard(
            title: _mileageLabel,
            value: formatDistance(_totalDistance, widget.unit),
            subtitle: '${widget.strings.tripsRecorded}: ${_periodTrips.length}',
          ),
          const SizedBox(height: 12),
          SummaryCard(
            title: widget.strings.businessTrips,
            value: formatDistance(_businessDistance, widget.unit),
            subtitle: '$businessCount ${widget.strings.tripsLabel}',
          ),
          const SizedBox(height: 12),
          DeductionCard(
            strings: widget.strings,
            country: widget.preferences.country,
            title: _taxLabel,
            amount: _taxPeriod,
            currencyCode: widget.preferences.currencyCode,
          ),
          const SizedBox(height: 12),
          if (entitlements.canUseMaintenanceReminders) ...[
            OilChangeCard(
              strings: widget.strings,
              preferences: widget.preferences,
              unit: widget.unit,
            ),
            const SizedBox(height: 12),
            BrakePadCard(
              strings: widget.strings,
              preferences: widget.preferences,
              unit: widget.unit,
            ),
          ] else ...[
            ProLockedCard(
              strings: widget.strings,
              title: widget.strings.proMaintenanceReminders,
              icon: Icons.car_repair_outlined,
            ),
          ],
          if (!_useCompactHomeHeader) ...[
            const SizedBox(height: 12),
            QuickActionsCard(
              strings: widget.strings,
              onStartTrip: widget.onStartTrip,
              onAddManually: widget.onAddManually,
              onAddExpense: widget.onAddExpense,
            ),
            const SizedBox(height: 12),
            ForegroundTrackingCard(
              strings: widget.strings,
              onTripSaved: _handleTripSaved,
            ),
            const SizedBox(height: 12),
            if (entitlements.canUseAutoDetection)
              AutoDetectionCard(
                strings: widget.strings,
                onTripSaved: _handleTripSaved,
                onDetectionStarted: _rememberAutoDetectionOn,
              )
            else
              ProLockedCard(
                strings: widget.strings,
                title: widget.strings.proAutoDetection,
                icon: Icons.radar_outlined,
              ),
            const SizedBox(height: 12),
            LiveTripMapCard(strings: widget.strings),
          ],
        ],
      ),
    );
  }
}
