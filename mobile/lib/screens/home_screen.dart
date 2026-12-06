import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/elder_nav_row.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/jkn_hero_header.dart';
import '../widgets/queue_type_selector.dart';
import '../widgets/status_badge.dart';

/// Home Dashboard strictly preserving 4 core cards for low cognitive load:
/// 1) Kartu Digital JKN
/// 2) Antrean Dokter (or active Ticket)
/// 3) Pengingat Obat
/// 4) Telepon Keluarga
/// Plus a standardized Panduan & Bantuan navigation row.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  Widget build(BuildContext context) {
    final Patient patient = controller.patient;
    final QueueTicket? activeTicket = controller.activeTicket;
    final ReferralRecord? activeReferral = controller.activeReferral;
    final FollowUpSchedule? activeFollowUp = controller.activeFollowUp;
    final int pendingMeds = controller.pendingMedicationCount;

    final double dpr = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
    final int iconCachePx = (60 * dpr).round();

    final Widget pillVoiceButton = ValueListenableBuilder<bool>(
      valueListenable: controller.speakingNotifier,
      builder: (_, bool speaking, _) {
        return ElderCompactButton(
          key: const Key('home-speak-summary-button'),
          label: speaking ? 'Hentikan Suara' : 'Dengarkan',
          icon: speaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
          palette: palette,
          tone: speaking
              ? ElderCompactTone.amberSoft
              : ElderCompactTone.primarySoft,
          onPressed: controller.toggleCurrentScreenVoice,
        );
      },
    );

    final Color activeTicketBg = palette.warmAntiGlare
        ? palette.surfaceSoft
        : const Color(0xFFECFDF5);

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: <Widget>[
        RepaintBoundary(
          child: JknHeroHeader(
            palette: palette,
            eyebrow: 'Selamat pagi,',
            headline: '${patient.sapaan}!',
            onOpenElderSettings: controller.openElderSettings,
            extraAction: pillVoiceButton,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Card #1: Kartu Digital JKN
              Material(
                key: const Key('home-card-kartu'),
                borderRadius: BorderRadius.circular(palette.cardRadius),
                child: InkWell(
                  onTap: () => controller.openSubScreen(SubScreen.kartu),
                  borderRadius: BorderRadius.circular(palette.cardRadius),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(palette.cardRadius),
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: <Color>[Color(0xFF0052A3), Color(0xFF0284C7)],
                      ),
                      border: Border.all(
                        color: palette.highContrastBorders
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF00408A),
                        width: palette.borderWidth,
                      ),
                    ),
                    padding: palette.cardPadding,
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 60,
                          height: 60,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(palette.controlRadius),
                          ),
                          child: Image.asset(
                            'assets/images/icon-kartu-jkn.png',
                            cacheWidth: iconCachePx,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.badge_rounded,
                              size: 36,
                              color: palette.primaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Kartu Digital JKN',
                                style: palette.titleStyle(19).copyWith(
                                      color: Colors.white,
                                    ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                patient.statusAktif ? 'Status Aktif' : 'Cek Status',
                                style: palette.bodyStyle(16).copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFF1F5F9),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.surface,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: palette.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: palette.itemSpacing + 2),

              // Card #2: Antrean Dokter OR Active Ticket Card
              Material(
                key: const Key('home-card-antrean'),
                color: activeTicket != null ? activeTicketBg : palette.surface,
                borderRadius: BorderRadius.circular(palette.cardRadius),
                child: InkWell(
                  onTap: () {
                    if (activeTicket != null) {
                      controller.openSubScreen(SubScreen.tiket);
                    } else {
                      showQueueTypeSheet(context, controller, palette);
                    }
                  },
                  borderRadius: BorderRadius.circular(palette.cardRadius),
                  child: Container(
                    padding: palette.cardPadding,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(palette.cardRadius),
                      border: Border.all(
                        color: activeTicket != null ? palette.emerald : palette.border,
                        width: activeTicket != null
                            ? palette.activeBorderWidth
                            : palette.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 60,
                          height: 60,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: palette.surfaceSoft,
                            borderRadius: BorderRadius.circular(palette.controlRadius),
                            border: Border.all(
                              color: activeTicket != null ? palette.emerald : palette.border,
                              width: palette.borderWidth,
                            ),
                          ),
                          child: Image.asset(
                            'assets/images/icon-antrean-rs.png',
                            cacheWidth: iconCachePx,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.local_hospital_rounded,
                              size: 34,
                              color: palette.primaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (activeTicket != null) ...<Widget>[
                                Text(
                                  'Tiket ${activeTicket.nomorAntrean}',
                                  style: palette.tabularNumberStyle(
                                    baseSize: 19,
                                    color: palette.emerald,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeTicket.namaFasilitas,
                                  style: palette.bodyStyle(16),
                                ),
                              ] else ...<Widget>[
                                Text('Antrean Online', style: palette.titleStyle(19)),
                                const SizedBox(height: 2),
                                Text(
                                  activeFollowUp != null
                                      ? 'Kontrol Ulang: ${activeFollowUp.tanggalKontrolLabel}'
                                      : activeReferral != null
                                          ? 'Rujukan Aktif ke ${activeReferral.rumahSakitTujuan}'
                                          : 'Klinik Saya, Rumah Sakit, atau Kantor BPJS',
                                  style: activeFollowUp != null || activeReferral != null
                                      ? palette.bodyStyle(15).copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: palette.emerald,
                                          )
                                      : palette.mutedStyle(15),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.surfaceSoft,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: activeTicket != null ? palette.emerald : palette.border,
                              width: palette.borderWidth,
                            ),
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: activeTicket != null ? palette.emerald : palette.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: palette.itemSpacing + 2),

              // Cards #3 & #4: 2-Col Tiles (1-Col in Jumbo)
              if (palette.isJumbo) ...<Widget>[
                _CompactServiceTile(
                  tileKey: const Key('home-card-obat'),
                  title: 'Pengingat Obat',
                  badgeLabel: pendingMeds > 0 ? '$pendingMeds Belum Diminum' : 'Semua Aman',
                  hasAlert: pendingMeds > 0,
                  assetPath: 'assets/images/icon-obat-catatan.png',
                  bgColor: palette.warmAntiGlare ? palette.surface : const Color(0xFFEDE9FE),
                  borderColor: palette.highContrastBorders
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF7C3AED),
                  palette: palette,
                  horizontal: true,
                  onTap: () => controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                _CompactServiceTile(
                  tileKey: const Key('home-card-telepon'),
                  title: 'Telepon Keluarga',
                  badgeLabel: 'Keluarga & 119',
                  hasAlert: false,
                  assetPath: 'assets/images/icon-telepon-keluarga.png',
                  bgColor: palette.warmAntiGlare ? palette.surface : const Color(0xFFDCFCE7),
                  borderColor: palette.highContrastBorders
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF15803D),
                  palette: palette,
                  horizontal: true,
                  onTap: () =>
                      controller.openSubScreen(SubScreen.panduanSos, helpTab: 0),
                ),
              ] else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _CompactServiceTile(
                          tileKey: const Key('home-card-obat'),
                          title: 'Pengingat Obat',
                          badgeLabel:
                              pendingMeds > 0 ? '$pendingMeds Belum' : 'Semua Aman',
                          hasAlert: pendingMeds > 0,
                          assetPath: 'assets/images/icon-obat-catatan.png',
                          bgColor: palette.warmAntiGlare
                              ? palette.surface
                              : const Color(0xFFEDE9FE),
                          borderColor: palette.highContrastBorders
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF7C3AED),
                          palette: palette,
                          onTap: () =>
                              controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
                        ),
                      ),
                      SizedBox(width: palette.itemSpacing + 2),
                      Expanded(
                        child: _CompactServiceTile(
                          tileKey: const Key('home-card-telepon'),
                          title: 'Telepon Keluarga',
                          badgeLabel: 'Keluarga & 119',
                          hasAlert: false,
                          assetPath: 'assets/images/icon-telepon-keluarga.png',
                          bgColor: palette.warmAntiGlare
                              ? palette.surface
                              : const Color(0xFFDCFCE7),
                          borderColor: palette.highContrastBorders
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF15803D),
                          palette: palette,
                          onTap: () => controller.openSubScreen(
                            SubScreen.panduanSos,
                            helpTab: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              SizedBox(height: palette.itemSpacing + 2),

              // Standardized Panduan & Bantuan navigation row
              ElderNavRow(
                title: 'Panduan & Bantuan',
                subtitle: 'Cara pakai & tanya jawab',
                icon: Icons.help_outline_rounded,
                iconBg: palette.surfaceSoft,
                iconColor: palette.primaryBlue,
                palette: palette,
                onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactServiceTile extends StatelessWidget {
  const _CompactServiceTile({
    required this.tileKey,
    required this.title,
    required this.badgeLabel,
    required this.hasAlert,
    required this.assetPath,
    required this.bgColor,
    required this.borderColor,
    required this.palette,
    required this.onTap,
    this.horizontal = false,
  });

  final Key tileKey;
  final String title;
  final String badgeLabel;
  final bool hasAlert;
  final String assetPath;
  final Color bgColor;
  final Color borderColor;
  final JknPalette palette;
  final VoidCallback onTap;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(palette.cardRadius);
    final int tileIconCachePx =
        (58 * MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0)).round();

    final Widget iconBox = Container(
      width: 58,
      height: 58,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(palette.controlRadius),
        border: Border.all(color: borderColor, width: palette.borderWidth),
      ),
      child: Image.asset(
        assetPath,
        cacheWidth: tileIconCachePx,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Icon(
          Icons.medical_services_rounded,
          size: 32,
          color: palette.primaryBlue,
        ),
      ),
    );

    final Widget textContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: palette.cardTitleStyle),
        const SizedBox(height: 8),
        if (hasAlert)
          StatusBadge(
            label: badgeLabel,
            palette: palette,
            tone: StatusTone.danger,
          )
        else
          Text(badgeLabel, style: palette.mutedStyle(16)),
      ],
    );

    return Material(
      key: tileKey,
      color: bgColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: palette.cardPadding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: borderColor,
              width: palette.borderWidth,
            ),
          ),
          child: horizontal
              ? Row(
                  children: <Widget>[
                    iconBox,
                    const SizedBox(width: 14),
                    Expanded(child: textContent),
                    Icon(Icons.chevron_right_rounded, color: palette.primaryBlue, size: 28),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        iconBox,
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: palette.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: borderColor, width: 1.2),
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 22,
                            color: palette.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    textContent,
                  ],
                ),
        ),
      ),
    );
  }
}
