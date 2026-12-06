import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/elder_nav_row.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/status_badge.dart';

/// Daily Reminders & Notifications Tab using unified tokens, [ElderSectionCard],
/// [ElderCompactButton], [ElderNavRow], and [StatusBadge].
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    final QueueTicket? ticket = controller.activeTicket;
    final ReferralRecord? activeReferral = controller.activeReferral;
    final FollowUpSchedule? activeFollowUp = controller.activeFollowUp;
    final List<MedicationItem> pendingMeds = controller.account.medications
        .where((MedicationItem m) => !m.sudahDiminum)
        .toList();
    final List<MedicationItem> dueNow = controller.dueMedicationsNow();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        ElderSectionCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: palette.iconBoxSize,
                    height: palette.iconBoxSize,
                    decoration: BoxDecoration(
                      color: palette.surfaceSoft,
                      borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                    ),
                    child: Icon(
                      Icons.notifications_active_rounded,
                      color: palette.primaryBlue,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Pengingat Hari Ini', style: palette.sectionTitleStyle),
                  ),
                ],
              ),
              if (dueNow.isNotEmpty) ...<Widget>[
                SizedBox(height: palette.itemSpacing),
                StatusBadge(
                  label: '${dueNow.length} obat masuk jadwal minum saat ini',
                  palette: palette,
                  tone: StatusTone.warning,
                  icon: Icons.alarm_on_rounded,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: palette.sectionSpacing),

        if (activeFollowUp != null) ...<Widget>[
          ElderSectionCard(
            key: const Key('notif-followup-card'),
            palette: palette,
            backgroundColor: palette.warmAntiGlare
                ? palette.surfaceSoft
                : const Color(0xFFECFDF5),
            borderColor: palette.emerald,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                StatusBadge(
                  label: 'Jadwal Kontrol Ulang Otomatis',
                  palette: palette,
                  tone: StatusTone.success,
                  icon: Icons.event_repeat_rounded,
                ),
                SizedBox(height: palette.itemSpacing),
                Text(
                  '${activeFollowUp.rumahSakitTujuan} (${activeFollowUp.poliSpesialis})',
                  style: palette.cardTitleStyle,
                ),
                const SizedBox(height: 4),
                Text(
                  'Jadwal: ${activeFollowUp.tanggalKontrolLabel} • ${activeFollowUp.jamKontrol}',
                  style: palette.bodyStyle(15).copyWith(
                        fontWeight: FontWeight.w800,
                        color: palette.emerald,
                      ),
                ),
                const SizedBox(height: 4),
                Text(activeFollowUp.catatanDokter, style: palette.mutedStyle(14)),
                SizedBox(height: palette.itemSpacing + 2),
                AccessibleButton(
                  key: const Key('notif-book-followup-button'),
                  label: 'Daftar Kontrol Ulang',
                  icon: Icons.event_available_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.emerald,
                  onPressed: () => controller.openSubScreen(
                    SubScreen.daftarAntrean,
                    queueFlow: QueueFlowType.fkrtl,
                    prefillFollowUp: true,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ] else if (activeReferral != null && ticket == null) ...<Widget>[
          ElderSectionCard(
            key: const Key('notif-referral-card'),
            palette: palette,
            borderColor: palette.primaryBlue,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                StatusBadge(
                  label: 'Rujukan Aktif Faskes 1 (Berlaku 3 Bulan)',
                  palette: palette,
                  tone: StatusTone.info,
                  icon: Icons.local_hospital_rounded,
                ),
                SizedBox(height: palette.itemSpacing),
                Text(activeReferral.rumahSakitTujuan, style: palette.cardTitleStyle),
                const SizedBox(height: 4),
                Text(
                  '${activeReferral.poliSpesialis} • Berlaku s/d ${activeReferral.tanggalKedaluwarsaLabel}',
                  style: palette.mutedStyle(15),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                AccessibleButton(
                  key: const Key('notif-book-referral-button'),
                  label: 'Ambil Antrean RS Rujukan',
                  icon: Icons.arrow_forward_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () => controller.openSubScreen(
                    SubScreen.daftarAntrean,
                    queueFlow: QueueFlowType.fkrtl,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        if (ticket != null) ...<Widget>[
          ElderSectionCard(
            palette: palette,
            backgroundColor: palette.warmAntiGlare
                ? palette.surfaceSoft
                : const Color(0xFFECFDF5),
            borderColor: palette.emerald,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    StatusBadge(
                      label: 'Antrean Aktif • ${ticket.nomorAntrean}',
                      palette: palette,
                      tone: StatusTone.success,
                      icon: Icons.confirmation_number_rounded,
                    ),
                  ],
                ),
                SizedBox(height: palette.itemSpacing),
                Text(ticket.namaFasilitas, style: palette.cardTitleStyle),
                const SizedBox(height: 4),
                Text(
                  'Jadwal ${ticket.hariLabel}, perkiraan dipanggil ${ticket.perkiraanDipanggil}.',
                  style: palette.mutedStyle(16),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                AccessibleButton(
                  label: 'Buka Tiket & Konfirmasi Hadir',
                  palette: palette,
                  variant: AccessibleButtonVariant.emerald,
                  onPressed: () =>
                      controller.openSubScreen(SubScreen.tiket, ticketTab: 0),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: palette.itemSpacing,
          spacing: palette.itemSpacing,
          children: <Widget>[
            Text('Pengingat Minum Obat', style: palette.sectionTitleStyle),
            ElderCompactButton(
              label: 'Kelola Semua',
              icon: Icons.tune_rounded,
              palette: palette,
              tone: ElderCompactTone.primarySoft,
              onPressed: () => controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
            ),
          ],
        ),
        SizedBox(height: palette.itemSpacing),
        if (pendingMeds.isEmpty)
          ElderSectionCard(
            palette: palette,
            borderColor: palette.emerald,
            child: Row(
              children: <Widget>[
                Icon(Icons.check_circle_rounded, color: palette.emerald, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Hebat! Semua obat rutin hari ini sudah diminum.',
                    style: palette.bodyStyle(16).copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.emerald,
                        ),
                  ),
                ),
              ],
            ),
          )
        else
          for (final MedicationItem med in pendingMeds) ...<Widget>[
            ElderSectionCard(
              palette: palette,
              backgroundColor: palette.warmAntiGlare
                  ? palette.surface
                  : const Color(0xFFFFFBEB),
              borderColor: palette.highContrastBorders
                  ? const Color(0xFF0F172A)
                  : palette.amber,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: palette.iconBoxSize,
                        height: palette.iconBoxSize,
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                          border: Border.all(
                            color: palette.amber,
                            width: palette.borderWidth,
                          ),
                        ),
                        child: Icon(
                          Icons.medication_rounded,
                          color: palette.amber,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            StatusBadge(
                              label:
                                  'Jadwal ${medicationScheduleLabel(med.jadwal)} • ${med.formattedAlarmTime}',
                              palette: palette,
                              tone: StatusTone.warning,
                            ),
                            const SizedBox(height: 6),
                            Text(med.namaObat, style: palette.cardTitleStyle),
                            const SizedBox(height: 2),
                            Text(med.dosis, style: palette.mutedStyle(16)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: palette.itemSpacing + 2),
                  AccessibleButton(
                    label: 'Tandai Sudah Minum',
                    icon: Icons.check_circle_outline_rounded,
                    palette: palette,
                    variant: AccessibleButtonVariant.emerald,
                    onPressed: () => controller.toggleMedication(med.id),
                  ),
                ],
              ),
            ),
            SizedBox(height: palette.itemSpacing + 2),
          ],

        SizedBox(height: palette.itemSpacing - 4),
        ElderNavRow(
          title: 'Cek Kesehatan Mandiri',
          subtitle: 'Skrining kesehatan lansia 4 pertanyaan sederhana',
          icon: Icons.monitor_heart_rounded,
          iconBg: const Color(0xFFEDE9FE),
          iconColor: const Color(0xFF6D28D9),
          palette: palette,
          onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 1),
        ),
      ],
    );
  }
}
