import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/elder_choice_card.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/elder_segmented_tabs.dart';
import '../widgets/status_badge.dart';

/// 3-in-1 Safety & Elderly Support Center (Darurat SOS, Cek Sehat, Panduan)
/// using unified tokens, strict 4-question screening validation, and anti-glare surfaces.
class HelpSosScreen extends StatefulWidget {
  const HelpSosScreen({
    super.key,
    required this.controller,
    required this.palette,
    this.initialSubTab = 0,
  });

  final JknController controller;
  final JknPalette palette;
  final int initialSubTab;

  @override
  State<HelpSosScreen> createState() => _HelpSosScreenState();
}

class _HelpSosScreenState extends State<HelpSosScreen> {
  late int _subTab;

  bool _showContactForm = false;
  EmergencyContact? _editingContact;
  final TextEditingController _nameCtrl = TextEditingController();
  String _relation = 'Anak';
  final TextEditingController _phoneCtrl = TextEditingController();
  bool _markPrimary = false;

  final List<bool?> _answers = <bool?>[null, null, null, null];
  bool _showScreeningForm = true;

  String? _openFaqId;

  static const List<String> _relationChips = <String>[
    'Anak',
    'Pasangan',
    'Dokter',
    'Tetangga',
  ];

  static const List<String> _screeningQuestions = <String>[
    'Apakah 1 bulan terakhir tekanan darah Anda sering tinggi (≥ 140/90)?',
    'Apakah sering merasa sangat haus atau sering buang air kecil di malam hari?',
    'Apakah sering terasa nyeri dada, sesak ringan, atau cepat lelah saat berjalan?',
    'Apakah ada riwayat keluarga dengan diabetes, jantung, atau stroke?',
  ];

  @override
  void initState() {
    super.initState();
    _subTab = widget.initialSubTab.clamp(0, 2);
    _showScreeningForm = widget.controller.account.lastScreening == null;
    _openFaqId = simpleFaqs.isNotEmpty ? simpleFaqs.first.id : null;
  }

  @override
  void didUpdateWidget(covariant HelpSosScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSubTab != widget.initialSubTab) {
      _subTab = widget.initialSubTab.clamp(0, 2);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _selectSubTab(int next) {
    setState(() => _subTab = next);
    if (widget.controller.prefs.autoVoice) {
      final String label = switch (next) {
        0 => 'Bagian Telepon Keluarga dan Darurat.',
        1 => 'Bagian Cek Sehat Mandiri 4 pertanyaan.',
        _ => 'Bagian Panduan penggunaan aplikasi.',
      };
      widget.controller.speak(label);
    }
  }

  void _openAddContact() {
    setState(() {
      _editingContact = null;
      _nameCtrl.clear();
      _relation = 'Anak';
      _phoneCtrl.clear();
      _markPrimary = false;
      _showContactForm = true;
    });
  }

  void _openEditContact(EmergencyContact contact) {
    setState(() {
      _editingContact = contact;
      _nameCtrl.text = contact.nama;
      _relation = contact.hubungan;
      _phoneCtrl.text = contact.nomorHp;
      _markPrimary = contact.utama;
      _showContactForm = true;
    });
  }

  Future<void> _confirmAndDial(
    BuildContext context,
    JknPalette palette,
    String label,
    String phoneNumber,
  ) async {
    final bool ok = await showElderConfirmDialog(
      context: context,
      palette: palette,
      title: 'Telepon $label?',
      message: 'Nomor tujuan: $phoneNumber. Pastikan Anda memang ingin menelepon sekarang.',
      confirmLabel: 'Ya, Panggil $phoneNumber',
      icon: Icons.phone_in_talk_rounded,
    );
    if (ok) {
      await widget.controller.dialPhoneNumber(
        label: label,
        phoneNumber: phoneNumber,
      );
    }
  }

  Future<void> _submitScreening() async {
    if (_answers.any((bool? a) => a == null)) {
      return;
    }
    final int yesCount = _answers.where((bool? v) => v == true).length;
    final ScreeningRisk risk;
    final String summary;
    final String advice;

    if (yesCount == 0) {
      risk = ScreeningRisk.rendah;
      summary = 'Kondisi kesehatan dasar Anda terpantau baik.';
      advice = 'Pertahankan pola makan sehat, jalan pagi ringan, dan kontrol rutin bulanan.';
    } else if (yesCount == 1) {
      risk = ScreeningRisk.sedang;
      summary = 'Ada 1 faktor yang perlu dipantau saat kontrol rutin.';
      advice =
          'Tetap minum obat teratur, kurangi garam/gula, dan laporkan ke dokter saat kontrol.';
    } else {
      risk = ScreeningRisk.tinggi;
      summary = 'Ada $yesCount tanda risiko yang perlu dicek dokter keluarga.';
      advice = 'Disarankan ambil antrean pemeriksaan rutin tensi & gula darah minggu ini.';
    }

    await widget.controller.saveScreeningResult(
      ScreeningResult(
        tanggalLabel: formatIndonesianDate(DateTime.now()),
        kategori: risk,
        ringkasan: summary,
        saran: advice,
      ),
    );
    if (mounted) {
      setState(() => _showScreeningForm = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: <Widget>[
        ElderSegmentedTabs<int>(
          selectedValue: _subTab,
          palette: palette,
          onChanged: _selectSubTab,
          items: const <ElderSegmentedTabItem<int>>[
            ElderSegmentedTabItem<int>(
              key: Key('sos-tab-darurat'),
              value: 0,
              label: 'Darurat SOS',
            ),
            ElderSegmentedTabItem<int>(
              key: Key('sos-tab-skrining'),
              value: 1,
              label: 'Cek Sehat',
            ),
            ElderSegmentedTabItem<int>(
              key: Key('sos-tab-panduan'),
              value: 2,
              label: 'Panduan',
            ),
          ],
        ),
        SizedBox(height: palette.sectionSpacing),
        if (_subTab == 0) _buildDaruratTab(context, palette),
        if (_subTab == 1) _buildScreeningTab(palette),
        if (_subTab == 2) _buildFaqTab(palette),
      ],
    );
  }

  Widget _buildDaruratTab(BuildContext context, JknPalette palette) {
    final List<EmergencyContact> contacts = widget.controller.account.emergencyContacts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: palette.itemSpacing,
          runSpacing: palette.itemSpacing,
          children: <Widget>[
            Text(
              'Kontak Darurat Anda (${contacts.length})',
              style: palette.sectionTitleStyle,
            ),
            if (!_showContactForm)
              ElderCompactButton(
                key: const Key('sos-add-contact-button'),
                label: 'Tambah Kontak',
                icon: Icons.add_rounded,
                palette: palette,
                tone: ElderCompactTone.primarySoft,
                onPressed: _openAddContact,
              ),
          ],
        ),
        SizedBox(height: palette.itemSpacing + 2),

        if (_showContactForm) ...<Widget>[
          ElderSectionCard(
            palette: palette,
            borderColor: palette.primaryBlue,
            borderWidth: palette.activeBorderWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _editingContact == null
                      ? 'Tambah Kontak Darurat Baru'
                      : 'Ubah Kontak Darurat',
                  style: palette.sectionTitleStyle,
                ),
                SizedBox(height: palette.itemSpacing + 2),
                TextField(
                  key: const Key('contact-name-input'),
                  controller: _nameCtrl,
                  style: palette.bodyStyle(17),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Nama Kontak',
                    hintText: 'Contoh: Pak Joko / Mbak Rina',
                  ),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                Text('Hubungan', style: palette.bodyStyle(16).copyWith(fontWeight: FontWeight.w800)),
                SizedBox(height: palette.itemSpacing),
                ElderSegmentedTabs<String>(
                  selectedValue: _relation,
                  palette: palette,
                  onChanged: (String rel) => setState(() => _relation = rel),
                  items: _relationChips
                      .map(
                        (String rel) => ElderSegmentedTabItem<String>(
                          value: rel,
                          label: rel,
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                TextField(
                  key: const Key('contact-phone-input'),
                  controller: _phoneCtrl,
                  style: palette.tabularNumberStyle(baseSize: 17, weight: FontWeight.w700),
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP / WA',
                    hintText: 'Contoh: 0812-3344-5566',
                  ),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Jadikan Kontak Utama (Paling Atas)',
                        style: palette.bodyStyle(16),
                      ),
                    ),
                    Switch(
                      value: _markPrimary,
                      onChanged: (bool val) => setState(() => _markPrimary = val),
                      activeThumbColor: palette.primaryBlue,
                    ),
                  ],
                ),
                SizedBox(height: palette.itemSpacing + 2),
                if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Isi Nama Kontak dan Nomor HP agar dapat disimpan.',
                      style: palette.bodyStyle(16).copyWith(color: palette.dangerRed),
                    ),
                  ),
                AccessibleButton(
                  key: const Key('contact-save-button'),
                  label: 'Simpan Kontak Darurat',
                  icon: Icons.check_circle_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: (_nameCtrl.text.trim().isNotEmpty &&
                          _phoneCtrl.text.trim().isNotEmpty)
                      ? () async {
                          if (_editingContact == null) {
                            await widget.controller.addEmergencyContact(
                              nama: _nameCtrl.text,
                              hubungan: _relation,
                              nomorHp: _phoneCtrl.text,
                              utama: _markPrimary,
                            );
                          } else {
                            await widget.controller.updateEmergencyContact(
                              _editingContact!.copyWith(
                                nama: _nameCtrl.text.trim(),
                                hubungan: _relation,
                                nomorHp: _phoneCtrl.text.trim(),
                                utama: _markPrimary,
                              ),
                            );
                          }
                          if (mounted) setState(() => _showContactForm = false);
                        }
                      : null,
                ),
                SizedBox(height: palette.itemSpacing),
                AccessibleButton(
                  label: 'Batal',
                  palette: palette,
                  variant: AccessibleButtonVariant.secondary,
                  onPressed: () => setState(() => _showContactForm = false),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.sectionSpacing),
        ],

        for (int i = 0; i < contacts.length; i++) ...<Widget>[
          Builder(
            builder: (BuildContext context) {
              final EmergencyContact contact = contacts[i];
              return ElderSectionCard(
                palette: palette,
                borderColor: contact.utama ? palette.emerald : palette.border,
                borderWidth:
                    contact.utama ? palette.activeBorderWidth : palette.borderWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          '${contact.nama} (${contact.hubungan})',
                          style: palette.cardTitleStyle,
                        ),
                        if (contact.utama)
                          StatusBadge(
                            label: 'Kontak Utama',
                            palette: palette,
                            tone: StatusTone.success,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contact.nomorHp,
                      style: palette.tabularNumberStyle(
                        baseSize: 17,
                        weight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: palette.itemSpacing + 2),
                    AccessibleButton(
                      key: Key('call-contact-${contact.id}'),
                      label: 'Telepon ${contact.nama}',
                      icon: Icons.call_rounded,
                      palette: palette,
                      variant: contact.utama
                          ? AccessibleButtonVariant.primary
                          : AccessibleButtonVariant.amber,
                      onPressed: () =>
                          _confirmAndDial(context, palette, contact.nama, contact.nomorHp),
                    ),
                    SizedBox(height: palette.itemSpacing),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (!contact.utama) ...<Widget>[
                          ElderCompactButton(
                            label: 'Jadikan Kontak Utama',
                            icon: Icons.star_outline_rounded,
                            palette: palette,
                            fullWidth: true,
                            tone: ElderCompactTone.primarySoft,
                            onPressed: () =>
                                widget.controller.setPrimaryContact(contact.id),
                          ),
                          SizedBox(height: palette.itemSpacing),
                        ],
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: ElderCompactButton(
                                key: Key('edit-contact-${contact.id}'),
                                label: 'Ubah',
                                icon: Icons.edit_rounded,
                                palette: palette,
                                fullWidth: true,
                                tone: ElderCompactTone.neutral,
                                onPressed: () => _openEditContact(contact),
                              ),
                            ),
                            SizedBox(width: palette.itemSpacing),
                            Expanded(
                              child: ElderCompactButton(
                                key: Key('delete-contact-${contact.id}'),
                                label: 'Hapus',
                                icon: Icons.delete_outline_rounded,
                                palette: palette,
                                fullWidth: true,
                                tone: ElderCompactTone.dangerSoft,
                                onPressed: () =>
                                    _deleteWithConfirm(context, palette, contact),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: palette.itemSpacing + 2),
        ],

        AccessibleButton(
          key: const Key('sos-call-165-button'),
          label: 'Hubungi BPJS Resmi (165)',
          icon: Icons.headset_mic_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.amber,
          onPressed: () =>
              _confirmAndDial(context, palette, 'BPJS Care Center 165', '165'),
        ),
        SizedBox(height: palette.itemSpacing),
        AccessibleButton(
          key: const Key('sos-call-119-button'),
          label: 'Darurat Medis / IGD (119)',
          icon: Icons.emergency_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.danger,
          onPressed: () => _confirmAndDial(
            context,
            palette,
            'Darurat Ambulans / IGD 119',
            '119',
          ),
        ),
      ],
    );
  }

  Future<void> _deleteWithConfirm(
    BuildContext context,
    JknPalette palette,
    EmergencyContact contact,
  ) async {
    final bool ok = await showElderConfirmDialog(
      context: context,
      palette: palette,
      title: 'Hapus Kontak Darurat?',
      message:
          'Anda akan menghapus ${contact.nama} (${contact.hubungan}) dari daftar kontak darurat.',
      confirmLabel: 'Ya, Hapus Kontak',
      cancelLabel: 'Batal, Simpan Kontak',
      isDanger: true,
    );
    if (ok) {
      await widget.controller.deleteEmergencyContact(contact.id);
    }
  }

  Widget _buildScreeningTab(JknPalette palette) {
    final ScreeningResult? result = widget.controller.account.lastScreening;
    final int remainingCount = _answers.where((bool? a) => a == null).length;
    final bool allAnswered = remainingCount == 0;

    return ElderSectionCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.monitor_heart_rounded, color: palette.primaryBlue, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Cek Kesehatan Mandiri Lansia', style: palette.sectionTitleStyle),
              ),
            ],
          ),
          SizedBox(height: palette.itemSpacing + 2),

          if (result != null && !_showScreeningForm) ...<Widget>[
            Container(
              key: const Key('screening-result-card'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceSoft,
                borderRadius: BorderRadius.circular(palette.controlRadius),
                border: Border.all(color: palette.border, width: palette.borderWidth),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  StatusBadge(
                    label: 'Hasil Skrining: ${screeningRiskLabel(result.kategori)}',
                    palette: palette,
                    tone: switch (result.kategori) {
                      ScreeningRisk.rendah => StatusTone.success,
                      ScreeningRisk.sedang => StatusTone.warning,
                      ScreeningRisk.tinggi => StatusTone.danger,
                    },
                  ),
                  SizedBox(height: palette.itemSpacing),
                  Text(result.ringkasan, style: palette.cardTitleStyle),
                  const SizedBox(height: 4),
                  Text(result.saran, style: palette.bodyStyle(16)),
                  const SizedBox(height: 6),
                  Text('Diisi pada: ${result.tanggalLabel}', style: palette.mutedStyle(16)),
                ],
              ),
            ),
            SizedBox(height: palette.itemSpacing + 4),
            AccessibleButton(
              label: 'Isi Ulang Cek Kesehatan',
              palette: palette,
              variant: AccessibleButtonVariant.secondary,
              onPressed: () => setState(() => _showScreeningForm = true),
            ),
          ] else ...<Widget>[
            Text(
              'Jawab 4 pertanyaan singkat di bawah ini:',
              style: palette.mutedStyle(16),
            ),
            SizedBox(height: palette.itemSpacing + 2),
            for (int i = 0; i < _screeningQuestions.length; i++) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surfaceSoft,
                  borderRadius: BorderRadius.circular(palette.controlRadius),
                  border: Border.all(
                    color: _answers[i] == null ? palette.border : palette.primaryBlue,
                    width: palette.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text('${i + 1}. ${_screeningQuestions[i]}', style: palette.bodyStyle(16)),
                    SizedBox(height: palette.itemSpacing),
                    ElderChoiceCard(
                      key: Key('screening-q$i-yes'),
                      title: 'Ya',
                      selected: _answers[i] == true,
                      palette: palette,
                      onTap: () => setState(() => _answers[i] = true),
                    ),
                    SizedBox(height: palette.itemSpacing),
                    ElderChoiceCard(
                      key: Key('screening-q$i-no'),
                      title: 'Tidak',
                      selected: _answers[i] == false,
                      palette: palette,
                      onTap: () => setState(() => _answers[i] = false),
                    ),
                  ],
                ),
              ),
              SizedBox(height: palette.itemSpacing + 2),
            ],
            if (!allAnswered)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'Masih ada $remainingCount pertanyaan belum dipilih (Ya atau Tidak).',
                  style: palette.bodyStyle(16).copyWith(color: palette.dangerRed),
                ),
              ),
            AccessibleButton(
              key: const Key('screening-submit-button'),
              label: allAnswered
                  ? 'Lihat Hasil Skrining'
                  : 'Jawab Semua 4 Pertanyaan Dulu',
              icon: Icons.check_circle_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.primary,
              onPressed: allAnswered ? _submitScreening : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFaqTab(JknPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < simpleFaqs.length; i++) ...<Widget>[
          Builder(
            builder: (_) {
              final FaqItem item = simpleFaqs[i];
              final bool isOpen = _openFaqId == item.id;
              final BorderRadius radius = BorderRadius.circular(palette.cardRadius);
              return Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: radius,
                  border: Border.all(
                    color: isOpen ? palette.primaryBlue : palette.border,
                    width: isOpen ? palette.activeBorderWidth : palette.borderWidth,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    InkWell(
                      onTap: () => setState(() => _openFaqId = isOpen ? null : item.id),
                      child: Padding(
                        padding: palette.cardPadding,
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(item.pertanyaan, style: palette.cardTitleStyle),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isOpen
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: palette.primaryBlue,
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isOpen)
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: palette.border, width: palette.borderWidth),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(item.jawaban, style: palette.bodyStyle(16)),
                            SizedBox(height: palette.itemSpacing + 2),
                            ElderCompactButton(
                              label: widget.controller.isSpeaking
                                  ? 'Hentikan Suara'
                                  : 'Bacakan Jawaban',
                              icon: widget.controller.isSpeaking
                                  ? Icons.stop_circle_rounded
                                  : Icons.volume_up_rounded,
                              palette: palette,
                              tone: widget.controller.isSpeaking
                                  ? ElderCompactTone.amberSoft
                                  : ElderCompactTone.primarySoft,
                              onPressed: () {
                                if (widget.controller.isSpeaking) {
                                  widget.controller.stopVoice();
                                } else {
                                  widget.controller.speak('${item.pertanyaan}. ${item.jawaban}');
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          if (i < simpleFaqs.length - 1) SizedBox(height: palette.itemSpacing + 2),
        ],
      ],
    );
  }
}
