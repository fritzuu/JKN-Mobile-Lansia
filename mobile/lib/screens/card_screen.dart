import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/code128_barcode.dart';
import '../widgets/elder_choice_card.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/elder_segmented_tabs.dart';
import '../widgets/status_badge.dart';

/// Upright Portrait KIS Digital Card Screen using unified tokens, real ISO Code 128 barcode,
/// anti-glare adaptive surfaces, tabular digits, and standardized [ElderChoiceCard] / [ElderCompactButton].
class CardScreen extends StatefulWidget {
  const CardScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> {
  String? _selectedMemberId;
  bool _isEditing = false;
  late TextEditingController _alamatCtrl;
  FktpDirectoryItem? _selectedFktp;

  @override
  void initState() {
    super.initState();
    _selectedMemberId = widget.controller.patient.id;
    _syncFromPatient(widget.controller.patient);
  }

  void _syncFromPatient(Patient p) {
    _alamatCtrl = TextEditingController(text: p.alamat);
    _selectedFktp = fktpChoices.cast<FktpDirectoryItem?>().firstWhere(
          (FktpDirectoryItem? item) => item?.nama == p.faskesPertama,
          orElse: () => fktpChoices.first,
        );
  }

  @override
  void dispose() {
    _alamatCtrl.dispose();
    super.dispose();
  }

  Patient get _displayMember {
    final List<Patient> members = widget.controller.account.familyMembers;
    return members.firstWhere(
      (Patient m) => m.id == _selectedMemberId,
      orElse: () => widget.controller.patient,
    );
  }

  void _openLoketMode(BuildContext context, Patient patient, JknPalette palette) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      builder: (BuildContext dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: palette.surface,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: palette.primaryBlue,
                        borderRadius: BorderRadius.circular(palette.controlRadius),
                      ),
                      child: Text(
                        'Tunjukkan ke Petugas Loket',
                        textAlign: TextAlign.center,
                        style: palette.cardTitleStyle.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                  ElderSectionCard(
                    palette: palette,
                    backgroundColor: palette.surfaceSoft,
                    borderColor: palette.textPrimary,
                    borderWidth: palette.activeBorderWidth + 0.5,
                    child: Column(
                      children: <Widget>[
                        Text(
                          patient.nama,
                          textAlign: TextAlign.center,
                          style: palette.titleStyle(24),
                        ),
                        SizedBox(height: palette.itemSpacing + 2),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(palette.controlRadius),
                            border: Border.all(
                              color: palette.textPrimary,
                              width: palette.activeBorderWidth,
                            ),
                          ),
                          child: Column(
                            children: <Widget>[
                              Code128Barcode(
                                data: patient.nomorKartu,
                                height: 72,
                                backgroundColor: palette.surface,
                                barColor: palette.textPrimary,
                              ),
                              const SizedBox(height: 8),
                              SelectableText(
                                patient.nomorKartu,
                                textAlign: TextAlign.center,
                                style: palette.tabularNumberStyle(
                                  baseSize: 23,
                                  weight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: palette.itemSpacing + 2),
                        Text(
                          'NIK: ${patient.nik}',
                          style: palette.tabularNumberStyle(baseSize: 17),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Klinik Utama: ${patient.faskesPertama}',
                          textAlign: TextAlign.center,
                          style: palette.bodyStyle(16).copyWith(
                                fontWeight: FontWeight.w800,
                                color: palette.primaryBlue,
                              ),
                        ),
                      ],
                    ),
                  ),
                  AccessibleButton(
                    key: const Key('card-loket-close-button'),
                    label: 'Tutup Tampilan Penuh',
                    icon: Icons.fullscreen_exit_rounded,
                    palette: palette,
                    variant: AccessibleButtonVariant.navy,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final List<Patient> members = widget.controller.account.familyMembers;
    final Patient member = _displayMember;
    final Patient activeProfile = widget.controller.patient;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        Text('Kartu Indonesia Sehat (BPJS)', style: palette.pageTitleStyle),
        SizedBox(height: palette.itemSpacing + 4),

        if (members.length > 1) ...<Widget>[
          ElderSegmentedTabs<String>(
            selectedValue: member.id,
            palette: palette,
            onChanged: (String id) => setState(() => _selectedMemberId = id),
            items: members
                .map(
                  (Patient m) => ElderSegmentedTabItem<String>(
                    value: m.id,
                    label: m.nama,
                  ),
                )
                .toList(),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        // KIS Digital Card
        RepaintBoundary(
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(palette.cardRadius),
              border: Border.all(
                color: palette.highContrastBorders ? palette.textPrimary : palette.primaryBlue,
                width: palette.activeBorderWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: <Color>[Color(0xFF00408A), Color(0xFF005EB8)],
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'BPJS Kesehatan',
                            style: palette.bodyStyle(16).copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFF1F5F9),
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Kartu Indonesia Sehat',
                            style: palette.titleStyle(21).copyWith(
                                  color: Colors.white,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 30,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: palette.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    StatusBadge(
                      label: member.statusAktif ? 'Status: Aktif' : 'Status: Nonaktif',
                      palette: palette,
                      tone: member.statusAktif ? StatusTone.success : StatusTone.danger,
                    ),
                    SizedBox(height: palette.itemSpacing + 4),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.surfaceSoft,
                        borderRadius: BorderRadius.circular(palette.controlRadius),
                        border: Border.all(
                          color: palette.textPrimary,
                          width: palette.activeBorderWidth,
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          Code128Barcode(
                            data: member.nomorKartu,
                            height: 58,
                            backgroundColor: palette.surface,
                            barColor: palette.textPrimary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            member.nomorKartu,
                            textAlign: TextAlign.center,
                            style: palette.tabularNumberStyle(
                              baseSize: 21,
                              weight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: palette.sectionSpacing),

                    _CardDetailRow(
                      label: 'Nama Peserta',
                      value: member.nama,
                      palette: palette,
                      isLarge: true,
                    ),
                    Divider(color: palette.border, thickness: 1.2),
                    _CardDetailRow(
                      label: 'NIK',
                      value: member.nik,
                      palette: palette,
                      tabular: true,
                    ),
                    Divider(color: palette.border, thickness: 1.2),
                    _CardDetailRow(
                      label: 'Tanggal Lahir',
                      value: '${member.tanggalLahir} (${member.usiaTahun} Tahun)',
                      palette: palette,
                    ),
                    Divider(color: palette.border, thickness: 1.2),
                    _CardDetailRow(
                      label: 'Dokter / Klinik Utama',
                      value: '${member.faskesPertama} (${member.alamatFaskes})',
                      palette: palette,
                      valueColor: palette.primaryBlue,
                    ),
                    Divider(color: palette.border, thickness: 1.2),
                    _CardDetailRow(
                      label: 'Alamat',
                      value: member.alamat,
                      palette: palette,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
        SizedBox(height: palette.sectionSpacing),

        AccessibleButton(
          key: const Key('card-loket-mode-button'),
          label: 'Perbesar untuk Loket (Layar Penuh)',
          icon: Icons.open_in_full_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.primary,
          onPressed: () => _openLoketMode(context, member, palette),
        ),
        SizedBox(height: palette.itemSpacing),
        AccessibleButton(
          key: const Key('card-speak-button'),
          label: widget.controller.isSpeaking
              ? 'Hentikan Suara Pembaca'
              : 'Bacakan Data Kartu',
          icon: widget.controller.isSpeaking
              ? Icons.stop_circle_rounded
              : Icons.volume_up_rounded,
          palette: palette,
          variant: widget.controller.isSpeaking
              ? AccessibleButtonVariant.amber
              : AccessibleButtonVariant.secondary,
          onPressed: () {
            if (widget.controller.isSpeaking) {
              widget.controller.stopVoice();
            } else {
              widget.controller.speak(
                'Kartu Indonesia Sehat atas nama ${member.nama}, nomor kartu ${member.nomorKartu}, Klinik Utama ${member.faskesPertama}.',
              );
            }
          },
        ),
        SizedBox(height: palette.itemSpacing),
        AccessibleButton(
          label: 'Salin Nomor Kartu BPJS',
          icon: Icons.copy_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: widget.controller.copyCardNumber,
        ),
        SizedBox(height: palette.itemSpacing),
        AccessibleButton(
          key: const Key('card-open-clinic-location-button'),
          label: 'Lihat Lokasi, Patokan & Jam Klinik',
          icon: Icons.location_on_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: () => widget.controller.openSubScreen(SubScreen.lokasiKlinik),
        ),
        SizedBox(height: palette.sectionSpacing),

        // Edit Klinik Utama & Alamat
        ElderSectionCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Text('Ubah Klinik Utama / Alamat', style: palette.cardTitleStyle),
                  if (!_isEditing)
                    ElderCompactButton(
                      key: const Key('card-edit-toggle-button'),
                      label: 'Ubah Data',
                      icon: Icons.edit_rounded,
                      palette: palette,
                      tone: ElderCompactTone.primarySoft,
                      onPressed: () {
                        setState(() {
                          _syncFromPatient(activeProfile);
                          _isEditing = true;
                        });
                      },
                    ),
                ],
              ),
              SizedBox(height: palette.itemSpacing),
              if (!_isEditing)
                RichText(
                  text: TextSpan(
                    style: palette.mutedStyle(16),
                    children: <InlineSpan>[
                      const TextSpan(text: 'Klinik saat ini: '),
                      TextSpan(
                        text: activeProfile.faskesPertama,
                        style: palette.bodyStyle(16).copyWith(
                              fontWeight: FontWeight.w800,
                              color: palette.textPrimary,
                            ),
                      ),
                    ],
                  ),
                )
              else ...<Widget>[
                Text('Pilih Klinik / Puskesmas Utama:', style: palette.bodyStyle(16).copyWith(fontWeight: FontWeight.w800)),
                SizedBox(height: palette.itemSpacing),
                for (int i = 0; i < fktpChoices.length; i++) ...<Widget>[
                  ElderChoiceCard(
                    key: Key('fktp-choice-${fktpChoices[i].id}'),
                    title: fktpChoices[i].nama,
                    subtitle: fktpChoices[i].alamat,
                    selected: _selectedFktp?.id == fktpChoices[i].id,
                    palette: palette,
                    onTap: () => setState(() => _selectedFktp = fktpChoices[i]),
                  ),
                  SizedBox(height: palette.itemSpacing),
                ],
                TextField(
                  key: const Key('card-edit-alamat-input'),
                  controller: _alamatCtrl,
                  style: palette.bodyStyle(17),
                  decoration: const InputDecoration(labelText: 'Alamat Domisili'),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                AccessibleButton(
                  key: const Key('card-save-edit-button'),
                  label: 'Simpan Perubahan Data',
                  icon: Icons.check_circle_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () async {
                    await widget.controller.updatePatientDetails(
                      alamat: _alamatCtrl.text,
                      faskes: _selectedFktp,
                    );
                    if (mounted) setState(() => _isEditing = false);
                  },
                ),
                SizedBox(height: palette.itemSpacing),
                AccessibleButton(
                  label: 'Batal',
                  palette: palette,
                  variant: AccessibleButtonVariant.secondary,
                  onPressed: () => setState(() => _isEditing = false),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CardDetailRow extends StatelessWidget {
  const _CardDetailRow({
    required this.label,
    required this.value,
    required this.palette,
    this.isLarge = false,
    this.tabular = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final JknPalette palette;
  final bool isLarge;
  final bool tabular;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final TextStyle valueStyle = tabular
        ? palette.tabularNumberStyle(
            baseSize: isLarge ? 20 : 17,
            weight: FontWeight.w800,
            color: valueColor ?? palette.textPrimary,
          )
        : palette.bodyStyle(isLarge ? 20 : 17).copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor ?? palette.textPrimary,
            );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: palette.mutedStyle(16)),
          const SizedBox(height: 2),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}
