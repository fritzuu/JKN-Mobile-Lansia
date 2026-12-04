import 'package:flutter/services.dart';

import '../models/jkn_models.dart';

class ScheduledMedicationAlarm {
  const ScheduledMedicationAlarm({
    required this.medicationId,
    required this.namaObat,
    required this.dosis,
    required this.jadwalLabel,
    required this.nextTrigger,
  });

  final String medicationId;
  final String namaObat;
  final String dosis;
  final String jadwalLabel;
  final DateTime nextTrigger;
}

/// Native Android local alarm & notification service for daily elder medication reminders.
///
/// Communicates with `MainActivity` over [MethodChannel] (`com.imkjkn.mobile_jkn_lansia/medication_alarm`)
/// and mirrors scheduled alarm states in memory for deterministic headless widget/unit testing.
class MedicationAlarmService {
  MedicationAlarmService({
    this.enabledPlatformCalls = true,
    this.initialPermissionGranted = true,
  }) : _permissionGranted = initialPermissionGranted {
    if (enabledPlatformCalls) {
      _channel.setMethodCallHandler(_handleNativeCall);
    }
  }

  static const MethodChannel _channel =
      MethodChannel('com.imkjkn.mobile_jkn_lansia/medication_alarm');

  final bool enabledPlatformCalls;
  final bool initialPermissionGranted;

  bool _permissionGranted;
  final List<ScheduledMedicationAlarm> _scheduledAlarms = <ScheduledMedicationAlarm>[];
  int testAlarmTriggerCount = 0;
  String? lastTestedMedId;

  void Function(String medId)? onMarkedTakenFromNotification;
  void Function()? onOpenMedicationTabRequested;

  bool get permissionGranted => _permissionGranted;
  List<ScheduledMedicationAlarm> get scheduledAlarms =>
      List<ScheduledMedicationAlarm>.unmodifiable(_scheduledAlarms);

  /// Computes the next local trigger [DateTime] for [med] relative to [now].
  static DateTime computeNextTrigger(MedicationItem med, {DateTime? now}) {
    final DateTime ref = (now ?? DateTime.now()).toLocal();
    DateTime candidate = DateTime(
      ref.year,
      ref.month,
      ref.day,
      med.effectiveHour.clamp(0, 23),
      med.effectiveMinute.clamp(0, 59),
    );
    if (med.sudahDiminum || !candidate.isAfter(ref)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onMedicationMarkedTaken':
        final String? medId = call.arguments as String?;
        if (medId != null && medId.isNotEmpty) {
          onMarkedTakenFromNotification?.call(medId);
        }
      case 'onOpenMedicationTab':
        onOpenMedicationTabRequested?.call();
    }
    return null;
  }

  Future<bool> checkPermission() async {
    if (!enabledPlatformCalls) return _permissionGranted;
    try {
      final bool? granted =
          await _channel.invokeMethod<bool>('hasNotificationPermission');
      _permissionGranted = granted ?? true;
    } on MissingPluginException {
      _permissionGranted = true;
    } on PlatformException {
      _permissionGranted = false;
    }
    return _permissionGranted;
  }

  Future<bool> requestPermission() async {
    if (!enabledPlatformCalls) {
      _permissionGranted = true;
      return true;
    }
    try {
      final bool? granted =
          await _channel.invokeMethod<bool>('requestNotificationPermission');
      _permissionGranted = granted ?? false;
    } on MissingPluginException {
      _permissionGranted = true;
    } on PlatformException {
      _permissionGranted = false;
    }
    return _permissionGranted;
  }

  Future<void> syncAlarms(
    List<MedicationItem> medications, {
    required bool enabled,
    DateTime? now,
  }) async {
    _scheduledAlarms.clear();
    if (enabled) {
      for (final MedicationItem med in medications) {
        _scheduledAlarms.add(
          ScheduledMedicationAlarm(
            medicationId: med.id,
            namaObat: med.namaObat,
            dosis: med.dosis,
            jadwalLabel: medicationScheduleLabel(med.jadwal),
            nextTrigger: computeNextTrigger(med, now: now),
          ),
        );
      }
    }

    if (!enabledPlatformCalls) return;

    try {
      final List<Map<String, Object>> payload = medications.map((MedicationItem m) {
        return <String, Object>{
          'id': m.id,
          'namaObat': m.namaObat,
          'dosis': m.dosis,
          'jadwalLabel': medicationScheduleLabel(m.jadwal),
          'hour': m.effectiveHour,
          'minute': m.effectiveMinute,
          'sudahDiminum': m.sudahDiminum,
        };
      }).toList();
      await _channel.invokeMethod<bool>(
        'syncMedicationAlarms',
        <String, Object>{
          'enabled': enabled,
          'items': payload,
        },
      );
    } on MissingPluginException {
      // Ignore on unsupported platforms or headless tests.
    } on PlatformException {
      // Ignore safely so medication state updates never crash.
    }
  }

  Future<bool> triggerTestAlarm(MedicationItem med) async {
    testAlarmTriggerCount += 1;
    lastTestedMedId = med.id;
    if (!enabledPlatformCalls) return _permissionGranted;

    try {
      final bool? shown = await _channel.invokeMethod<bool>(
        'triggerTestAlarm',
        <String, Object>{
          'id': med.id,
          'namaObat': med.namaObat,
          'dosis': med.dosis,
          'jadwalLabel': medicationScheduleLabel(med.jadwal),
          'hour': med.effectiveHour,
          'minute': med.effectiveMinute,
        },
      );
      return shown ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    }
  }

  Future<List<String>> consumePendingTakenIds() async {
    if (!enabledPlatformCalls) return const <String>[];
    try {
      final List<dynamic>? raw =
          await _channel.invokeMethod<List<dynamic>>('consumePendingTakenIds');
      return raw?.whereType<String>().toList() ?? const <String>[];
    } on MissingPluginException {
      return const <String>[];
    } on PlatformException {
      return const <String>[];
    }
  }

  Future<String?> consumeLaunchTarget() async {
    if (!enabledPlatformCalls) return null;
    try {
      return await _channel.invokeMethod<String>('consumeLaunchTarget');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  void dispose() {
    onMarkedTakenFromNotification = null;
    onOpenMedicationTabRequested = null;
    if (enabledPlatformCalls) {
      _channel.setMethodCallHandler(null);
    }
  }
}
