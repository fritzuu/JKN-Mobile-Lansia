import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/status_badge.dart';

/// 2-Step Queue Booking Wizard matching Web QueueWizardScreen + WizardStepOne + WideDatePicker + WizardStepTwo 1:1.
class QueueWizardScreen extends StatefulWidget {
  const QueueWizardScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<QueueWizardScreen> createState() => _QueueWizardScreenState();
}

class _QueueWizardScreenState extends State<QueueWizardScreen> {
  int _step = 1;
  bool _showFamilyPicker = false;
  bool _showWideCalendar = false;
  int _weekOffset = 0;

  late String _selectedPatientId;
  late String _selectedFacilityId;
  String _selectedDayId = '';
  String _selectedSession = '';
  String _selectedComplaint = symptomChips.first;

  @override
  void initState() {
    super.initState();
    _selectedPatientId = widget.controller.patient.id;
    final List<FacilityOption> facilities = widget.controller.availableFacilities;
    _selectedFacilityId = facilities.first.id;
    _selectedSession = facilities.first.jamBuka.first;
    _ensureValidQuickDay();
  }

  Patient get _bookingPatient {
    return widget.controller.account.familyMembers.firstWhere(
      (Patient m) => m.id == _selectedPatientId,
      orElse: () => widget.controller.patient,
    );
  }

  List<FacilityOption> get _facilities => buildFacilitiesForPatient(_bookingPatient);

  FacilityOption get _currentFacility {
    return _facilities.firstWhere(
      (FacilityOption f) => f.id == _selectedFacilityId,
      orElse: () => _facilities.first,
    );
  }

  List<DayOption> get _quickDays => buildDayOptions(_currentFacility.hariIniTutup);

  void _ensureValidQuickDay() {
    final List<DayOption> days = _quickDays;
    final DayOption firstAvail = days.firstWhere(
      (DayOption d) => d.tersedia,
      orElse: () => days.first,
    );
    if (!days.any((DayOption d) => d.id == _selectedDayId && d.tersedia)) {
      _selectedDayId = firstAvail.id;
    }
    if (!_currentFacility.jamBuka.contains(_selectedSession)) {
      _selectedSession = _currentFacility.jamBuka.first;
    }
  }

  DayOption get _resolvedSelectedDay =>
      findDayOptionById(_selectedDayId, _currentFacility.hariIniTutup);

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final List<Patient> members = widget.controller.account.familyMembers;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: <Widget>[
        // Top Step Progress Card matching Web
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: palette.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              StatusBadge(
                label: 'ANTREAN: LANGKAH $_step / 2',
                palette: palette,
                tone: StatusTone.info,
              ),
              const SizedBox(height: 8),
              Text(
                _step == 1
                    ? 'Pilih Tempat & Jadwal Berobat'
                    : 'Periksa Lagi Pilihan Anda',
                style: palette.titleStyle(20),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A56B3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: _step == 2
                            ? const Color(0xFF0A56B3)
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (_step == 1) ...<Widget>[
          // 1. Pasien yang Berobat
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border, width: palette.borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('1. Pasien yang Berobat:', style: palette.mutedStyle(14)),
                          Text(_bookingPatient.sapaan, style: palette.titleStyle(17.5)),
                        ],
                      ),
                    ),
                    if (members.length > 1)
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _showFamilyPicker = !_showFamilyPicker),
                        icon: const Icon(Icons.people_alt_rounded, size: 18),
                        label: Text(_showFamilyPicker ? 'Tutup' : 'Ganti'),
                      ),
                  ],
                ),
                if (_showFamilyPicker && members.length > 1) ...<Widget>[
                  const SizedBox(height: 10),
                  for (final Patient m in members) ...<Widget>[
                    Material(
                      color: m.id == _selectedPatientId
                          ? const Color(0xFFEFF6FF)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () => setState(() {
                          _selectedPatientId = m.id;
                          _showFamilyPicker = false;
                        }),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: m.id == _selectedPatientId
                                  ? const Color(0xFF0A56B3)
                                  : palette.border,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(m.sapaan, style: palette.titleStyle(16)),
                                    Text(
                                      'Kartu: ${m.nomorKartu}',
                                      style: palette.mutedStyle(13.5),
                                    ),
                                  ],
                                ),
                              ),
                              if (m.id == _selectedPatientId)
                                const Icon(Icons.check_circle_rounded,
                                    color: Color(0xFF0A56B3)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Mau Berobat ke Mana?
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border, width: palette.borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('2. Mau Berobat ke Mana?', style: palette.titleStyle(18)),
                const SizedBox(height: 10),
                for (final FacilityOption fac in _facilities) ...<Widget>[
                  Material(
                    key: Key('facility-option-${fac.id}'),
                    color: fac.id == _selectedFacilityId
                        ? const Color(0xFFEFF6FF)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: () => setState(() {
                        _selectedFacilityId = fac.id;
                        _ensureValidQuickDay();
                      }),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: fac.id == _selectedFacilityId
                                ? const Color(0xFF0A56B3)
                                : palette.border,
                            width: fac.id == _selectedFacilityId ? 2.4 : 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    fac.judulSederhana,
                                    style: palette.titleStyle(16.5),
                                  ),
                                ),
                                if (fac.id == _selectedFacilityId)
                                  const Icon(Icons.check_circle_rounded,
                                      color: Color(0xFF0A56B3)),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              fac.namaFasilitas,
                              style: palette.titleStyle(15.5)
                                  .copyWith(color: const Color(0xFF0A56B3)),
                            ),
                            Text(fac.namaPoli, style: palette.mutedStyle(14)),
                            if (fac.berlakuSampai != null) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                'Rujukan aktif s/d ${fac.berlakuSampai}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF03543F),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. Pilih Hari & Jam (Quick Days OR Inline WideDatePicker)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.border, width: palette.borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('3. Pilih Hari & Jam', style: palette.titleStyle(18)),
                const SizedBox(height: 12),

                if (_showWideCalendar)
                  _buildWideDatePicker(palette)
                else ...<Widget>[
                  for (final DayOption d in _quickDays)
                    if (!d.tersedia && d.alasanTutup != null) ...<Widget>[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF92400E), width: 1.8),
                        ),
                        child: Text(
                          d.alasanTutup!,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],

                  for (final DayOption day in _quickDays) ...<Widget>[
                    _DayOptionCard(
                      key: Key('date-option-${day.id}'),
                      day: day,
                      chosen: day.id == _selectedDayId,
                      subtitle: day.tanggalLengkap,
                      palette: palette,
                      onTap: day.tersedia
                          ? () => setState(() => _selectedDayId = day.id)
                          : null,
                    ),
                    const SizedBox(height: 8),
                  ],

                  if (!_quickDays.any((DayOption d) => d.id == _selectedDayId)) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A56B3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Text(
                                  'Tanggal Kontrol Dipilih:',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  _resolvedSelectedDay.tanggalLengkap,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.check_circle_rounded, color: Colors.white),
                        ],
                      ),
                    ),
                  ],

                  AccessibleButton(
                    key: const Key('open-wide-date-picker-button'),
                    label: 'Pilih Tanggal Lain (Minggu Depan)',
                    icon: Icons.calendar_month_rounded,
                    palette: palette,
                    variant: AccessibleButtonVariant.secondary,
                    onPressed: () => setState(() => _showWideCalendar = true),
                  ),
                ],
                const SizedBox(height: 16),

                Text('Pilih Jam Kedatangan:', style: palette.titleStyle(16)),
                const SizedBox(height: 8),
                for (final String slot in _currentFacility.jamBuka) ...<Widget>[
                  Material(
                    color: slot == _selectedSession
                        ? const Color(0xFF0A56B3)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => setState(() => _selectedSession = slot),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: slot == _selectedSession
                                ? const Color(0xFF08428A)
                                : palette.border,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                slot,
                                style: palette.titleStyle(15.5).copyWith(
                                      color: slot == _selectedSession
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                    ),
                              ),
                            ),
                            if (slot == _selectedSession)
                              const Icon(Icons.check_circle_rounded, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),

                Text(
                  'Keperluan / Keluhan (Ketuk 1 Pilihan):',
                  style: palette.titleStyle(16),
                ),
                const SizedBox(height: 8),
                for (final String chip in symptomChips) ...<Widget>[
                  Material(
                    color: chip == _selectedComplaint
                        ? const Color(0xFFEFF6FF)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => setState(() => _selectedComplaint = chip),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: chip == _selectedComplaint
                                ? const Color(0xFF0A56B3)
                                : palette.border,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                chip,
                                style: palette.titleStyle(15.5).copyWith(
                                      color: chip == _selectedComplaint
                                          ? const Color(0xFF0A56B3)
                                          : const Color(0xFF0F172A),
                                    ),
                              ),
                            ),
                            if (chip == _selectedComplaint)
                              const Icon(Icons.check_circle_rounded,
                                  color: Color(0xFF0A56B3)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          AccessibleButton(
            key: const Key('queue-next-step-button'),
            label: 'Lanjut Periksa Ringkasan',
            icon: Icons.arrow_forward_rounded,
            palette: palette,
            variant: AccessibleButtonVariant.primary,
            onPressed: _resolvedSelectedDay.tersedia
                ? () => setState(() => _step = 2)
                : null,
          ),
        ] else ...<Widget>[
          // Step 2: Summary + Reassurance Box matching Web WizardStepTwo
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF0F172A), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Ringkasan Rencana Berobat Anda:', style: palette.titleStyle(19)),
                const SizedBox(height: 12),
                _SummaryDetail(
                  label: 'Nama Pasien',
                  value: _bookingPatient.sapaan,
                  palette: palette,
                ),
                const Divider(color: Color(0xFFE2E8F0)),
                _SummaryDetail(
                  label: 'Tujuan Berobat',
                  value: _currentFacility.namaFasilitas,
                  subvalue: _currentFacility.namaPoli,
                  palette: palette,
                  highlightBlue: true,
                ),
                const Divider(color: Color(0xFFE2E8F0)),
                _SummaryDetail(
                  label: 'Hari & Jam',
                  value: _resolvedSelectedDay.tanggalLengkap,
                  subvalue: _selectedSession,
                  palette: palette,
                ),
                const Divider(color: Color(0xFFE2E8F0)),
                _SummaryDetail(
                  label: 'Keperluan',
                  value: _selectedComplaint,
                  palette: palette,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F4EE),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF03543F), width: 2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.verified_user_rounded, color: Color(0xFF03543F), size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tenang, mengambil antrean AMAN dan tidak membatalkan rujukan atau kartu BPJS Anda.',
                    style: palette.titleStyle(15.5).copyWith(color: const Color(0xFF03543F)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AccessibleButton(
            key: const Key('queue-confirm-submit-button'),
            label: 'YA, AMBIL TIKET ANTREAN',
            icon: Icons.check_circle_rounded,
            palette: palette,
            variant: AccessibleButtonVariant.primary,
            onPressed: () => widget.controller.bookQueue(
              facility: _currentFacility,
              day: _resolvedSelectedDay,
              sesiJam: _selectedSession,
              keluhan: _selectedComplaint,
            ),
          ),
          const SizedBox(height: 10),
          AccessibleButton(
            label: 'Kembali Ubah Pilihan',
            icon: Icons.arrow_back_rounded,
            palette: palette,
            variant: AccessibleButtonVariant.secondary,
            onPressed: () => setState(() => _step = 1),
          ),
        ],
      ],
    );
  }

  Widget _buildWideDatePicker(JknPalette palette) {
    final List<DayOption> weekDays = buildWeekDateOptions(_weekOffset);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: () => setState(() => _showWideCalendar = false),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Pilihan Cepat'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                weekLabels[_weekOffset],
                textAlign: TextAlign.right,
                style: palette.titleStyle(14.5).copyWith(color: const Color(0xFF0A56B3)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                key: const Key('date-prev-week'),
                onPressed:
                    _weekOffset > 0 ? () => setState(() => _weekOffset -= 1) : null,
                child: const Text('← Sebelumnya'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                key: const Key('date-next-week'),
                onPressed: _weekOffset < maxWeekOffset
                    ? () => setState(() => _weekOffset += 1)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  foregroundColor: const Color(0xFF0A56B3),
                ),
                child: const Text('Minggu Depan →'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final DayOption day in weekDays) ...<Widget>[
          _DayOptionCard(
            key: Key('wide-date-${day.id}'),
            day: day,
            chosen: day.id == _selectedDayId,
            subtitle: day.alasanTutup ?? 'Jadwal Praktik Buka',
            palette: palette,
            onTap: day.tersedia
                ? () {
                    setState(() {
                      _selectedDayId = day.id;
                      _showWideCalendar = false;
                    });
                  }
                : null,
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _DayOptionCard extends StatelessWidget {
  const _DayOptionCard({
    super.key,
    required this.day,
    required this.chosen,
    required this.subtitle,
    required this.palette,
    required this.onTap,
  });

  final DayOption day;
  final bool chosen;
  final String subtitle;
  final JknPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool avail = day.tersedia;
    return Material(
      color: !avail
          ? const Color(0xFFFEF2F2)
          : chosen
              ? const Color(0xFF0A56B3)
              : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: !avail
                  ? const Color(0xFFFCA5A5)
                  : chosen
                      ? const Color(0xFF08428A)
                      : palette.border,
              width: 2,
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      day.label,
                      style: palette.titleStyle(16).copyWith(
                            color: !avail
                                ? const Color(0xFF991B1B)
                                : chosen
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                          ),
                    ),
                    Text(
                      subtitle,
                      style: palette.mutedStyle(14).copyWith(
                            color: !avail
                                ? const Color(0xFFB91C1C)
                                : chosen
                                    ? Colors.white.withValues(alpha: 0.92)
                                    : const Color(0xFF334155),
                          ),
                    ),
                  ],
                ),
              ),
              if (chosen && avail)
                const Icon(Icons.check_circle_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryDetail extends StatelessWidget {
  const _SummaryDetail({
    required this.label,
    required this.value,
    this.subvalue,
    required this.palette,
    this.highlightBlue = false,
  });

  final String label;
  final String value;
  final String? subvalue;
  final JknPalette palette;
  final bool highlightBlue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: palette.mutedStyle(14)),
          const SizedBox(height: 2),
          Text(
            value,
            style: palette.titleStyle(17).copyWith(
                  color: highlightBlue ? const Color(0xFF0A56B3) : const Color(0xFF0F172A),
                ),
          ),
          if (subvalue != null) Text(subvalue!, style: palette.mutedStyle(14.5)),
        ],
      ),
    );
  }
}
