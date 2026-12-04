import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/jkn_hero_header.dart';

/// Ultra-clean Home Dashboard stripped of tiny subtitle clutter:
/// - Sky-blue layered wave hero + grandparents PNG + Mode Lansia + Bacakan Halaman
/// - Strictly 4 Bold Essential Cards with large, readable text & minimal noise
/// - Clean "Butuh Bantuan?" guide button below.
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
    final int pendingMeds = controller.pendingMedicationCount;

    final Widget pillVoiceButton = Material(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: const Key('home-speak-summary-button'),
        onTap: () {
          final String ticketInfo = activeTicket == null
              ? 'Saat ini belum ada tiket antrean aktif.'
              : 'Anda memiliki tiket antrean nomor ${activeTicket.nomorAntrean} di ${activeTicket.namaFasilitas}.';
          controller.speak(
            'Halo ${patient.sapaan}. Pilih Kartu Digital JKN, Antrean Dokter, Jadwal Obat, atau Telepon Keluarga. $ticketInfo',
          );
        },
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: palette.primaryBlue,
              width: 1.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.volume_up_rounded,
                size: 20,
                color: palette.primaryBlue,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Bacakan',
                  style: TextStyle(
                    fontSize: 15.5 * palette.fontScaleFactor.clamp(1.0, 1.15),
                    fontWeight: FontWeight.w800,
                    color: palette.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: <Widget>[
        JknHeroHeader(
          palette: palette,
          eyebrow: 'Selamat pagi,',
          headline: '${patient.sapaan}!',
          onOpenElderSettings: controller.openElderSettings,
          extraAction: pillVoiceButton,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Card #1: Vivid JKN Blue Gradient Banner (Kartu Digital JKN)
              Material(
                key: const Key('home-card-kartu'),
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  onTap: () => controller.openSubScreen(SubScreen.kartu),
                  borderRadius: BorderRadius.circular(24),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: <Color>[Color(0xFF0A56B3), Color(0xFF0284C7)],
                      ),
                      border: palette.highContrastBorders
                          ? Border.all(color: const Color(0xFF0F172A), width: 2.5)
                          : null,
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 64,
                          height: 60,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Image.asset(
                            'assets/images/icon-kartu-jkn.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.badge_rounded,
                              size: 36,
                              color: Color(0xFF0A56B3),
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
                                style: TextStyle(
                                  fontSize: 19.5 * palette.fontScaleFactor,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                patient.statusAktif ? 'Status Aktif' : 'Cek Status',
                                style: TextStyle(
                                  fontSize: 15.5 * palette.fontScaleFactor,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white.withValues(alpha: 0.94),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFF0A56B3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Card #2: Antrean Online OR Active Ticket Card
              Material(
                key: const Key('home-card-antrean'),
                color: activeTicket != null ? const Color(0xFFECFDF5) : palette.surface,
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  onTap: () => controller.openSubScreen(
                    activeTicket != null ? SubScreen.tiket : SubScreen.daftarAntrean,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: activeTicket != null ? palette.emerald : palette.border,
                        width: activeTicket != null ? 2.2 : palette.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 64,
                          height: 60,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: activeTicket != null
                                ? Colors.white
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: activeTicket != null
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFBFDBFE),
                            ),
                          ),
                          child: Image.asset(
                            'assets/images/icon-antrean-rs.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.local_hospital_rounded,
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
                              if (activeTicket != null) ...<Widget>[
                                Text(
                                  'Tiket ${activeTicket.nomorAntrean}',
                                  style: palette.titleStyle(19.5).copyWith(
                                        color: const Color(0xFF03543F),
                                      ),
                                ),
                                Text(
                                  activeTicket.namaFasilitas,
                                  style: palette.bodyStyle(15.5),
                                ),
                              ] else ...<Widget>[
                                Text('Antrean Dokter', style: palette.titleStyle(19.5)),
                                Text('Daftar periksa cepat', style: palette.mutedStyle(15.5)),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: activeTicket != null
                                ? Colors.white
                                : const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: activeTicket != null
                                  ? palette.emerald
                                  : palette.border,
                            ),
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: activeTicket != null
                                ? palette.emerald
                                : palette.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Cards #3 & #4: Clean 2-Col Tiles (1-Col in Jumbo)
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
                      : const Color(0xFFC4B5FD),
                  palette: palette,
                  horizontal: true,
                  onTap: () => controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
                ),
                const SizedBox(height: 12),
                _CompactServiceTile(
                  tileKey: const Key('home-card-telepon'),
                  title: 'Telepon Keluarga',
                  badgeLabel: 'Keluarga & 119',
                  hasAlert: false,
                  assetPath: 'assets/images/icon-telepon-keluarga.png',
                  bgColor: palette.warmAntiGlare ? palette.surface : const Color(0xFFDCFCE7),
                  borderColor: palette.highContrastBorders
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF86EFAC),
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
                              : const Color(0xFFC4B5FD),
                          palette: palette,
                          onTap: () =>
                              controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
                        ),
                      ),
                      const SizedBox(width: 12),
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
                              : const Color(0xFF86EFAC),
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

              const SizedBox(height: 12),

              // Ultra-clean Help Button Strip
              Material(
                color: palette.surface,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  onTap: () =>
                      controller.openSubScreen(SubScreen.panduanSos, helpTab: 2),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: palette.border,
                        width: palette.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.primaryBlue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.help_outline_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Panduan & Bantuan', style: palette.titleStyle(17.5)),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: palette.primaryBlue,
                        ),
                      ],
                    ),
                  ),
                ),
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
    final Widget iconBox = Container(
      width: 58,
      height: 58,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Image.asset(
        assetPath,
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
        Text(title, style: palette.titleStyle(17.5)),
        const SizedBox(height: 6),
        if (hasAlert)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: palette.dangerRed,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeLabel,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14 * palette.fontScaleFactor.clamp(1.0, 1.15),
                fontWeight: FontWeight.w800,
              ),
            ),
          )
        else
          Text(badgeLabel, style: palette.mutedStyle(15)),
      ],
    );

    return Material(
      key: tileKey,
      color: bgColor,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: borderColor,
              width: palette.highContrastBorders ? 2.4 : 1.6,
            ),
          ),
          child: horizontal
              ? Row(
                  children: <Widget>[
                    iconBox,
                    const SizedBox(width: 14),
                    Expanded(child: textContent),
                    Icon(Icons.chevron_right_rounded, color: palette.textPrimary),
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
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: Color(0xFF0F172A),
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
