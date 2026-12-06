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
import 'package:mobile_jkn_lansia/services/voice_text_normalizer.dart';
import 'package:mobile_jkn_lansia/state/jkn_controller.dart';

Future<JknController> _createAuthenticatedController({
  bool autoVoice = false,
  bool tactileFeedback = true,
}) async {
  final StorageService storage = StorageService.memory();
  await storage.saveElderPrefs(
    ElderPrefs(
      isAuthenticated: true,
      autoVoice: autoVoice,
      tactileFeedback: tactileFeedback,
    ),
  );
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
  test('normalizeSpeechText keeps acronyms natural and formats queue codes, clocks, and medical terms', () {
    expect(
      normalizeSpeechText('Antrean P-009 pukul 08:00 - 11:30 WIB di FKTP dr. Salman Sp.PD'),
      'Antrean P, 9 pukul 8 sampai 11 lewat 30 di Klinik dokter Salman spesialis penyakit dalam',
    );
    expect(
      normalizeSpeechText('Rujukan A-014 ke FKRTL RSUD lewat BPJS JKN'),
      'Rujukan A, 14 ke Rumah Sakit Rumah Sakit Umum Daerah lewat BPJS JKN',
    );
  });

  testWidgets(
      'Unified header Dengarkan anchor toggles cleanly without duplicate subscreen strip and auto-stops on navigation',
      (WidgetTester tester) async {
    final JknController controller = await _createAuthenticatedController();
    await tester.pumpWidget(MobileJknLansiaApp(controller: controller));
    await tester.pumpAndSettle();

    // Open QueueTypeSheet -> select Periksa ke Klinik Saya -> lands on QueueWizardScreen.
    await tester.tap(find.byKey(const Key('home-card-antrean')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('queue-type-fktp')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscreen-voice-button')), findsOneWidget);
    expect(controller.isSpeaking, isFalse);

    await tester.tap(find.byKey(const Key('subscreen-voice-button')));
    await tester.pump();
    expect(controller.isSpeaking, isTrue);
    expect(find.byKey(const Key('app-now-speaking-bar')), findsNothing);
    expect(find.text('Hentikan'), findsOneWidget);
    expect(controller.voice.lastSpokenText, contains('Daftar ke Klinik'));

    // Tapping Hentikan stops immediately, and rapid second start within 250ms is debounced.
    await tester.tap(find.byKey(const Key('subscreen-voice-button')));
    await tester.pump();
    expect(controller.isSpeaking, isFalse);

    await tester.tap(find.byKey(const Key('subscreen-voice-button')));
    await tester.pump();
    expect(controller.isSpeaking, isFalse);

    // Navigate to another screen resets debounce cleanly, and navigation stops speech.
    await tester.tap(find.byKey(const Key('queue-change-type-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('subscreen-voice-button')));
    await tester.pump();
    expect(controller.isSpeaking, isTrue);

    await tester.tap(find.byKey(const Key('appbar-home-button')));
    await tester.pumpAndSettle();
    expect(controller.isSpeaking, isFalse);
    expect(find.byKey(const Key('app-now-speaking-bar')), findsNothing);

    // Home Dengarkan toggles directly in header pill without duplicate floating bar.
    await tester.tap(find.byKey(const Key('home-speak-summary-button')));
    await tester.pump();
    expect(controller.isSpeaking, isTrue);
    expect(find.byKey(const Key('app-now-speaking-bar')), findsNothing);
    expect(find.text('Hentikan Suara'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-speak-summary-button')));
    await tester.pump();
    expect(controller.isSpeaking, isFalse);

    controller.dispose();
  });

  testWidgets(
      'Profile Bacakan Layar Otomatis toggle speaks confirmation and controls auto-narration while keeping Dengarkan always visible',
      (WidgetTester tester) async {
    final JknController controller = await _createAuthenticatedController(
      autoVoice: false,
      tactileFeedback: true,
    );
    await tester.pumpWidget(MobileJknLansiaApp(controller: controller));
    await tester.pumpAndSettle();

    // Dengarkan button is ALWAYS visible even when autoVoice is OFF, and works on demand.
    expect(find.byKey(const Key('home-speak-summary-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-speak-summary-button')));
    await tester.pump();
    expect(controller.isSpeaking, isTrue);
    await tester.tap(find.byKey(const Key('home-speak-summary-button')));
    await tester.pump();

    // Navigate to Profile: navigation does NOT auto-speak while autoVoice is OFF.
    controller.voice.lastSpokenText = null;
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(controller.voice.lastSpokenText, isNull);
    expect(find.byKey(const Key('subscreen-voice-button')), findsOneWidget);

    // Toggle "Bacakan Layar Otomatis" ON -> immediately speaks confirmation & auto-speaks on navigation.
    final Finder profileToggle = find.byKey(const Key('profile-auto-voice-toggle'));
    await tester.scrollUntilVisible(profileToggle, 200);
    await tester.tap(profileToggle);
    await tester.pumpAndSettle();

    expect(controller.prefs.autoVoice, isTrue);
    expect(controller.voice.lastSpokenText, contains('otomatis diaktifkan'));

    // Switching back to Beranda auto-speaks when autoVoice is ON, and Dengarkan stays visible when turned OFF.
    await tester.tap(profileToggle);
    await tester.pumpAndSettle();
    expect(controller.prefs.autoVoice, isFalse);
    expect(controller.isSpeaking, isFalse);
    expect(find.byKey(const Key('subscreen-voice-button')), findsOneWidget);

    controller.dismissBanner();
    await tester.pump();
    await tester.tap(find.byKey(const Key('appbar-home-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-speak-summary-button')), findsOneWidget);

    controller.dispose();
  });

  test(
      'Remote doctor call plays queueCall chime AND speaks call announcement even when autoVoice is false (Opsi 1 Safety Override)',
      () async {
    final JknController controller = await _createAuthenticatedController(
      autoVoice: false,
      tactileFeedback: true,
    );
    final DayOption day = findDayOptionById('besok', false);
    final QueueTicket ticket = await controller.bookFktpQueue(
      targetPatient: controller.patient,
      poli: 'Poli Umum',
      day: day,
      sesiJam: 'Pagi (08:00 - 11:30 WIB)',
      tenagaMedis: 'dr. Salman Al Faris',
      keluhan: 'Pusing dan lemas sejak kemarin pagi',
    );

    final QueueTicket calledTicket = ticket.copyWith(
      statusTahap: QueueStatusStep.dipanggil,
      sisaAntrean: 0,
    );

    controller.faskesSync.onSnapshotReceived!(
      SyncSnapshot(
        version: 2,
        activeTicket: calledTicket,
        referrals: const <ReferralRecord>[],
        followUpSchedules: const <FollowUpSchedule>[],
        visitHistory: const <VisitHistoryItem>[],
        lastEventMessage: 'Dokter memanggil nomor antrean ${ticket.nomorAntrean}',
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(controller.tactile.lastKind, TactileFeedbackKind.queueCall);
    expect(controller.voice.lastSpokenText, contains('Giliran Anda sekarang!'));
    expect(controller.voice.lastSpokenText, contains('P, 9'));

    controller.dispose();
  });

  test(
      'Remote doctor call keeps speaking call announcement when autoVoice is true',
      () async {
    final JknController controller = await _createAuthenticatedController(
      autoVoice: true,
      tactileFeedback: true,
    );
    final DayOption day = findDayOptionById('besok', false);
    final QueueTicket ticket = await controller.bookFktpQueue(
      targetPatient: controller.patient,
      poli: 'Poli Umum',
      day: day,
      sesiJam: 'Pagi (08:00 - 11:30 WIB)',
      tenagaMedis: 'dr. Salman Al Faris',
      keluhan: 'Pusing dan lemas sejak kemarin pagi',
    );

    final QueueTicket calledTicket = ticket.copyWith(
      statusTahap: QueueStatusStep.dipanggil,
      sisaAntrean: 0,
    );

    controller.faskesSync.onSnapshotReceived!(
      SyncSnapshot(
        version: 2,
        activeTicket: calledTicket,
        referrals: const <ReferralRecord>[],
        followUpSchedules: const <FollowUpSchedule>[],
        visitHistory: const <VisitHistoryItem>[],
        lastEventMessage: 'Dokter memanggil nomor antrean ${ticket.nomorAntrean}',
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(controller.tactile.lastKind, TactileFeedbackKind.queueCall);
    expect(controller.voice.lastSpokenText, contains('Giliran Anda sekarang!'));
    expect(controller.voice.lastSpokenText, contains('P, 9'));

    controller.dispose();
  });

  test('HapticStrength couples with tremor preset, triggers instant preview, and keeps queueCall chime when mati', () async {
    final JknController controller = await _createAuthenticatedController();
    expect(controller.prefs.hapticStrength, HapticStrength.lembut);

    // Tangan Gemetar preset upgrades hapticStrength to Kuat automatically.
    await controller.applyAccessibilityPreset(AccessibilityPreset.tremor);
    expect(controller.prefs.hapticStrength, HapticStrength.kuat);
    expect(controller.tactile.lastStrength, HapticStrength.kuat);

    // Selecting Lembut -> instant confirm preview at Lembut.
    await controller.setHapticStrength(HapticStrength.lembut);
    expect(controller.prefs.hapticStrength, HapticStrength.lembut);
    expect(controller.prefs.tactileFeedback, isTrue);
    expect(controller.tactile.lastKind, TactileFeedbackKind.confirm);
    expect(controller.tactile.lastStrength, HapticStrength.lembut);

    // Selecting Mati -> disables taps, but queueCall chime STILL fires on remote call.
    await controller.setHapticStrength(HapticStrength.mati);
    expect(controller.prefs.tactileFeedback, isFalse);
    final int beforeTapCount = controller.tactile.feedbackCount;
    await controller.feedback(kind: TactileFeedbackKind.tap);
    expect(controller.tactile.feedbackCount, beforeTapCount);

    final DayOption day = findDayOptionById('besok', false);
    final QueueTicket ticket = await controller.bookFktpQueue(
      targetPatient: controller.patient,
      poli: 'Poli Umum',
      day: day,
      sesiJam: 'Pagi (08:00 - 11:30 WIB)',
      tenagaMedis: 'dr. Salman Al Faris',
      keluhan: 'Pusing dan tremor sejak pagi',
    );
    controller.faskesSync.onSnapshotReceived!(
      SyncSnapshot(
        version: 4,
        activeTicket: ticket.copyWith(statusTahap: QueueStatusStep.dipanggil, sisaAntrean: 0),
        referrals: const <ReferralRecord>[],
        followUpSchedules: const <FollowUpSchedule>[],
        visitHistory: const <VisitHistoryItem>[],
        lastEventMessage: 'Dokter memanggil ${ticket.nomorAntrean}',
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(controller.tactile.lastKind, TactileFeedbackKind.queueCall);

    // Backward-compatible ElderPrefs.fromJson migration without hapticStrength key.
    final ElderPrefs migrated = ElderPrefs.fromJson(<String, dynamic>{
      'textScale': 'besar',
      'tactileFeedback': false,
      'autoVoice': false,
      'isAuthenticated': true,
    });
    expect(migrated.hapticStrength, HapticStrength.mati);

    controller.dispose();
  });
}
