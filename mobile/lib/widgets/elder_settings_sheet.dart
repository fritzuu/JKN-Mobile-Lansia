import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';

/// Interactive Mode Lansia bottom sheet matching Web ElderSettingsSheet:
/// - Rounded white/warm-cream dialog (`border #0A56B3`) with X close + "Bacakan Penjelasan"
/// - Soft-blue "Ukuran Huruf" box with "Kembalikan Standar" button + Besar|Ekstra|Jumbo + Live preview
/// - 2 equal segmented tabs ("Kondisi Saya" vs "Atur Sendiri")
/// - Active preset turns solid `#0A56B3` with white checkmark; manual items show green "Aktif" / grey "Mati" pill.
class ElderSettingsSheet extends StatefulWidget {
  const ElderSettingsSheet({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<ElderSettingsSheet> createState() => _ElderSettingsSheetState();
}

class _ElderSettingsSheetState extends State<ElderSettingsSheet> {
  int _activeTab = 0; // 0 = Kondisi Saya, 1 = Atur Sendiri

  @override
  Widget build(BuildContext context) {
    final JknController controller = widget.controller;
    final ElderPrefs prefs = controller.prefs;
    final JknPalette palette = JknPalette.fromPrefs(prefs);

    return Container(
      decoration: BoxDecoration(
        color: prefs.warmAntiGlare ? const Color(0xFFFFFDF7) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: const Color(0xFF0A56B3), width: 2),
      ),
      child: SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          initialChildSize: 0.90,
          minChildSize: 0.65,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, ScrollController scrollController) {
            return Column(
              children: <Widget>[
                // Sticky Top Header matching Web
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text('Pengaturan Mode Lansia', style: palette.titleStyle(20)),
                          ),
                          const SizedBox(width: 10),
                          Material(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () {
                                controller.closeElderSettings();
                                Navigator.of(context).pop();
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: palette.border, width: 1.8),
                                ),
                                child: const Icon(Icons.close_rounded, color: Color(0xFF0F172A)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => controller.speak(
                            'Ini adalah pengaturan Mode Lansia. Pilih ukuran huruf Besar, Ekstra, atau Jumbo. Atau pilih satu tombol di tab Kondisi Saya seperti Mata Buram atau Tangan Gemetar.',
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 46),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF0A56B3), width: 1.6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(Icons.volume_up_rounded, size: 20, color: Color(0xFF0A56B3)),
                                SizedBox(width: 8),
                                Text(
                                  'Bacakan Penjelasan',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0A56B3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Body
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                    children: <Widget>[
                      // Soft-blue Font Size & Live Preview Box matching Web
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runSpacing: 8,
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text('Ukuran Huruf', style: palette.titleStyle(17)),
                                Material(
                                  key: const Key('elder-reset-button'),
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    onTap: controller.resetElderSettings,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFF0A56B3),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Icon(
                                            Icons.refresh_rounded,
                                            size: 16,
                                            color: Color(0xFF0A56B3),
                                          ),
                                          SizedBox(width: 6),
                                          Text(
                                            'Kembalikan Standar',
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF0A56B3),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                _FontChoiceChip(
                                  key: const Key('font-scale-besar'),
                                  label: 'Besar',
                                  selected: prefs.textScale == TextScale.besar,
                                  palette: palette,
                                  onTap: () => controller.setTextScale(TextScale.besar),
                                ),
                                const SizedBox(width: 8),
                                _FontChoiceChip(
                                  key: const Key('font-scale-ekstra'),
                                  label: 'Ekstra',
                                  selected: prefs.textScale == TextScale.ekstra,
                                  palette: palette,
                                  onTap: () => controller.setTextScale(TextScale.ekstra),
                                ),
                                const SizedBox(width: 8),
                                _FontChoiceChip(
                                  key: const Key('font-scale-jumbo'),
                                  label: 'Jumbo',
                                  selected: prefs.textScale == TextScale.jumbo,
                                  palette: palette,
                                  onTap: () => controller.setTextScale(TextScale.jumbo),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: palette.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Contoh besar tulisan sekarang:',
                                    style: palette.mutedStyle(13.5),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Selamat Pagi, Bapak/Ibu!',
                                    style: palette.titleStyle(20),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 2 Equal Mode Tabs matching Web
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _SegmentButton(
                              key: const Key('elder-tab-kondisi'),
                              label: 'Kondisi Saya',
                              selected: _activeTab == 0,
                              palette: palette,
                              onTap: () => setState(() => _activeTab = 0),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _SegmentButton(
                              key: const Key('elder-tab-manual'),
                              label: 'Atur Sendiri',
                              selected: _activeTab == 1,
                              palette: palette,
                              onTap: () => setState(() => _activeTab = 1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      if (_activeTab == 0) ...<Widget>[
                        _PresetCard(
                          key: const Key('preset-buram'),
                          title: 'Mata Buram',
                          description: 'Huruf Jumbo & garis tegas',
                          icon: Icons.visibility_rounded,
                          active: prefs.activePreset == AccessibilityPreset.buram,
                          palette: palette,
                          onTap: () => controller.applyAccessibilityPreset(
                            prefs.activePreset == AccessibilityPreset.buram
                                ? AccessibilityPreset.standar
                                : AccessibilityPreset.buram,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PresetCard(
                          key: const Key('preset-silau'),
                          title: 'Silau / Katarak',
                          description: 'Layar krem hangat nyaman',
                          icon: Icons.wb_sunny_rounded,
                          active: prefs.activePreset == AccessibilityPreset.silau,
                          palette: palette,
                          onTap: () => controller.applyAccessibilityPreset(
                            prefs.activePreset == AccessibilityPreset.silau
                                ? AccessibilityPreset.standar
                                : AccessibilityPreset.silau,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PresetCard(
                          key: const Key('preset-kontras'),
                          title: 'Susah Bedakan Warna',
                          description: 'Garis tombol lebih tebal',
                          icon: Icons.contrast_rounded,
                          active: prefs.activePreset == AccessibilityPreset.kontras,
                          palette: palette,
                          onTap: () => controller.applyAccessibilityPreset(
                            prefs.activePreset == AccessibilityPreset.kontras
                                ? AccessibilityPreset.standar
                                : AccessibilityPreset.kontras,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _PresetCard(
                          key: const Key('preset-tremor'),
                          title: 'Tangan Gemetar',
                          description: 'Tombol tinggi & lega',
                          icon: Icons.touch_app_rounded,
                          active: prefs.activePreset == AccessibilityPreset.tremor,
                          palette: palette,
                          onTap: () => controller.applyAccessibilityPreset(
                            prefs.activePreset == AccessibilityPreset.tremor
                                ? AccessibilityPreset.standar
                                : AccessibilityPreset.tremor,
                          ),
                        ),
                      ] else ...<Widget>[
                        _ManualPillToggleCard(
                          title: 'Warna Hangat (Tidak Silau)',
                          subtitle: 'Nyaman untuk mata perih atau katarak',
                          active: prefs.warmAntiGlare,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            warmAntiGlare: !prefs.warmAntiGlare,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ManualPillToggleCard(
                          title: 'Garis Kotak Lebih Tebal',
                          subtitle: 'Agar batas tombol tampak jelas',
                          active: prefs.highContrastBorders,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            highContrastBorders: !prefs.highContrastBorders,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ManualPillToggleCard(
                          title: 'Tombol Tinggi & Berjarak',
                          subtitle: 'Mencegah salah tekan saat tangan gemetar',
                          active: prefs.largeTouchSpacing,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            largeTouchSpacing: !prefs.largeTouchSpacing,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ManualPillToggleCard(
                          title: 'Layar Diam (Tidak Pusing)',
                          subtitle: 'Menghentikan gerakan animasi di layar',
                          active: prefs.reduceMotion,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            reduceMotion: !prefs.reduceMotion,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ManualPillToggleCard(
                          title: 'Suara Pembaca Layar',
                          subtitle: 'Bacakan isi menu secara otomatis',
                          active: prefs.autoVoice,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            autoVoice: !prefs.autoVoice,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ManualPillToggleCard(
                          title: 'Bunyi Ketuk & Getar',
                          subtitle: 'Getar halus & bunyi lembut saat tombol ditekan',
                          active: prefs.tactileFeedback,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            tactileFeedback: !prefs.tactileFeedback,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      AccessibleButton(
                        key: const Key('elder-save-close-button'),
                        label: 'Selesai & Simpan Pengaturan',
                        icon: Icons.check_circle_rounded,
                        variant: AccessibleButtonVariant.emerald,
                        palette: palette,
                        onPressed: () {
                          controller.closeElderSettings();
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FontChoiceChip extends StatelessWidget {
  const _FontChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? const Color(0xFF0A56B3) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? const Color(0xFF08428A) : palette.border,
                width: 2,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16 * palette.fontScaleFactor.clamp(1.0, 1.15),
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF0A56B3) : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? const Color(0xFF08428A) : palette.border,
              width: 2,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16 * palette.fontScaleFactor.clamp(1.0, 1.15),
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool active;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFF0A56B3) : const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? const Color(0xFF08428A) : palette.border,
              width: 2,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: active ? Colors.white.withValues(alpha: 0.2) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: active ? null : Border.all(color: palette.border),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: active ? Colors.white : const Color(0xFF0A56B3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: palette.titleStyle(17).copyWith(
                            color: active ? Colors.white : const Color(0xFF0F172A),
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: palette.mutedStyle(14.5).copyWith(
                            color: active
                                ? Colors.white.withValues(alpha: 0.94)
                                : const Color(0xFF334155),
                          ),
                    ),
                  ],
                ),
              ),
              if (active) ...<Widget>[
                const SizedBox(width: 8),
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 28),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ManualPillToggleCard extends StatelessWidget {
  const _ManualPillToggleCard({
    required this.title,
    required this.subtitle,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool active;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border, width: 2),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: palette.titleStyle(16)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: palette.mutedStyle(14)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFF03543F) : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  active ? 'Aktif' : 'Mati',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
