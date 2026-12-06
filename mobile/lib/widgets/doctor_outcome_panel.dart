import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import 'accessible_button.dart';
import 'elder_choice_card.dart';
import 'elder_section_card.dart';
import 'elder_segmented_tabs.dart';
import 'queue_form_sections.dart';
import 'status_badge.dart';

/// Interactive doctor examination outcome simulator for demonstrating:
/// 1) FKTP visit completion OR issuing a 3-month referral restricted to FKTP's partner hospitals.
/// 2) FKRTL visit completion OR scheduling a follow-up visit ("Kontrol Ulang").
class DoctorOutcomePanel extends StatefulWidget {
  const DoctorOutcomePanel({
    super.key,
    required this.ticket,
    required this.controller,
    required this.palette,
  });

  final QueueTicket ticket;
  final JknController controller;
  final JknPalette palette;

  @override
  State<DoctorOutcomePanel> createState() => _DoctorOutcomePanelState();
}

class _DoctorOutcomePanelState extends State<DoctorOutcomePanel> {
  // FKTP state
  bool _needsReferral = true;
  late String _selectedHospitalId;
  late String _selectedSpecialistId;
  String _plannedDayId = '';
  late String _plannedTime;
  final TextEditingController _diagCtrl = TextEditingController();
  final TextEditingController _resepCtrl = TextEditingController();

  // FKRTL state
  bool _needsFollowUp = true;
  String _followUpDayId = '';
  String _followUpJam = 'Pagi (08:00 - 11:00 WIB)';
  final TextEditingController _followUpNoteCtrl = TextEditingController(
    text: 'Kontrol evaluasi terapi saraf & bawa hasil lab terbaru',
  );

  @override
  void initState() {
    super.initState();
    _initDefaults();
  }

  @override
  void didUpdateWidget(covariant DoctorOutcomePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ticket.kodeBooking != widget.ticket.kodeBooking) {
      _initDefaults();
    }
  }

  void _initDefaults() {
    final List<ReferralHospitalOption> hospitals =
        getReferralHospitalsForFktp(widget.ticket.namaFasilitas);
    final ReferralHospitalOption firstRs = hospitals.first;
    final SpecialistDoctorOption firstSp = firstRs.spesialis.first;
    _selectedHospitalId = firstRs.id;
    _selectedSpecialistId = firstSp.id;
    _plannedTime = firstSp.jamPraktik.first;

    final List<DayOption> quick = buildDayOptions(false);
    final DayOption nextAvail = quick.firstWhere(
      (DayOption d) => d.id == 'besok' && d.tersedia,
      orElse: () =>
          quick.firstWhere((DayOption d) => d.tersedia, orElse: () => quick.last),
    );
    _plannedDayId = nextAvail.id;

    final List<DayOption> nextWeek = buildWeekDateOptions(1);
    _followUpDayId = nextWeek
        .firstWhere((DayOption d) => d.tersedia, orElse: () => nextWeek.first)
        .id;
  }

  @override
  void dispose() {
    _diagCtrl.dispose();
    _resepCtrl.dispose();
    _followUpNoteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final QueueTicket ticket = widget.ticket;

    if (ticket.jenis == FacilityType.kantorCabang) {
      return ElderSectionCard(
        palette: palette,
        borderColor: palette.primaryBlue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            StatusBadge(
              label: 'Simulasi Layanan Kantor Cabang',
              palette: palette,
              tone: StatusTone.info,
            ),
            SizedBox(height: palette.itemSpacing),
            Text(
              'Setelah urusan administrasi di loket selesai, tekan tombol di bawah untuk menutup antrean.',
              style: palette.bodyStyle(15),
            ),
            SizedBox(height: palette.itemSpacing + 2),
            AccessibleButton(
              key: const Key('branch-complete-button'),
              label: 'Selesaikan Layanan Cabang',
              icon: Icons.check_circle_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.emerald,
              onPressed: widget.controller.completeBranchVisit,
            ),
          ],
        ),
      );
    }

    if (ticket.jenis == FacilityType.fktp) {
      return _buildFktpPanel(palette, ticket);
    }

    return _buildFkrtlPanel(palette, ticket);
  }

  Widget _buildFktpPanel(JknPalette palette, QueueTicket ticket) {
    final List<ReferralHospitalOption> partnerHospitals =
        getReferralHospitalsForFktp(ticket.namaFasilitas);
    final ReferralHospitalOption chosenHospital = partnerHospitals.firstWhere(
      (ReferralHospitalOption h) => h.id == _selectedHospitalId,
      orElse: () => partnerHospitals.first,
    );
    final SpecialistDoctorOption chosenSpec =
        chosenHospital.spesialis.firstWhere(
      (SpecialistDoctorOption s) => s.id == _selectedSpecialistId,
      orElse: () => chosenHospital.spesialis.first,
    );
    if (!chosenSpec.jamPraktik.contains(_plannedTime)) {
      _plannedTime = chosenSpec.jamPraktik.first;
    }

    final DateTime validUntil = DateTime.now().toLocal().add(
          const Duration(days: 90),
        );

    return ElderSectionCard(
      key: const Key('fktp-doctor-outcome-panel'),
      palette: palette,
      borderColor: palette.primaryBlue,
      borderWidth: palette.activeBorderWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StatusBadge(
            label: 'Simulasi Hasil Pemeriksaan Dokter Faskes 1',
            palette: palette,
            tone: StatusTone.info,
            icon: Icons.medical_information_rounded,
          ),
          SizedBox(height: palette.itemSpacing),
          Text(
            'Pilih keputusan pemeriksaan dokter untuk ${ticket.namaPasien}:',
            style: palette.bodyStyle(15),
          ),
          SizedBox(height: palette.itemSpacing),
          ElderSegmentedTabs<bool>(
            selectedValue: _needsReferral,
            palette: palette,
            onChanged: (bool val) => setState(() => _needsReferral = val),
            items: const <ElderSegmentedTabItem<bool>>[
              ElderSegmentedTabItem<bool>(
                key: Key('fktp-outcome-finish-tab'),
                value: false,
                label: 'Selesai di Faskes 1',
              ),
              ElderSegmentedTabItem<bool>(
                key: Key('fktp-outcome-referral-tab'),
                value: true,
                label: 'Butuh Rujukan RS',
              ),
            ],
          ),
          SizedBox(height: palette.sectionSpacing),

          if (!_needsReferral) ...<Widget>[
            TextField(
              key: const Key('fktp-finish-diag-input'),
              controller: _diagCtrl,
              style: palette.bodyStyle(15),
              decoration: const InputDecoration(
                labelText: 'Diagnosa / Catatan Dokter',
                hintText: 'Contoh: Kondisi stabil, keluhan ditangani rawat jalan',
              ),
            ),
            SizedBox(height: palette.itemSpacing),
            TextField(
              controller: _resepCtrl,
              style: palette.bodyStyle(15),
              decoration: const InputDecoration(
                labelText: 'Resep Obat Faskes 1 (Opsional)',
                hintText: 'Contoh: Paracetamol 500mg & Vitamin B Kompleks',
              ),
            ),
            SizedBox(height: palette.sectionSpacing),
            AccessibleButton(
              key: const Key('fktp-complete-no-referral-button'),
              label: 'Selesaikan Kunjungan Faskes 1',
              icon: Icons.check_circle_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.emerald,
              onPressed: () => widget.controller.completeFktpWithoutReferral(
                diagnosaRingkas: _diagCtrl.text,
                resepObat: _resepCtrl.text,
              ),
            ),
          ] else ...<Widget>[
            Text(
              'Rumah Sakit Tujuan (Mitra ${ticket.namaFasilitas}):',
              style: palette.cardTitleStyle,
            ),
            const SizedBox(height: 4),
            Text(
              'Daftar RS dibatasi khusus untuk faskes pengirim ini.',
              style: palette.mutedStyle(14),
            ),
            SizedBox(height: palette.itemSpacing),
            for (int i = 0; i < partnerHospitals.length; i++) ...<Widget>[
              ElderChoiceCard(
                key: Key('referral-rs-${partnerHospitals[i].id}'),
                title: partnerHospitals[i].nama,
                subtitle: partnerHospitals[i].alamat,
                selected: partnerHospitals[i].id == chosenHospital.id,
                palette: palette,
                onTap: () {
                  final ReferralHospitalOption nextRs = partnerHospitals[i];
                  setState(() {
                    _selectedHospitalId = nextRs.id;
                    _selectedSpecialistId = nextRs.spesialis.first.id;
                    _plannedTime = nextRs.spesialis.first.jamPraktik.first;
                  });
                },
              ),
              if (i < partnerHospitals.length - 1)
                SizedBox(height: palette.itemSpacing),
            ],
            SizedBox(height: palette.sectionSpacing),

            Text('Dokter Spesialis & Poli:', style: palette.cardTitleStyle),
            SizedBox(height: palette.itemSpacing),
            for (int i = 0; i < chosenHospital.spesialis.length; i++) ...<Widget>[
              ElderChoiceCard(
                key: Key('referral-sp-${chosenHospital.spesialis[i].id}'),
                title: chosenHospital.spesialis[i].dokter,
                subtitle: chosenHospital.spesialis[i].poli,
                selected: chosenHospital.spesialis[i].id == chosenSpec.id,
                palette: palette,
                onTap: () => setState(() {
                  _selectedSpecialistId = chosenHospital.spesialis[i].id;
                  _plannedTime = chosenHospital.spesialis[i].jamPraktik.first;
                }),
              ),
              if (i < chosenHospital.spesialis.length - 1)
                SizedBox(height: palette.itemSpacing),
            ],
            SizedBox(height: palette.sectionSpacing),

            Text('Rencana Tanggal & Jam Kunjungan RS:',
                style: palette.cardTitleStyle),
            SizedBox(height: palette.itemSpacing),
            QueueDatePickerSection(
              selectedDayId: _plannedDayId,
              hariIniTutup: false,
              palette: palette,
              customDayBadgeLabel: 'Rencana Tanggal RS:',
              onSelectDayId: (String nextId) =>
                  setState(() => _plannedDayId = nextId),
            ),
            SizedBox(height: palette.itemSpacing),
            for (int i = 0; i < chosenSpec.jamPraktik.length; i++) ...<Widget>[
              ElderChoiceCard(
                title: chosenSpec.jamPraktik[i],
                selected: chosenSpec.jamPraktik[i] == _plannedTime,
                palette: palette,
                onTap: () =>
                    setState(() => _plannedTime = chosenSpec.jamPraktik[i]),
              ),
              if (i < chosenSpec.jamPraktik.length - 1)
                SizedBox(height: palette.itemSpacing),
            ],
            SizedBox(height: palette.sectionSpacing),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.warmAntiGlare
                    ? palette.surfaceSoft
                    : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(palette.controlRadius),
                border: Border.all(
                  color: palette.emerald,
                  width: palette.borderWidth,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.event_available_rounded,
                      color: palette.emerald, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Masa berlaku rujukan: 3 bulan (90 hari) sampai ${formatIndonesianDateShort(validUntil)}.',
                      style: palette.bodyStyle(15).copyWith(
                            fontWeight: FontWeight.w800,
                            color: palette.emerald,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: palette.sectionSpacing),

            AccessibleButton(
              key: const Key('fktp-issue-referral-button'),
              label: 'Terbitkan Rujukan & Tutup Kunjungan',
              icon: Icons.send_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.primary,
              onPressed: () {
                final DayOption plannedDay = findDayOptionById(_plannedDayId, false);
                widget.controller.issueFktpReferralAndCloseVisit(
                  hospital: chosenHospital,
                  specialist: chosenSpec,
                  plannedDay: plannedDay,
                  plannedJam: _plannedTime,
                  diagnosaAwal: _diagCtrl.text,
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFkrtlPanel(JknPalette palette, QueueTicket ticket) {
    return ElderSectionCard(
      key: const Key('fkrtl-doctor-outcome-panel'),
      palette: palette,
      borderColor: palette.primaryBlue,
      borderWidth: palette.activeBorderWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StatusBadge(
            label: 'Status Kontrol Ulang (Pasca-Faskes Lanjutan)',
            palette: palette,
            tone: StatusTone.info,
            icon: Icons.assignment_turned_in_rounded,
          ),
          SizedBox(height: palette.itemSpacing),
          Text(
            'Pilih hasil pemeriksaan dari ${ticket.tenagaMedis.isNotEmpty ? ticket.tenagaMedis : "dokter spesialis"}:',
            style: palette.bodyStyle(15),
          ),
          SizedBox(height: palette.itemSpacing),
          ElderSegmentedTabs<bool>(
            selectedValue: _needsFollowUp,
            palette: palette,
            onChanged: (bool val) => setState(() => _needsFollowUp = val),
            items: const <ElderSegmentedTabItem<bool>>[
              ElderSegmentedTabItem<bool>(
                key: Key('fkrtl-outcome-done-tab'),
                value: false,
                label: 'Tidak Perlu Kontrol',
              ),
              ElderSegmentedTabItem<bool>(
                key: Key('fkrtl-outcome-followup-tab'),
                value: true,
                label: 'Perlu Kontrol Ulang',
              ),
            ],
          ),
          SizedBox(height: palette.sectionSpacing),

          if (!_needsFollowUp) ...<Widget>[
            Text(
              'Kunjungan dinyatakan selesai. Tidak ada tiket lanjutan atau jadwal kontrol ulang.',
              style: palette.bodyStyle(15),
            ),
            SizedBox(height: palette.sectionSpacing),
            AccessibleButton(
              key: const Key('fkrtl-complete-no-followup-button'),
              label: 'Selesaikan Kunjungan RS (Selesai)',
              icon: Icons.check_circle_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.emerald,
              onPressed: () => widget.controller.completeFkrtlWithoutFollowUp(
                diagnosaRingkas: _diagCtrl.text,
                resepObat: _resepCtrl.text,
              ),
            ),
          ] else ...<Widget>[
            Text('Tanggal Kontrol Ulang Berikutnya:',
                style: palette.cardTitleStyle),
            SizedBox(height: palette.itemSpacing),
            QueueDatePickerSection(
              selectedDayId: _followUpDayId,
              hariIniTutup: false,
              minWeekOffset: 1,
              palette: palette,
              customDayBadgeLabel: 'Tanggal Kontrol Berikutnya:',
              onSelectDayId: (String nextId) =>
                  setState(() => _followUpDayId = nextId),
            ),
            SizedBox(height: palette.itemSpacing),
            for (final String slot in <String>[
              'Pagi (08:00 - 11:00 WIB)',
              'Siang (13:00 - 15:00 WIB)',
            ]) ...<Widget>[
              ElderChoiceCard(
                title: slot,
                selected: _followUpJam == slot,
                palette: palette,
                onTap: () => setState(() => _followUpJam = slot),
              ),
              SizedBox(height: palette.itemSpacing),
            ],
            TextField(
              controller: _followUpNoteCtrl,
              style: palette.bodyStyle(15),
              decoration: const InputDecoration(
                labelText: 'Catatan Kontrol Dokter Spesialis',
              ),
            ),
            SizedBox(height: palette.sectionSpacing),
            AccessibleButton(
              key: const Key('fkrtl-save-followup-button'),
              label: 'Simpan Jadwal Kontrol Ulang',
              icon: Icons.event_repeat_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.primary,
              onPressed: () {
                final DayOption nextDay = findDayOptionById(_followUpDayId, false);
                widget.controller.scheduleFkrtlFollowUpAndClose(
                  nextControlDay: nextDay,
                  nextControlJam: _followUpJam,
                  catatanDokter: _followUpNoteCtrl.text,
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
