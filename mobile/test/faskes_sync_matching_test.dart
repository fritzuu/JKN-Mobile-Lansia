import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_jkn_lansia/data/mock_patient_data.dart';
import 'package:mobile_jkn_lansia/models/jkn_models.dart';
import 'package:mobile_jkn_lansia/screens/profile_screen.dart';
import 'package:mobile_jkn_lansia/screens/ticket_screen.dart';
import 'package:mobile_jkn_lansia/services/faskes_sync_service.dart';
import 'package:mobile_jkn_lansia/services/medication_alarm_service.dart';
import 'package:mobile_jkn_lansia/services/storage_service.dart';
import 'package:mobile_jkn_lansia/services/tactile_service.dart';
import 'package:mobile_jkn_lansia/services/voice_service.dart';
import 'package:mobile_jkn_lansia/state/jkn_controller.dart';
import 'package:mobile_jkn_lansia/theme/jkn_theme.dart';

Future<JknController> _buildSyncController() async {
  final StorageService storage = StorageService.memory();
  await storage.saveElderPrefs(const ElderPrefs(isAuthenticated: true));
  final JknController controller = JknController(
    storage: storage,
    voice: VoiceService(enabledPlatformCalls: false),
    tactile: TactileService(enabledPlatformCalls: false),
    medicationAlarms: MedicationAlarmService(enabledPlatformCalls: false),
    faskesSync: FaskesSyncService(enabledPlatformCalls: false),
  );
  await controller.initialize();
  return controller;
}

void main() {
  test('primary patient ID matches web and resolves referrals by normalized name', () async {
    expect(defaultPatientData.id, 'pasien-utama');
    final JknController controller = await _buildSyncController();
    final DateTime futureExpiry = DateTime.now().add(const Duration(days: 60));

    final SyncSnapshot snapshot = SyncSnapshot(
      version: 5,
      activeTicket: null,
      referrals: <ReferralRecord>[
        ReferralRecord(
          id: 'ref-sync-1',
          nomorRujukan: '0151R0081129K0877',
          pasienId: 'pasien-budi-santoso',
          namaPasien: 'budi santoso',
          faskesPerujuk: 'Klinik Utama Sehat Sentosa',
          hospitalId: 'rsud-dr-iskak',
          rumahSakitTujuan: 'RSUD dr. Iskak',
          alamatRs: 'Jl. Wahidin Sudiro Husodo',
          poliSpesialis: 'Poli Saraf',
          dokterSpesialis: 'dr. Hendra Wijaya, Sp.N',
          rencanaTanggalLabel: 'Selasa, 1 Des 2026',
          rencanaTanggalIso: '2026-12-01',
          rencanaJam: '09:00 WIB',
          tanggalTerbitIso: DateTime.now().toIso8601String(),
          tanggalKedaluwarsaIso: futureExpiry.toIso8601String(),
          tanggalKedaluwarsaLabel: '28 Feb 2027',
          keluhanAsal: 'Tremor tangan kiri',
          diagnosaAwal: 'Observasi tremor',
        ),
      ],
      followUpSchedules: const <FollowUpSchedule>[
        FollowUpSchedule(
          id: 'fu-sync-1',
          referralId: 'ref-sync-1',
          pasienId: 'pasien-budi-santoso',
          namaPasien: 'BUDI SANTOSO',
          rumahSakitTujuan: 'RSUD dr. Iskak',
          poliSpesialis: 'Poli Saraf',
          dokterSpesialis: 'dr. Hendra Wijaya, Sp.N',
          tanggalKontrolLabel: 'Selasa, 15 Des 2026',
          tanggalKontrolIso: '2026-12-15',
          jamKontrol: '09:30 WIB',
          catatanDokter: 'Kontrol rutin saraf',
        ),
      ],
      visitHistory: const <VisitHistoryItem>[],
    );

    controller.faskesSync.onSnapshotReceived!(snapshot);
    await Future<void>.delayed(Duration.zero);

    expect(controller.activeReferralFor('pasien-utama')?.id, 'ref-sync-1');
    expect(controller.activeFollowUpFor('pasien-utama')?.id, 'fu-sync-1');
    expect(controller.activeReferralFor('pasien-istri'), isNull);
    expect(controller.activeFollowUpFor('pasien-istri'), isNull);

    controller.dispose();
  });

  testWidgets(
      'TicketScreen hides technical USB/sync card while Profile companion drawer exposes FaskesSyncCard',
      (WidgetTester tester) async {
    final JknController controller = await _buildSyncController();
    final JknPalette palette = JknPalette.fromPrefs(controller.prefs);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TicketScreen(controller: controller, palette: palette),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ticket-empty-sync-status-card')), findsNothing);
    expect(find.byKey(const Key('ticket-empty-book-button')), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileScreen(
            controller: controller,
            palette: palette,
            onOpenRegister: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-faskes-sync-card')), findsNothing);
    final Finder demoToggle = find.byKey(const Key('profile-demo-settings-toggle'));
    await tester.scrollUntilVisible(demoToggle, 120);
    await tester.ensureVisible(demoToggle);
    await tester.pumpAndSettle();
    await tester.tap(demoToggle);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-faskes-sync-card')), findsOneWidget);

    controller.dispose();
  });
}
