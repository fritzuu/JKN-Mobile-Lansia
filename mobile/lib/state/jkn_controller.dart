import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../services/biometric_service.dart';
import '../services/medication_alarm_service.dart';
import '../services/storage_service.dart';
import '../services/tactile_service.dart';
import '../services/voice_service.dart';

/// Sub-screens opened on top of the main tab shell, preserving predictable Back behavior.
enum SubScreen { none, kartu, daftarAntrean, tiket, panduanSos, lokasiKlinik }

class StatusBannerData {
  const StatusBannerData({
    required this.message,
    this.isError = false,
  });

  final String message;
  final bool isError;
}

class _NavEntry {
  const _NavEntry({
    required this.tab,
    required this.subScreen,
    required this.ticketTab,
    required this.helpTab,
  });

  final TabRoute tab;
  final SubScreen subScreen;
  final int ticketTab;
  final int helpTab;
}

/// Central application controller holding patient account state, elder preferences,
/// active queue ticket, medication check-offs, and multimodal voice/haptic helpers.
class JknController extends ChangeNotifier {
  JknController({
    required this.storage,
    required this.voice,
    required this.tactile,
    BiometricService? biometric,
    MedicationAlarmService? medicationAlarms,
    this.enablePlatformDialer = true,
  })  : biometric = biometric ?? BiometricService(enabledPlatformCalls: enablePlatformDialer),
        medicationAlarms =
            medicationAlarms ?? MedicationAlarmService(enabledPlatformCalls: enablePlatformDialer),
        _prefs = const ElderPrefs(),
        _account = createDefaultAccountState() {
    voice.onSpeakingChanged = (bool speaking) {
      if (speakingNotifier.value != speaking) {
        speakingNotifier.value = speaking;
      }
    };
    this.medicationAlarms.onMarkedTakenFromNotification = _handleMarkedTakenFromNotification;
    this.medicationAlarms.onOpenMedicationTabRequested = _handleOpenMedicationTab;
  }

  final StorageService storage;
  final VoiceService voice;
  final TactileService tactile;
  final BiometricService biometric;
  final MedicationAlarmService medicationAlarms;
  final bool enablePlatformDialer;

  ElderPrefs _prefs;
  AccountState _account;
  QueueTicket? _activeTicket;

  TabRoute _activeTab = TabRoute.beranda;
  SubScreen _subScreen = SubScreen.none;
  int _ticketInitialSubTab = 0; // 0 = Tiket, 1 = Obat Harian, 2 = Riwayat
  int _helpInitialSubTab = 0; // 0 = Darurat SOS, 1 = Cek Sehat, 2 = Panduan
  final List<_NavEntry> _history = <_NavEntry>[];
  int _ticketSequence = 0;
  String? _preselectedFacilityId;

  bool _isLoading = false;
  bool _isElderSettingsOpen = false;
  final ValueNotifier<StatusBannerData?> bannerNotifier =
      ValueNotifier<StatusBannerData?>(null);
  final ValueNotifier<bool> speakingNotifier = ValueNotifier<bool>(false);
  MedicationItem? _medUndoSnapshot;
  Timer? _medUndoTimer;
  Timer? _bannerTimer;

  ElderPrefs get prefs => _prefs;
  AccountState get account => _account;
  Patient get patient => _account.activeProfile;
  QueueTicket? get activeTicket => _activeTicket;
  TabRoute get activeTab => _activeTab;
  SubScreen get subScreen => _subScreen;
  int get ticketInitialSubTab => _ticketInitialSubTab;
  int get helpInitialSubTab => _helpInitialSubTab;
  String? get preselectedFacilityId => _preselectedFacilityId;
  bool get canGoBack => _history.isNotEmpty;
  bool get isSpeaking => speakingNotifier.value;
  bool get hasMedicationAlarmPermission => medicationAlarms.permissionGranted;
  bool get isLoading => _isLoading;
  bool get isElderSettingsOpen => _isElderSettingsOpen;
  String? get bannerMessage => bannerNotifier.value?.message;
  bool get bannerIsError => bannerNotifier.value?.isError ?? false;
  MedicationItem? get medUndoSnapshot => _medUndoSnapshot;

  List<FacilityOption> get availableFacilities => buildFacilitiesForPatient(patient);

  int get pendingMedicationCount =>
      _account.medications.where((MedicationItem m) => !m.sudahDiminum).length;

  int get unreadNotificationCount =>
      (_activeTicket != null ? 1 : 0) + pendingMedicationCount;

  EmergencyContact? get primaryEmergencyContact {
    for (final EmergencyContact contact in _account.emergencyContacts) {
      if (contact.utama) return contact;
    }
    return _account.emergencyContacts.isNotEmpty ? _account.emergencyContacts.first : null;
  }

  /// Hydrates persisted preferences, account state, active queue ticket, and local alarms.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    _prefs = storage.loadElderPrefs();
    _account = storage.loadAccountState();
    _activeTicket = storage.loadActiveTicket();

    final (bool _, List<String> pendingTaken, String? launchTarget) = await (
      medicationAlarms.checkPermission(),
      medicationAlarms.consumePendingTakenIds(),
      medicationAlarms.consumeLaunchTarget(),
    ).wait;

    await _applyPendingTakenIds(pendingTaken);
    if (launchTarget == 'obat' && _prefs.isAuthenticated) {
      _subScreen = SubScreen.tiket;
      _ticketInitialSubTab = 1;
    }
    unawaited(_syncMedicationAlarms());
    _isLoading = false;
    notifyListeners();
  }

  /// Re-syncs notification permissions and pending notification actions when app resumes.
  Future<void> refreshNativeMedicationSync() async {
    final (bool _, List<String> pendingTaken) = await (
      medicationAlarms.checkPermission(),
      medicationAlarms.consumePendingTakenIds(),
    ).wait;
    await _applyPendingTakenIds(pendingTaken);
    await _syncMedicationAlarms();
    notifyListeners();
  }

  Future<void> _syncMedicationAlarms() async {
    await medicationAlarms.syncAlarms(
      _account.medications,
      enabled: _prefs.medicationAlarmsEnabled,
    );
  }

  Future<void> _applyPendingTakenIds(List<String> takenIds) async {
    if (takenIds.isEmpty) return;
    bool changed = false;
    final List<MedicationItem> updated = _account.medications.map((MedicationItem m) {
      if (takenIds.contains(m.id) && !m.sudahDiminum) {
        changed = true;
        return m.copyWith(sudahDiminum: true);
      }
      return m;
    }).toList();
    if (changed) {
      _account = _account.copyWith(medications: updated);
      await storage.saveAccountState(_account);
    }
  }

  Future<void> _handleMarkedTakenFromNotification(String medId) async {
    final int idx = _account.medications.indexWhere((MedicationItem m) => m.id == medId);
    if (idx == -1) return;
    final MedicationItem target = _account.medications[idx];
    if (!target.sudahDiminum) {
      final List<MedicationItem> updated = List<MedicationItem>.from(_account.medications);
      updated[idx] = target.copyWith(sudahDiminum: true);
      _account = _account.copyWith(medications: updated);
      await storage.saveAccountState(_account);
      await _syncMedicationAlarms();
      notifyListeners();
      _showBanner('${target.namaObat} ditandai sudah diminum dari alarm.');
    }
  }

  void _handleOpenMedicationTab() {
    if (!_prefs.isAuthenticated) return;
    openSubScreen(SubScreen.tiket, ticketTab: 1);
  }

  void _showBanner(String message, {bool isError = false, int seconds = 5}) {
    _bannerTimer?.cancel();
    bannerNotifier.value = StatusBannerData(message: message, isError: isError);
    _bannerTimer = Timer(Duration(seconds: seconds), () {
      bannerNotifier.value = null;
    });
  }

  void dismissBanner() {
    _bannerTimer?.cancel();
    if (bannerNotifier.value != null) {
      bannerNotifier.value = null;
    }
  }

  /// Triggers tactile pulse for button feedback.
  Future<void> feedback({TactileFeedbackKind kind = TactileFeedbackKind.tap}) =>
      tactile.trigger(isEnabled: _prefs.tactileFeedback, kind: kind);

  /// Speaks [text] aloud using [VoiceService].
  Future<void> speak(String text) async {
    await feedback();
    await voice.speak(text);
  }

  Future<void> stopVoice() async {
    await voice.stop();
  }

  /// Returns pending medications matching the current time of day window.
  List<MedicationItem> dueMedicationsNow({DateTime? now}) {
    final int hour = (now ?? DateTime.now()).hour;
    final MedicationSchedule activeSlot;
    if (hour < 11) {
      activeSlot = MedicationSchedule.pagi;
    } else if (hour < 17) {
      activeSlot = MedicationSchedule.siang;
    } else {
      activeSlot = MedicationSchedule.malam;
    }
    return _account.medications
        .where((MedicationItem m) => !m.sudahDiminum && m.jadwal == activeSlot)
        .toList();
  }

  // --- Navigation ---

  void _pushHistoryIfChanged() {
    final _NavEntry current = _NavEntry(
      tab: _activeTab,
      subScreen: _subScreen,
      ticketTab: _ticketInitialSubTab,
      helpTab: _helpInitialSubTab,
    );
    if (_history.isNotEmpty) {
      final _NavEntry top = _history.last;
      if (top.tab == current.tab &&
          top.subScreen == current.subScreen &&
          top.ticketTab == current.ticketTab &&
          top.helpTab == current.helpTab) {
        return;
      }
    }
    _history.add(current);
    if (_history.length > 20) {
      _history.removeAt(0);
    }
  }

  void _speakCurrentDestination() {
    if (!_prefs.autoVoice) return;
    final String summary = switch (_subScreen) {
      SubScreen.kartu => 'Kartu Digital JKN milik ${patient.nama}.',
      SubScreen.daftarAntrean => 'Layar Daftar Antrean Periksa Dokter.',
      SubScreen.tiket => _ticketInitialSubTab == 1
          ? 'Daftar pengingat minum obat harian. Masih ada $pendingMedicationCount obat yang belum diminum.'
          : _ticketInitialSubTab == 2
              ? 'Riwayat kunjungan dokter dan daftar obat yang ditanggung BPJS.'
              : (_activeTicket != null
                  ? 'Tiket antrean aktif nomor ${_activeTicket!.nomorAntrean} di ${_activeTicket!.namaFasilitas}.'
                  : 'Belum ada tiket antrean aktif.'),
      SubScreen.panduanSos => _helpInitialSubTab == 1
          ? 'Cek Sehat Lansia. Jawab 4 pertanyaan sederhana.'
          : _helpInitialSubTab == 2
              ? 'Panduan penggunaan aplikasi untuk lansia.'
              : 'Layar Telepon Keluarga dan bantuan darurat.',
      SubScreen.lokasiKlinik =>
        'Info lokasi klinik utama ${patient.faskesPertama} dan rumah sakit rujukan.',
      SubScreen.none => switch (_activeTab) {
          TabRoute.beranda => 'Beranda Mobile JKN Mode Lansia. Pilih satu dari 4 menu utama.',
          TabRoute.notifikasi => 'Menu Pengingat dan Jadwal Hari Ini.',
          TabRoute.profil => 'Halaman Profil Peserta dan Pengaturan Mode Lansia.',
          TabRoute.menu => 'Daftar seluruh menu layanan lainnya.',
        },
    };
    voice.speak(summary);
  }

  void selectTab(TabRoute tab) {
    feedback();
    if (_subScreen == SubScreen.none && _activeTab == tab) return;
    _pushHistoryIfChanged();
    _activeTab = tab;
    _subScreen = SubScreen.none;
    notifyListeners();
    _speakCurrentDestination();
  }

  void openSubScreen(
    SubScreen screen, {
    int ticketTab = 0,
    int helpTab = 0,
    String? preselectedFacilityId,
  }) {
    feedback();
    if (_subScreen != screen ||
        _ticketInitialSubTab != ticketTab ||
        _helpInitialSubTab != helpTab) {
      _pushHistoryIfChanged();
    }
    _preselectedFacilityId = preselectedFacilityId;
    _ticketInitialSubTab = ticketTab;
    _helpInitialSubTab = helpTab;
    _subScreen = screen;
    notifyListeners();
    _speakCurrentDestination();
  }

  /// Navigates back to the previous tab/sub-screen in history, falling back to Home.
  void goBack() {
    feedback();
    if (_history.isNotEmpty) {
      final _NavEntry prev = _history.removeLast();
      _activeTab = prev.tab;
      _subScreen = prev.subScreen;
      _ticketInitialSubTab = prev.ticketTab;
      _helpInitialSubTab = prev.helpTab;
      notifyListeners();
      _speakCurrentDestination();
      return;
    }
    _subScreen = SubScreen.none;
    _activeTab = TabRoute.beranda;
    notifyListeners();
    _speakCurrentDestination();
  }

  void goHome() {
    feedback();
    _history.clear();
    _subScreen = SubScreen.none;
    _activeTab = TabRoute.beranda;
    notifyListeners();
    _speakCurrentDestination();
  }

  void openElderSettings() {
    feedback();
    _isElderSettingsOpen = true;
    notifyListeners();
  }

  void closeElderSettings() {
    feedback();
    _isElderSettingsOpen = false;
    notifyListeners();
  }

  // --- Authentication & Registration ---

  Future<bool> loginWithPin(String pin) async {
    if (pin.trim() != _account.pinCode) {
      await feedback(kind: TactileFeedbackKind.warning);
      _showBanner('PIN belum cocok. Coba periksa 6 angka Anda.', isError: true);
      return false;
    }
    await feedback(kind: TactileFeedbackKind.confirm);
    _prefs = _prefs.copyWith(isAuthenticated: true, lastAuthMode: AuthMode.pin);
    await storage.saveElderPrefs(_prefs);
    _activeTab = TabRoute.beranda;
    _subScreen = SubScreen.none;
    notifyListeners();
    if (_prefs.autoVoice) {
      await voice.speak('Selamat datang, ${patient.sapaan} ${patient.nama}.');
    }
    return true;
  }

  Future<void> loginBiometric() async {
    final BiometricAttemptResult result = await biometric.authenticateElder();
    if (!result.isSuccess) {
      await feedback(kind: TactileFeedbackKind.warning);
      _showBanner(result.message, isError: true);
      return;
    }
    await feedback(kind: TactileFeedbackKind.confirm);
    _prefs = _prefs.copyWith(isAuthenticated: true, lastAuthMode: AuthMode.biometrik);
    await storage.saveElderPrefs(_prefs);
    _history.clear();
    _activeTab = TabRoute.beranda;
    _subScreen = SubScreen.none;
    notifyListeners();
    if (_prefs.autoVoice) {
      await voice.speak('Sidik jari dikenali. Selamat datang, ${patient.sapaan}.');
    }
  }

  Future<void> loginViaCompanion() async {
    await feedback(kind: TactileFeedbackKind.confirm);
    _prefs = _prefs.copyWith(isAuthenticated: true, lastAuthMode: AuthMode.pendamping);
    await storage.saveElderPrefs(_prefs);
    _activeTab = TabRoute.beranda;
    _subScreen = SubScreen.none;
    notifyListeners();
    _showBanner('Masuk lewat bantuan ${patient.namaPendamping} berhasil.');
  }

  Future<void> logout() async {
    await feedback();
    _prefs = _prefs.copyWith(isAuthenticated: false);
    await storage.saveElderPrefs(_prefs);
    _subScreen = SubScreen.none;
    _activeTab = TabRoute.beranda;
    notifyListeners();
  }

  /// Registers a newly onboarded elder participant + emergency contact + 6-digit PIN.
  Future<void> completeRegistration({
    required RegistrationHelper helperRole,
    required String nama,
    required String nik,
    required String nomorKartu,
    required String tanggalLahir,
    required String alamat,
    required FktpDirectoryItem faskes,
    required String namaPendamping,
    required String hubunganPendamping,
    required String teleponPendamping,
    required String pinCode,
  }) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final String cleanName = nama.trim().toUpperCase();
    final String firstName = cleanName.split(' ').first;
    final String sapaan = firstName.isEmpty
        ? 'Bapak/Ibu'
        : 'Pak/Bu ${firstName[0]}${firstName.substring(1).toLowerCase()}';

    final Patient newPatient = Patient(
      id: 'patient-custom-${DateTime.now().millisecondsSinceEpoch}',
      nama: cleanName,
      sapaan: sapaan,
      nomorKartu: nomorKartu.trim(),
      nik: nik.trim(),
      tanggalLahir: tanggalLahir.trim().isEmpty ? '01 Januari 1958' : tanggalLahir.trim(),
      usiaTahun: 67,
      alamat: alamat.trim(),
      faskesPertama: faskes.nama,
      alamatFaskes: faskes.alamat,
      teleponFaskes: faskes.telepon,
      statusAktif: true,
      kelasRawat: 'Kelas I (BPJS)',
      namaPendamping: namaPendamping.trim(),
      teleponPendamping: teleponPendamping.trim(),
    );

    final EmergencyContact primaryContact = EmergencyContact(
      id: 'contact-${DateTime.now().millisecondsSinceEpoch}',
      nama: namaPendamping.trim(),
      hubungan: hubunganPendamping.trim(),
      nomorHp: teleponPendamping.trim(),
      utama: true,
    );

    final List<Patient> updatedMembers = <Patient>[
      newPatient,
      ..._account.familyMembers.where((Patient m) => !m.id.startsWith('patient-custom-')),
    ];

    _account = _account.copyWith(
      activeProfile: newPatient,
      familyMembers: updatedMembers,
      pinCode: pinCode,
      helperRole: helperRole,
      isCustomAccount: true,
      emergencyContacts: <EmergencyContact>[
        primaryContact,
        ..._account.emergencyContacts.map((EmergencyContact c) => c.copyWith(utama: false)),
      ],
    );

    _prefs = _prefs.copyWith(isAuthenticated: true, lastAuthMode: AuthMode.pin);
    await storage.saveAccountState(_account);
    await storage.saveElderPrefs(_prefs);
    await _syncMedicationAlarms();

    _activeTab = TabRoute.beranda;
    _subScreen = SubScreen.none;
    notifyListeners();
    _showBanner('Akun $sapaan aktif dan siap digunakan.');
  }

  /// Switches the active profile inside one family (e.g. Pak Budi <-> Ibu Siti).
  Future<void> switchFamilyMember(String memberId) async {
    final Patient? target = _account.familyMembers.cast<Patient?>().firstWhere(
          (Patient? m) => m?.id == memberId,
          orElse: () => null,
        );
    if (target == null) return;
    await feedback(kind: TactileFeedbackKind.confirm);
    _account = _account.copyWith(activeProfile: target);
    await storage.saveAccountState(_account);
    await _syncMedicationAlarms();
    notifyListeners();
    _showBanner('Profil diganti ke ${target.nama}.');
  }

  // --- Mode Lansia & Accessibility Presets ---

  Future<void> setTextScale(TextScale scale) async {
    await feedback();
    _prefs = _prefs.copyWith(textScale: scale);
    await storage.saveElderPrefs(_prefs);
    notifyListeners();
  }

  Future<void> applyAccessibilityPreset(AccessibilityPreset preset) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    switch (preset) {
      case AccessibilityPreset.standar:
        _prefs = _prefs.copyWith(
          textScale: TextScale.besar,
          activePreset: AccessibilityPreset.standar,
          warmAntiGlare: false,
          highContrastBorders: false,
          largeTouchSpacing: false,
          reduceMotion: false,
          tactileFeedback: true,
        );
      case AccessibilityPreset.buram:
        _prefs = _prefs.copyWith(
          textScale: TextScale.jumbo,
          activePreset: AccessibilityPreset.buram,
          warmAntiGlare: false,
          highContrastBorders: true,
          largeTouchSpacing: true,
          autoVoice: true,
        );
      case AccessibilityPreset.silau:
        _prefs = _prefs.copyWith(
          textScale: TextScale.ekstra,
          activePreset: AccessibilityPreset.silau,
          warmAntiGlare: true,
          highContrastBorders: false,
          reduceMotion: true,
        );
      case AccessibilityPreset.kontras:
        _prefs = _prefs.copyWith(
          textScale: TextScale.ekstra,
          activePreset: AccessibilityPreset.kontras,
          highContrastBorders: true,
          largeTouchSpacing: true,
        );
      case AccessibilityPreset.tremor:
        _prefs = _prefs.copyWith(
          textScale: TextScale.ekstra,
          activePreset: AccessibilityPreset.tremor,
          largeTouchSpacing: true,
          reduceMotion: true,
          tactileFeedback: true,
        );
    }
    await storage.saveElderPrefs(_prefs);
    notifyListeners();
  }

  Future<void> updateElderToggles({
    bool? warmAntiGlare,
    bool? highContrastBorders,
    bool? largeTouchSpacing,
    bool? reduceMotion,
    bool? autoVoice,
    bool? tactileFeedback,
    bool? medicationAlarmsEnabled,
  }) async {
    await feedback();
    _prefs = _prefs.copyWith(
      warmAntiGlare: warmAntiGlare,
      highContrastBorders: highContrastBorders,
      largeTouchSpacing: largeTouchSpacing,
      reduceMotion: reduceMotion,
      autoVoice: autoVoice,
      tactileFeedback: tactileFeedback,
      medicationAlarmsEnabled: medicationAlarmsEnabled,
    );
    await storage.saveElderPrefs(_prefs);
    if (medicationAlarmsEnabled != null) {
      await _syncMedicationAlarms();
    }
    notifyListeners();
  }

  Future<void> resetElderSettings() async {
    await applyAccessibilityPreset(AccessibilityPreset.standar);
    await updateElderToggles(
      autoVoice: false,
      tactileFeedback: true,
      medicationAlarmsEnabled: true,
    );
  }

  Future<void> setMedicationAlarmsEnabled(bool enabled) async {
    if (enabled) {
      final bool granted = await medicationAlarms.requestPermission();
      if (!granted) {
        await feedback(kind: TactileFeedbackKind.warning);
        notifyListeners();
        _showBanner(
          'Izin notifikasi HP belum diaktifkan. Izinkan notifikasi agar alarm obat bisa berbunyi.',
          isError: true,
        );
        return;
      }
    }
    await updateElderToggles(medicationAlarmsEnabled: enabled);
    _showBanner(
      enabled
          ? 'Alarm pengingat minum obat diaktifkan.'
          : 'Alarm pengingat minum obat dimatikan.',
    );
  }

  Future<void> requestMedicationAlarmPermission() async {
    await feedback();
    final bool granted = await medicationAlarms.requestPermission();
    if (granted) {
      await _syncMedicationAlarms();
      notifyListeners();
      _showBanner('Izin bunyi alarm obat sudah aktif.');
    } else {
      notifyListeners();
      _showBanner(
        'Izin notifikasi masih ditolak. Aktifkan lewat Pengaturan Aplikasi HP Anda.',
        isError: true,
      );
    }
  }

  Future<void> triggerTestMedicationAlarm() async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final bool granted = await medicationAlarms.requestPermission();
    if (!granted) {
      notifyListeners();
      _showBanner(
        'Izinkan notifikasi dulu agar contoh alarm obat bisa muncul.',
        isError: true,
      );
      return;
    }
    final List<MedicationItem> meds = _account.medications;
    final MedicationItem sample = meds.firstWhere(
      (MedicationItem m) => !m.sudahDiminum,
      orElse: () => meds.isNotEmpty
          ? meds.first
          : const MedicationItem(
              id: 'sample-alarm',
              namaObat: 'Amlodipine (Tekanan Darah)',
              dosis: '1 Tablet (5 mg) sesudah makan',
              jadwal: MedicationSchedule.pagi,
              sudahDiminum: false,
            ),
    );
    final bool shown = await medicationAlarms.triggerTestAlarm(sample);
    notifyListeners();
    _showBanner(
      shown
          ? 'Contoh alarm "${sample.namaObat}" dikirim ke notifikasi HP Anda.'
          : 'Gagal memunculkan alarm contoh. Periksa izin notifikasi HP.',
      isError: !shown,
    );
  }

  // --- Card / Patient Profile Updates ---

  Future<void> updatePatientDetails({
    required String alamat,
    FktpDirectoryItem? faskes,
  }) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final Patient updatedPatient = _account.activeProfile.copyWith(
      alamat: alamat.trim().isEmpty ? _account.activeProfile.alamat : alamat.trim(),
      faskesPertama: faskes?.nama ?? _account.activeProfile.faskesPertama,
      alamatFaskes: faskes?.alamat ?? _account.activeProfile.alamatFaskes,
      teleponFaskes: faskes?.telepon ?? _account.activeProfile.teleponFaskes,
    );
    final List<Patient> updatedMembers = _account.familyMembers
        .map((Patient m) => m.id == updatedPatient.id ? updatedPatient : m)
        .toList();

    _account = _account.copyWith(
      activeProfile: updatedPatient,
      familyMembers: updatedMembers,
    );
    await storage.saveAccountState(_account);
    notifyListeners();
    _showBanner('Data kartu & Klinik Utama berhasil disimpan.');
  }

  Future<void> copyCardNumber() async {
    await feedback(kind: TactileFeedbackKind.confirm);
    try {
      await Clipboard.setData(ClipboardData(text: patient.nomorKartu));
    } on MissingPluginException {
      // Ignore on test harness without platform channel.
    }
    _showBanner('Nomor kartu ${patient.nomorKartu} disalin.');
  }

  // --- Queue Booking & Active Ticket ---

  Future<QueueTicket> bookQueue({
    required FacilityOption facility,
    required DayOption day,
    required String sesiJam,
    required String keluhan,
  }) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    _ticketSequence++;
    final int numSuffix = (facility.jenis == FacilityType.fkrtl ? 13 : 8) + _ticketSequence;
    final String queueNumber =
        '${facility.jenis == FacilityType.fkrtl ? 'A' : 'P'}-${numSuffix.toString().padLeft(3, '0')}';
    final String perkiraan = sesiJam.startsWith('Pagi')
        ? '08:40 WIB'
        : sesiJam.startsWith('Siang')
            ? '13:30 WIB'
            : '16:30 WIB';
    final QueueTicket ticket = QueueTicket(
      kodeBooking: 'JKN-${DateTime.now().millisecondsSinceEpoch % 9000 + 1000}',
      nomorAntrean: queueNumber,
      pasienId: patient.id,
      namaPasien: patient.nama,
      facilityId: facility.id,
      jenis: facility.jenis,
      namaFasilitas: facility.namaFasilitas,
      namaPoli: facility.namaPoli,
      alamat: facility.alamat,
      hariLabel: day.label,
      tanggalLengkap: day.tanggalLengkap,
      sesiJam: sesiJam,
      perkiraanDipanggil: perkiraan,
      sisaAntrean: 3,
      keluhan: keluhan.trim().isEmpty ? 'Kontrol rutin lansia' : keluhan.trim(),
      statusTahap: QueueStatusStep.terdaftar,
      dibuatPadaIso: DateTime.now().toIso8601String(),
    );

    _activeTicket = ticket;
    await storage.saveActiveTicket(ticket);
    _pushHistoryIfChanged();
    _ticketInitialSubTab = 0;
    _subScreen = SubScreen.tiket;
    notifyListeners();
    _showBanner('Antrean $queueNumber di ${facility.namaFasilitas} siap digunakan.');
    if (_prefs.autoVoice) {
      await voice.speak(
        'Tiket antrean nomor $queueNumber di ${facility.namaFasilitas} untuk ${day.label} berhasil dibuat.',
      );
    }
    return ticket;
  }

  Future<void> advanceQueueStep() async {
    final QueueTicket? current = _activeTicket;
    if (current == null) return;
    await feedback(kind: TactileFeedbackKind.confirm);

    final QueueStatusStep nextStep = switch (current.statusTahap) {
      QueueStatusStep.terdaftar => QueueStatusStep.menuju,
      QueueStatusStep.menuju => QueueStatusStep.dipanggil,
      QueueStatusStep.dipanggil => QueueStatusStep.dipanggil,
    };
    final int nextRemaining = switch (nextStep) {
      QueueStatusStep.terdaftar => 3,
      QueueStatusStep.menuju => 1,
      QueueStatusStep.dipanggil => 0,
    };

    _activeTicket = current.copyWith(
      statusTahap: nextStep,
      sisaAntrean: nextRemaining,
    );
    await storage.saveActiveTicket(_activeTicket);
    notifyListeners();
  }

  Future<void> cancelActiveTicket() async {
    await feedback(kind: TactileFeedbackKind.warning);
    _activeTicket = null;
    await storage.saveActiveTicket(null);
    notifyListeners();
    _showBanner('Tiket antrean dibatalkan. Anda dapat mendaftar ulang kapan saja.');
  }

  // --- Medication Tracker with Undo ---

  Future<void> toggleMedication(String id) async {
    final int index = _account.medications.indexWhere((MedicationItem m) => m.id == id);
    if (index == -1) return;
    final MedicationItem before = _account.medications[index];
    final MedicationItem after = before.copyWith(sudahDiminum: !before.sudahDiminum);

    await feedback(kind: TactileFeedbackKind.confirm);
    _medUndoTimer?.cancel();
    _medUndoSnapshot = before;
    _medUndoTimer = Timer(const Duration(seconds: 6), () {
      _medUndoSnapshot = null;
      notifyListeners();
    });

    final List<MedicationItem> updated = List<MedicationItem>.from(_account.medications);
    updated[index] = after;
    _account = _account.copyWith(medications: updated);
    await storage.saveAccountState(_account);
    await _syncMedicationAlarms();
    notifyListeners();
  }

  Future<void> undoLastMedicationToggle() async {
    final MedicationItem? snapshot = _medUndoSnapshot;
    if (snapshot == null) return;
    _medUndoTimer?.cancel();
    _medUndoSnapshot = null;
    await feedback();

    final List<MedicationItem> updated = _account.medications
        .map((MedicationItem m) => m.id == snapshot.id ? snapshot : m)
        .toList();
    _account = _account.copyWith(medications: updated);
    await storage.saveAccountState(_account);
    await _syncMedicationAlarms();
    notifyListeners();
  }

  Future<void> addMedication({
    required String namaObat,
    required String dosis,
    required MedicationSchedule jadwal,
    int? alarmHour,
    int? alarmMinute,
  }) async {
    if (namaObat.trim().isEmpty) return;
    await feedback(kind: TactileFeedbackKind.confirm);
    final (int defHour, int defMinute) = defaultAlarmHourMinute(jadwal);
    final MedicationItem item = MedicationItem(
      id: 'med-${DateTime.now().millisecondsSinceEpoch}',
      namaObat: namaObat.trim(),
      dosis: dosis.trim().isEmpty ? '1 tablet sesudah makan' : dosis.trim(),
      jadwal: jadwal,
      sudahDiminum: false,
      alarmHour: alarmHour ?? defHour,
      alarmMinute: alarmMinute ?? defMinute,
    );
    _account = _account.copyWith(
      medications: <MedicationItem>[..._account.medications, item],
    );
    await storage.saveAccountState(_account);
    await _syncMedicationAlarms();
    notifyListeners();
    _showBanner('${item.namaObat} ditambahkan (alarm ${item.formattedAlarmTime}).');
  }

  Future<void> deleteMedication(String id) async {
    await feedback(kind: TactileFeedbackKind.warning);
    _account = _account.copyWith(
      medications: _account.medications.where((MedicationItem m) => m.id != id).toList(),
    );
    await storage.saveAccountState(_account);
    await _syncMedicationAlarms();
    notifyListeners();
    _showBanner('Obat dihapus dari daftar.');
  }

  // --- Emergency Contacts CRUD & Native Dialer ---

  Future<void> _commitEmergencyContacts(
    List<EmergencyContact> rawContacts,
    String bannerMessage,
  ) async {
    final List<EmergencyContact> normalized = normalizeEmergencyContacts(rawContacts);
    final EmergencyContact? top = normalized.isNotEmpty ? normalized.first : null;
    final Patient nextProfile = top == null
        ? _account.activeProfile
        : _account.activeProfile.copyWith(
            namaPendamping: '${top.nama} (${top.hubungan})',
            teleponPendamping: top.nomorHp,
          );
    final List<Patient> nextMembers = _account.familyMembers
        .map((Patient m) => m.id == nextProfile.id ? nextProfile : m)
        .toList();

    _account = _account.copyWith(
      emergencyContacts: normalized,
      activeProfile: nextProfile,
      familyMembers: nextMembers,
    );
    await storage.saveAccountState(_account);
    notifyListeners();
    _showBanner(bannerMessage);
  }

  Future<void> addEmergencyContact({
    required String nama,
    required String hubungan,
    required String nomorHp,
    bool utama = false,
  }) async {
    if (nama.trim().isEmpty || nomorHp.trim().isEmpty) return;
    await feedback(kind: TactileFeedbackKind.confirm);
    final bool isPrimary = utama || _account.emergencyContacts.isEmpty;
    final EmergencyContact newContact = EmergencyContact(
      id: 'contact-${DateTime.now().millisecondsSinceEpoch}',
      nama: nama.trim(),
      hubungan: hubungan.trim().isEmpty ? 'Keluarga' : hubungan.trim(),
      nomorHp: nomorHp.trim(),
      utama: isPrimary,
    );
    final List<EmergencyContact> baseList = isPrimary
        ? _account.emergencyContacts.map((EmergencyContact c) => c.copyWith(utama: false)).toList()
        : List<EmergencyContact>.from(_account.emergencyContacts);
    final List<EmergencyContact> rawList = isPrimary
        ? <EmergencyContact>[newContact, ...baseList]
        : <EmergencyContact>[...baseList, newContact];
    await _commitEmergencyContacts(
      rawList,
      isPrimary
          ? '${newContact.nama} disimpan sebagai Kontak Utama (#1) di paling atas.'
          : 'Kontak ${newContact.nama} disimpan.',
    );
  }

  Future<void> updateEmergencyContact(EmergencyContact updated) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final EmergencyContact cleanUpdated = updated.copyWith(
      nama: updated.nama.trim(),
      hubungan: updated.hubungan.trim().isEmpty ? 'Keluarga' : updated.hubungan.trim(),
      nomorHp: updated.nomorHp.trim(),
    );
    final int previousIndex = _account.emergencyContacts
        .indexWhere((EmergencyContact c) => c.id == cleanUpdated.id);
    final bool wasPrimary =
        previousIndex >= 0 && _account.emergencyContacts[previousIndex].utama;

    List<EmergencyContact> list = _account.emergencyContacts.map((EmergencyContact c) {
      if (c.id == cleanUpdated.id) return cleanUpdated;
      return cleanUpdated.utama ? c.copyWith(utama: false) : c;
    }).toList();

    // If the user explicitly turned off primary on the current primary while others exist,
    // promote the next contact rather than leaving zero primaries or silently keeping it primary.
    if (wasPrimary && !cleanUpdated.utama && list.length > 1) {
      final int fallbackIdx = list.indexWhere((EmergencyContact c) => c.id != cleanUpdated.id);
      if (fallbackIdx >= 0) {
        list[fallbackIdx] = list[fallbackIdx].copyWith(utama: true);
      }
    }

    await _commitEmergencyContacts(
      list,
      cleanUpdated.utama
          ? 'Kontak ${cleanUpdated.nama} diperbarui dan ditempatkan paling atas.'
          : 'Kontak ${cleanUpdated.nama} diperbarui.',
    );
  }

  Future<void> setPrimaryContact(String id) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    EmergencyContact? chosen;
    final List<EmergencyContact> list = _account.emergencyContacts.map((EmergencyContact c) {
      if (c.id == id) {
        chosen = c.copyWith(utama: true);
        return chosen!;
      }
      return c.copyWith(utama: false);
    }).toList();
    final String label = chosen?.nama ?? 'Kontak';
    await _commitEmergencyContacts(
      list,
      '$label dijadikan Kontak Utama (#1) di paling atas.',
    );
  }

  Future<void> deleteEmergencyContact(String id) async {
    await feedback(kind: TactileFeedbackKind.warning);
    final List<EmergencyContact> remaining =
        _account.emergencyContacts.where((EmergencyContact c) => c.id != id).toList();
    await _commitEmergencyContacts(remaining, 'Kontak darurat dihapus.');
  }

  /// Launches the device dialer to call [phoneNumber] safely, falling back cleanly in tests.
  Future<void> dialPhoneNumber({
    required String label,
    required String phoneNumber,
  }) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final String cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    bool launched = false;
    if (enablePlatformDialer && cleaned.isNotEmpty) {
      try {
        final Uri uri = Uri(scheme: 'tel', path: cleaned);
        if (await canLaunchUrl(uri)) {
          launched = await launchUrl(uri);
        }
      } on MissingPluginException {
        launched = false;
      } on PlatformException {
        launched = false;
      }
    }
    _showBanner(
      launched
          ? 'Membuka telepon ke $label ($phoneNumber)...'
          : 'Menghubungi $label ($phoneNumber)...',
    );
  }

  /// Launches external map directions for [clinic] safely, falling back cleanly in tests.
  Future<void> openClinicDirections(ClinicLocationInfo clinic) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final String query = '${clinic.nama}, ${clinic.alamatLengkap}';
    bool launched = false;
    if (enablePlatformDialer) {
      try {
        final Uri mapsUri = Uri.https(
          'www.google.com',
          '/maps/search/',
          <String, String>{'api': '1', 'query': query},
        );
        if (await canLaunchUrl(mapsUri)) {
          launched = await launchUrl(
            mapsUri,
            mode: LaunchMode.externalApplication,
          );
        }
      } on MissingPluginException {
        launched = false;
      } on PlatformException {
        launched = false;
      }
    }
    _showBanner(
      launched
          ? 'Membuka petunjuk arah peta ke ${clinic.nama}...'
          : 'Alamat tujuan: ${clinic.alamatLengkap} (Patokan: ${clinic.patokan}).',
    );
  }

  /// Copies [clinic] address and landmark so caregivers can share it via WhatsApp.
  Future<void> copyClinicAddress(ClinicLocationInfo clinic) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final String shareText =
        '${clinic.nama}\n${clinic.alamatLengkap}\nPatokan: ${clinic.patokan}\nTelp: ${clinic.telepon}';
    try {
      await Clipboard.setData(ClipboardData(text: shareText));
    } on MissingPluginException {
      // Ignore on headless tests.
    }
    _showBanner('Alamat & patokan ${clinic.nama} disalin untuk dibagikan.');
  }

  // --- Health Screening ---

  Future<void> saveScreeningResult(ScreeningResult result) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    _account = _account.copyWith(lastScreening: result);
    await storage.saveAccountState(_account);
    notifyListeners();
    if (_prefs.autoVoice) {
      await voice.speak('${result.ringkasan}. ${result.saran}');
    }
  }

  @override
  void dispose() {
    voice.onSpeakingChanged = null;
    medicationAlarms.dispose();
    bannerNotifier.dispose();
    speakingNotifier.dispose();
    _medUndoTimer?.cancel();
    _bannerTimer?.cancel();
    super.dispose();
  }
}
