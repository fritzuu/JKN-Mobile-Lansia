import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/elder_nav_row.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/queue_type_selector.dart';

class _MenuFeatureItem {
  const _MenuFeatureItem({
    required this.title,
    required this.subtitle,
    required this.keywords,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String keywords;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback onTap;
}

/// Complete list of JKN services using unified [ElderNavRow] cards and tokens.
class MenuLainnyaScreen extends StatefulWidget {
  const MenuLainnyaScreen({
    super.key,
    required this.controller,
    required this.palette,
    this.onOpenRegister,
  });

  final JknController controller;
  final JknPalette palette;
  final VoidCallback? onOpenRegister;

  @override
  State<MenuLainnyaScreen> createState() => _MenuLainnyaScreenState();
}

class _MenuLainnyaScreenState extends State<MenuLainnyaScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final JknController controller = widget.controller;
    final JknPalette palette = widget.palette;
    final String query = _searchCtrl.text.trim().toLowerCase();

    final List<_MenuFeatureItem> standardItems = <_MenuFeatureItem>[
      _MenuFeatureItem(
        title: 'Pendaftaran Peserta Baru',
        subtitle: 'Daftar peserta JKN baru',
        keywords: 'daftar registrasi peserta baru akun',
        icon: Icons.person_add_alt_1_rounded,
        iconBg: const Color(0xFFDCFCE7),
        iconColor: palette.emerald,
        onTap: widget.onOpenRegister ?? () => controller.selectTab(TabRoute.profil),
      ),
      _MenuFeatureItem(
        title: 'Jadwal Obat & Info Sehat',
        subtitle: 'Pengingat obat & info BPJS',
        keywords: 'obat minum bugar pengingat sehat dosis',
        icon: Icons.medication_rounded,
        iconBg: const Color(0xFFDBEAFE),
        iconColor: palette.primaryBlue,
        onTap: () => controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
      ),
      _MenuFeatureItem(
        title: 'Cek Kesehatan Mandiri',
        subtitle: 'Skrining singkat 4 pertanyaan',
        keywords: 'rehabilitasi skrining cek kesehatan jantung',
        icon: Icons.monitor_heart_rounded,
        iconBg: const Color(0xFFEDE9FE),
        iconColor: const Color(0xFF6D28D9),
        onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 1),
      ),
      _MenuFeatureItem(
        title: 'Info Lokasi Klinik & RS',
        subtitle: 'Alamat, patokan & jam buka',
        keywords: 'lokasi faskes klinik puskesmas rumah sakit peta alamat patokan',
        icon: Icons.location_on_rounded,
        iconBg: const Color(0xFFCCFBF1),
        iconColor: const Color(0xFF0F766E),
        onTap: () => controller.openSubScreen(SubScreen.lokasiKlinik),
      ),
      _MenuFeatureItem(
        title: 'Antrean Online (Ambil Antrean)',
        subtitle: 'Faskes 1, Rujukan RS & Kantor Cabang',
        keywords: 'antre dokter daftar periksa poli rujukan faskes kantor cabang',
        icon: Icons.local_hospital_rounded,
        iconBg: const Color(0xFFE0F2FE),
        iconColor: palette.primaryBlue,
        onTap: () => showQueueTypeSheet(context, controller, palette),
      ),
      _MenuFeatureItem(
        title: 'Kartu Digital JKN & Klinik Utama',
        subtitle: 'Kartu BPJS, barcode & klinik',
        keywords: 'ubah data faskes alamat pindah peserta kartu kis klinik',
        icon: Icons.badge_rounded,
        iconBg: const Color(0xFFFEF3C7),
        iconColor: palette.amber,
        onTap: () => controller.openSubScreen(SubScreen.kartu),
      ),
    ];

    final List<_MenuFeatureItem> filtered = query.isEmpty
        ? standardItems
        : standardItems.where((_MenuFeatureItem item) {
            return item.title.toLowerCase().contains(query) ||
                item.subtitle.toLowerCase().contains(query) ||
                item.keywords.toLowerCase().contains(query);
          }).toList();

    final bool showSos = query.isEmpty ||
        'layanan darurat sos telepon 119 165 keluarga'.contains(query);
    final bool showGuide =
        query.isEmpty || 'panduan penggunaan cara pakai bantuan'.contains(query);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        TextField(
          key: const Key('menu-search-input'),
          controller: _searchCtrl,
          style: palette.bodyStyle(17),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Cari fitur atau layanan...',
            prefixIcon: Icon(Icons.search_rounded, color: palette.textSecondary),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
        SizedBox(height: palette.sectionSpacing),
        Text('Layanan JKN', style: palette.sectionTitleStyle),
        SizedBox(height: palette.itemSpacing),
        if (filtered.isEmpty && !showSos && !showGuide)
          ElderSectionCard(
            palette: palette,
            child: Column(
              children: <Widget>[
                Text(
                  'Fitur "$query" tidak ditemukan.',
                  textAlign: TextAlign.center,
                  style: palette.cardTitleStyle,
                ),
                SizedBox(height: palette.itemSpacing),
                ElderCompactButton(
                  label: 'Tampilkan Semua Menu',
                  icon: Icons.refresh_rounded,
                  palette: palette,
                  tone: ElderCompactTone.primarySoft,
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {});
                  },
                ),
              ],
            ),
          )
        else ...<Widget>[
          for (final _MenuFeatureItem item in filtered) ...<Widget>[
            ElderNavRow(
              title: item.title,
              subtitle: item.subtitle,
              icon: item.icon,
              iconBg: item.iconBg,
              iconColor: item.iconColor,
              palette: palette,
              onTap: item.onTap,
            ),
            SizedBox(height: palette.itemSpacing),
          ],
          if (showSos) ...<Widget>[
            ElderNavRow(
              title: 'Telepon Keluarga & Darurat',
              subtitle: 'Keluarga, IGD 119 & BPJS 165',
              icon: Icons.emergency_rounded,
              iconBg: const Color(0xFFFEE2E2),
              iconColor: palette.dangerRed,
              borderColor: palette.highContrastBorders
                  ? const Color(0xFF0F172A)
                  : palette.dangerRed,
              palette: palette,
              onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 0),
            ),
            SizedBox(height: palette.itemSpacing),
          ],
          if (showGuide)
            ElderNavRow(
              title: 'Panduan & Bantuan Aplikasi',
              subtitle: 'Cara pakai langkah demi langkah',
              icon: Icons.menu_book_rounded,
              iconBg: palette.surfaceSoft,
              iconColor: palette.primaryBlue,
              backgroundColor: palette.surfaceSoft,
              palette: palette,
              onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 2),
            ),
        ],
      ],
    );
  }
}
