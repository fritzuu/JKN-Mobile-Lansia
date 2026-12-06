import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../services/tactile_service.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import 'elder_section_card.dart';
import 'status_badge.dart';

/// Shared 3-choice queue type selector ("Pilih Jenis Antrean") using plain
/// everyday Indonesian per IMK research while preserving tiered referral logic.
class QueueTypeSelectorContent extends StatefulWidget {
  const QueueTypeSelectorContent({
    super.key,
    required this.controller,
    required this.palette,
    required this.onSelectFlow,
  });

  final JknController controller;
  final JknPalette palette;
  final ValueChanged<QueueFlowType> onSelectFlow;

  @override
  State<QueueTypeSelectorContent> createState() =>
      _QueueTypeSelectorContentState();
}

class _QueueTypeSelectorContentState extends State<QueueTypeSelectorContent> {
  bool _showReferralLockAlert = false;

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final ReferralRecord? activeRef = widget.controller.activeReferral;
    final FollowUpSchedule? activeFollowUp = widget.controller.activeFollowUp;
    final bool hasActiveReferral = activeRef != null;
    final int remainingDays =
        activeRef?.remainingDaysAt(DateTime.now()) ?? 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Mau Urus Antrean Ke Mana?',
          textAlign: TextAlign.center,
          style: palette.sectionTitleStyle.copyWith(color: palette.primaryBlue),
        ),
        const SizedBox(height: 6),
        Text(
          'Pilih salah satu tujuan layanan di bawah ini:',
          textAlign: TextAlign.center,
          style: palette.mutedStyle(15),
        ),
        SizedBox(height: palette.sectionSpacing),

        // 1. Klinik / Dokter Saya (Faskes 1)
        _QueueTypeOptionTile(
          tileKey: const Key('queue-type-fktp'),
          title: 'Periksa ke Klinik Saya',
          subtitle: '${widget.controller.patient.faskesPertama} • Dokter umum & gigi',
          icon: Icons.medical_services_rounded,
          iconColor: palette.primaryBlue,
          iconBg: palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFE0F2FE),
          palette: palette,
          onTap: () => widget.onSelectFlow(QueueFlowType.fktp),
        ),
        SizedBox(height: palette.itemSpacing + 2),

        // 2. Rumah Sakit Rujukan (Referral-gated)
        _QueueTypeOptionTile(
          tileKey: const Key('queue-type-fkrtl'),
          title: 'Lanjut ke Rumah Sakit',
          subtitle: hasActiveReferral
              ? (activeFollowUp != null
                  ? 'Kontrol Ulang: ${activeFollowUp.tanggalKontrolLabel} • ${activeRef.rumahSakitTujuan}'
                  : '${activeRef.rumahSakitTujuan} • ${activeRef.poliSpesialis}')
              : 'Khusus pasien yang sudah punya surat rujukan dari Klinik',
          badgeLabel: hasActiveReferral
              ? 'Rujukan Aktif • Sisa $remainingDays hari'
              : 'Perlu Rujukan Klinik',
          badgeTone: hasActiveReferral ? StatusTone.success : StatusTone.warning,
          locked: !hasActiveReferral,
          icon: Icons.local_hospital_rounded,
          iconColor: hasActiveReferral ? palette.emerald : palette.amber,
          iconBg: palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFECFDF5),
          palette: palette,
          onTap: () {
            if (!hasActiveReferral) {
              widget.controller.feedback(kind: TactileFeedbackKind.warning);
              setState(() => _showReferralLockAlert = true);
              if (widget.controller.prefs.autoVoice) {
                widget.controller.speak(
                  'Belum bisa memilih Rumah Sakit karena Anda belum memiliki surat rujukan aktif dari Klinik. Silakan daftar pemeriksaan ke Klinik Anda terlebih dahulu.',
                );
              }
              return;
            }
            widget.onSelectFlow(QueueFlowType.fkrtl);
          },
        ),

        if (_showReferralLockAlert && !hasActiveReferral) ...<Widget>[
          SizedBox(height: palette.itemSpacing + 2),
          ElderSectionCard(
            key: const Key('referral-lock-warning'),
            palette: palette,
            backgroundColor:
                palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFFFFBEB),
            borderColor: palette.amber,
            borderWidth: palette.activeBorderWidth,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.lock_outline_rounded, color: palette.amber, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Belum bisa langsung ke Rumah Sakit. Periksa ke Klinik Anda dulu agar dokter memberi surat rujukan aktif.',
                        style: palette.bodyStyle(15).copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElderCompactButton(
                  key: const Key('referral-lock-go-fktp'),
                  label: 'Daftar ke Klinik Saya',
                  icon: Icons.arrow_forward_rounded,
                  palette: palette,
                  fullWidth: true,
                  tone: ElderCompactTone.primarySoft,
                  onPressed: () => widget.onSelectFlow(QueueFlowType.fktp),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: palette.itemSpacing + 2),

        // 3. Kantor BPJS (Kantor Cabang)
        _QueueTypeOptionTile(
          tileKey: const Key('queue-type-kantor-cabang'),
          title: 'Urus Kartu di Kantor BPJS',
          subtitle: 'Pindah klinik, ubah data keluarga, atau info BPJS',
          icon: Icons.apartment_rounded,
          iconColor: palette.amber,
          iconBg: palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFFEF3C7),
          palette: palette,
          onTap: () => widget.onSelectFlow(QueueFlowType.kantorCabang),
        ),
      ],
    );
  }
}

/// Shows the elder-friendly bottom sheet matching the "Pilih Jenis Antrean" flow.
Future<void> showQueueTypeSheet(
  BuildContext context,
  JknController controller,
  JknPalette palette,
) {
  controller.feedback();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 16),
                QueueTypeSelectorContent(
                  controller: controller,
                  palette: palette,
                  onSelectFlow: (QueueFlowType flow) {
                    Navigator.of(sheetContext).pop();
                    controller.openSubScreen(
                      SubScreen.daftarAntrean,
                      queueFlow: flow,
                    );
                  },
                ),
                const SizedBox(height: 16),
                ElderCompactButton(
                  key: const Key('queue-sheet-close-button'),
                  label: 'Tutup',
                  icon: Icons.close_rounded,
                  palette: palette,
                  fullWidth: true,
                  tone: ElderCompactTone.neutral,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _QueueTypeOptionTile extends StatelessWidget {
  const _QueueTypeOptionTile({
    required this.tileKey,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.palette,
    required this.onTap,
    this.badgeLabel,
    this.badgeTone = StatusTone.info,
    this.locked = false,
  });

  final Key tileKey;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final JknPalette palette;
  final VoidCallback onTap;
  final String? badgeLabel;
  final StatusTone badgeTone;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(palette.cardRadius);

    return Material(
      key: tileKey,
      color: palette.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: palette.minButtonHeight + 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: locked ? palette.amber : palette.border,
              width: palette.borderWidth,
            ),
            boxShadow: palette.warmAntiGlare
                ? null
                : const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0D0F172A),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(palette.controlRadius),
                  border: Border.all(color: palette.border, width: 1.2),
                ),
                child: Icon(icon, size: 28, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: palette.cardTitleStyle),
                    const SizedBox(height: 3),
                    Text(subtitle, style: palette.mutedStyle(14)),
                    if (badgeLabel != null) ...<Widget>[
                      const SizedBox(height: 6),
                      StatusBadge(
                        label: badgeLabel!,
                        palette: palette,
                        tone: badgeTone,
                        icon: locked ? Icons.lock_outline_rounded : Icons.verified_rounded,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                locked ? Icons.lock_rounded : Icons.chevron_right_rounded,
                size: 28,
                color: locked ? palette.amber : palette.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
