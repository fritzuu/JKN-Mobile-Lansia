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

  bool _manageContactsMode = false;

  final List<bool?> _answers = <bool?>[null, null, null, null];
  bool _showScreeningForm = true;

  String? _openFaqId;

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

  Future<void> _openContactSheet(
    BuildContext context, {
    EmergencyContact? editingContact,
    required int totalContacts,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return ListenableBuilder(
          listenable: widget.controller,
          builder: (_, _) {
            final JknPalette livePalette = JknPalette.fromPrefs(widget.controller.prefs);
            return _EmergencyContactFormSheet(
              palette: livePalette,
              controller: widget.controller,
              editingContact: editingContact,
              totalContacts: totalContacts,
            );
          },
        );
      },
    );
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
    final List<EmergencyContact> contacts =
        normalizeEmergencyContacts(widget.controller.account.emergencyContacts);
    final EmergencyContact? primaryContact = contacts.isNotEmpty ? contacts.first : null;
    final List<EmergencyContact> secondaryContacts =
        contacts.length > 1 ? contacts.sublist(1) : const <EmergencyContact>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // ZONA 1A: Kontak Keluarga Utama (#1 Hero Card)
        if (primaryContact != null)
          _buildContactCard(
            context: context,
            palette: palette,
            contact: primaryContact,
            totalContacts: contacts.length,
            isPrimaryHero: true,
          )
        else
          ElderSectionCard(
            palette: palette,
            borderColor: palette.amber,
            borderWidth: palette.activeBorderWidth,
            backgroundColor: palette.warmAntiGlare ? const Color(0xFFFAF0D7) : const Color(0xFFFFFBEB),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('Belum Ada Kontak Keluarga', style: palette.cardTitleStyle),
                const SizedBox(height: 6),
                Text(
                  'Tambahkan nomor anak atau pendamping agar bisa ditelepon dengan 1 ketukan.',
                  style: palette.bodyStyle(16),
                ),
                SizedBox(height: palette.itemSpacing + 2),
                AccessibleButton(
                  key: const Key('sos-empty-add-contact-button'),
                  label: 'Tambah Kontak Utama Sekarang',
                  icon: Icons.person_add_alt_1_rounded,
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () => _openContactSheet(context, totalContacts: 0),
                ),
              ],
            ),
          ),

        SizedBox(height: palette.sectionSpacing),

        // ZONA 1B: Jalur Darurat Resmi (119 paling atas, 165 di bawahnya)
        ElderSectionCard(
          palette: palette,
          borderColor: palette.dangerRed,
          borderWidth: palette.activeBorderWidth,
          backgroundColor: palette.warmAntiGlare ? const Color(0xFFFAE6E6) : const Color(0xFFFEF2F2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Layanan Darurat Resmi 24 Jam',
                style: palette.cardTitleStyle.copyWith(color: palette.dangerRed),
              ),
              const SizedBox(height: 4),
              Text(
                'Jika sesak napas, nyeri dada, pingsan, atau butuh ambulans segera:',
                style: palette.bodyStyle(16),
              ),
              SizedBox(height: palette.itemSpacing + 2),
              AccessibleButton(
                key: const Key('sos-call-119-button'),
                label: 'DARURAT MEDIS / IGD (119)',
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
              SizedBox(height: palette.itemSpacing),
              AccessibleButton(
                key: const Key('sos-call-165-button'),
                label: 'Hubungi BPJS Resmi (165)',
                icon: Icons.headset_mic_rounded,
                palette: palette,
                variant: AccessibleButtonVariant.amber,
                onPressed: () =>
                    _confirmAndDial(context, palette, 'BPJS Care Center 165', '165'),
              ),
            ],
          ),
        ),

        SizedBox(height: palette.sectionSpacing),

        // ZONA 2: Daftar Kontak Cadangan (tanpa clutter Ubah/Hapus di mode normal)
        Text(
          'Kontak Cadangan (${secondaryContacts.length})',
          style: palette.sectionTitleStyle,
        ),
        const SizedBox(height: 4),
        Text(
          'Dihubungi apabila kontak utama sedang tidak menjawab.',
          style: palette.mutedStyle(16),
        ),
        SizedBox(height: palette.itemSpacing + 2),

        if (_manageContactsMode) ...<Widget>[
          ElderSectionCard(
            palette: palette,
            borderColor: palette.primaryBlue,
            borderWidth: palette.activeBorderWidth,
            backgroundColor: palette.surfaceSoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Mode Atur Kontak Aktif',
                  style: palette.cardTitleStyle.copyWith(color: palette.primaryBlue),
                ),
                const SizedBox(height: 4),
                Text(
                  'Anda dapat memindahkan kontak ke Prioritas #1, mengubah nomor, atau menghapus kontak.',
                  style: palette.bodyStyle(16),
                ),
                SizedBox(height: palette.itemSpacing),
                ElderCompactButton(
                  key: const Key('sos-finish-manage-button'),
                  label: 'Selesai Mengatur',
                  icon: Icons.check_rounded,
                  palette: palette,
                  fullWidth: true,
                  tone: ElderCompactTone.primarySoft,
                  onPressed: () => setState(() => _manageContactsMode = false),
                ),
              ],
            ),
          ),
          SizedBox(height: palette.itemSpacing + 2),
        ],

        if (secondaryContacts.isEmpty)
          ElderSectionCard(
            palette: palette,
            child: Text(
              contacts.isEmpty
                  ? 'Belum ada kontak cadangan tersimpan.'
                  : 'Baru ada 1 kontak utama. Anda atau pendamping dapat menambah kontak cadangan di bawah.',
              style: palette.bodyStyle(16),
            ),
          )
        else
          for (final EmergencyContact contact in secondaryContacts) ...<Widget>[
            _buildContactCard(
              context: context,
              palette: palette,
              contact: contact,
              totalContacts: contacts.length,
              isPrimaryHero: false,
            ),
            SizedBox(height: palette.itemSpacing + 2),
          ],

        SizedBox(height: palette.itemSpacing),

        // ZONA 3: Kontrol Tambah & Mode Kelola Terpisah (Ramah Pendamping)
        ElderSectionCard(
          palette: palette,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Pengaturan Daftar Kontak',
                style: palette.cardTitleStyle,
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola daftar keluarga agar panggilan darurat tetap rapi dan bebas salah tekan.',
                style: palette.mutedStyle(16),
              ),
              SizedBox(height: palette.itemSpacing + 2),
              ElderCompactButton(
                key: const Key('sos-add-contact-button'),
                label: 'Tambah Kontak Keluarga',
                icon: Icons.person_add_alt_1_rounded,
                palette: palette,
                fullWidth: true,
                tone: ElderCompactTone.primarySoft,
                onPressed: () => _openContactSheet(context, totalContacts: contacts.length),
              ),
              if (contacts.isNotEmpty) ...<Widget>[
                SizedBox(height: palette.itemSpacing),
                ElderCompactButton(
                  key: const Key('sos-toggle-manage-button'),
                  label: _manageContactsMode
                      ? 'Selesai Mengatur Kontak'
                      : 'Atur / Ubah Kontak',
                  icon: _manageContactsMode ? Icons.check_rounded : Icons.tune_rounded,
                  palette: palette,
                  fullWidth: true,
                  tone: _manageContactsMode
                      ? ElderCompactTone.emeraldSoft
                      : ElderCompactTone.neutral,
                  onPressed: () => setState(() => _manageContactsMode = !_manageContactsMode),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactCard({
    required BuildContext context,
    required JknPalette palette,
    required EmergencyContact contact,
    required int totalContacts,
    required bool isPrimaryHero,
  }) {
    return ElderSectionCard(
      key: Key('contact-card-${contact.id}'),
      palette: palette,
      borderColor: isPrimaryHero ? palette.emerald : palette.border,
      borderWidth: isPrimaryHero ? palette.activeBorderWidth : palette.borderWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (isPrimaryHero) ...<Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                StatusBadge(
                  label: 'PRIORITAS #1 • KONTAK UTAMA',
                  icon: Icons.verified_user_rounded,
                  palette: palette,
                  tone: StatusTone.success,
                ),
              ],
            ),
            SizedBox(height: palette.itemSpacing),
          ],
          Text(
            '${contact.nama} (${contact.hubungan})',
            style: isPrimaryHero ? palette.sectionTitleStyle : palette.cardTitleStyle,
          ),
          const SizedBox(height: 4),
          Text(
            contact.nomorHp,
            style: palette.tabularNumberStyle(
              baseSize: isPrimaryHero ? 19 : 17,
              weight: FontWeight.w800,
            ),
          ),
          if (isPrimaryHero) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              'Ketuk tombol di bawah untuk langsung menelepon keluarga utama.',
              style: palette.mutedStyle(16),
            ),
          ],
          SizedBox(height: palette.itemSpacing + 2),
          AccessibleButton(
            key: Key('call-contact-${contact.id}'),
            label: isPrimaryHero
                ? 'Telepon ${contact.nama} Sekarang'
                : 'Telepon ${contact.nama}',
            icon: Icons.call_rounded,
            palette: palette,
            variant: isPrimaryHero
                ? AccessibleButtonVariant.primary
                : AccessibleButtonVariant.amber,
            onPressed: () => _confirmAndDial(context, palette, contact.nama, contact.nomorHp),
          ),
          if (_manageContactsMode) ...<Widget>[
            SizedBox(height: palette.itemSpacing + 2),
            if (!contact.utama) ...<Widget>[
              ElderCompactButton(
                key: Key('set-primary-${contact.id}'),
                label: 'Jadikan Prioritas #1 (Pindah ke Atas)',
                icon: Icons.vertical_align_top_rounded,
                palette: palette,
                fullWidth: true,
                tone: ElderCompactTone.primarySoft,
                onPressed: () => widget.controller.setPrimaryContact(contact.id),
              ),
              SizedBox(height: palette.itemSpacing),
            ],
            if (palette.isJumbo)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ElderCompactButton(
                    key: Key('edit-contact-${contact.id}'),
                    label: 'Ubah Data',
                    icon: Icons.edit_rounded,
                    palette: palette,
                    fullWidth: true,
                    tone: ElderCompactTone.neutral,
                    onPressed: () => _openContactSheet(
                      context,
                      editingContact: contact,
                      totalContacts: totalContacts,
                    ),
                  ),
                  SizedBox(height: palette.itemSpacing),
                  ElderCompactButton(
                    key: Key('delete-contact-${contact.id}'),
                    label: 'Hapus',
                    icon: Icons.delete_outline_rounded,
                    palette: palette,
                    fullWidth: true,
                    tone: ElderCompactTone.dangerSoft,
                    onPressed: () => _deleteWithConfirm(context, palette, contact),
                  ),
                ],
              )
            else
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElderCompactButton(
                      key: Key('edit-contact-${contact.id}'),
                      label: 'Ubah Data',
                      icon: Icons.edit_rounded,
                      palette: palette,
                      fullWidth: true,
                      tone: ElderCompactTone.neutral,
                      onPressed: () => _openContactSheet(
                        context,
                        editingContact: contact,
                        totalContacts: totalContacts,
                      ),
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
                      onPressed: () => _deleteWithConfirm(context, palette, contact),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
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

class _EmergencyContactFormSheet extends StatefulWidget {
  const _EmergencyContactFormSheet({
    required this.palette,
    required this.controller,
    required this.editingContact,
    required this.totalContacts,
  });

  final JknPalette palette;
  final JknController controller;
  final EmergencyContact? editingContact;
  final int totalContacts;

  @override
  State<_EmergencyContactFormSheet> createState() => _EmergencyContactFormSheetState();
}

class _EmergencyContactFormSheetState extends State<_EmergencyContactFormSheet> {
  static const List<String> _baseRelations = <String>[
    'Anak',
    'Pasangan',
    'Dokter',
    'Tetangga / RT',
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final List<String> _relationOptions;
  late String _relation;
  late bool _markPrimary;
  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final EmergencyContact? editing = widget.editingContact;
    _nameCtrl = TextEditingController(text: editing?.nama ?? '');
    _phoneCtrl = TextEditingController(text: editing?.nomorHp ?? '');

    final String initialRaw = (editing?.hubungan ?? 'Anak').trim();
    final String normalizedRelation = switch (initialRaw.toLowerCase()) {
      'tetangga' || 'tetangga / ketua rt' || 'tetangga / rt' => 'Tetangga / RT',
      _ => initialRaw.isEmpty ? 'Anak' : initialRaw,
    };
    _relationOptions = <String>[
      ..._baseRelations,
      if (!_baseRelations.contains(normalizedRelation)) normalizedRelation,
    ];
    _relation = normalizedRelation;
    _markPrimary = editing?.utama ?? (widget.totalContacts == 0);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  String? _validateInputs() {
    final String cleanName = _nameCtrl.text.trim();
    if (cleanName.length < 2) {
      return 'Isi nama kontak minimal 2 huruf (contoh: Ibu Sari).';
    }
    final String cleanPhone = _phoneCtrl.text.trim();
    final String digitsOnly = cleanPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length < 8 || digitsOnly.length > 16) {
      return 'Masukkan nomor HP atau telepon yang benar (8–16 angka).';
    }
    return null;
  }

  Future<void> _handleSave() async {
    if (_saving) return;
    final String? validationError = _validateInputs();
    if (validationError != null) {
      setState(() => _errorText = validationError);
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    final EmergencyContact? editing = widget.editingContact;
    if (editing == null) {
      await widget.controller.addEmergencyContact(
        nama: _nameCtrl.text.trim(),
        hubungan: _relation,
        nomorHp: _phoneCtrl.text.trim(),
        utama: _markPrimary,
      );
    } else {
      await widget.controller.updateEmergencyContact(
        editing.copyWith(
          nama: _nameCtrl.text.trim(),
          hubungan: _relation,
          nomorHp: _phoneCtrl.text.trim(),
          utama: _markPrimary,
        ),
      );
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildRelationGrid(JknPalette palette) {
    final List<Widget> rows = <Widget>[];
    if (palette.isJumbo) {
      for (final String rel in _relationOptions) {
        rows.add(
          _RelationOptionTile(
            label: rel,
            selected: _relation == rel,
            palette: palette,
            onTap: () => setState(() => _relation = rel),
          ),
        );
        if (rel != _relationOptions.last) {
          rows.add(SizedBox(height: palette.itemSpacing));
        }
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
    }

    for (int i = 0; i < _relationOptions.length; i += 2) {
      final String first = _relationOptions[i];
      final String? second =
          (i + 1 < _relationOptions.length) ? _relationOptions[i + 1] : null;
      rows.add(
        Row(
          children: <Widget>[
            Expanded(
              child: _RelationOptionTile(
                label: first,
                selected: _relation == first,
                palette: palette,
                onTap: () => setState(() => _relation = first),
              ),
            ),
            SizedBox(width: palette.itemSpacing),
            Expanded(
              child: second == null
                  ? const SizedBox.shrink()
                  : _RelationOptionTile(
                      label: second,
                      selected: _relation == second,
                      palette: palette,
                      onTap: () => setState(() => _relation = second),
                    ),
            ),
          ],
        ),
      );
      if (i + 2 < _relationOptions.length) {
        rows.add(SizedBox(height: palette.itemSpacing));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final bool isEditingCurrentPrimary =
        widget.editingContact?.utama == true && widget.totalContacts > 1;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(palette.cardRadius + 4)),
          border: Border.all(color: palette.border, width: palette.borderWidth),
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    widget.editingContact == null
                        ? 'Tambah Kontak Keluarga'
                        : 'Ubah Data: ${widget.editingContact!.nama}',
                    style: palette.pageTitleStyle,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: palette.surfaceSoft,
                  ),
                  icon: Icon(Icons.close_rounded, color: palette.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Isi nama dan nomor yang mudah dihubungi saat keadaan mendesak.',
              style: palette.mutedStyle(16),
            ),
            SizedBox(height: palette.sectionSpacing),

            if (_errorText != null) ...<Widget>[
              Container(
                key: const Key('contact-form-error'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.warmAntiGlare ? const Color(0xFFFAE6E6) : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(palette.controlRadius),
                  border: Border.all(color: palette.dangerRed, width: palette.activeBorderWidth),
                ),
                child: Text(
                  _errorText!,
                  style: palette.bodyStyle(16).copyWith(
                        color: palette.dangerRed,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              SizedBox(height: palette.itemSpacing + 2),
            ],

            TextField(
              key: const Key('contact-name-input'),
              controller: _nameCtrl,
              style: palette.bodyStyle(17),
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: const InputDecoration(
                labelText: 'Nama Panggilan / Lengkap',
                hintText: 'Contoh: Ibu Sari / Mas Andi',
              ),
            ),
            SizedBox(height: palette.sectionSpacing),

            Text(
              'Hubungan dengan Pasien',
              style: palette.bodyStyle(16).copyWith(fontWeight: FontWeight.w800),
            ),
            SizedBox(height: palette.itemSpacing),
            _buildRelationGrid(palette),
            SizedBox(height: palette.sectionSpacing),

            TextField(
              key: const Key('contact-phone-input'),
              controller: _phoneCtrl,
              style: palette.tabularNumberStyle(baseSize: 17, weight: FontWeight.w700),
              keyboardType: TextInputType.phone,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: const InputDecoration(
                labelText: 'Nomor HP / Telepon',
                hintText: 'Contoh: 0812-3344-5566',
              ),
            ),
            SizedBox(height: palette.sectionSpacing),

            if (isEditingCurrentPrimary)
              ElderChoiceCard(
                key: const Key('contact-primary-locked-card'),
                title: 'Sedang Menjadi Kontak Utama (#1)',
                subtitle:
                    'Untuk memindahkan prioritas utama, tekan "Jadikan Prioritas #1" pada kontak lain.',
                badgeLabel: 'UTAMA #1',
                badgeTone: StatusTone.success,
                icon: Icons.verified_user_rounded,
                selected: true,
                palette: palette,
                onTap: () {},
              )
            else
              ElderChoiceCard(
                key: const Key('contact-primary-choice'),
                title: 'Jadikan Kontak Utama (#1)',
                subtitle: 'Selalu tampil paling atas untuk panggilan darurat 1 ketukan.',
                badgeLabel: _markPrimary ? 'PRIORITAS #1' : null,
                badgeTone: StatusTone.success,
                icon: Icons.star_rounded,
                selected: _markPrimary,
                palette: palette,
                onTap: () => setState(() => _markPrimary = !_markPrimary),
              ),

            SizedBox(height: palette.sectionSpacing),
            AccessibleButton(
              key: const Key('contact-save-button'),
              label: 'Simpan Kontak Darurat',
              icon: Icons.check_circle_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.primary,
              onPressed: _saving ? null : _handleSave,
            ),
            SizedBox(height: palette.itemSpacing),
            AccessibleButton(
              label: 'Batal / Tutup',
              palette: palette,
              variant: AccessibleButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _RelationOptionTile extends StatelessWidget {
  const _RelationOptionTile({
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
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Hubungan $label',
      child: Material(
        color: selected ? palette.primaryBlue : palette.surfaceSoft,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: BoxConstraints(minHeight: palette.minButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? palette.deepNavy : palette.border,
                width: selected ? palette.activeBorderWidth : palette.borderWidth,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (selected) ...<Widget>[
                  const Icon(Icons.check_circle_rounded, size: 18, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: palette.bodyStyle(16).copyWith(
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : palette.textPrimary,
                          height: 1.2,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
