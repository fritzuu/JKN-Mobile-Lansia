import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import 'accessible_button.dart';
import 'elder_section_card.dart';
import 'elder_segmented_tabs.dart';
import 'status_badge.dart';

/// Interactive Mode Lansia bottom sheet with unified tokens, labeled close button,
/// standardized segmented tabs, and WCAG AAA warm anti-glare compliance.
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
        color: palette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(palette.cardRadius + 4)),
        border: Border.all(
          color: palette.primaryBlue,
          width: palette.activeBorderWidth,
        ),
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
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: palette.border, width: palette.borderWidth),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Pengaturan Mode Lansia',
                              style: palette.sectionTitleStyle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElderCompactButton(
                            label: 'Tutup',
                            icon: Icons.close_rounded,
                            palette: palette,
                            tone: ElderCompactTone.neutral,
                            onPressed: () {
                              controller.closeElderSettings();
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: palette.itemSpacing),
                      ValueListenableBuilder<bool>(
                        valueListenable: controller.speakingNotifier,
                        builder: (_, bool speaking, _) {
                          return ElderCompactButton(
                            label: speaking
                                ? 'Hentikan Suara Penjelasan'
                                : 'Bacakan Penjelasan',
                            icon: speaking
                                ? Icons.stop_circle_rounded
                                : Icons.volume_up_rounded,
                            palette: palette,
                            tone: speaking
                                ? ElderCompactTone.amberSoft
                                : ElderCompactTone.primarySoft,
                            onPressed: () {
                              if (speaking) {
                                controller.stopVoice();
                              } else {
                                controller.speak(
                                  'Ini adalah pengaturan Mode Lansia. Pilih ukuran huruf Besar, Ekstra, atau Jumbo. Atau pilih satu tombol di tab Kondisi Saya seperti Mata Buram atau Tangan Gemetar.',
                                );
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                    children: <Widget>[
                      ElderSectionCard(
                        palette: palette,
                        backgroundColor: palette.surfaceSoft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runSpacing: palette.itemSpacing,
                              spacing: palette.itemSpacing,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text('Ukuran Huruf', style: palette.cardTitleStyle),
                                ElderCompactButton(
                                  key: const Key('elder-reset-button'),
                                  label: 'Kembalikan Standar',
                                  icon: Icons.refresh_rounded,
                                  palette: palette,
                                  tone: ElderCompactTone.primarySoft,
                                  onPressed: controller.resetElderSettings,
                                ),
                              ],
                            ),
                            SizedBox(height: palette.itemSpacing),
                            ElderSegmentedTabs<TextScale>(
                              selectedValue: prefs.textScale,
                              palette: palette,
                              onChanged: controller.setTextScale,
                              items: const <ElderSegmentedTabItem<TextScale>>[
                                ElderSegmentedTabItem<TextScale>(
                                  key: Key('font-scale-besar'),
                                  value: TextScale.besar,
                                  label: 'Besar',
                                ),
                                ElderSegmentedTabItem<TextScale>(
                                  key: Key('font-scale-ekstra'),
                                  value: TextScale.ekstra,
                                  label: 'Ekstra',
                                ),
                                ElderSegmentedTabItem<TextScale>(
                                  key: Key('font-scale-jumbo'),
                                  value: TextScale.jumbo,
                                  label: 'Jumbo',
                                ),
                              ],
                            ),
                            SizedBox(height: palette.itemSpacing),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(palette.controlRadius),
                                border: Border.all(
                                  color: palette.border,
                                  width: palette.borderWidth,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Contoh besar tulisan sekarang:',
                                    style: palette.mutedStyle(16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Selamat Pagi, Bapak/Ibu!',
                                    style: palette.sectionTitleStyle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: palette.sectionSpacing),
                      ElderSegmentedTabs<int>(
                        selectedValue: _activeTab,
                        palette: palette,
                        onChanged: (int value) => setState(() => _activeTab = value),
                        items: const <ElderSegmentedTabItem<int>>[
                          ElderSegmentedTabItem<int>(
                            key: Key('elder-tab-kondisi'),
                            value: 0,
                            label: 'Kondisi Saya',
                          ),
                          ElderSegmentedTabItem<int>(
                            key: Key('elder-tab-manual'),
                            value: 1,
                            label: 'Atur Sendiri',
                          ),
                        ],
                      ),
                      SizedBox(height: palette.itemSpacing + 4),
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
                        SizedBox(height: palette.itemSpacing),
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
                        SizedBox(height: palette.itemSpacing),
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
                        SizedBox(height: palette.itemSpacing),
                        _PresetCard(
                          key: const Key('preset-tremor'),
                          title: 'Tangan Gemetar',
                          description: 'Tombol tinggi, lega & tahan ketuk ganda',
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
                        SizedBox(height: palette.itemSpacing),
                        _ManualPillToggleCard(
                          title: 'Garis Kotak Lebih Tebal',
                          subtitle: 'Agar batas tombol tampak jelas',
                          active: prefs.highContrastBorders,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            highContrastBorders: !prefs.highContrastBorders,
                          ),
                        ),
                        SizedBox(height: palette.itemSpacing),
                        _ManualPillToggleCard(
                          title: 'Tombol Tinggi & Berjarak',
                          subtitle: 'Mencegah salah tekan saat tangan gemetar',
                          active: prefs.largeTouchSpacing,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            largeTouchSpacing: !prefs.largeTouchSpacing,
                          ),
                        ),
                        SizedBox(height: palette.itemSpacing),
                        _ManualPillToggleCard(
                          title: 'Layar Diam (Tidak Pusing)',
                          subtitle: 'Menghentikan gerakan animasi di layar',
                          active: prefs.reduceMotion,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            reduceMotion: !prefs.reduceMotion,
                          ),
                        ),
                        SizedBox(height: palette.itemSpacing),
                        _ManualPillToggleCard(
                          title: 'Suara Pembaca Layar',
                          subtitle: 'Bacakan isi menu secara otomatis',
                          active: prefs.autoVoice,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            autoVoice: !prefs.autoVoice,
                          ),
                        ),
                        SizedBox(height: palette.itemSpacing),
                        _ManualPillToggleCard(
                          title: 'Bunyi Ketuk & Getar',
                          subtitle: 'Getar halus & bunyi lembut saat tombol ditekan',
                          active: prefs.tactileFeedback,
                          palette: palette,
                          onTap: () => controller.updateElderToggles(
                            tactileFeedback: !prefs.tactileFeedback,
                          ),
                        ),
                        SizedBox(height: palette.itemSpacing),
                        _ManualPillToggleCard(
                          title: 'Alarm Pengingat Obat',
                          subtitle: 'Bunyikan alarm otomatis di jam minum obat harian',
                          active: prefs.medicationAlarmsEnabled,
                          palette: palette,
                          onTap: () => controller.setMedicationAlarmsEnabled(
                            !prefs.medicationAlarmsEnabled,
                          ),
                        ),
                      ],
                      SizedBox(height: palette.sectionSpacing),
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
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Material(
      color: active ? palette.primaryBlue : palette.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: palette.minButtonHeight + 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: active
                  ? (palette.highContrastBorders ? const Color(0xFF0F172A) : palette.primaryBlue)
                  : palette.border,
              width: active ? palette.activeBorderWidth : palette.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: palette.iconBoxSize,
                height: palette.iconBoxSize,
                decoration: BoxDecoration(
                  color: active ? Colors.white.withValues(alpha: 0.18) : palette.surfaceSoft,
                  borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                ),
                child: Icon(
                  icon,
                  size: 26,
                  color: active ? Colors.white : palette.primaryBlue,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: palette.cardTitleStyle.copyWith(
                        color: active ? Colors.white : palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: palette.mutedStyle(16).copyWith(
                        color: active ? const Color(0xFFF1F5F9) : palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                active ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 28,
                color: active ? Colors.white : palette.textSecondary,
              ),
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
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Material(
      color: palette.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: palette.minButtonHeight + 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: active ? palette.emerald : palette.border,
              width: active ? palette.activeBorderWidth : palette.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: palette.bodyStyle(17).copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: palette.mutedStyle(16)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              StatusBadge(
                label: active ? 'Aktif' : 'Mati',
                palette: palette,
                tone: active ? StatusTone.success : StatusTone.neutral,
                icon: active ? Icons.check_rounded : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
