import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/status_badge.dart';

/// 3-in-1 Safety & Elderly Support Center matching Web HelpSosScreen 1:1:
/// - 3 Pill Tabs (`Darurat SOS | Cek Sehat | Panduan`, solid `#0A56B3` active)
/// - Darurat SOS: Header card -> `Kontak Darurat Anda` CRUD (UTAMA green border + 3-col controls) -> Amber `165` -> Red `119`
/// - Cek Sehat: Single white card with 4 yes/no screening questions matching exact Web clinical prompts
/// - Panduan: Expandable FAQ accordion list with `Bacakan Jawaban` button.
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

  // Health screening 4 questions matching Web exact text
  final List<bool?> _answers = <bool?>[null, null, null, null];
  bool _showScreeningForm = true;

  String? _openFaqId;

  static const List<String> _relationChips = <String>['Anak', 'Pasangan', 'Dokter', 'Tetangga'];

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
        tanggalLabel: '4 Desember 2026',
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
        // Web 3-Pill Category Selector (#0A56B3 active / #FFFFFF inactive)
        if (palette.isJumbo)
          Column(
            children: <Widget>[
              _SosTabPill(
                key: const Key('sos-tab-darurat'),
                label: 'Darurat SOS',
                selected: _subTab == 0,
                palette: palette,
                onTap: () => setState(() => _subTab = 0),
              ),
              const SizedBox(height: 6),
              _SosTabPill(
                key: const Key('sos-tab-skrining'),
                label: 'Cek Sehat',
                selected: _subTab == 1,
                palette: palette,
                onTap: () => setState(() => _subTab = 1),
              ),
              const SizedBox(height: 6),
              _SosTabPill(
                key: const Key('sos-tab-panduan'),
                label: 'Panduan',
                selected: _subTab == 2,
                palette: palette,
                onTap: () => setState(() => _subTab = 2),
              ),
            ],
          )
        else
          Row(
            children: <Widget>[
              Expanded(
                child: _SosTabPill(
                  key: const Key('sos-tab-darurat'),
                  label: 'Darurat SOS',
                  selected: _subTab == 0,
                  palette: palette,
                  onTap: () => setState(() => _subTab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SosTabPill(
                  key: const Key('sos-tab-skrining'),
                  label: 'Cek Sehat',
                  selected: _subTab == 1,
                  palette: palette,
                  onTap: () => setState(() => _subTab = 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SosTabPill(
                  key: const Key('sos-tab-panduan'),
                  label: 'Panduan',
                  selected: _subTab == 2,
                  palette: palette,
                  onTap: () => setState(() => _subTab = 2),
                ),
              ),
            ],
          ),
        const SizedBox(height: 14),

        if (_subTab == 0) _buildEmergencyTab(context, palette),
        if (_subTab == 1) _buildScreeningTab(palette),
        if (_subTab == 2) _buildFaqTab(palette),
      ],
    );
  }

  Widget _buildEmergencyTab(BuildContext context, JknPalette palette) {
    final List<EmergencyContact> contacts = widget.controller.account.emergencyContacts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Contacts Header Row + Tambah Kontak Pill matching Web
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Kontak Darurat Anda (${contacts.length})',
                style: palette.titleStyle(18),
              ),
            ),
            if (!_showContactForm)
              Material(
                key: const Key('sos-add-contact-button'),
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: _openAddContact,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF0A56B3), width: 2),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.add_rounded, size: 18, color: Color(0xFF0A56B3)),
                        SizedBox(width: 4),
                        Text(
                          'Tambah Kontak',
                          style: TextStyle(
                            fontSize: 14,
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
        const SizedBox(height: 10),

        if (_showContactForm) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF0A56B3), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _editingContact == null
                      ? 'Tambah Kontak Darurat Baru'
                      : 'Ubah Kontak Darurat',
                  style: palette.titleStyle(18),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('contact-name-input'),
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kontak',
                    hintText: 'Contoh: Pak Joko / Mbak Rina',
                  ),
                ),
                const SizedBox(height: 12),
                Text('Hubungan', style: palette.titleStyle(15)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _relationChips.map((String rel) {
                    final bool active = _relation == rel;
                    return ChoiceChip(
                      label: Text(rel),
                      selected: active,
                      selectedColor: const Color(0xFF0A56B3),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: active ? Colors.white : const Color(0xFF0F172A),
                      ),
                      onSelected: (_) => setState(() => _relation = rel),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('contact-phone-input'),
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP / WA',
                    hintText: 'Contoh: 0812-3344-5566',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Jadikan Kontak Utama (Paling Atas)',
                        style: palette.bodyStyle(15),
                      ),
                    ),
                    Switch(
                      value: _markPrimary,
                      onChanged: (bool val) => setState(() => _markPrimary = val),
                      activeThumbColor: const Color(0xFF0A56B3),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AccessibleButton(
                  key: const Key('contact-save-button'),
                  label: 'Simpan Kontak Darurat',
                  palette: palette,
                  variant: AccessibleButtonVariant.primary,
                  onPressed: () async {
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
                  },
                ),
                const SizedBox(height: 8),
                AccessibleButton(
                  label: 'Batal',
                  palette: palette,
                  variant: AccessibleButtonVariant.secondary,
                  onPressed: () => setState(() => _showContactForm = false),
                ),
              ],
            ),
          ),
        ],

        for (final EmergencyContact contact in contacts) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: contact.utama ? const Color(0xFF03543F) : palette.border,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      '${contact.nama} (${contact.hubungan})',
                      style: palette.titleStyle(18),
                    ),
                    if (contact.utama)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF03543F)),
                        ),
                        child: const Text(
                          'UTAMA',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF03543F),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  contact.nomorHp,
                  style: palette.bodyStyle(16).copyWith(fontFamily: 'monospace'),
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 10),
                if (palette.isJumbo)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _ContactActionChip(
                        label: contact.utama ? 'Prioritas #1' : 'Jadikan Utama',
                        color: const Color(0xFF0A56B3),
                        onTap: contact.utama
                            ? null
                            : () => widget.controller.setPrimaryContact(contact.id),
                      ),
                      const SizedBox(height: 6),
                      _ContactActionChip(
                        key: Key('edit-contact-${contact.id}'),
                        label: 'Ubah',
                        color: const Color(0xFF0F172A),
                        onTap: () => _openEditContact(contact),
                      ),
                      const SizedBox(height: 6),
                      _ContactActionChip(
                        key: Key('delete-contact-${contact.id}'),
                        label: 'Hapus',
                        color: const Color(0xFF991B1B),
                        onTap: () => _deleteWithConfirm(context, palette, contact),
                      ),
                    ],
                  )
                else
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _ContactActionChip(
                          label: contact.utama ? 'Prioritas #1' : 'Jadikan Utama',
                          color: const Color(0xFF0A56B3),
                          onTap: contact.utama
                              ? null
                              : () => widget.controller.setPrimaryContact(contact.id),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ContactActionChip(
                          key: Key('edit-contact-${contact.id}'),
                          label: 'Ubah',
                          color: const Color(0xFF0F172A),
                          onTap: () => _openEditContact(contact),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ContactActionChip(
                          key: Key('delete-contact-${contact.id}'),
                          label: 'Hapus',
                          color: const Color(0xFF991B1B),
                          onTap: () => _deleteWithConfirm(context, palette, contact),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 4),

        // Official BPJS 165 & Ambulans 119 at Bottom matching Web
        AccessibleButton(
          key: const Key('sos-call-165-button'),
          label: 'Hubungi BPJS Resmi (165)',
          icon: Icons.headset_mic_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.amber,
          onPressed: () =>
              _confirmAndDial(context, palette, 'BPJS Care Center 165', '165'),
        ),
        const SizedBox(height: 10),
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
      message: 'Anda akan menghapus ${contact.nama} (${contact.hubungan}) dari daftar kontak darurat.',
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

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.monitor_heart_rounded, color: Color(0xFF0A56B3)),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Cek Kesehatan Mandiri Lansia', style: palette.titleStyle(19)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (result != null && !_showScreeningForm) ...<Widget>[
            Container(
              key: const Key('screening-result-card'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  StatusBadge(
                    label:
                        'HASIL SKRINING: ${screeningRiskLabel(result.kategori).toUpperCase()}',
                    palette: palette,
                    tone: switch (result.kategori) {
                      ScreeningRisk.rendah => StatusTone.success,
                      ScreeningRisk.sedang => StatusTone.warning,
                      ScreeningRisk.tinggi => StatusTone.danger,
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(result.ringkasan, style: palette.titleStyle(17)),
                  const SizedBox(height: 4),
                  Text(result.saran, style: palette.bodyStyle(15)),
                  const SizedBox(height: 6),
                  Text('Diisi pada: ${result.tanggalLabel}', style: palette.mutedStyle(13.5)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AccessibleButton(
              label: 'Isi Ulang Cek Kesehatan',
              palette: palette,
              variant: AccessibleButtonVariant.secondary,
              onPressed: () => setState(() => _showScreeningForm = true),
            ),
          ] else ...<Widget>[
            Text(
              'Jawab 4 pertanyaan singkat di bawah ini (pengganti menu Skrining):',
              style: palette.mutedStyle(14.5),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < _screeningQuestions.length; i++) ...<Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('${i + 1}. ${_screeningQuestions[i]}', style: palette.bodyStyle(16)),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _AnswerChip(
                            key: Key('screening-q$i-yes'),
                            label: 'Ya',
                            selected: _answers[i] == true,
                            activeColor: const Color(0xFF0A56B3),
                            palette: palette,
                            onTap: () => setState(() => _answers[i] = true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _AnswerChip(
                            key: Key('screening-q$i-no'),
                            label: 'Tidak',
                            selected: _answers[i] == false,
                            activeColor: const Color(0xFF03543F),
                            palette: palette,
                            onTap: () => setState(() => _answers[i] = false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            AccessibleButton(
              key: const Key('screening-submit-button'),
              label: _answers.every((bool? a) => a != null)
                  ? 'Lihat Hasil Skrining'
                  : 'Jawab Semua 4 Pertanyaan Dulu',
              icon: Icons.check_circle_rounded,
              palette: palette,
              variant: AccessibleButtonVariant.primary,
              onPressed: _submitScreening,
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
        for (final FaqItem item in simpleFaqs) ...<Widget>[
          Builder(
            builder: (_) {
              final bool isOpen = _openFaqId == item.id;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    InkWell(
                      onTap: () => setState(() => _openFaqId = isOpen ? null : item.id),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(item.pertanyaan, style: palette.titleStyle(16)),
                            ),
                            Icon(
                              isOpen
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: const Color(0xFF0A56B3),
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isOpen)
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(item.jawaban, style: palette.mutedStyle(15)),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => widget.controller.speak(
                                '${item.pertanyaan}. ${item.jawaban}',
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFEFF6FF),
                                foregroundColor: const Color(0xFF0A56B3),
                                side: const BorderSide(color: Color(0xFF0A56B3)),
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: const Text('Bacakan Jawaban'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _ContactActionChip extends StatelessWidget {
  const _ContactActionChip({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? const Color(0xFFF8FAFC) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: onTap == null ? const Color(0xFFE2E8F0) : color,
              width: onTap == null ? 1.2 : 2,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: onTap == null ? const Color(0xFF334155) : color,
            ),
          ),
        ),
      ),
    );
  }
}

class _SosTabPill extends StatelessWidget {
  const _SosTabPill({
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
      color: selected ? const Color(0xFF0A56B3) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 54),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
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
              fontSize: 14.5 * palette.fontScaleFactor.clamp(1.0, 1.15),
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnswerChip extends StatelessWidget {
  const _AnswerChip({
    super.key,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? activeColor : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? activeColor : palette.border,
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
        ),
      ),
    );
  }
}
