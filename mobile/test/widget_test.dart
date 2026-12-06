import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_jkn_lansia/app.dart';
import 'package:mobile_jkn_lansia/data/mock_patient_data.dart';
import 'package:mobile_jkn_lansia/models/jkn_models.dart';
import 'package:mobile_jkn_lansia/services/faskes_sync_service.dart';
import 'package:mobile_jkn_lansia/services/medication_alarm_service.dart';
import 'package:mobile_jkn_lansia/services/storage_service.dart';
import 'package:mobile_jkn_lansia/services/tactile_service.dart';
import 'package:mobile_jkn_lansia/services/voice_service.dart';
import 'package:mobile_jkn_lansia/state/jkn_controller.dart';
import 'package:mobile_jkn_lansia/theme/jkn_theme.dart';
import 'package:mobile_jkn_lansia/widgets/elder_pin_pad.dart';
import 'package:mobile_jkn_lansia/widgets/elder_section_card.dart';

Future<JknController> createTestController({
  bool authenticated = false,
  bool alarmPermissionGranted = true,
}) async {
  final StorageService storage = StorageService.memory();
  if (authenticated) {
    await storage.saveElderPrefs(const ElderPrefs(isAuthenticated: true));
  }
  final VoiceService voice = VoiceService(enabledPlatformCalls: false);
  final TactileService tactile = TactileService(enabledPlatformCalls: false);
  final MedicationAlarmService alarms = MedicationAlarmService(
    enabledPlatformCalls: false,
    initialPermissionGranted: alarmPermissionGranted,
  );
  return JknController(
    storage: storage,
    voice: voice,
    tactile: tactile,
    medicationAlarms: alarms,
    enablePlatformDialer: false,
  );
}

Future<void> pumpJknApp(
  WidgetTester tester,
  JknController controller, {
  Size screenSize = const Size(412, 915),
}) async {
  await controller.initialize();
  await tester.binding.setSurfaceSize(screenSize);
  await tester.pumpWidget(MobileJknLansiaApp(controller: controller));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final Finder listViews = find.byType(ListView);
    final Finder targetScrollable = listViews.evaluate().isNotEmpty
        ? find.descendant(
            of: listViews.last,
            matching: find.byType(Scrollable),
          ).first
        : find.byType(Scrollable).first;

    try {
      await tester.scrollUntilVisible(
        finder,
        240,
        scrollable: targetScrollable,
      );
    } catch (_) {
      await tester.scrollUntilVisible(
        finder,
        -240,
        scrollable: targetScrollable,
      );
    }
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> finishTest(WidgetTester tester, JknController controller) async {
  await tester.pump(const Duration(seconds: 7));
  controller.dispose();
}

void main() {
  test('StorageService memory persistence & model roundtrip work accurately', () async {
    final StorageService storage = StorageService.memory();
    const ElderPrefs customPrefs = ElderPrefs(
      textScale: TextScale.jumbo,
      activePreset: AccessibilityPreset.buram,
      warmAntiGlare: true,
      highContrastBorders: true,
      largeTouchSpacing: true,
      isAuthenticated: true,
    );
    await storage.saveElderPrefs(customPrefs);

    final ElderPrefs loaded = storage.loadElderPrefs();
    expect(loaded.textScale, TextScale.jumbo);
    expect(loaded.activePreset, AccessibilityPreset.buram);
    expect(loaded.warmAntiGlare, isTrue);
    expect(loaded.isAuthenticated, isTrue);

    final AccountState defaultAccount = storage.loadAccountState();
    expect(defaultAccount.activeProfile.nama, defaultPatientData.nama);
    expect(defaultAccount.familyMembers.length, 2);
  });

  testWidgets('Auth Gate opens first and signs in with PIN Isi Demo & Sidik Jari',
      (WidgetTester tester) async {
    final JknController controller = await createTestController();
    await pumpJknApp(tester, controller);

    expect(find.text('Masuk atau Daftar Akun JKN'), findsOneWidget);
    expect(find.byKey(const Key('home-card-kartu')), findsNothing);

    await tapVisible(tester, find.byKey(const Key('auth-tab-pin')));
    await tapVisible(tester, find.byKey(const Key('pin-fill-demo-button')));
    await tapVisible(tester, find.byKey(const Key('pin-submit-button')));

    // Home renders strictly 4 essential cards
    expect(find.byKey(const Key('home-card-kartu')), findsOneWidget);
    expect(find.byKey(const Key('home-card-antrean')), findsOneWidget);
    expect(find.byKey(const Key('home-card-obat')), findsOneWidget);
    expect(find.byKey(const Key('home-card-telepon')), findsOneWidget);

    // Test logout returns to Auth Gate and biometric login re-enters
    await tapVisible(tester, find.byKey(const Key('nav-tab-profil')));
    await tapVisible(tester, find.byKey(const Key('profile-logout-button')));
    expect(find.text('Masuk atau Daftar Akun JKN'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('biometric-login-button')));
    expect(find.byKey(const Key('home-card-kartu')), findsOneWidget);

    await finishTest(tester, controller);
  });

  testWidgets('Caregiver 4-step registration creates & activates new elder profile',
      (WidgetTester tester) async {
    final JknController controller = await createTestController();
    await pumpJknApp(tester, controller);

    await tapVisible(tester, find.byKey(const Key('open-register-wizard-button')));

    // Step 1
    await tapVisible(tester, find.byKey(const Key('reg-helper-keluarga')));
    await tapVisible(tester, find.byKey(const Key('reg-next-1')));

    // Step 2
    await tapVisible(tester, find.byKey(const Key('reg-fill-sample-patient')));
    await tapVisible(tester, find.byKey(const Key('reg-next-2')));

    // Step 3
    await tapVisible(tester, find.byKey(const Key('reg-fill-sample-companion')));
    await tapVisible(tester, find.byKey(const Key('reg-next-3')));

    // Step 4
    await tapVisible(tester, find.byKey(const Key('reg-fill-sample-pin')));
    await tapVisible(tester, find.byKey(const Key('reg-submit-finish')));

    expect(controller.patient.nama, 'HENDRA WIJAYA');
    expect(controller.prefs.isAuthenticated, isTrue);

    await finishTest(tester, controller);
  });

  testWidgets('Mode Lansia presets update Jumbo typography & adapt nav without overflow',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    await tapVisible(tester, find.byKey(const Key('hero-mode-lansia-button')));

    // Activate Mata Buram preset -> sets Jumbo + AutoVoice + Contrast + LargeSpacing
    await tapVisible(tester, find.byKey(const Key('preset-buram')));

    expect(controller.prefs.textScale, TextScale.jumbo);
    expect(controller.prefs.highContrastBorders, isTrue);
    expect(controller.prefs.largeTouchSpacing, isTrue);

    await tapVisible(tester, find.byKey(const Key('elder-save-close-button')));

    // Verify all 4 bottom nav labels still visible and unclipped in Jumbo 2x2 grid
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Menu Lainnya'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    // Open again and reset to standard
    await tapVisible(tester, find.byKey(const Key('hero-mode-lansia-button')));
    await tapVisible(tester, find.byKey(const Key('elder-reset-button')));
    expect(controller.prefs.textScale, TextScale.besar);

    await finishTest(tester, controller);
  });

  testWidgets('Menu search, Family switcher, Queue booking WideDatePicker & Cancel dialog',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    // Search in Menu Lainnya
    await tapVisible(tester, find.byKey(const Key('nav-tab-menu')));
    await tester.enterText(find.byKey(const Key('menu-search-input')), 'Obat');
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Obat & Info Sehat'), findsOneWidget);

    // Switch family member in Profile
    await tapVisible(tester, find.byKey(const Key('nav-tab-profil')));
    await tapVisible(tester, find.byKey(const Key('switch-profile-pasien-istri')));
    expect(controller.patient.nama, 'SITI RAHAYU');

    // Return to Beranda & open Queue Type Selector sheet -> choose Klinik Saya (FKTP)
    await tapVisible(tester, find.byKey(const Key('nav-tab-beranda')));
    await tapVisible(tester, find.byKey(const Key('home-card-antrean')));
    expect(find.text('Mau Urus Antrean Ke Mana?'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('queue-type-fktp')));

    // Auto-filled Klinik & Smart Default appear on 1 screen, detailed WIB jam visible, WideDatePicker works
    expect(find.byKey(const Key('fktp-autofill-name')), findsOneWidget);
    expect(find.byKey(const Key('fktp-poli-0')), findsNothing);
    await tapVisible(tester, find.byKey(const Key('fktp-toggle-customize-button')));
    expect(find.byKey(const Key('fktp-poli-0')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('fktp-toggle-customize-button')));

    expect(find.byKey(const Key('fktp-schedule-0')), findsOneWidget);
    expect(find.textContaining('08:00 - 11:30 WIB'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('open-wide-date-picker-button')));
    await tapVisible(tester, find.byKey(const Key('date-next-week')));
    expect(find.textContaining('Minggu Depan ('), findsOneWidget);
    await tapVisible(tester, find.text('Pilihan Cepat'));

    await tapVisible(tester, find.byKey(const Key('fktp-save-queue-button')));

    expect(controller.activeTicket, isNotNull);
    expect(controller.activeTicket!.jenis, FacilityType.fktp);
    expect(find.byKey(const Key('active-ticket-number')), findsOneWidget);

    // Safe Cancel ConfirmDialog
    await tapVisible(tester, find.byKey(const Key('ticket-cancel-button')));
    expect(find.text('Batalkan Tiket Antrean?'), findsOneWidget);
    await tapVisible(tester, find.text('Ya, Batalkan Antrean'));
    expect(controller.activeTicket, isNull);

    await finishTest(tester, controller);
  });

  testWidgets('Card Loket Mode, Medication Undo, Contacts CRUD, and Health Screening work',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    // Card Screen & Loket Mode + FKTP edit
    await tapVisible(tester, find.byKey(const Key('home-card-kartu')));
    await tapVisible(tester, find.byKey(const Key('card-loket-mode-button')));
    expect(find.text('Tunjukkan ke Petugas Loket'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('card-loket-close-button')));

    await tapVisible(tester, find.byKey(const Key('card-edit-toggle-button')));
    await tapVisible(tester, find.byKey(const Key('fktp-choice-fktp-puskesmas-baki')));
    await tapVisible(tester, find.byKey(const Key('card-save-edit-button')));
    expect(controller.patient.faskesPertama, 'PUSKESMAS BAKI');
    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // Return home -> Pengingat Obat & Undo
    await tapVisible(tester, find.byKey(const Key('subscreen-back-home-button')));
    await tapVisible(tester, find.byKey(const Key('home-card-obat')));

    await tapVisible(tester, find.byKey(const Key('med-toggle-med-amlodipine')));
    expect(controller.account.medications.first.sudahDiminum, isTrue);

    await tapVisible(tester, find.byKey(const Key('med-undo-button')));
    expect(controller.account.medications.first.sudahDiminum, isFalse);

    // Return home -> Telepon Keluarga -> Add Contact + Screening
    await tapVisible(tester, find.byKey(const Key('subscreen-back-home-button')));
    await tapVisible(tester, find.byKey(const Key('home-card-telepon')));

    await tapVisible(tester, find.byKey(const Key('sos-add-contact-button')));
    await tester.enterText(find.byKey(const Key('contact-name-input')), 'Pak Dokter');
    await tester.enterText(find.byKey(const Key('contact-phone-input')), '08111222333');
    await tapVisible(tester, find.byKey(const Key('contact-save-button')));
    expect(
      controller.account.emergencyContacts.any((EmergencyContact c) => c.nama == 'Pak Dokter'),
      isTrue,
    );

    // Cek Sehat Screening enforces all 4 questions before submission
    await tapVisible(tester, find.byKey(const Key('sos-tab-skrining')));
    await tapVisible(tester, find.byKey(const Key('screening-submit-button')));
    expect(find.byKey(const Key('screening-result-card')), findsNothing);
    expect(find.textContaining('Masih ada 4 pertanyaan'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('screening-q0-yes')));
    await tapVisible(tester, find.byKey(const Key('screening-q1-no')));
    await tapVisible(tester, find.byKey(const Key('screening-q2-no')));
    await tapVisible(tester, find.byKey(const Key('screening-q3-yes')));
    await tapVisible(tester, find.byKey(const Key('screening-submit-button')));
    expect(find.byKey(const Key('screening-result-card')), findsOneWidget);

    await finishTest(tester, controller);
  });

  testWidgets('Narrow 360x640 viewport has zero overflow across Besar, Ekstra, and Jumbo Anti-Glare',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller, screenSize: const Size(360, 640));

    // Verify Home, Card, Queue, Ticket, and Help/SOS on Besar, Ekstra, and Jumbo + Anti-Glare
    for (final TextScale scale in TextScale.values) {
      await controller.setTextScale(scale);
      if (scale == TextScale.jumbo) {
        await controller.updateElderToggles(warmAntiGlare: true);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      controller.openSubScreen(SubScreen.kartu);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      controller.openSubScreen(SubScreen.daftarAntrean);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      controller.openSubScreen(SubScreen.tiket, ticketTab: 1);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      controller.openSubScreen(SubScreen.panduanSos, helpTab: 0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      controller.goHome();
      await tester.pumpAndSettle();
    }

    await finishTest(tester, controller);
  });

  testWidgets('Ergonomic target sizes & PIN visibility toggle work consistently',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: false);
    await pumpJknApp(tester, controller);

    await tapVisible(tester, find.byKey(const Key('auth-tab-pin')));

    // Verify PIN keypad digit & action buttons >= 56dp standard
    final Finder keypadContainer = find.ancestor(
      of: find.text('Hapus'),
      matching: find.byType(InkWell),
    ).first;
    expect(tester.getSize(keypadContainer).height, greaterThanOrEqualTo(56));

    // Toggle PIN visibility
    await tapVisible(tester, find.text('1').first);
    expect(find.text('●'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('auth-pin-visibility-toggle')));
    expect(find.text('Sembunyikan Angka PIN'), findsOneWidget);

    // Enable Tangan Gemetar preset (66dp target height)
    await controller.applyAccessibilityPreset(AccessibilityPreset.tremor);
    await tester.pumpAndSettle();
    expect(tester.getSize(keypadContainer).height, greaterThanOrEqualTo(66));
    expect(find.byType(ElderPinPad), findsOneWidget);
    expect(find.byType(ElderCompactButton), findsWidgets);

    await finishTest(tester, controller);
  });

  testWidgets('Medication delete confirmation, Back stack vs Home, and Stop Voice work',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    // Trigger voice summary and verify inline Stop Voice control (without top voice banner)
    await tapVisible(tester, find.byKey(const Key('home-speak-summary-button')));
    expect(controller.isSpeaking, isTrue);
    expect(find.byKey(const Key('voice-stop-button')), findsNothing);
    expect(find.text('Hentikan Suara'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('home-speak-summary-button')));
    expect(controller.isSpeaking, isFalse);

    // Trigger app status banner and verify it overlays without shifting layout
    final double cardTopBeforeBanner =
        tester.getTopLeft(find.byKey(const Key('home-card-kartu'))).dy;
    await controller.setPrimaryContact('ec-pak-rt');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-overlay-banner')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('home-card-kartu'))).dy,
      equals(cardTopBeforeBanner),
    );
    await tapVisible(tester, find.text('Tutup'));
    expect(find.byKey(const Key('app-overlay-banner')), findsNothing);

    // Deep navigation: Home -> Menu Lainnya -> Kartu Digital -> Back pops to Menu Lainnya
    await tapVisible(tester, find.byKey(const Key('nav-tab-menu')));
    await tapVisible(tester, find.text('Kartu Digital JKN & Klinik Utama'));
    expect(controller.subScreen, SubScreen.kartu);

    await tapVisible(tester, find.byKey(const Key('subscreen-back-home-button')));
    expect(controller.subScreen, SubScreen.none);
    expect(controller.activeTab, TabRoute.menu);

    // Navigate again to SubScreen -> AppBar Home button jumps directly to Beranda
    await tapVisible(tester, find.text('Kartu Digital JKN & Klinik Utama'));
    await tapVisible(tester, find.byKey(const Key('appbar-home-button')));
    expect(controller.subScreen, SubScreen.none);
    expect(controller.activeTab, TabRoute.beranda);

    // Medication delete shows confirmation dialog first
    await tapVisible(tester, find.byKey(const Key('home-card-obat')));
    final int beforeCount = controller.account.medications.length;
    await tapVisible(tester, find.byKey(const Key('med-delete-med-amlodipine')));
    expect(find.text('Hapus Pengingat Obat?'), findsOneWidget);
    await tapVisible(tester, find.text('Batal, Kembali'));
    expect(controller.account.medications.length, beforeCount);

    await tapVisible(tester, find.byKey(const Key('med-delete-med-amlodipine')));
    await tapVisible(tester, find.text('Ya, Hapus Obat'));
    expect(controller.account.medications.length, beforeCount - 1);

    await finishTest(tester, controller);
  });

  testWidgets('ClinicLocationsScreen shows landmarks, accessibility tags, confirmation call, and preselected queue',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller, screenSize: const Size(360, 640));

    // Apply Jumbo + Anti-Glare on narrow viewport to verify zero overflow
    await controller.applyAccessibilityPreset(AccessibilityPreset.buram);
    await controller.updateElderToggles(warmAntiGlare: true);
    await tester.pumpAndSettle();

    // Navigate from Menu Lainnya -> Info Lokasi Klinik & RS
    await tapVisible(tester, find.byKey(const Key('nav-tab-menu')));
    await tapVisible(tester, find.text('Info Lokasi Klinik & RS'));
    expect(controller.subScreen, SubScreen.lokasiKlinik);

    final Finder listScrollable = find.descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.text('Depan Masjid Al-Falah Tangkil Baru'),
      200,
      scrollable: listScrollable,
    );
    expect(find.text('Depan Masjid Al-Falah Tangkil Baru'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Lantai 1 tanpa tangga'),
      200,
      scrollable: listScrollable,
    );
    expect(find.text('Lantai 1 tanpa tangga'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Filter to show all partner clinics
    await tapVisible(tester, find.byKey(const Key('clinic-filter-all')));
    await tester.scrollUntilVisible(
      find.text('PUSKESMAS BAKI'),
      240,
      scrollable: listScrollable,
    );
    expect(find.text('PUSKESMAS BAKI'), findsOneWidget);

    // Dialing requires confirmation dialog
    await tapVisible(tester, find.byKey(const Key('clinic-call-fktp-salman')));
    expect(find.text('Telepon DR. SALMAN AL FARIS?'), findsOneWidget);
    await tapVisible(tester, find.text('Batal, Kembali'));

    // Direct queue booking preselects hospital facility
    await tapVisible(tester, find.byKey(const Key('clinic-queue-loc-rs-oen')));
    expect(controller.subScreen, SubScreen.daftarAntrean);
    expect(controller.preselectedFacilityId, 'fac-rs-oen');

    await finishTest(tester, controller);
  });

  testWidgets(
      'Emergency Contacts enforce primary-first ordering, urgency hierarchy, manage mode, and modal validation',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    await tapVisible(tester, find.byKey(const Key('home-card-telepon')));

    // Calm emergency view: Hero primary above 119, and 119 above 165, without CRUD clutter.
    final double heroTop =
        tester.getTopLeft(find.byKey(const Key('call-contact-ec-ibu-sari'))).dy;
    final double call119Top =
        tester.getTopLeft(find.byKey(const Key('sos-call-119-button'))).dy;
    final double call165Top =
        tester.getTopLeft(find.byKey(const Key('sos-call-165-button'))).dy;
    expect(heroTop, lessThan(call119Top));
    expect(call119Top, lessThan(call165Top));
    expect(find.byKey(const Key('edit-contact-ec-ibu-sari')), findsNothing);
    expect(find.byKey(const Key('delete-contact-ec-ibu-sari')), findsNothing);

    // Enable Manage Mode -> promote secondary contact ec-pak-rt to Primary #1
    await tapVisible(tester, find.byKey(const Key('sos-toggle-manage-button')));
    expect(find.text('Mode Atur Kontak Aktif'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('set-primary-ec-pak-rt')));

    expect(controller.account.emergencyContacts.first.id, 'ec-pak-rt');
    expect(controller.account.emergencyContacts.first.utama, isTrue);
    expect(
      controller.account.emergencyContacts.where((EmergencyContact c) => c.utama).length,
      1,
    );
    expect(controller.patient.namaPendamping, contains('Bapak Hendra'));

    // Verify Bapak Hendra moved to the top Hero slot above 119
    await tester.scrollUntilVisible(
      find.byKey(const Key('call-contact-ec-pak-rt')),
      -240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const Key('call-contact-ec-pak-rt'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('sos-call-119-button'))).dy),
    );
    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // Editing ec-pak-rt normalizes 'Tetangga / Ketua RT' and allows editing safely
    await tapVisible(tester, find.byKey(const Key('edit-contact-ec-pak-rt')));
    expect(find.text('Tetangga / RT'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('contact-save-button')));
    expect(controller.account.emergencyContacts.first.hubungan, 'Tetangga / RT');

    // Opening Add modal & entering short phone displays gentle inline error instead of saving
    await tapVisible(tester, find.byKey(const Key('sos-add-contact-button')));
    await tester.enterText(find.byKey(const Key('contact-name-input')), 'Mbak Rina');
    await tester.enterText(find.byKey(const Key('contact-phone-input')), '123');
    await tapVisible(tester, find.byKey(const Key('contact-save-button')));
    expect(find.byKey(const Key('contact-form-error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('contact-phone-input')), '081399887766');
    await tapVisible(tester, find.byKey(const Key('contact-primary-choice')));
    await tapVisible(tester, find.byKey(const Key('contact-save-button')));
    expect(controller.account.emergencyContacts.first.nama, 'Mbak Rina');
    expect(controller.account.emergencyContacts.first.utama, isTrue);

    await finishTest(tester, controller);
  });

  test('MedicationAlarmService computes next daily trigger accurately', () {
    const MedicationItem morningMed = MedicationItem(
      id: 'med-1',
      namaObat: 'Amlodipine',
      dosis: '1 tablet',
      jadwal: MedicationSchedule.pagi,
      sudahDiminum: false,
    );

    final DateTime atSixAm = DateTime(2026, 12, 4, 6, 0);
    expect(
      MedicationAlarmService.computeNextTrigger(morningMed, now: atSixAm),
      DateTime(2026, 12, 4, 7, 0),
    );

    final DateTime atEightAm = DateTime(2026, 12, 4, 8, 0);
    expect(
      MedicationAlarmService.computeNextTrigger(morningMed, now: atEightAm),
      DateTime(2026, 12, 5, 7, 0),
    );

    expect(
      MedicationAlarmService.computeNextTrigger(
        morningMed.copyWith(sudahDiminum: true),
        now: atSixAm,
      ),
      DateTime(2026, 12, 5, 7, 0),
    );
  });

  testWidgets('Local medication alarm card toggles, triggers test alarm, and handles notification action',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    expect(controller.medicationAlarms.scheduledAlarms.length, 3);

    await tapVisible(tester, find.byKey(const Key('home-card-obat')));
    expect(find.byKey(const Key('med-alarm-card')), findsOneWidget);
    expect(find.text('Alarm Aktif'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('med-test-alarm-button')));
    expect(controller.medicationAlarms.testAlarmTriggerCount, 1);

    // Simulate tapping "Sudah Diminum" from lock-screen/tray notification
    controller.medicationAlarms.onMarkedTakenFromNotification?.call('med-amlodipine');
    await tester.pumpAndSettle();
    expect(controller.account.medications.first.sudahDiminum, isTrue);
    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // Turn alarm off -> clears scheduled alarms
    await tapVisible(tester, find.byKey(const Key('med-toggle-alarm-button')));
    expect(controller.prefs.medicationAlarmsEnabled, isFalse);
    expect(controller.medicationAlarms.scheduledAlarms, isEmpty);
    expect(find.text('Alarm Mati'), findsOneWidget);

    await finishTest(tester, controller);
  });

  testWidgets('JknThemeCache skips ThemeData rebuilds on banners, tabs, and TTS toggles',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    final JknThemeCache themeCache = JknThemeCache();
    await controller.initialize();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(
      MobileJknLansiaApp(controller: controller, themeCache: themeCache),
    );
    await tester.pumpAndSettle();

    expect(themeCache.themeBuildCount, 1);

    // Non-visual actions must NOT rebuild ThemeData
    await tapVisible(tester, find.byKey(const Key('home-speak-summary-button')));
    await tapVisible(tester, find.byKey(const Key('home-speak-summary-button')));
    await tapVisible(tester, find.byKey(const Key('nav-tab-menu')));
    await tapVisible(tester, find.byKey(const Key('nav-tab-profil')));
    await controller.setPrimaryContact('ec-pak-rt');
    await tester.pumpAndSettle();
    expect(themeCache.themeBuildCount, 1);

    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // Visual setting change MUST rebuild ThemeData exactly once more
    await controller.setTextScale(TextScale.ekstra);
    await tester.pumpAndSettle();
    expect(themeCache.themeBuildCount, 2);

    await finishTest(tester, controller);
  });

  test('validateFktpComplaint rejects referral-only requests and accepts real symptoms', () {
    expect(validateFktpComplaint('Minta surat rujukan').isValid, isFalse);
    expect(validateFktpComplaint('surat rujukan ke rs').isValid, isFalse);
    expect(validateFktpComplaint('Perpanjang rujukan saja').isValid, isFalse);
    expect(validateFktpComplaint('').isValid, isFalse);
    expect(validateFktpComplaint('Tremor, tangan kiri lemah').isValid, isTrue);
    expect(validateFktpComplaint('Sakit perut dan pusing sejak kemarin').isValid, isTrue);

    expect(
      getReferralHospitalsForFktp('PUSKESMAS BAKI').map((ReferralHospitalOption h) => h.nama),
      contains('RSUD IR. SOEKARNO SUKOHARJO'),
    );
    expect(
      getReferralHospitalsForFktp('DR. SALMAN AL FARIS').map((ReferralHospitalOption h) => h.nama),
      isNot(contains('RSUD IR. SOEKARNO SUKOHARJO')),
    );
  });

  testWidgets(
      'Tiered Referral E2E: FKRTL locked until FKTP referral, complaint validation, 3-month referral, FKRTL booking & Kontrol Ulang',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    // 1. Open Pilih Jenis Antrean -> FKRTL is locked without referral
    await tapVisible(tester, find.byKey(const Key('home-card-antrean')));
    expect(find.byKey(const Key('queue-type-fktp')), findsOneWidget);
    expect(find.byKey(const Key('queue-type-fkrtl')), findsOneWidget);
    expect(find.byKey(const Key('queue-type-kantor-cabang')), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('queue-type-fkrtl')));
    expect(find.byKey(const Key('referral-lock-warning')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('referral-lock-go-fktp')));

    // 2. In FKTP Smart Default 1-screen form: reject "Minta surat rujukan", then accept real complaint
    await tester.enterText(
      find.byKey(const Key('fktp-complaint-input')),
      'Minta surat rujukan saja',
    );
    await tapVisible(tester, find.byKey(const Key('fktp-save-queue-button')));
    expect(find.byKey(const Key('fktp-complaint-error')), findsOneWidget);
    expect(controller.activeTicket, isNull);

    await tester.enterText(
      find.byKey(const Key('fktp-complaint-input')),
      'Tangan kiri terasa lemah dan tremor',
    );
    await tapVisible(tester, find.byKey(const Key('fktp-save-queue-button')));
    expect(controller.activeTicket, isNotNull);
    expect(controller.activeTicket!.jenis, FacilityType.fktp);

    // Clear overlay banner if present
    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // Patient ticket screen stays passive without manual advance/call simulation buttons
    expect(find.byKey(const Key('ticket-passive-status-card')), findsOneWidget);
    expect(find.byKey(const Key('ticket-advance-status-button')), findsNothing);
    expect(find.byKey(const Key('fktp-doctor-outcome-panel')), findsNothing);

    // Simulate clinic calling the queue -> passive TicketScreen updates to Dipanggil automatically
    await controller.advanceQueueStep();
    await controller.advanceQueueStep();
    await tester.pumpAndSettle();
    expect(find.text('Giliran Anda Sekarang!'), findsOneWidget);

    // Enable offline doctor simulation mode via controller (or collapsed Profile drawer) for standalone test
    await controller.setOfflineDoctorSim(true);
    await tester.pumpAndSettle();

    // 3. Issue referral from FKTP doctor outcome (RS restricted to DR. SALMAN AL FARIS partners, 3-month validity)
    expect(find.byKey(const Key('fktp-doctor-outcome-panel')), findsOneWidget);
    expect(find.byKey(const Key('referral-rs-rs-oen-solo-baru')), findsOneWidget);
    expect(find.byKey(const Key('referral-rs-rsud-sukoharjo')), findsNothing);

    await tapVisible(tester, find.byKey(const Key('fktp-issue-referral-button')));
    expect(controller.activeTicket, isNull);
    expect(controller.activeReferral, isNotNull);
    expect(controller.activeReferral!.rumahSakitTujuan, 'RS DR. OEN SOLO BARU');
    expect(controller.activeReferral!.remainingDaysAt(DateTime.now()), greaterThanOrEqualTo(89));
    expect(find.byKey(const Key('ticket-active-referral-card')), findsOneWidget);

    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // 4. Now book FKRTL using auto-populated referral (1-screen Smart Default + detailed jam)
    await tapVisible(tester, find.byKey(const Key('ticket-book-referral-button')));
    expect(find.byKey(const Key('fkrtl-referral-auto-card')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('fkrtl-save-queue-button')));
    expect(controller.activeTicket, isNotNull);
    expect(controller.activeTicket!.jenis, FacilityType.fkrtl);

    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // 5. Post-FKRTL: schedule Kontrol Ulang and verify it automatically surfaces
    expect(find.byKey(const Key('fkrtl-doctor-outcome-panel')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('fkrtl-save-followup-button')));
    expect(controller.activeTicket, isNull);
    expect(controller.activeFollowUp, isNotNull);
    expect(find.byKey(const Key('ticket-followup-schedule-card')), findsOneWidget);

    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    // Re-book follow-up directly from auto-surfaced card -> close with "Tidak Perlu Kontrol"
    await tapVisible(tester, find.byKey(const Key('ticket-book-followup-button')));
    expect(find.byKey(const Key('fkrtl-followup-banner')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('fkrtl-save-queue-button')));
    expect(controller.activeTicket, isNotNull);
    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }

    await tapVisible(tester, find.byKey(const Key('fkrtl-outcome-done-tab')));
    await tapVisible(tester, find.byKey(const Key('fkrtl-complete-no-followup-button')));
    expect(controller.activeTicket, isNull);
    expect(controller.activeFollowUp, isNull);
    expect(controller.activeReferral, isNull);

    await finishTest(tester, controller);
  });

  testWidgets('Kantor Cabang queue booking and Profile real-time Faskes sync settings work',
      (WidgetTester tester) async {
    final JknController controller = await createTestController(authenticated: true);
    await pumpJknApp(tester, controller);

    // Book Kantor BPJS (1-screen Smart Default + detailed jam)
    await tapVisible(tester, find.byKey(const Key('home-card-antrean')));
    await tapVisible(tester, find.byKey(const Key('queue-type-kantor-cabang')));
    await tapVisible(tester, find.byKey(const Key('branch-save-queue-button')));
    expect(controller.activeTicket?.jenis, FacilityType.kantorCabang);
    if (find.byKey(const Key('app-overlay-banner')).evaluate().isNotEmpty) {
      await tapVisible(tester, find.text('Tutup'));
    }
    await controller.setOfflineDoctorSim(true);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('branch-complete-button')));
    expect(controller.activeTicket, isNull);

    // Technical sync settings in Profile are collapsed by default so elders are not overwhelmed
    await tapVisible(tester, find.byKey(const Key('nav-tab-profil')));
    expect(find.byKey(const Key('faskes-sync-url-input')), findsNothing);
    await tapVisible(tester, find.byKey(const Key('profile-demo-settings-toggle')));
    await tapVisible(tester, find.byKey(const Key('faskes-sync-url-input')));
    await tester.enterText(
      find.byKey(const Key('faskes-sync-url-input')),
      '192.168.101.9:5173/',
    );
    await tapVisible(tester, find.byKey(const Key('faskes-sync-connect-button')));
    expect(controller.prefs.syncServerUrl, 'http://192.168.101.9:5173');

    final FaskesSyncService sync = FaskesSyncService(enabledPlatformCalls: false);
    expect(sync.normalizeUrl(' 192.168.1.10:5173/ '), 'http://192.168.1.10:5173');
    final SyncSnapshot parsed = SyncSnapshot.fromJson(<String, dynamic>{
      'version': 3,
      'activeTicket': null,
      'referrals': <dynamic>[],
      'followUpSchedules': <dynamic>[],
      'visitHistory': <dynamic>[],
      'lastEventMessage': 'Rujukan diterbitkan',
    });
    expect(parsed.version, 3);
    expect(parsed.lastEventMessage, 'Rujukan diterbitkan');
    sync.dispose();

    await finishTest(tester, controller);
  });
}
