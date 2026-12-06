import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../theme/jkn_theme.dart';
import 'accessible_button.dart';
import 'elder_choice_card.dart';
import 'elder_section_card.dart';

/// Shared KK family member selector showing auto-linked Faskes 1 info.
class QueuePatientPickerCard extends StatefulWidget {
  const QueuePatientPickerCard({
    super.key,
    required this.stepTitle,
    required this.members,
    required this.selectedPatient,
    required this.palette,
    required this.onSelectPatient,
  });

  final String stepTitle;
  final List<Patient> members;
  final Patient selectedPatient;
  final JknPalette palette;
  final ValueChanged<Patient> onSelectPatient;

  @override
  State<QueuePatientPickerCard> createState() => _QueuePatientPickerCardState();
}

class _QueuePatientPickerCardState extends State<QueuePatientPickerCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final Patient p = widget.selectedPatient;

    return ElderSectionCard(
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
                  Text(widget.stepTitle, style: palette.mutedStyle(15)),
                  const SizedBox(height: 2),
                  Text(p.nama, style: palette.cardTitleStyle),
                  Text(
                    'No. Kartu: ${p.nomorKartu} • KK Terdaftar',
                    style: palette.mutedStyle(14),
                  ),
                ],
              ),
              if (widget.members.length > 1)
                ElderCompactButton(
                  key: const Key('queue-toggle-family-picker'),
                  label: _expanded ? 'Tutup' : 'Pilih Anggota KK',
                  icon: Icons.people_alt_rounded,
                  palette: palette,
                  tone: ElderCompactTone.primarySoft,
                  onPressed: () => setState(() => _expanded = !_expanded),
                ),
            ],
          ),
          if (_expanded && widget.members.length > 1) ...<Widget>[
            SizedBox(height: palette.itemSpacing + 2),
            for (int i = 0; i < widget.members.length; i++) ...<Widget>[
              ElderChoiceCard(
                key: Key('kk-member-${widget.members[i].id}'),
                title: widget.members[i].nama,
                subtitle:
                    '${widget.members[i].sapaan} • No. Kartu: ${widget.members[i].nomorKartu}',
                selected: widget.members[i].id == p.id,
                palette: palette,
                onTap: () {
                  widget.onSelectPatient(widget.members[i]);
                  setState(() => _expanded = false);
                },
              ),
              if (i < widget.members.length - 1)
                SizedBox(height: palette.itemSpacing),
            ],
          ],
        ],
      ),
    );
  }
}

/// Reusable visit date & wide weekly picker shared across FKTP, FKRTL, Branch,
/// and Follow-up scheduling dialogs.
class QueueDatePickerSection extends StatefulWidget {
  const QueueDatePickerSection({
    super.key,
    required this.selectedDayId,
    required this.hariIniTutup,
    required this.palette,
    required this.onSelectDayId,
    this.customDayBadgeLabel = 'Tanggal Dipilih:',
    this.minWeekOffset = 0,
  });

  final String selectedDayId;
  final bool hariIniTutup;
  final JknPalette palette;
  final ValueChanged<String> onSelectDayId;
  final String customDayBadgeLabel;
  final int minWeekOffset;

  @override
  State<QueueDatePickerSection> createState() => _QueueDatePickerSectionState();
}

class _QueueDatePickerSectionState extends State<QueueDatePickerSection> {
  bool _showWideCalendar = false;
  late int _weekOffset;

  @override
  void initState() {
    super.initState();
    _weekOffset = widget.minWeekOffset.clamp(0, maxWeekOffset);
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final List<DayOption> quickDays = buildDayOptions(widget.hariIniTutup);
    final List<String> labels = buildWeekLabels();
    final DayOption resolved =
        findDayOptionById(widget.selectedDayId, widget.hariIniTutup);

    if (_showWideCalendar) {
      final List<DayOption> weekDays = buildWeekDateOptions(_weekOffset);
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
                labels[_weekOffset],
                style: palette.bodyStyle(15).copyWith(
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
                  onPressed: _weekOffset > 0
                      ? () => setState(() => _weekOffset -= 1)
                      : null,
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
            QueueDayOptionCard(
              key: Key('wide-date-${weekDays[i].id}'),
              day: weekDays[i],
              chosen: weekDays[i].id == widget.selectedDayId,
              subtitle: weekDays[i].alasanTutup ?? 'Jadwal Praktik Buka',
              palette: palette,
              onTap: weekDays[i].tersedia
                  ? () {
                      widget.onSelectDayId(weekDays[i].id);
                      setState(() => _showWideCalendar = false);
                    }
                  : null,
            ),
            if (i < weekDays.length - 1) SizedBox(height: palette.itemSpacing),
          ],
        ],
      );
    }

    final bool inQuick =
        quickDays.any((DayOption d) => d.id == widget.selectedDayId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (palette.isJumbo || quickDays.length != 2)
          for (int i = 0; i < quickDays.length; i++) ...<Widget>[
            QueueDayOptionCard(
              key: Key('date-option-${quickDays[i].id}'),
              day: quickDays[i],
              chosen: quickDays[i].id == widget.selectedDayId,
              subtitle: quickDays[i].alasanTutup ?? quickDays[i].tanggalLengkap,
              palette: palette,
              onTap: quickDays[i].tersedia
                  ? () => widget.onSelectDayId(quickDays[i].id)
                  : null,
            ),
            SizedBox(height: palette.itemSpacing),
          ]
        else
          Padding(
            padding: EdgeInsets.only(bottom: palette.itemSpacing),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int i = 0; i < quickDays.length; i++) ...<Widget>[
                  Expanded(
                    child: QueueDayOptionCard(
                      key: Key('date-option-${quickDays[i].id}'),
                      day: quickDays[i],
                      chosen: quickDays[i].id == widget.selectedDayId,
                      subtitle:
                          quickDays[i].alasanTutup ?? quickDays[i].tanggalLengkap,
                      palette: palette,
                      compact: true,
                      onTap: quickDays[i].tersedia
                          ? () => widget.onSelectDayId(quickDays[i].id)
                          : null,
                    ),
                  ),
                  if (i == 0) SizedBox(width: palette.itemSpacing),
                ],
              ],
            ),
          ),
        if (!inQuick) ...<Widget>[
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
                        widget.customDayBadgeLabel,
                        style: palette.bodyStyle(15).copyWith(
                              color: const Color(0xFFF1F5F9),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        resolved.tanggalLengkap,
                        style: palette.cardTitleStyle
                            .copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 28),
              ],
            ),
          ),
          SizedBox(height: palette.itemSpacing),
        ],
        AccessibleButton(
          key: const Key('open-wide-date-picker-button'),
          label: 'Pilih Tanggal Lain (Kalender Mingguan)',
          icon: Icons.calendar_month_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: () => setState(() => _showWideCalendar = true),
        ),
      ],
    );
  }
}

class QueueDayOptionCard extends StatelessWidget {
  const QueueDayOptionCard({
    super.key,
    required this.day,
    required this.chosen,
    required this.subtitle,
    required this.palette,
    required this.onTap,
    this.compact = false,
  });

  final DayOption day;
  final bool chosen;
  final String subtitle;
  final JknPalette palette;
  final VoidCallback? onTap;
  final bool compact;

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
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 12 : 14,
          ),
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
                      style: palette.bodyStyle(16).copyWith(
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
                      style: palette.mutedStyle(14).copyWith(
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
                  child: Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 28),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class QueueInfoRow extends StatelessWidget {
  const QueueInfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
    this.highlight = false,
  });

  final String label;
  final String value;
  final JknPalette palette;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: palette.mutedStyle(14)),
          const SizedBox(height: 2),
          Text(
            value,
            style: palette.bodyStyle(16).copyWith(
                  fontWeight: FontWeight.w800,
                  color: highlight ? palette.primaryBlue : palette.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}

/// Detailed schedule slot tile showing morning/afternoon icon, exact WIB hours,
/// and registration/service window guidance for older adults.
class QueueScheduleSlotTile extends StatelessWidget {
  const QueueScheduleSlotTile({
    super.key,
    required this.slotLabel,
    required this.detailHint,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String slotLabel;
  final String detailHint;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isMorning = !slotLabel.toLowerCase().contains('siang') &&
        !slotLabel.toLowerCase().contains('sore');
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Material(
      color: selected ? palette.primaryBlue : palette.surfaceSoft,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: palette.minButtonHeight + 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? palette.deepNavy : palette.border,
              width: selected ? palette.activeBorderWidth : palette.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.18)
                      : palette.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isMorning
                      ? Icons.wb_sunny_rounded
                      : Icons.wb_twilight_rounded,
                  color: selected
                      ? Colors.white
                      : (isMorning ? palette.amber : palette.primaryBlue),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      slotLabel,
                      style: palette.tabularNumberStyle(
                        baseSize: 16,
                        weight: FontWeight.w800,
                        color: selected ? Colors.white : palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detailHint,
                      style: palette.mutedStyle(13).copyWith(
                            color: selected
                                ? const Color(0xFFF1F5F9)
                                : palette.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 26),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Builds concise Indonesian clock/loket guidance matching a schedule label.
String describeScheduleSlotDetail(String slotLabel) {
  final String lower = slotLabel.toLowerCase();
  if (lower.contains('siang') || lower.contains('13:00') || lower.contains('13:30')) {
    return 'Loket pendaftaran siang dibuka mulai 12:30 WIB • Datang 20 menit lebih awal';
  }
  if (lower.contains('sore') || lower.contains('16:00')) {
    return 'Loket sore dibuka mulai 15:30 WIB • Datang 20 menit lebih awal';
  }
  return 'Loket pagi dibuka mulai 07:30 WIB • Datang 20 menit lebih awal';
}
