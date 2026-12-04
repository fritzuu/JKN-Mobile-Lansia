import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/elder_choice_card.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/status_badge.dart';

/// Guided 2-Step Queue Booking Wizard using standardized [ElderSectionCard],
/// [ElderChoiceCard], [ElderCompactButton], and hit-safe external spacing.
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
  bool _showComplaintPicker = false;
  int _weekOffset = 0;

  late String _selectedPatientId;
  late String _selectedFacilityId;
  String _selectedDayId = '';
  String _selectedSession = '';
  String _selectedComplaint = symptomChips.first;

  String _cachedDayStamp = '';
  bool? _cachedHariIniTutup;
  List<DayOption>? _cachedQuickDays;
  List<String>? _cachedWeekLabels;
  final Map<int, List<DayOption>> _cachedWeekDays = <int, List<DayOption>>{};

  String _todayStamp() {
    final DateTime now = DateTime.now().toLocal();
    return '${now.year}-${now.month}-${now.day}';
  }

  void _invalidateDateCachesIfNewDay() {
    final String stamp = _todayStamp();
    if (_cachedDayStamp != stamp) {
      _cachedDayStamp = stamp;
      _cachedQuickDays = null;
      _cachedWeekLabels = null;
      _cachedWeekDays.clear();
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedPatientId = widget.controller.patient.id;
    final List<FacilityOption> facilities = widget.controller.availableFacilities;
    final String? preselected = widget.controller.preselectedFacilityId;
    final FacilityOption initialFacility = preselected != null
        ? facilities.firstWhere(
            (FacilityOption f) => f.id == preselected,
            orElse: () => facilities.first,
          )
        : facilities.first;
    _selectedFacilityId = initialFacility.id;
    _selectedSession = initialFacility.jamBuka.first;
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

  List<DayOption> get _quickDays {
    _invalidateDateCachesIfNewDay();
    final bool closed = _currentFacility.hariIniTutup;
    if (_cachedQuickDays != null && _cachedHariIniTutup == closed) {
      return _cachedQuickDays!;
    }
    _cachedHariIniTutup = closed;
    return _cachedQuickDays = buildDayOptions(closed);
  }

  List<String> get _weekLabels {
    _invalidateDateCachesIfNewDay();
    return _cachedWeekLabels ??= buildWeekLabels();
  }

  List<DayOption> _weekDaysFor(int offset) {
    _invalidateDateCachesIfNewDay();
    return _cachedWeekDays.putIfAbsent(
      offset,
      () => buildWeekDateOptions(offset),
    );
  }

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

  DayOption get _resolvedSelectedDay {
    for (final DayOption d in _quickDays) {
      if (d.id == _selectedDayId) return d;
    }
    for (int week = 0; week <= maxWeekOffset; week++) {
      for (final DayOption d in _weekDaysFor(week)) {
        if (d.id == _selectedDayId) return d;
      }
    }
    return _quickDays.length > 1 ? _quickDays[1] : _quickDays.first;
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final List<Patient> members = widget.controller.account.familyMembers;
    final List<String> dynamicWeekLabels = _weekLabels;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: <Widget>[
        ElderSectionCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              StatusBadge(
                label: 'Antrean: Langkah $_step dari 2',
                palette: palette,
                tone: StatusTone.info,
              ),
              SizedBox(height: palette.itemSpacing),
              Text(
                _step == 1
                    ? 'Pilih Tempat & Jadwal Berobat'
                    : 'Periksa Kembali Pilihan Anda',
                style: palette.sectionTitleStyle,
              ),
              SizedBox(height: palette.itemSpacing + 2),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: palette.primaryBlue,
                        borderRadius: BorderRadius.circular(palette.badgeRadius),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: _step == 2 ? palette.primaryBlue : palette.surfaceSoft,
                        borderRadius: BorderRadius.circular(palette.badgeRadius),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        if (_step == 1) ...<Widget>[
          // 1. Pasien yang Berobat
          ElderSectionCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: palette.itemSpacing,
                  runSpacing: palette.itemSpacing,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('1. Pasien yang Berobat', style: palette.mutedStyle(16)),
                        const SizedBox(height: 2),
                        Text(_bookingPatient.sapaan, style: palette.cardTitleStyle),
                      ],
                    ),
                    if (members.length > 1)
                      ElderCompactButton(
                        label: _showFamilyPicker ? 'Tutup' : 'Ganti Pasien',
                        icon: Icons.people_alt_rounded,
                        palette: palette,
                        tone: ElderCompactTone.primarySoft,
                        onPressed: () =>
                            setState(() => _showFamilyPicker = !_showFamilyPicker),
                      ),
                  ],
                ),
                if (_showFamilyPicker && members.length > 1) ...<Widget>[
                  SizedBox(height: palette.itemSpacing + 2),
                  for (int i = 0; i < members.length; i++) ...<Widget>[
                    ElderChoiceCard(
                      title: members[i].sapaan,
                      subtitle: 'No. Kartu: ${members[i].nomorKartu}',
                      selected: members[i].id == _selectedPatientId,
                      palette: palette,
                      onTap: () => setState(() {
                        _selectedPatientId = members[i].id;
                        _showFamilyPicker = false;
                      }),
                    ),
                    if (i < members.length - 1) SizedBox(height: palette.itemSpacing),
                  ],
                ],
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),

          // 2. Tujuan Fasilitas
          ElderSectionCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('2. Mau Berobat ke Mana?', style: palette.cardTitleStyle),
                SizedBox(height: palette.itemSpacing + 2),
                for (int i = 0; i < _facilities.length; i++) ...<Widget>[
                  ElderChoiceCard(
                    key: Key('facility-option-${_facilities[i].id}'),
                    title: _facilities[i].judulSederhana,
                    subtitle: '${_facilities[i].namaFasilitas} • ${_facilities[i].namaPoli}',
                    badgeLabel: _facilities[i].berlakuSampai != null
                        ? 'Rujukan aktif • ${_facilities[i].berlakuSampai}'
                        : null,
                    badgeTone: StatusTone.success,
                    selected: _facilities[i].id == _selectedFacilityId,
                    palette: palette,
                    onTap: () => setState(() {
                      _selectedFacilityId = _facilities[i].id;
                      _ensureValidQuickDay();
                    }),
                  ),
                  if (i < _facilities.length - 1) SizedBox(height: palette.itemSpacing),
                ],
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),

          // 3. Hari, Jam & Keperluan
          ElderSectionCard(
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('3. Pilih Hari & Jam', style: palette.cardTitleStyle),
                SizedBox(height: palette.itemSpacing + 2),

                if (_showWideCalendar)
                  _buildWideDatePicker(palette, dynamicWeekLabels)
                else ...<Widget>[
                  for (final DayOption d in _quickDays)
                    if (!d.tersedia && d.alasanTutup != null) ...<Widget>[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.warmAntiGlare
                              ? palette.surfaceSoft
                              : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(palette.controlRadius),
                          border: Border.all(
                            color: palette.amber,
                            width: palette.borderWidth,
                          ),
                        ),
                        child: Text(
                          d.alasanTutup!,
                          style: palette.bodyStyle(16).copyWith(
                                fontWeight: FontWeight.w800,
                                color: palette.amber,
                              ),
                        ),
                      ),
                      SizedBox(height: palette.itemSpacing),
                    ],

                  for (int i = 0; i < _quickDays.length; i++) ...<Widget>[
                    _DayOptionCard(
                      key: Key('date-option-${_quickDays[i].id}'),
                      day: _quickDays[i],
                      chosen: _quickDays[i].id == _selectedDayId,
                      subtitle: _quickDays[i].tanggalLengkap,
                      palette: palette,
                      onTap: _quickDays[i].tersedia
                          ? () => setState(() => _selectedDayId = _quickDays[i].id)
                          : null,
                    ),
                    SizedBox(height: palette.itemSpacing),
                  ],

                  if (!_quickDays.any((DayOption d) => d.id == _selectedDayId)) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.primaryBlue,
                        borderRadius: BorderRadius.circular(palette.controlRadius),
                        border: Border.all(
                          color: palette.deepNavy,
                          width: palette.borderWidth,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Tanggal Kontrol Dipilih:',
                                  style: palette.bodyStyle(16).copyWith(
                                        color: const Color(0xFFF1F5F9),
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _resolvedSelectedDay.tanggalLengkap,
                                  style: palette.cardTitleStyle.copyWith(
                                        color: Colors.white,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 28),
                        ],
                      ),
                    ),
                    SizedBox(height: palette.itemSpacing),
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

                SizedBox(height: palette.sectionSpacing),
                Text('Pilih Jam Kedatangan:', style: palette.cardTitleStyle),
                SizedBox(height: palette.itemSpacing),
                for (int i = 0; i < _currentFacility.jamBuka.length; i++) ...<Widget>[
                  ElderChoiceCard(
                    title: _currentFacility.jamBuka[i],
                    selected: _currentFacility.jamBuka[i] == _selectedSession,
                    palette: palette,
                    onTap: () =>
                        setState(() => _selectedSession = _currentFacility.jamBuka[i]),
                  ),
                  if (i < _currentFacility.jamBuka.length - 1)
                    SizedBox(height: palette.itemSpacing),
                ],

                SizedBox(height: palette.sectionSpacing),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: palette.itemSpacing,
                  runSpacing: palette.itemSpacing,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Keperluan Berobat:', style: palette.mutedStyle(16)),
                        const SizedBox(height: 2),
                        Text(_selectedComplaint, style: palette.cardTitleStyle),
                      ],
                    ),
                    ElderCompactButton(
                      label: _showComplaintPicker ? 'Tutup' : 'Ubah',
                      icon: Icons.edit_rounded,
                      palette: palette,
                      tone: ElderCompactTone.primarySoft,
                      onPressed: () => setState(
                        () => _showComplaintPicker = !_showComplaintPicker,
                      ),
                    ),
                  ],
                ),
                if (_showComplaintPicker) ...<Widget>[
                  SizedBox(height: palette.itemSpacing),
                  for (int i = 0; i < symptomChips.length; i++) ...<Widget>[
                    ElderChoiceCard(
                      title: symptomChips[i],
                      selected: symptomChips[i] == _selectedComplaint,
                      palette: palette,
                      onTap: () => setState(() {
                        _selectedComplaint = symptomChips[i];
                        _showComplaintPicker = false;
                      }),
                    ),
                    if (i < symptomChips.length - 1)
                      SizedBox(height: palette.itemSpacing),
                  ],
                ],
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),

          if (!_resolvedSelectedDay.tersedia)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Pilih hari berobat yang masih buka agar dapat melanjutkan.',
                style: palette.bodyStyle(16).copyWith(color: palette.dangerRed),
              ),
            ),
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
          // Step 2: Confirmation Summary
          ElderSectionCard(
            palette: palette,
            borderColor: palette.textPrimary,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Ringkasan Rencana Berobat Anda:', style: palette.sectionTitleStyle),
                SizedBox(height: palette.itemSpacing + 2),
                _SummaryDetail(
                  label: 'Nama Pasien',
                  value: _bookingPatient.sapaan,
                  palette: palette,
                ),
                Divider(color: palette.border, thickness: 1.2),
                _SummaryDetail(
                  label: 'Tujuan Berobat',
                  value: _currentFacility.namaFasilitas,
                  subvalue: _currentFacility.namaPoli,
                  palette: palette,
                  highlightBlue: true,
                ),
                Divider(color: palette.border, thickness: 1.2),
                _SummaryDetail(
                  label: 'Hari & Jam',
                  value: _resolvedSelectedDay.tanggalLengkap,
                  subvalue: _selectedSession,
                  palette: palette,
                ),
                Divider(color: palette.border, thickness: 1.2),
                _SummaryDetail(
                  label: 'Keperluan',
                  value: _selectedComplaint,
                  palette: palette,
                ),
              ],
            ),
          ),
          SizedBox(height: palette.itemSpacing + 4),

          ElderSectionCard(
            palette: palette,
            backgroundColor: palette.warmAntiGlare
                ? palette.surfaceSoft
                : const Color(0xFFE6F4EE),
            borderColor: palette.emerald,
            borderWidth: palette.activeBorderWidth,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.verified_user_rounded, color: palette.emerald, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tenang, mengambil antrean aman dan tidak membatalkan rujukan atau kartu BPJS Anda.',
                    style: palette.bodyStyle(16).copyWith(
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
            key: const Key('queue-confirm-submit-button'),
            label: 'Ya, Ambil Tiket Antrean',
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
          SizedBox(height: palette.itemSpacing),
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

  Widget _buildWideDatePicker(JknPalette palette, List<String> dynamicWeekLabels) {
    final List<DayOption> weekDays = _weekDaysFor(_weekOffset);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: <Widget>[
            ElderCompactButton(
              label: 'Pilihan Cepat',
              icon: Icons.arrow_back_rounded,
              palette: palette,
              tone: ElderCompactTone.neutral,
              onPressed: () => setState(() => _showWideCalendar = false),
            ),
            Text(
              dynamicWeekLabels[_weekOffset],
              style: palette.bodyStyle(16).copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.primaryBlue,
                  ),
            ),
          ],
        ),
        SizedBox(height: palette.itemSpacing),
        Row(
          children: <Widget>[
            Expanded(
              child: ElderCompactButton(
                key: const Key('date-prev-week'),
                label: 'Sebelumnya',
                icon: Icons.chevron_left_rounded,
                palette: palette,
                fullWidth: true,
                tone: ElderCompactTone.neutral,
                onPressed:
                    _weekOffset > 0 ? () => setState(() => _weekOffset -= 1) : null,
              ),
            ),
            SizedBox(width: palette.itemSpacing),
            Expanded(
              child: ElderCompactButton(
                key: const Key('date-next-week'),
                label: 'Minggu Depan',
                icon: Icons.chevron_right_rounded,
                palette: palette,
                fullWidth: true,
                tone: ElderCompactTone.primarySoft,
                onPressed: _weekOffset < maxWeekOffset
                    ? () => setState(() => _weekOffset += 1)
                    : null,
              ),
            ),
          ],
        ),
        SizedBox(height: palette.itemSpacing + 2),
        for (int i = 0; i < weekDays.length; i++) ...<Widget>[
          _DayOptionCard(
            key: Key('wide-date-${weekDays[i].id}'),
            day: weekDays[i],
            chosen: weekDays[i].id == _selectedDayId,
            subtitle: weekDays[i].alasanTutup ?? 'Jadwal Praktik Buka',
            palette: palette,
            onTap: weekDays[i].tersedia
                ? () {
                    setState(() {
                      _selectedDayId = weekDays[i].id;
                      _showWideCalendar = false;
                    });
                  }
                : null,
          ),
          if (i < weekDays.length - 1) SizedBox(height: palette.itemSpacing),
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
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Material(
      color: !avail
          ? (palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFFEF2F2))
          : chosen
              ? palette.primaryBlue
              : palette.surfaceSoft,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: palette.minButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: !avail
                  ? palette.dangerRed
                  : chosen
                      ? palette.deepNavy
                      : palette.border,
              width: chosen ? palette.activeBorderWidth : palette.borderWidth,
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
                      style: palette.bodyStyle(17).copyWith(
                            fontWeight: FontWeight.w800,
                            color: !avail
                                ? palette.dangerRed
                                : chosen
                                    ? Colors.white
                                    : palette.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: palette.mutedStyle(16).copyWith(
                            color: !avail
                                ? palette.dangerRed
                                : chosen
                                    ? const Color(0xFFF1F5F9)
                                    : palette.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              if (chosen && avail)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 28),
                ),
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
          Text(label, style: palette.mutedStyle(16)),
          const SizedBox(height: 2),
          Text(
            value,
            style: palette.cardTitleStyle.copyWith(
                  color: highlightBlue ? palette.primaryBlue : palette.textPrimary,
                ),
          ),
          if (subvalue != null) Text(subvalue!, style: palette.mutedStyle(16)),
        ],
      ),
    );
  }
}
