import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../services/tactile_service.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import 'accessible_button.dart';
import 'elder_choice_card.dart';
import 'elder_section_card.dart';
import 'queue_form_sections.dart';

/// Single-screen Smart Default form for "Periksa ke Klinik Saya" (Faskes 1):
/// keeps navigation flat (2 total layers from Home), pre-fills active patient,
/// registered clinic, Poli Umum & doctor with an optional "Ubah" drawer,
/// while preserving detailed WIB schedule hours & anti-"surat rujukan" validation.
class FktpBookingForm extends StatefulWidget {
  const FktpBookingForm({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<FktpBookingForm> createState() => _FktpBookingFormState();
}

class _FktpBookingFormState extends State<FktpBookingForm> {
  bool _showCustomize = false;
  late String _selectedPatientId;
  String _selectedPoli = fktpPoliOptions.first;
  String _selectedDayId = '';
  String _selectedSchedule = fktpScheduleOptions.first;
  late String _selectedDoctor;
  late final TextEditingController _complaintCtrl;
  String? _complaintError;

  @override
  void initState() {
    super.initState();
    final Patient p = widget.controller.patient;
    _selectedPatientId = p.id;
    _selectedDoctor = getFktpDoctorsFor(p.faskesPertama, _selectedPoli).first;
    _complaintCtrl = TextEditingController(text: symptomChips.first);

    final List<DayOption> quick = buildDayOptions(false);
    final DayOption firstAvail = quick.firstWhere(
      (DayOption d) => d.tersedia,
      orElse: () => quick.first,
    );
    _selectedDayId = firstAvail.id;
  }

  @override
  void dispose() {
    _complaintCtrl.dispose();
    super.dispose();
  }

  Patient get _bookingPatient {
    return widget.controller.account.familyMembers.firstWhere(
      (Patient m) => m.id == _selectedPatientId,
      orElse: () => widget.controller.patient,
    );
  }

  void _syncDoctorSelection(Patient patient, String poli) {
    final List<String> doctors = getFktpDoctorsFor(patient.faskesPertama, poli);
    if (!doctors.contains(_selectedDoctor)) {
      _selectedDoctor = doctors.first;
    }
  }

  Future<void> _submitFktp() async {
    final ComplaintValidationResult check =
        validateFktpComplaint(_complaintCtrl.text);
    if (!check.isValid) {
      await widget.controller.feedback(kind: TactileFeedbackKind.warning);
      setState(() => _complaintError = check.errorMessage);
      if (widget.controller.prefs.autoVoice && check.errorMessage != null) {
        await widget.controller.speak(check.errorMessage!);
      }
      return;
    }

    final DayOption day = findDayOptionById(_selectedDayId, false);
    if (!day.tersedia) {
      setState(() {
        _complaintError = 'Pilih tanggal daftar yang sedang buka terlebih dahulu.';
      });
      return;
    }

    await widget.controller.bookFktpQueue(
      targetPatient: _bookingPatient,
      poli: _selectedPoli,
      day: day,
      sesiJam: _selectedSchedule,
      tenagaMedis: _selectedDoctor,
      keluhan: _complaintCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final Patient p = _bookingPatient;
    final List<Patient> members = widget.controller.account.familyMembers;
    final List<String> doctors = getFktpDoctorsFor(p.faskesPertama, _selectedPoli);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // 1. Smart Default Summary Card (Patient + Auto Clinic + Poli + Doctor)
        ElderSectionCard(
          key: const Key('fktp-autofill-card'),
          palette: palette,
          backgroundColor:
              palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFEFF6FF),
          borderColor: palette.primaryBlue,
          borderWidth: palette.activeBorderWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.primaryBlue, width: 1.5),
                    ),
                    child: Icon(
                      Icons.local_hospital_rounded,
                      color: palette.primaryBlue,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(p.nama, style: palette.cardTitleStyle),
                        const SizedBox(height: 2),
                        Text(
                          p.faskesPertama,
                          key: const Key('fktp-autofill-name'),
                          style: palette.bodyStyle(16).copyWith(
                                fontWeight: FontWeight.w800,
                                color: palette.primaryBlue,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$_selectedPoli • $_selectedDoctor',
                          style: palette.mutedStyle(14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElderCompactButton(
                    key: const Key('fktp-toggle-customize-button'),
                    label: _showCustomize ? 'Selesai' : 'Ubah',
                    icon: _showCustomize ? Icons.check_rounded : Icons.edit_rounded,
                    palette: palette,
                    tone: ElderCompactTone.neutral,
                    onPressed: () =>
                        setState(() => _showCustomize = !_showCustomize),
                  ),
                ],
              ),

              if (_showCustomize) ...<Widget>[
                SizedBox(height: palette.sectionSpacing),
                if (members.length > 1) ...<Widget>[
                  Text('Pilih Peserta (Kartu Keluarga):',
                      style: palette.mutedStyle(14)),
                  const SizedBox(height: 8),
                  for (int i = 0; i < members.length; i++) ...<Widget>[
                    ElderChoiceCard(
                      key: Key('kk-member-${members[i].id}'),
                      title: members[i].nama,
                      subtitle:
                          '${members[i].sapaan} • Kartu: ${members[i].nomorKartu}',
                      selected: members[i].id == p.id,
                      palette: palette,
                      onTap: () {
                        setState(() {
                          _selectedPatientId = members[i].id;
                          _syncDoctorSelection(members[i], _selectedPoli);
                        });
                      },
                    ),
                    if (i < members.length - 1)
                      SizedBox(height: palette.itemSpacing),
                  ],
                  SizedBox(height: palette.sectionSpacing),
                ],
                Text('Bagian Pemeriksaan:', style: palette.mutedStyle(14)),
                const SizedBox(height: 8),
                for (int i = 0; i < fktpPoliOptions.length; i++) ...<Widget>[
                  ElderChoiceCard(
                    key: Key('fktp-poli-$i'),
                    title: fktpPoliOptions[i],
                    selected: fktpPoliOptions[i] == _selectedPoli,
                    palette: palette,
                    onTap: () => setState(() {
                      _selectedPoli = fktpPoliOptions[i];
                      _syncDoctorSelection(p, _selectedPoli);
                    }),
                  ),
                  if (i < fktpPoliOptions.length - 1)
                    SizedBox(height: palette.itemSpacing),
                ],
                SizedBox(height: palette.sectionSpacing),
                Text('Pilih Dokter:', style: palette.mutedStyle(14)),
                const SizedBox(height: 8),
                for (int i = 0; i < doctors.length; i++) ...<Widget>[
                  ElderChoiceCard(
                    key: Key('fktp-doctor-$i'),
                    title: doctors[i],
                    subtitle: '$_selectedPoli • ${p.faskesPertama}',
                    selected: doctors[i] == _selectedDoctor,
                    palette: palette,
                    onTap: () => setState(() => _selectedDoctor = doctors[i]),
                  ),
                  if (i < doctors.length - 1) SizedBox(height: palette.itemSpacing),
                ],
              ],
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        // 2. Hari & Detail Jam Kedatangan
        ElderSectionCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Kapan Datang?', style: palette.cardTitleStyle),
              SizedBox(height: palette.itemSpacing),
              QueueDatePickerSection(
                selectedDayId: _selectedDayId,
                hariIniTutup: false,
                palette: palette,
                customDayBadgeLabel: 'Tanggal Dipilih:',
                onSelectDayId: (String nextId) =>
                    setState(() => _selectedDayId = nextId),
              ),
              SizedBox(height: palette.sectionSpacing),
              Text(
                'Jam Kedatangan (Detail Waktu):',
                style: palette.cardTitleStyle,
              ),
              SizedBox(height: palette.itemSpacing),
              for (int i = 0; i < fktpScheduleOptions.length; i++) ...<Widget>[
                QueueScheduleSlotTile(
                  key: Key('fktp-schedule-$i'),
                  slotLabel: fktpScheduleOptions[i],
                  detailHint: describeScheduleSlotDetail(fktpScheduleOptions[i]),
                  selected: fktpScheduleOptions[i] == _selectedSchedule,
                  palette: palette,
                  onTap: () =>
                      setState(() => _selectedSchedule = fktpScheduleOptions[i]),
                ),
                if (i < fktpScheduleOptions.length - 1)
                  SizedBox(height: palette.itemSpacing),
              ],
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        // 3. Keluhan Singkat + Validasi Ketat Anti-"Surat Rujukan"
        ElderSectionCard(
          palette: palette,
          borderColor:
              _complaintError != null ? palette.dangerRed : palette.border,
          borderWidth: _complaintError != null
              ? palette.activeBorderWidth
              : palette.borderWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Keluhan yang Dirasakan', style: palette.cardTitleStyle),
              const SizedBox(height: 4),
              Text(
                'Pilih atau tulis keluhan sakit Anda (bukan hanya "minta surat rujukan").',
                style: palette.mutedStyle(14),
              ),
              SizedBox(height: palette.itemSpacing),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: symptomChips.map((String chip) {
                  return ElderCompactButton(
                    label: chip,
                    palette: palette,
                    tone: _complaintCtrl.text.trim() == chip
                        ? ElderCompactTone.primarySoft
                        : ElderCompactTone.neutral,
                    onPressed: () {
                      setState(() {
                        _complaintCtrl.text = chip;
                        _complaintError = null;
                      });
                    },
                  );
                }).toList(),
              ),
              SizedBox(height: palette.itemSpacing + 2),
              TextField(
                key: const Key('fktp-complaint-input'),
                controller: _complaintCtrl,
                maxLines: 2,
                minLines: 1,
                style: palette.bodyStyle(16),
                onChanged: (String val) {
                  if (widget.controller.isSpeaking) {
                    widget.controller.stopVoice();
                  }
                  if (_complaintError != null) {
                    final ComplaintValidationResult check =
                        validateFktpComplaint(val);
                    setState(() {
                      _complaintError = check.isValid ? null : check.errorMessage;
                    });
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Keluhan Medis Pasien',
                  hintText: 'Contoh: tremor, tangan kiri lemah, sakit perut',
                ),
              ),
              if (_complaintError != null) ...<Widget>[
                SizedBox(height: palette.itemSpacing),
                Container(
                  key: const Key('fktp-complaint-error'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.warmAntiGlare
                        ? palette.surfaceSoft
                        : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(palette.controlRadius),
                    border: Border.all(
                      color: palette.dangerRed,
                      width: palette.borderWidth,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.warning_amber_rounded,
                          color: palette.dangerRed, size: 24),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _complaintError!,
                          style: palette.bodyStyle(15).copyWith(
                                color: palette.dangerRed,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        AccessibleButton(
          key: const Key('fktp-save-queue-button'),
          label: 'Simpan & Ambil Nomor Antrean',
          icon: Icons.check_circle_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: _submitFktp,
        ),
      ],
    );
  }
}
