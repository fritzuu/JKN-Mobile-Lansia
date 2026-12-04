import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';

class _MenuFeatureItem {
  const _MenuFeatureItem({
    required this.title,
    required this.subtitle,
    required this.keywords,
    required this.icon,
    required this.circleBg,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String keywords;
  final IconData icon;
  final Color circleBg;
  final Color iconColor;
  final VoidCallback onTap;
}

/// Complete list of JKN services matching Web MenuLainnyaScreen 1:1:
/// - "Cari fitur..." white search bar
/// - "Layanan JKN" header + 5 pastel-circle white rows
/// - Highlighted red SOS row ("SOS" badge)
/// - Soft-blue Panduan Penggunaan row at bottom.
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
        subtitle: 'Daftar sebagai peserta JKN',
        keywords: 'daftar registrasi peserta baru akun',
        icon: Icons.medical_services_rounded,
        circleBg: const Color(0xFFDCFCE7),
        iconColor: const Color(0xFF047857),
        onTap: widget.onOpenRegister ?? () => controller.selectTab(TabRoute.profil),
      ),
      _MenuFeatureItem(
        title: 'Jadwal Obat & Info Sehat',
        subtitle: 'Pengingat minum obat & catatan harian',
        keywords: 'obat minum bugar pengingat sehat dosis',
        icon: Icons.medication_rounded,
        circleBg: const Color(0xFFDBEAFE),
        iconColor: const Color(0xFF0A56B3),
        onTap: () => controller.openSubScreen(SubScreen.tiket, ticketTab: 1),
      ),
      _MenuFeatureItem(
        title: 'Cek Kesehatan & Rehabilitasi',
        subtitle: 'Skrining kesehatan lansia 4 pertanyaan',
        keywords: 'rehabilitasi skrining cek kesehatan jantung',
        icon: Icons.accessibility_new_rounded,
        circleBg: const Color(0xFFEDE9FE),
        iconColor: const Color(0xFF6D28D9),
        onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 1),
      ),
      _MenuFeatureItem(
        title: 'Info Lokasi Klinik & RS',
        subtitle: 'Cari klinik atau rumah sakit terdekat',
        keywords: 'lokasi faskes klinik puskesmas rumah sakit antre',
        icon: Icons.location_on_rounded,
        circleBg: const Color(0xFFCCFBF1),
        iconColor: const Color(0xFF0F766E),
        onTap: () => controller.openSubScreen(SubScreen.daftarAntrean),
      ),
      _MenuFeatureItem(
        title: 'Ubah Klinik Utama & Alamat',
        subtitle: 'Perbarui klinik utama atau alamat rumah Anda',
        keywords: 'ubah data faskes alamat pindah peserta kartu',
        icon: Icons.sync_rounded,
        circleBg: const Color(0xFFFEF3C7),
        iconColor: const Color(0xFFB45309),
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
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Cari fitur...',
            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF64748B)),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 16),

        Text('Layanan JKN', style: palette.titleStyle(18)),
        const SizedBox(height: 10),

        if (filtered.isEmpty && !showSos && !showGuide)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.border, width: palette.borderWidth),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  'Fitur "$query" tidak ditemukan.',
                  textAlign: TextAlign.center,
                  style: palette.titleStyle(17),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {});
                  },
                  child: const Text(
                    'Tampilkan Semua Menu',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          )
        else ...<Widget>[
          for (final _MenuFeatureItem item in filtered) ...<Widget>[
            Material(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: palette.border,
                      width: palette.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: item.circleBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item.icon, size: 24, color: item.iconColor),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(item.title, style: palette.titleStyle(17.5)),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF0A56B3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          if (showSos) ...<Widget>[
            Material(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 0),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: palette.highContrastBorders
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFFECACA),
                      width: palette.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEE2E2),
                          shape: BoxShape.circle,
                        ),
                        child: const Text(
                          'SOS',
                          style: TextStyle(
                            color: Color(0xFFB91C1C),
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text('Layanan Darurat (SOS)', style: palette.titleStyle(17.5)),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFB91C1C),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          if (showGuide)
            Material(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: () => controller.openSubScreen(SubScreen.panduanSos, helpTab: 2),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: palette.highContrastBorders
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF93C5FD),
                      width: palette.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF93C5FD)),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          size: 24,
                          color: Color(0xFF0A56B3),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text('Panduan Penggunaan', style: palette.titleStyle(17.5)),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF0A56B3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
