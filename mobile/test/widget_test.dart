import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_jkn_lansia/app.dart';
import 'package:mobile_jkn_lansia/data/mock_patient_data.dart';
import 'package:mobile_jkn_lansia/models/jkn_models.dart';
import 'package:mobile_jkn_lansia/services/storage_service.dart';
import 'package:mobile_jkn_lansia/services/tactile_service.dart';
import 'package:mobile_jkn_lansia/services/voice_service.dart';
import 'package:mobile_jkn_lansia/state/jkn_controller.dart';

Future<JknController> createTestController({bool authenticated = false}) async {
  final StorageService storage = StorageService.memory();
  if (authenticated) {
    await storage.saveElderPrefs(const ElderPrefs(isAuthenticated: true));
  }
  final VoiceService voice = VoiceService(enabledPlatformCalls: false);
  final TactileService tactile = TactileService(enabledPlatformCalls: false);
  return JknController(
    storage: storage,
    voice: voice,
    tactile: tactile,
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

    // Return to Beranda & open Queue Wizard
    await tapVisible(tester, find.byKey(const Key('nav-tab-beranda')));
    await tapVisible(tester, find.byKey(const Key('home-card-antrean')));

    // Open WideDatePicker & navigate week forward
    await tapVisible(tester, find.byKey(const Key('open-wide-date-picker-button')));
    await tapVisible(tester, find.byKey(const Key('date-next-week')));
    expect(find.text('Minggu Depan (7 – 13 Des)'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('queue-next-step-button')));
    await tapVisible(tester, find.byKey(const Key('queue-confirm-submit-button')));

    expect(controller.activeTicket, isNotNull);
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
    expect(find.text('TUNJUKKAN KE PETUGAS LOKET'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('card-loket-close-button')));

    await tapVisible(tester, find.byKey(const Key('card-edit-toggle-button')));
    await tapVisible(tester, find.byKey(const Key('fktp-choice-fktp-puskesmas-baki')));
    await tapVisible(tester, find.byKey(const Key('card-save-edit-button')));
    expect(controller.patient.faskesPertama, 'PUSKESMAS BAKI');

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

    // Cek Sehat Screening
    await tapVisible(tester, find.byKey(const Key('sos-tab-skrining')));
    await tapVisible(tester, find.byKey(const Key('screening-submit-button')));
    expect(find.byKey(const Key('screening-result-card')), findsOneWidget);

    await finishTest(tester, controller);
  });
}
