import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import 'accessible_button.dart';
import 'elder_section_card.dart';
import 'queue_form_sections.dart';
import 'status_badge.dart';

/// Registration view for Faskes Rujukan Tingkat Lanjut (RS Rujukan),
/// automatically populated from Faskes 1 referral & optional follow-up schedule.
class FkrtlBookingView extends StatefulWidget {
  const FkrtlBookingView({
    super.key,
    required this.controller,
    required this.palette,
    required this.onSwitchToFktp,
  });

  final JknController controller;
  final JknPalette palette;
  final VoidCallback onSwitchToFktp;

  @override
  State<FkrtlBookingView> createState() => _FkrtlBookingViewState();
}

class _FkrtlBookingViewState extends State<FkrtlBookingView> {
  late String _selectedPatientId;
  String _selectedDayId = '';
  String _selectedSession = fktpScheduleOptions.first;

  @override
  void initState() {
    super.initState();
    _selectedPatientId = widget.controller.patient.id;
    _syncFromReferralOrFollowUp(_selectedPatientId);
  }

  void _syncFromReferralOrFollowUp(String patientId) {
    final ReferralRecord? referral = widget.controller.activeReferralFor(patientId);
    final FollowUpSchedule? followUp = widget.controller.activeFollowUpFor(patientId);

    if (followUp != null) {
      _selectedDayId = dayIdFromIsoDate(followUp.tanggalKontrolIso);
      _selectedSession = followUp.jamKontrol;
      return;
    }
    if (referral != null) {
      _selectedDayId = dayIdFromIsoDate(referral.rencanaTanggalIso);
      _selectedSession = referral.rencanaJam;
      return;
    }
    final List<DayOption> quick = buildDayOptions(false);
    _selectedDayId =
        quick.firstWhere((DayOption d) => d.tersedia, orElse: () => quick.first).id;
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
    final ReferralRecord? referral = widget.controller.activeReferralFor(p.id);
    final FollowUpSchedule? followUp = widget.controller.activeFollowUpFor(p.id);
    final List<Patient> members = widget.controller.account.familyMembers;

    if (referral == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (members.length > 1) ...<Widget>[
            QueuePatientPickerCard(
              stepTitle: 'Peserta yang Berobat (Sesuai KK)',
              members: members,
              selectedPatient: p,
              palette: palette,
              onSelectPatient: (Patient next) {
                setState(() {
                  _selectedPatientId = next.id;
                  _syncFromReferralOrFollowUp(next.id);
                });
              },
            ),
            SizedBox(height: palette.sectionSpacing),
          ],
          ElderSectionCard(
            key: const Key('fkrtl-no-referral-card'),
            palette: palette,
            backgroundColor:
                palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFFFFBEB),
            borderColor: palette.amber,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                StatusBadge(
                  label: 'Belum Ada Surat Rujukan Aktif',
                  palette: palette,
                  tone: StatusTone.warning,
                  icon: Icons.lock_outline_rounded,
                ),
                SizedBox(height: palette.itemSpacing),
                Text(
                  'Periksa di Klinik Anda Terlebih Dahulu',
                  style: palette.sectionTitleStyle,
                ),
                const SizedBox(height: 6),
                Text(
                  'Anda belum memiliki surat rujukan aktif untuk ${p.nama}. Surat rujukan rumah sakit akan muncul otomatis di sini setelah dokter klinik menerbitkan rujukan.',
                  style: palette.bodyStyle(16),
                ),
                SizedBox(height: palette.sectionSpacing),
                AccessibleButton(
                  key: const Key('fkrtl-go-fktp-button'),
                  label: 'Daftar ke Klinik Saya',
                  icon: Icons.medical_services_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: widget.onSwitchToFktp,
                ),
              ],
            ),
          ),
        ],
      );
    }

    final int remainingDays = referral.remainingDaysAt(DateTime.now());
    final List<String> sessionOptions = <String>{
      referral.rencanaJam,
      if (followUp != null) followUp.jamKontrol,
      'Pagi (08:00 - 11:00 WIB)',
      'Siang (13:00 - 15:00 WIB)',
    }.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (followUp != null) ...<Widget>[
          ElderSectionCard(
            key: const Key('fkrtl-followup-banner'),
            palette: palette,
            backgroundColor: palette.warmAntiGlare
                ? palette.surfaceSoft
                : const Color(0xFFECFDF5),
            borderColor: palette.emerald,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                StatusBadge(
                  label: 'Jadwal Kontrol Ulang Otomatis',
                  palette: palette,
                  tone: StatusTone.success,
                  icon: Icons.event_repeat_rounded,
                ),
                SizedBox(height: palette.itemSpacing),
                Text(
                  '${followUp.tanggalKontrolLabel} • ${followUp.jamKontrol}',
                  style: palette.cardTitleStyle.copyWith(color: palette.emerald),
                ),
                const SizedBox(height: 4),
                Text(
                  'Catatan dokter: ${followUp.catatanDokter}',
                  style: palette.bodyStyle(15),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        // Smart-default auto-populated referral + patient card
        ElderSectionCard(
          key: const Key('fkrtl-referral-auto-card'),
          palette: palette,
          borderColor: palette.primaryBlue,
          borderWidth: palette.activeBorderWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              StatusBadge(
                label: 'Rujukan Aktif • Berlaku 3 Bulan (Sisa $remainingDays hari)',
                palette: palette,
                tone: StatusTone.success,
                icon: Icons.verified_rounded,
              ),
              SizedBox(height: palette.itemSpacing),
              Text(referral.rumahSakitTujuan, style: palette.sectionTitleStyle),
              const SizedBox(height: 2),
              Text(
                '${referral.poliSpesialis} • ${referral.dokterSpesialis}',
                style: palette.bodyStyle(16).copyWith(
                      fontWeight: FontWeight.w800,
                      color: palette.primaryBlue,
                    ),
              ),
              SizedBox(height: palette.itemSpacing),
              QueueInfoRow(
                label: 'Pasien & No. Rujukan',
                value: '${p.nama} • ${referral.nomorRujukan}',
                palette: palette,
              ),
              QueueInfoRow(
                label: 'Surat Rujukan dari & Masa Berlaku',
                value:
                    '${referral.faskesPerujuk} • s/d ${referral.tanggalKedaluwarsaLabel}',
                palette: palette,
              ),
            ],
          ),
        ),
        if (members.length > 1) ...<Widget>[
          SizedBox(height: palette.itemSpacing),
          QueuePatientPickerCard(
            stepTitle: 'Ganti Peserta KK (Jika Diwakilkan)',
            members: members,
            selectedPatient: p,
            palette: palette,
            onSelectPatient: (Patient next) {
              setState(() {
                _selectedPatientId = next.id;
                _syncFromReferralOrFollowUp(next.id);
              });
            },
          ),
        ],
        SizedBox(height: palette.sectionSpacing),

        ElderSectionCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Tanggal & Jam Kedatangan di RS',
                  style: palette.cardTitleStyle),
              SizedBox(height: palette.itemSpacing),
              QueueDatePickerSection(
                selectedDayId: _selectedDayId,
                hariIniTutup: false,
                palette: palette,
                customDayBadgeLabel: followUp != null
                    ? 'Tanggal Kontrol Ulang Dipilih:'
                    : 'Tanggal Kunjungan RS:',
                onSelectDayId: (String nextId) =>
                    setState(() => _selectedDayId = nextId),
              ),
              SizedBox(height: palette.sectionSpacing),
              Text(
                'Jam Praktik Spesialis (Detail Waktu):',
                style: palette.cardTitleStyle,
              ),
              SizedBox(height: palette.itemSpacing),
              for (int i = 0; i < sessionOptions.length; i++) ...<Widget>[
                QueueScheduleSlotTile(
                  slotLabel: sessionOptions[i],
                  detailHint: describeScheduleSlotDetail(sessionOptions[i]),
                  selected: sessionOptions[i] == _selectedSession,
                  palette: palette,
                  onTap: () =>
                      setState(() => _selectedSession = sessionOptions[i]),
                ),
                if (i < sessionOptions.length - 1)
                  SizedBox(height: palette.itemSpacing),
              ],
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        AccessibleButton(
          key: const Key('fkrtl-save-queue-button'),
          label: 'Ambil Nomor Antrean Rumah Sakit',
          icon: Icons.check_circle_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: () {
            final DayOption day = findDayOptionById(_selectedDayId, false);
            widget.controller.bookFkrtlQueue(
              targetPatient: p,
              referral: referral,
              day: day,
              sesiJam: _selectedSession,
              followUp: followUp,
            );
          },
        ),
      ],
    );
  }
}
