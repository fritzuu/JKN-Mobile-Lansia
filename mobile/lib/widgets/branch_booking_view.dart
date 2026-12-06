import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import 'accessible_button.dart';
import 'elder_choice_card.dart';
import 'elder_section_card.dart';
import 'queue_form_sections.dart';

/// Single-screen Smart Default form for BPJS Kantor Cabang administrative queues.
class BranchBookingView extends StatefulWidget {
  const BranchBookingView({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<BranchBookingView> createState() => _BranchBookingViewState();
}

class _BranchBookingViewState extends State<BranchBookingView> {
  bool _showCustomize = false;
  late String _selectedPatientId;
  String _selectedOfficeId = branchOfficeChoices.first.id;
  late String _selectedService;
  String _selectedDayId = '';
  late String _selectedSession;

  @override
  void initState() {
    super.initState();
    _selectedPatientId = widget.controller.patient.id;
    final BranchOfficeOption office = branchOfficeChoices.first;
    _selectedService = office.layanan.first;
    _selectedSession = office.jamBuka.first;
    final List<DayOption> quick = buildDayOptions(false);
    _selectedDayId =
        quick.firstWhere((DayOption d) => d.tersedia, orElse: () => quick.first).id;
  }

  BranchOfficeOption get _office {
    return branchOfficeChoices.firstWhere(
      (BranchOfficeOption o) => o.id == _selectedOfficeId,
      orElse: () => branchOfficeChoices.first,
    );
  }

  Patient get _bookingPatient {
    return widget.controller.account.familyMembers.firstWhere(
      (Patient m) => m.id == _selectedPatientId,
      orElse: () => widget.controller.patient,
    );
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final Patient p = _bookingPatient;
    final BranchOfficeOption office = _office;
    final List<Patient> members = widget.controller.account.familyMembers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ElderSectionCard(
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
                      Icons.apartment_rounded,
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
                          office.nama,
                          style: palette.bodyStyle(16).copyWith(
                                fontWeight: FontWeight.w800,
                                color: palette.primaryBlue,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(_selectedService, style: palette.mutedStyle(14)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElderCompactButton(
                    key: const Key('branch-toggle-customize-button'),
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
                      onTap: () =>
                          setState(() => _selectedPatientId = members[i].id),
                    ),
                    if (i < members.length - 1)
                      SizedBox(height: palette.itemSpacing),
                  ],
                  SizedBox(height: palette.sectionSpacing),
                ],
                Text('Pilih Kantor BPJS:', style: palette.mutedStyle(14)),
                const SizedBox(height: 8),
                for (int i = 0; i < branchOfficeChoices.length; i++) ...<Widget>[
                  ElderChoiceCard(
                    title: branchOfficeChoices[i].nama,
                    subtitle: branchOfficeChoices[i].alamat,
                    selected: branchOfficeChoices[i].id == _selectedOfficeId,
                    palette: palette,
                    onTap: () {
                      final BranchOfficeOption next = branchOfficeChoices[i];
                      setState(() {
                        _selectedOfficeId = next.id;
                        if (!next.layanan.contains(_selectedService)) {
                          _selectedService = next.layanan.first;
                        }
                        if (!next.jamBuka.contains(_selectedSession)) {
                          _selectedSession = next.jamBuka.first;
                        }
                      });
                    },
                  ),
                  if (i < branchOfficeChoices.length - 1)
                    SizedBox(height: palette.itemSpacing),
                ],
                SizedBox(height: palette.sectionSpacing),
                Text('Keperluan Administrasi:', style: palette.mutedStyle(14)),
                const SizedBox(height: 8),
                for (int i = 0; i < office.layanan.length; i++) ...<Widget>[
                  ElderChoiceCard(
                    title: office.layanan[i],
                    selected: office.layanan[i] == _selectedService,
                    palette: palette,
                    onTap: () =>
                        setState(() => _selectedService = office.layanan[i]),
                  ),
                  if (i < office.layanan.length - 1)
                    SizedBox(height: palette.itemSpacing),
                ],
              ],
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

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
                onSelectDayId: (String nextId) =>
                    setState(() => _selectedDayId = nextId),
              ),
              SizedBox(height: palette.sectionSpacing),
              Text(
                'Jam Layanan Kantor (Detail Waktu):',
                style: palette.cardTitleStyle,
              ),
              SizedBox(height: palette.itemSpacing),
              for (int i = 0; i < office.jamBuka.length; i++) ...<Widget>[
                QueueScheduleSlotTile(
                  slotLabel: office.jamBuka[i],
                  detailHint: describeScheduleSlotDetail(office.jamBuka[i]),
                  selected: office.jamBuka[i] == _selectedSession,
                  palette: palette,
                  onTap: () =>
                      setState(() => _selectedSession = office.jamBuka[i]),
                ),
                if (i < office.jamBuka.length - 1)
                  SizedBox(height: palette.itemSpacing),
              ],
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        AccessibleButton(
          key: const Key('branch-save-queue-button'),
          label: 'Ambil Nomor Antrean Kantor BPJS',
          icon: Icons.check_circle_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: () {
            final DayOption day = findDayOptionById(_selectedDayId, false);
            widget.controller.bookBranchQueue(
              targetPatient: p,
              office: office,
              layanan: _selectedService,
              day: day,
              sesiJam: _selectedSession,
            );
          },
        ),
      ],
    );
  }
}
