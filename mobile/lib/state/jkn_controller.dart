import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../services/biometric_service.dart';
import '../services/faskes_sync_service.dart';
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
    FaskesSyncService? faskesSync,
    this.enablePlatformDialer = true,
  })  : biometric = biometric ?? BiometricService(enabledPlatformCalls: enablePlatformDialer),
        medicationAlarms =
            medicationAlarms ?? MedicationAlarmService(enabledPlatformCalls: enablePlatformDialer),
        faskesSync =
            faskesSync ?? FaskesSyncService(enabledPlatformCalls: enablePlatformDialer),
        _prefs = const ElderPrefs(),
        _account = createDefaultAccountState() {
    voice.onSpeakingChanged = (bool speaking) {
      if (speakingNotifier.value != speaking) {
        speakingNotifier.value = speaking;
      }
    };
    this.medicationAlarms.onMarkedTakenFromNotification = _handleMarkedTakenFromNotification;
    this.medicationAlarms.onOpenMedicationTabRequested = _handleOpenMedicationTab;
    this.faskesSync.onSnapshotReceived = _handleRemoteClinicalSnapshot;
  }

  final StorageService storage;
  final VoiceService voice;
  final TactileService tactile;
  final BiometricService biometric;
  final MedicationAlarmService medicationAlarms;
  final FaskesSyncService faskesSync;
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
  int _referralSequence = 0;
  String? _preselectedFacilityId;
  QueueFlowType? _initialQueueFlow;
  QueueFlowType? _activeQueueFlow;
  bool _prefillFollowUpOnQueue = false;
  bool _pushedPendingTicketOnZero = false;

  bool _isLoading = false;
  bool _isElderSettingsOpen = false;
  DateTime? _lastVoiceToggleAt;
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
  QueueFlowType? get initialQueueFlow => _initialQueueFlow;
  QueueFlowType? get activeQueueFlow => _activeQueueFlow;
  bool get prefillFollowUpOnQueue => _prefillFollowUpOnQueue;
  bool get canGoBack => _history.isNotEmpty;
  bool get isSpeaking => speakingNotifier.value;
  bool get hasMedicationAlarmPermission => medicationAlarms.permissionGranted;
  bool get isLoading => _isLoading;
  bool get isElderSettingsOpen => _isElderSettingsOpen;
  String? get bannerMessage => bannerNotifier.value?.message;
  bool get bannerIsError => bannerNotifier.value?.isError ?? false;
  MedicationItem? get medUndoSnapshot => _medUndoSnapshot;
  ValueListenable<SyncConnectionState> get syncConnectionNotifier =>
      faskesSync.connectionStateNotifier;
  ValueListenable<String?> get syncDetailNotifier =>
      faskesSync.statusDetailNotifier;

  List<FacilityOption> get availableFacilities => buildFacilitiesForPatient(patient);

  bool _matchesFamilyMember(
    String targetPatientId,
    String recordPatientId,
    String recordPatientName,
  ) {
    if (recordPatientId == targetPatientId) return true;
    final String normalizedRecord = recordPatientName.trim().toUpperCase();
    if (normalizedRecord.isEmpty) return false;
    for (final Patient member in _account.familyMembers) {
      if (member.id == targetPatientId) {
        return member.nama.trim().toUpperCase() == normalizedRecord;
      }
    }
    return false;
  }

  ReferralRecord? activeReferralFor(String patientId, {DateTime? now}) {
    final DateTime refNow = now ?? DateTime.now();
    for (final ReferralRecord ref in _account.referrals) {
      if (_matchesFamilyMember(patientId, ref.pasienId, ref.namaPasien) &&
          ref.aktif &&
          !ref.isExpiredAt(refNow)) {
        return ref;
      }
    }
    return null;
  }

  ReferralRecord? get activeReferral => activeReferralFor(patient.id);

  FollowUpSchedule? activeFollowUpFor(String patientId) {
    for (final FollowUpSchedule schedule in _account.followUpSchedules) {
      if (_matchesFamilyMember(patientId, schedule.pasienId, schedule.namaPasien) &&
          schedule.aktif) {
        return schedule;
      }
    }
    return null;
  }

  FollowUpSchedule? get activeFollowUp => activeFollowUpFor(patient.id);

  int get pendingMedicationCount =>
      _account.medications.where((MedicationItem m) => !m.sudahDiminum).length;

  int get unreadNotificationCount =>
      (_activeTicket != null ? 1 : 0) +
      (activeFollowUp != null ? 1 : 0) +
      (activeReferral != null ? 1 : 0) +
      pendingMedicationCount;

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
    unawaited(
      faskesSync.configure(
        serverUrl: _prefs.syncServerUrl,
        enabled: _prefs.syncEnabled,
      ),
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _handleRemoteClinicalSnapshot(SyncSnapshot snapshot) async {
    // Do not wipe existing local tickets/referrals with an untouched empty server (version 0);
    // push any active local ticket up once so a freshly started Portal sees it immediately.
    if (snapshot.version == 0) {
      if (_activeTicket != null &&
          snapshot.activeTicket == null &&
          !_pushedPendingTicketOnZero &&
          faskesSync.isEnabled) {
        _pushedPendingTicketOnZero = true;
        final QueueTicket pending = _activeTicket!;
        unawaited(
          faskesSync.sendAction(<String, dynamic>{
            'type': 'patient:book_ticket',
            'ticket': pending.toJson(),
            if (pending.followUpId != null)
              'consumeFollowUpId': pending.followUpId,
          }),
        );
      }
      if (_activeTicket != null ||
          _account.referrals.isNotEmpty ||
          _account.followUpSchedules.isNotEmpty) {
        return;
      }
    } else {
      _pushedPendingTicketOnZero = false;
    }

    final QueueTicket? previousTicket = _activeTicket;
    final int prevReferralCount = _account.referrals.where((ReferralRecord r) => r.aktif).length;
    final int prevFollowUpCount =
        _account.followUpSchedules.where((FollowUpSchedule f) => f.aktif).length;

    _activeTicket = snapshot.activeTicket;
    _account = _account.copyWith(
      referrals: snapshot.referrals,
      followUpSchedules: snapshot.followUpSchedules,
      visitHistory: snapshot.visitHistory.isNotEmpty
          ? snapshot.visitHistory
          : _account.visitHistory,
    );
    await storage.saveAccountState(_account);
    await storage.saveActiveTicket(_activeTicket);
    notifyListeners();

    final String? msg = snapshot.lastEventMessage;
    if (msg != null && msg.isNotEmpty) {
      final int nextRefCount = _account.referrals.where((ReferralRecord r) => r.aktif).length;
      final int nextFuCount =
          _account.followUpSchedules.where((FollowUpSchedule f) => f.aktif).length;
      final bool calledNow = previousTicket?.statusTahap != QueueStatusStep.dipanggil &&
          _activeTicket?.statusTahap == QueueStatusStep.dipanggil;
      final bool completedNow = previousTicket != null && _activeTicket == null;
      final bool hasNewReferralOrFollowUp =
          nextRefCount > prevReferralCount || nextFuCount > prevFollowUpCount;
      if (calledNow && _activeTicket != null) {
        final QueueTicket calledTicket = _activeTicket!;
        unawaited(feedback(kind: TactileFeedbackKind.queueCall));
        _showBanner(msg);
        // Opsi 1 (Safety Override): doctor queue call always announces aloud so waiting-room elders don't miss their turn.
        unawaited(
          voice.speakAfterDelay(
            'Giliran Anda sekarang! Nomor antrean ${calledTicket.nomorAntrean} di ${calledTicket.namaFasilitas}, silakan masuk ke ruang periksa ${calledTicket.namaPoli}.',
            const Duration(milliseconds: 850),
          ),
        );
      } else if (hasNewReferralOrFollowUp) {
        unawaited(feedback(kind: TactileFeedbackKind.referralReady));
        _showBanner(msg);
        if (_prefs.autoVoice) {
          unawaited(voice.speakAfterDelay(msg, const Duration(milliseconds: 650)));
        }
      } else if (completedNow) {
        unawaited(feedback(kind: TactileFeedbackKind.confirm));
        _showBanner(msg);
        if (_prefs.autoVoice) {
          unawaited(voice.speak(msg));
        }
      }
    }
  }

  Future<void> configureFaskesSync({
    required String serverUrl,
    required bool enabled,
  }) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    final String normalized = faskesSync.normalizeUrl(serverUrl);
    _prefs = _prefs.copyWith(syncServerUrl: normalized, syncEnabled: enabled);
    await storage.saveElderPrefs(_prefs);
    await faskesSync.configure(serverUrl: normalized, enabled: enabled);
    notifyListeners();
    _showBanner(
      enabled
          ? 'Sinkronisasi real-time diatur ke $normalized.'
          : 'Sinkronisasi real-time dimatikan (mode offline).',
    );
  }

  Future<void> setOfflineDoctorSim(bool enabled) async {
    await feedback();
    _prefs = _prefs.copyWith(offlineDoctorSim: enabled);
    await storage.saveElderPrefs(_prefs);
    notifyListeners();
  }

  /// Pauses background SSE sync watchdog when app enters background.
  void handleAppPaused() {
    faskesSync.pauseForBackground();
  }

  /// Re-syncs notification permissions and pending notification actions when app resumes.
  Future<void> refreshNativeMedicationSync() async {
    final (bool _, List<String> pendingTaken) = await (
      medicationAlarms.checkPermission(),
      medicationAlarms.consumePendingTakenIds(),
    ).wait;
    await _applyPendingTakenIds(pendingTaken);
    await _syncMedicationAlarms();
    if (_prefs.syncEnabled) {
      unawaited(faskesSync.resumeFromBackground());
    }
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

  /// Triggers tactile pulse & sound cue calibrated to user haptic strength.
  Future<void> feedback({TactileFeedbackKind kind = TactileFeedbackKind.tap}) =>
      tactile.trigger(
        isEnabled: _prefs.tactileFeedback,
        kind: kind,
        strength: _prefs.hapticStrength,
      );

  /// Speaks [text] aloud using [VoiceService] on explicit or auto request.
  Future<void> speak(String text) => voice.speak(text);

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

  /// Builds a concise, action-guided spoken script for the currently active screen.
  String buildCurrentScreenVoiceScript() {
    final QueueTicket? ticket = _activeTicket;
    final ReferralRecord? referral = activeReferral;
    final FollowUpSchedule? followUp = activeFollowUp;
    final int pendingMeds = pendingMedicationCount;

    switch (_subScreen) {
      case SubScreen.kartu:
        return 'Kartu Digital JKN atas nama ${patient.nama}, status aktif, faskes utama ${patient.faskesPertama}. Tekan Perbesar untuk Loket saat di petugas.';
      case SubScreen.daftarAntrean:
        return switch (_activeQueueFlow ?? _initialQueueFlow) {
          QueueFlowType.fktp =>
            'Daftar ke Klinik ${patient.faskesPertama}. Jadwal sudah dipilihkan otomatis. Isi keluhan singkat lalu tekan tombol hijau Ambil Antrean.',
          QueueFlowType.fkrtl => referral != null
              ? 'Daftar ke ${referral.rumahSakitTujuan}, ${referral.poliSpesialis}. Pilih tanggal dan jam kunjungan lalu tekan Ambil Antrean.'
              : 'Rumah Sakit masih terkunci karena belum ada surat rujukan aktif. Pilih Daftar ke Klinik Saya terlebih dahulu.',
          QueueFlowType.kantorCabang =>
            'Daftar antrean Kantor Cabang BPJS. Pilih layanan administrasi dan jam kunjungan, lalu tekan Ambil Antrean.',
          null =>
            'Mau berobat ke mana? Pilih Periksa ke Klinik Saya, Lanjut ke Rumah Sakit jika ada rujukan, atau Urus Kartu di Kantor BPJS.',
        };
      case SubScreen.tiket:
        if (_ticketInitialSubTab == 1) {
          return pendingMeds == 0
              ? 'Pengingat obat harian. Semua obat hari ini sudah diminum.'
              : 'Pengingat obat harian. Masih ada $pendingMeds obat yang belum diminum. Tekan tanda ceklis setelah minum obat.';
        }
        if (_ticketInitialSubTab == 2) {
          return 'Riwayat kunjungan dokter dan daftar obat rutin yang ditanggung BPJS.';
        }
        if (ticket != null) {
          if (ticket.statusTahap == QueueStatusStep.dipanggil) {
            return 'Giliran Anda sekarang! Nomor antrean ${ticket.nomorAntrean} di ${ticket.namaFasilitas}, silakan masuk ke ${ticket.namaPoli}.';
          }
          return 'Nomor antrean Anda ${ticket.nomorAntrean} di ${ticket.namaFasilitas}, ${ticket.tanggalLengkap}, ${ticket.sesiJam}. Sisa ${ticket.sisaAntrean} pasien lagi. Duduk tenang, HP akan berbunyi saat giliran Anda dipanggil.';
        }
        if (followUp != null) {
          return 'Belum ada tiket aktif, namun Anda punya jadwal kontrol ulang ke ${followUp.rumahSakitTujuan}. Tekan Daftar Kontrol Ulang Sekarang.';
        }
        if (referral != null) {
          return 'Belum ada tiket aktif, namun surat rujukan ke ${referral.rumahSakitTujuan} sudah aktif. Tekan Ambil Antrean Rumah Sakit.';
        }
        return 'Belum ada tiket antrean aktif. Tekan Ambil Antrean Sekarang untuk mendaftar.';
      case SubScreen.panduanSos:
        return switch (_helpInitialSubTab) {
          1 => 'Cek Sehat Lansia. Jawab 4 pertanyaan singkat untuk melihat anjuran kesehatan.',
          2 => 'Panduan aplikasi. Tekan salah satu pertanyaan untuk membuka penjelasannya.',
          _ => 'Telepon Keluarga dan Bantuan Darurat. Tekan tombol biru untuk menghubungi ${patient.namaPendamping} atau 119.',
        };
      case SubScreen.lokasiKlinik:
        return 'Info lokasi Klinik Utama ${patient.faskesPertama} dan rumah sakit rujukan beserta alamat dan patokannya.';
      case SubScreen.none:
        return switch (_activeTab) {
          TabRoute.beranda => () {
              final String statusLine = ticket != null
                  ? 'Tiket antrean Anda nomor ${ticket.nomorAntrean} di ${ticket.namaFasilitas}${ticket.statusTahap == QueueStatusStep.dipanggil ? ", giliran Anda sudah dipanggil" : ", sisa ${ticket.sisaAntrean} pasien lagi"}.'
                  : followUp != null
                      ? 'Ada jadwal kontrol ulang ke ${followUp.rumahSakitTujuan}.'
                      : referral != null
                          ? 'Ada surat rujukan aktif ke ${referral.rumahSakitTujuan}.'
                          : pendingMeds > 0
                              ? 'Masih ada $pendingMeds obat belum diminum hari ini.'
                              : 'Semua jadwal obat dan antrean terpantau aman.';
              return 'Selamat datang, ${patient.sapaan}. $statusLine Pilih Antrean Dokter, Kartu Digital, Pengingat Obat, atau Telepon Keluarga.';
            }(),
          TabRoute.notifikasi =>
            'Halaman pengingat hari ini. Ada $pendingMeds obat belum diminum${ticket != null ? " dan 1 tiket antrean aktif" : ""}.',
          TabRoute.profil =>
            'Halaman Profil Peserta atas nama ${patient.nama} dan pengaturan Mode Lansia.',
          TabRoute.menu =>
            'Menu Lainnya. Ketik di kotak pencarian atau pilih langsung layanan yang dibutuhkan.',
        };
    }
  }

  Future<void> toggleCurrentScreenVoice() async {
    if (isSpeaking) {
      await feedback();
      await stopVoice();
      return;
    }
    final DateTime now = DateTime.now();
    if (_lastVoiceToggleAt != null &&
        now.difference(_lastVoiceToggleAt!) <
            const Duration(milliseconds: 250)) {
      return;
    }
    _lastVoiceToggleAt = now;
    await speak(buildCurrentScreenVoiceScript());
  }

  Future<void> replayCalledTicketAnnouncement() async {
    final QueueTicket? ticket = _activeTicket;
    if (ticket == null) return;
    await feedback(kind: TactileFeedbackKind.queueCall);
    await voice.speakAfterDelay(
      'Giliran Anda sekarang! Nomor antrean ${ticket.nomorAntrean} di ${ticket.namaFasilitas}, silakan masuk ke ruang periksa ${ticket.namaPoli}.',
      const Duration(milliseconds: 850),
    );
  }

  Future<void> testQueueCallSound() async {
    await feedback(kind: TactileFeedbackKind.queueCall);
    await voice.speakAfterDelay(
      'Contoh bel panggilan antrean. Nomor antrean P-009, silakan menuju ruang periksa Poli Umum.',
      const Duration(milliseconds: 850),
    );
  }

  Future<void> setAutoVoice(bool enabled) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    _prefs = _prefs.copyWith(autoVoice: enabled);
    await storage.saveElderPrefs(_prefs);
    notifyListeners();
    if (enabled) {
      await voice.speak('Panduan suara otomatis diaktifkan.');
    } else {
      await voice.stop();
    }
    _showBanner(
      enabled
          ? 'Bacakan layar otomatis aktif.'
          : 'Bacakan layar otomatis dimatikan. Tombol Dengarkan tetap tersedia.',
    );
  }

  void setActiveQueueFlow(QueueFlowType? flow) {
    if (_activeQueueFlow == flow) return;
    _activeQueueFlow = flow;
    _lastVoiceToggleAt = null;
    unawaited(voice.stop());
    _speakCurrentDestination();
  }

  void setTicketSubTab(int index) {
    final int clamped = index.clamp(0, 2);
    if (_ticketInitialSubTab == clamped) return;
    _ticketInitialSubTab = clamped;
    _lastVoiceToggleAt = null;
    unawaited(voice.stop());
    _speakCurrentDestination();
  }

  void setHelpSubTab(int index) {
    final int clamped = index.clamp(0, 2);
    if (_helpInitialSubTab == clamped) return;
    _helpInitialSubTab = clamped;
    _lastVoiceToggleAt = null;
    unawaited(voice.stop());
    _speakCurrentDestination();
  }

  void _speakCurrentDestination() {
    if (!_prefs.autoVoice) return;
    unawaited(voice.speak(buildCurrentScreenVoiceScript()));
  }

  void selectTab(TabRoute tab) {
    feedback();
    if (_subScreen == SubScreen.none && _activeTab == tab) return;
    _lastVoiceToggleAt = null;
    unawaited(voice.stop());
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
    QueueFlowType? queueFlow,
    bool prefillFollowUp = false,
  }) {
    feedback();
    _lastVoiceToggleAt = null;
    unawaited(voice.stop());
    if (_subScreen != screen ||
        _ticketInitialSubTab != ticketTab ||
        _helpInitialSubTab != helpTab) {
      _pushHistoryIfChanged();
    }
    _preselectedFacilityId = preselectedFacilityId;
    _initialQueueFlow = queueFlow;
    _activeQueueFlow = queueFlow;
    _prefillFollowUpOnQueue = prefillFollowUp;
    _ticketInitialSubTab = ticketTab;
    _helpInitialSubTab = helpTab;
    _subScreen = screen;
    notifyListeners();
    _speakCurrentDestination();
  }

  /// Navigates back to the previous tab/sub-screen in history, falling back to Home.
  void goBack() {
    feedback();
    _lastVoiceToggleAt = null;
    unawaited(voice.stop());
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
    _lastVoiceToggleAt = null;
    unawaited(voice.stop());
    _history.clear();
    _subScreen = SubScreen.none;
    _activeTab = TabRoute.beranda;
    notifyListeners();
    _speakCurrentDestination();
  }

  void openElderSettings() {
    feedback();
    unawaited(voice.stop());
    _isElderSettingsOpen = true;
    notifyListeners();
  }

  void closeElderSettings() {
    feedback();
    unawaited(voice.stop());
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
    await voice.stop();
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
          hapticStrength: HapticStrength.lembut,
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
          hapticStrength: HapticStrength.kuat,
        );
    }
    await storage.saveElderPrefs(_prefs);
    notifyListeners();
    await feedback(kind: TactileFeedbackKind.confirm);
  }

  Future<void> setHapticStrength(HapticStrength strength) async {
    _prefs = _prefs.copyWith(
      hapticStrength: strength,
      tactileFeedback: strength != HapticStrength.mati,
    );
    await storage.saveElderPrefs(_prefs);
    notifyListeners();
    if (strength != HapticStrength.mati) {
      await tactile.trigger(
        isEnabled: true,
        kind: TactileFeedbackKind.confirm,
        strength: strength,
      );
    }
  }

  Future<void> updateElderToggles({
    bool? warmAntiGlare,
    bool? highContrastBorders,
    bool? largeTouchSpacing,
    bool? reduceMotion,
    bool? autoVoice,
    bool? tactileFeedback,
    HapticStrength? hapticStrength,
    bool? medicationAlarmsEnabled,
  }) async {
    final HapticStrength nextStrength = hapticStrength ??
        (tactileFeedback == false
            ? HapticStrength.mati
            : (tactileFeedback == true &&
                    _prefs.hapticStrength == HapticStrength.mati
                ? HapticStrength.lembut
                : _prefs.hapticStrength));
    final bool nextTactile = nextStrength != HapticStrength.mati;
    final bool prevAutoVoice = _prefs.autoVoice;
    final bool nextAutoVoice = autoVoice ?? prevAutoVoice;
    _prefs = _prefs.copyWith(
      warmAntiGlare: warmAntiGlare,
      highContrastBorders: highContrastBorders,
      largeTouchSpacing: largeTouchSpacing,
      reduceMotion: reduceMotion,
      autoVoice: nextAutoVoice,
      tactileFeedback: nextTactile,
      hapticStrength: nextStrength,
      medicationAlarmsEnabled: medicationAlarmsEnabled,
    );
    await storage.saveElderPrefs(_prefs);
    if (!prevAutoVoice && nextAutoVoice) {
      unawaited(voice.speak('Panduan suara otomatis diaktifkan.'));
    } else if (prevAutoVoice && !nextAutoVoice) {
      unawaited(voice.stop());
    }
    if (medicationAlarmsEnabled != null) {
      await _syncMedicationAlarms();
    }
    notifyListeners();
    await feedback();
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

  // --- Queue Booking, Tiered Referral, & Post-Visit Outcomes ---

  String _estimateCallTime(String sesiJam) {
    if (sesiJam.startsWith('Pagi')) return '08:40 WIB';
    if (sesiJam.startsWith('Siang')) return '13:30 WIB';
    return '16:30 WIB';
  }

  Future<QueueTicket> _saveAndOpenTicket(
    QueueTicket ticket,
    String bannerMessage,
    String voiceSummary,
  ) async {
    _activeTicket = ticket;
    await storage.saveActiveTicket(ticket);
    _pushHistoryIfChanged();
    _ticketInitialSubTab = 0;
    _subScreen = SubScreen.tiket;
    notifyListeners();
    unawaited(
      faskesSync.sendAction(<String, dynamic>{
        'type': 'patient:book_ticket',
        'ticket': ticket.toJson(),
        if (ticket.followUpId != null) 'consumeFollowUpId': ticket.followUpId,
      }).then((bool ok) {
        if (!ok && _prefs.syncEnabled && faskesSync.enabledPlatformCalls) {
          _showBanner(
            'Tiket tersimpan di HP, namun Portal Laptop belum terjangkau. Pastikan kabel USB / server menyala.',
          );
        }
      }),
    );
    _showBanner(bannerMessage);
    if (_prefs.autoVoice) {
      await voice.speak(voiceSummary);
    }
    return ticket;
  }

  Future<QueueTicket> bookFktpQueue({
    required Patient targetPatient,
    required String poli,
    required DayOption day,
    required String sesiJam,
    required String tenagaMedis,
    required String keluhan,
  }) async {
    final ComplaintValidationResult validation = validateFktpComplaint(keluhan);
    if (!validation.isValid) {
      await feedback(kind: TactileFeedbackKind.warning);
      _showBanner(
        validation.errorMessage ?? 'Tuliskan keluhan medis yang dirasakan.',
        isError: true,
      );
      throw ArgumentError(validation.errorMessage);
    }

    await feedback(kind: TactileFeedbackKind.confirm);
    _ticketSequence++;
    final int numSuffix = 8 + _ticketSequence;
    final String queueNumber = 'P-${numSuffix.toString().padLeft(3, '0')}';
    final DateTime dateObj = resolveDateTimeFromDayId(day.id);

    final QueueTicket ticket = QueueTicket(
      kodeBooking: 'FKTP-${DateTime.now().millisecondsSinceEpoch % 9000 + 1000}',
      nomorAntrean: queueNumber,
      pasienId: targetPatient.id,
      namaPasien: targetPatient.nama,
      facilityId: 'fktp-${targetPatient.id}',
      jenis: FacilityType.fktp,
      namaFasilitas: targetPatient.faskesPertama,
      namaPoli: poli,
      alamat: '${targetPatient.alamatFaskes} • Telp: ${targetPatient.teleponFaskes}',
      hariLabel: day.label.replaceAll(' (Disarankan)', ''),
      tanggalLengkap: day.tanggalLengkap,
      sesiJam: sesiJam,
      perkiraanDipanggil: _estimateCallTime(sesiJam),
      sisaAntrean: 2,
      keluhan: keluhan.trim(),
      statusTahap: QueueStatusStep.terdaftar,
      dibuatPadaIso: DateTime.now().toIso8601String(),
      tenagaMedis: tenagaMedis,
      tanggalIso: toIsoDateOnly(dateObj),
    );

    return _saveAndOpenTicket(
      ticket,
      'Antrean Faskes 1 $queueNumber di ${targetPatient.faskesPertama} terhubung.',
      'Tiket antrean Faskes 1 nomor $queueNumber di ${targetPatient.faskesPertama}, $poli, berhasil dibuat.',
    );
  }

  Future<QueueTicket> bookFkrtlQueue({
    required Patient targetPatient,
    required ReferralRecord referral,
    required DayOption day,
    required String sesiJam,
    FollowUpSchedule? followUp,
  }) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    _ticketSequence++;
    final int numSuffix = 13 + _ticketSequence;
    final String queueNumber = 'A-${numSuffix.toString().padLeft(3, '0')}';
    final DateTime dateObj = resolveDateTimeFromDayId(day.id);

    // Consume follow-up reminder once booked for the scheduled visit.
    if (followUp != null) {
      final List<FollowUpSchedule> nextFollowUps = _account.followUpSchedules
          .map((FollowUpSchedule f) => f.id == followUp.id ? f.copyWith(aktif: false) : f)
          .toList();
      _account = _account.copyWith(followUpSchedules: nextFollowUps);
      await storage.saveAccountState(_account);
    }

    final QueueTicket ticket = QueueTicket(
      kodeBooking: 'FKRTL-${DateTime.now().millisecondsSinceEpoch % 9000 + 1000}',
      nomorAntrean: queueNumber,
      pasienId: targetPatient.id,
      namaPasien: targetPatient.nama,
      facilityId: referral.hospitalId,
      jenis: FacilityType.fkrtl,
      namaFasilitas: referral.rumahSakitTujuan,
      namaPoli: '${referral.poliSpesialis} — ${referral.dokterSpesialis}',
      alamat: referral.alamatRs,
      hariLabel: day.label.replaceAll(' (Disarankan)', ''),
      tanggalLengkap: day.tanggalLengkap,
      sesiJam: sesiJam,
      perkiraanDipanggil: _estimateCallTime(sesiJam),
      sisaAntrean: 3,
      keluhan: followUp != null
          ? 'Kontrol Ulang: ${followUp.catatanDokter}'
          : 'Rujukan Faskes 1 (${referral.keluhanAsal})',
      statusTahap: QueueStatusStep.terdaftar,
      dibuatPadaIso: DateTime.now().toIso8601String(),
      tenagaMedis: referral.dokterSpesialis,
      nomorRujukan: referral.nomorRujukan,
      berlakuSampai: 'Berlaku s/d ${referral.tanggalKedaluwarsaLabel} (3 bulan)',
      referralId: referral.id,
      followUpId: followUp?.id,
      tanggalIso: toIsoDateOnly(dateObj),
    );

    return _saveAndOpenTicket(
      ticket,
      'Antrean Faskes Lanjutan $queueNumber di ${referral.rumahSakitTujuan} aktif.',
      'Tiket antrean rumah sakit rujukan nomor $queueNumber di ${referral.rumahSakitTujuan} berhasil dibuat.',
    );
  }

  Future<QueueTicket> bookBranchQueue({
    required Patient targetPatient,
    required BranchOfficeOption office,
    required String layanan,
    required DayOption day,
    required String sesiJam,
  }) async {
    await feedback(kind: TactileFeedbackKind.confirm);
    _ticketSequence++;
    final int numSuffix = 20 + _ticketSequence;
    final String queueNumber = 'C-${numSuffix.toString().padLeft(3, '0')}';
    final DateTime dateObj = resolveDateTimeFromDayId(day.id);

    final QueueTicket ticket = QueueTicket(
      kodeBooking: 'KC-${DateTime.now().millisecondsSinceEpoch % 9000 + 1000}',
      nomorAntrean: queueNumber,
      pasienId: targetPatient.id,
      namaPasien: targetPatient.nama,
      facilityId: office.id,
      jenis: FacilityType.kantorCabang,
      namaFasilitas: office.nama,
      namaPoli: layanan,
      alamat: office.alamat,
      hariLabel: day.label.replaceAll(' (Disarankan)', ''),
      tanggalLengkap: day.tanggalLengkap,
      sesiJam: sesiJam,
      perkiraanDipanggil: _estimateCallTime(sesiJam),
      sisaAntrean: 4,
      keluhan: layanan,
      statusTahap: QueueStatusStep.terdaftar,
      dibuatPadaIso: DateTime.now().toIso8601String(),
      tenagaMedis: 'Petugas Layanan BPJS',
      tanggalIso: toIsoDateOnly(dateObj),
    );

    return _saveAndOpenTicket(
      ticket,
      'Antrean Kantor Cabang $queueNumber di ${office.nama} aktif.',
      'Tiket antrean Kantor Cabang nomor $queueNumber di ${office.nama} berhasil dibuat.',
    );
  }

  Future<QueueTicket> bookQueue({
    required FacilityOption facility,
    required DayOption day,
    required String sesiJam,
    required String keluhan,
  }) async {
    if (facility.jenis == FacilityType.fktp) {
      return bookFktpQueue(
        targetPatient: patient,
        poli: facility.namaPoli.split('—').first.trim(),
        day: day,
        sesiJam: sesiJam,
        tenagaMedis: getFktpDoctorsFor(facility.namaFasilitas, 'Poli Umum').first,
        keluhan: keluhan,
      );
    }
    final ReferralRecord? currentRef = activeReferral;
    if (currentRef != null) {
      return bookFkrtlQueue(
        targetPatient: patient,
        referral: currentRef,
        day: day,
        sesiJam: sesiJam,
      );
    }
    throw StateError('Belum memiliki rujukan aktif dari Faskes 1.');
  }

  /// Closes the current FKTP visit without issuing a specialist referral.
  Future<void> completeFktpWithoutReferral({
    required String diagnosaRingkas,
    required String resepObat,
  }) async {
    final QueueTicket? current = _activeTicket;
    if (current == null || current.jenis != FacilityType.fktp) return;
    await feedback(kind: TactileFeedbackKind.confirm);

    final VisitHistoryItem historyEntry = VisitHistoryItem(
      id: 'visit-${DateTime.now().millisecondsSinceEpoch}',
      tanggal: current.tanggalLengkap,
      namaFasilitas: current.namaFasilitas,
      poli: current.namaPoli,
      dokter: current.tenagaMedis.isNotEmpty ? current.tenagaMedis : 'Dokter Faskes 1',
      diagnosaRingkas: diagnosaRingkas.trim().isEmpty
          ? 'Selesai ditangani di Faskes 1 (${current.keluhan})'
          : diagnosaRingkas.trim(),
      resepObat: resepObat.trim().isEmpty ? 'Resep obat rawat jalan Faskes 1' : resepObat.trim(),
    );

    _account = _account.copyWith(
      visitHistory: <VisitHistoryItem>[historyEntry, ..._account.visitHistory],
    );
    _activeTicket = null;
    await storage.saveAccountState(_account);
    await storage.saveActiveTicket(null);
    notifyListeners();
    _showBanner('Pemeriksaan selesai di Faskes 1. Kunjungan ditutup.');
  }

  /// Records Faskes 1 exam outcome as requiring referral, emits a 3-month (90-day) active
  /// [ReferralRecord] restricted to [hospital], and closes the current FKTP visit.
  Future<ReferralRecord?> issueFktpReferralAndCloseVisit({
    required ReferralHospitalOption hospital,
    required SpecialistDoctorOption specialist,
    required DayOption plannedDay,
    required String plannedJam,
    required String diagnosaAwal,
    DateTime? now,
  }) async {
    final QueueTicket? current = _activeTicket;
    if (current == null || current.jenis != FacilityType.fktp) return null;
    await feedback(kind: TactileFeedbackKind.confirm);

    _referralSequence++;
    final DateTime issuedDate = (now ?? DateTime.now()).toLocal();
    final DateTime issuedDayOnly = DateTime(issuedDate.year, issuedDate.month, issuedDate.day);
    final DateTime expiryDate = issuedDayOnly.add(const Duration(days: 90));
    final DateTime plannedDateObj = resolveDateTimeFromDayId(plannedDay.id, now: issuedDate);

    final String referralNumber =
        '0151R008${issuedDate.month.toString().padLeft(2, '0')}${issuedDate.day.toString().padLeft(2, '0')}K${(410 + _referralSequence).toString().padLeft(4, '0')}';

    final ReferralRecord referral = ReferralRecord(
      id: 'ref-${DateTime.now().millisecondsSinceEpoch}',
      nomorRujukan: referralNumber,
      pasienId: current.pasienId,
      namaPasien: current.namaPasien,
      faskesPerujuk: current.namaFasilitas,
      hospitalId: hospital.id,
      rumahSakitTujuan: hospital.nama,
      alamatRs: hospital.alamat,
      poliSpesialis: specialist.poli,
      dokterSpesialis: specialist.dokter,
      rencanaTanggalLabel: plannedDay.tanggalLengkap,
      rencanaTanggalIso: toIsoDateOnly(plannedDateObj),
      rencanaJam: plannedJam,
      tanggalTerbitIso: toIsoDateOnly(issuedDayOnly),
      tanggalKedaluwarsaIso: toIsoDateOnly(expiryDate),
      tanggalKedaluwarsaLabel: formatIndonesianDateShort(expiryDate),
      keluhanAsal: current.keluhan,
      diagnosaAwal: diagnosaAwal.trim().isEmpty
          ? 'Perlu evaluasi lanjutan ${specialist.poli}'
          : diagnosaAwal.trim(),
      aktif: true,
    );

    final VisitHistoryItem historyEntry = VisitHistoryItem(
      id: 'visit-${DateTime.now().millisecondsSinceEpoch}',
      tanggal: current.tanggalLengkap,
      namaFasilitas: current.namaFasilitas,
      poli: current.namaPoli,
      dokter: current.tenagaMedis.isNotEmpty ? current.tenagaMedis : 'Dokter Faskes 1',
      diagnosaRingkas:
          '${referral.diagnosaAwal} — Dirujuk ke ${hospital.nama} (${specialist.poli})',
      resepObat: 'Surat Rujukan $referralNumber (berlaku 3 bulan s/d ${referral.tanggalKedaluwarsaLabel})',
    );

    // Replace previous active referral for the same patient to avoid conflicting active referrals.
    final List<ReferralRecord> updatedReferrals = <ReferralRecord>[
      referral,
      ..._account.referrals.map(
        (ReferralRecord r) => r.pasienId == current.pasienId ? r.copyWith(aktif: false) : r,
      ),
    ];

    _account = _account.copyWith(
      visitHistory: <VisitHistoryItem>[historyEntry, ..._account.visitHistory],
      referrals: updatedReferrals,
    );
    _activeTicket = null;
    await storage.saveAccountState(_account);
    await storage.saveActiveTicket(null);
    notifyListeners();
    _showBanner(
      'Rujukan ke ${hospital.nama} terbit (berlaku 3 bulan). Menu Faskes Rujukan Tingkat Lanjut kini terbuka.',
    );
    return referral;
  }

  /// Closes the FKRTL visit when specialist decides no follow-up visit is required.
  Future<void> completeFkrtlWithoutFollowUp({
    required String diagnosaRingkas,
    required String resepObat,
  }) async {
    final QueueTicket? current = _activeTicket;
    if (current == null || current.jenis != FacilityType.fkrtl) return;
    await feedback(kind: TactileFeedbackKind.confirm);

    final VisitHistoryItem historyEntry = VisitHistoryItem(
      id: 'visit-${DateTime.now().millisecondsSinceEpoch}',
      tanggal: current.tanggalLengkap,
      namaFasilitas: current.namaFasilitas,
      poli: current.namaPoli,
      dokter: current.tenagaMedis.isNotEmpty ? current.tenagaMedis : 'Dokter Spesialis',
      diagnosaRingkas: diagnosaRingkas.trim().isEmpty
          ? 'Pemeriksaan spesialis selesai — tidak perlu kontrol ulang'
          : diagnosaRingkas.trim(),
      resepObat: resepObat.trim().isEmpty ? 'Lanjutkan obat rutin sesuai anjuran' : resepObat.trim(),
    );

    final List<ReferralRecord> updatedReferrals = _account.referrals.map((ReferralRecord r) {
      if (current.referralId != null && r.id == current.referralId) {
        return r.copyWith(aktif: false);
      }
      return r;
    }).toList();

    final List<FollowUpSchedule> updatedFollowUps = _account.followUpSchedules
        .map((FollowUpSchedule f) => f.pasienId == current.pasienId ? f.copyWith(aktif: false) : f)
        .toList();

    _account = _account.copyWith(
      visitHistory: <VisitHistoryItem>[historyEntry, ..._account.visitHistory],
      referrals: updatedReferrals,
      followUpSchedules: updatedFollowUps,
    );
    _activeTicket = null;
    await storage.saveAccountState(_account);
    await storage.saveActiveTicket(null);
    notifyListeners();
    _showBanner('Kunjungan Faskes Lanjutan selesai. Tidak ada tiket lanjutan.');
  }

  /// Closes the current FKRTL visit and publishes an automatic follow-up schedule in the app.
  Future<FollowUpSchedule?> scheduleFkrtlFollowUpAndClose({
    required DayOption nextControlDay,
    required String nextControlJam,
    required String catatanDokter,
  }) async {
    final QueueTicket? current = _activeTicket;
    if (current == null || current.jenis != FacilityType.fkrtl) return null;
    await feedback(kind: TactileFeedbackKind.confirm);

    final DateTime nextDateObj = resolveDateTimeFromDayId(nextControlDay.id);
    final FollowUpSchedule schedule = FollowUpSchedule(
      id: 'fu-${DateTime.now().millisecondsSinceEpoch}',
      referralId: current.referralId ?? '',
      pasienId: current.pasienId,
      namaPasien: current.namaPasien,
      rumahSakitTujuan: current.namaFasilitas,
      poliSpesialis: current.namaPoli.split('—').first.trim(),
      dokterSpesialis: current.tenagaMedis.isNotEmpty ? current.tenagaMedis : 'Dokter Spesialis',
      tanggalKontrolLabel: nextControlDay.tanggalLengkap,
      tanggalKontrolIso: toIsoDateOnly(nextDateObj),
      jamKontrol: nextControlJam,
      catatanDokter: catatanDokter.trim().isEmpty
          ? 'Kontrol ulang evaluasi terapi & hasil pemeriksaan'
          : catatanDokter.trim(),
      aktif: true,
    );

    final VisitHistoryItem historyEntry = VisitHistoryItem(
      id: 'visit-${DateTime.now().millisecondsSinceEpoch}',
      tanggal: current.tanggalLengkap,
      namaFasilitas: current.namaFasilitas,
      poli: current.namaPoli,
      dokter: schedule.dokterSpesialis,
      diagnosaRingkas:
          '${schedule.catatanDokter} — Jadwal kontrol: ${schedule.tanggalKontrolLabel}',
      resepObat: 'Obat rutin dilanjutkan hingga kontrol berikutnya',
    );

    final List<FollowUpSchedule> updatedFollowUps = <FollowUpSchedule>[
      schedule,
      ..._account.followUpSchedules.map(
        (FollowUpSchedule f) => f.pasienId == current.pasienId ? f.copyWith(aktif: false) : f,
      ),
    ];

    _account = _account.copyWith(
      visitHistory: <VisitHistoryItem>[historyEntry, ..._account.visitHistory],
      followUpSchedules: updatedFollowUps,
    );
    _activeTicket = null;
    await storage.saveAccountState(_account);
    await storage.saveActiveTicket(null);
    notifyListeners();
    _showBanner(
      'Jadwal kontrol ulang ${schedule.tanggalKontrolLabel} otomatis tersimpan di aplikasi.',
    );
    return schedule;
  }

  /// Completes a Kantor Cabang administrative ticket.
  Future<void> completeBranchVisit() async {
    final QueueTicket? current = _activeTicket;
    if (current == null || current.jenis != FacilityType.kantorCabang) return;
    await feedback(kind: TactileFeedbackKind.confirm);
    _activeTicket = null;
    await storage.saveActiveTicket(null);
    notifyListeners();
    _showBanner('Layanan Kantor Cabang selesai.');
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
    unawaited(
      faskesSync.sendAction(<String, dynamic>{
        'type': 'patient:checkin_stage',
        'nextStage': nextStep.name,
      }),
    );
  }

  Future<void> cancelActiveTicket() async {
    await feedback(kind: TactileFeedbackKind.warning);
    _activeTicket = null;
    await storage.saveActiveTicket(null);
    notifyListeners();
    unawaited(
      faskesSync.sendAction(<String, dynamic>{
        'type': 'patient:cancel_ticket',
      }),
    );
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
    faskesSync.onSnapshotReceived = null;
    faskesSync.dispose();
    medicationAlarms.dispose();
    bannerNotifier.dispose();
    speakingNotifier.dispose();
    _medUndoTimer?.cancel();
    _bannerTimer?.cancel();
    super.dispose();
  }
}
