import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/elder_choice_card.dart';
import '../widgets/elder_pin_pad.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/status_badge.dart';

/// Guided 4-Step Elder & Caregiver Account Registration Wizard with:
/// - Standardized [ElderChoiceCard] and [ElderPinPad]
/// - [PopScope] exit confirmation when form has unsaved progress
/// - Human-readable validation reasons when Next/Finish buttons are disabled.
class RegisterWizardScreen extends StatefulWidget {
  const RegisterWizardScreen({
    super.key,
    required this.controller,
    required this.palette,
    required this.onCancel,
  });

  final JknController controller;
  final JknPalette palette;
  final VoidCallback onCancel;

  @override
  State<RegisterWizardScreen> createState() => _RegisterWizardScreenState();
}

class _RegisterWizardScreenState extends State<RegisterWizardScreen> {
  int _step = 1;
  RegistrationHelper _helperRole = RegistrationHelper.keluarga;

  final TextEditingController _namaCtrl = TextEditingController();
  final TextEditingController _nikCtrl = TextEditingController();
  final TextEditingController _kartuCtrl = TextEditingController();
  final TextEditingController _tglLahirCtrl = TextEditingController();
  final TextEditingController _alamatCtrl = TextEditingController();
  FktpDirectoryItem _selectedFaskes = fktpChoices.first;

  final TextEditingController _pendampingNamaCtrl = TextEditingController();
  final TextEditingController _pendampingHubCtrl =
      TextEditingController(text: 'Anak Kandung');
  final TextEditingController _pendampingHpCtrl = TextEditingController();

  String _pin = '';

  bool get _hasDraftData =>
      _step > 1 ||
      _namaCtrl.text.trim().isNotEmpty ||
      _nikCtrl.text.trim().isNotEmpty ||
      _kartuCtrl.text.trim().isNotEmpty ||
      _pendampingNamaCtrl.text.trim().isNotEmpty ||
      _pin.isNotEmpty;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nikCtrl.dispose();
    _kartuCtrl.dispose();
    _tglLahirCtrl.dispose();
    _alamatCtrl.dispose();
    _pendampingNamaCtrl.dispose();
    _pendampingHubCtrl.dispose();
    _pendampingHpCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleBackOrExit(BuildContext context) async {
    if (_step > 1) {
      setState(() => _step -= 1);
      return;
    }
    if (!_hasDraftData) {
      widget.onCancel();
      return;
    }
    final bool confirmLeave = await showElderConfirmDialog(
      context: context,
      palette: widget.palette,
      title: 'Keluar dari Pendaftaran?',
      message: 'Isian pendaftaran Anda belum disimpan dan akan terhapus jika keluar.',
      confirmLabel: 'Ya, Keluar Pendaftaran',
      cancelLabel: 'Lanjutkan Mengisi',
      isDanger: true,
      icon: Icons.warning_amber_rounded,
    );
    if (confirmLeave) {
      widget.onCancel();
    }
  }

  void _fillSamplePatient() {
    widget.controller.feedback();
    setState(() {
      _namaCtrl.text = 'HENDRA WIJAYA';
      _nikCtrl.text = '3311091205570002';
      _kartuCtrl.text = '0002499881721';
      _tglLahirCtrl.text = '12 Mei 1957';
      _alamatCtrl.text = 'Jl. Cempaka Indah No. 8, Kartasura';
      _selectedFaskes = fktpChoices.first;
    });
  }

  void _fillSampleCompanion() {
    widget.controller.feedback();
    setState(() {
      _pendampingNamaCtrl.text = 'Andi Wijaya';
      _pendampingHubCtrl.text = 'Anak Kandung';
      _pendampingHpCtrl.text = '0813-2244-8899';
    });
  }

  Future<void> _submitFinal() async {
    await widget.controller.completeRegistration(
      helperRole: _helperRole,
      nama: _namaCtrl.text,
      nik: _nikCtrl.text,
      nomorKartu: _kartuCtrl.text,
      tanggalLahir: _tglLahirCtrl.text,
      alamat: _alamatCtrl.text,
      faskes: _selectedFaskes,
      namaPendamping: _pendampingNamaCtrl.text,
      hubunganPendamping: _pendampingHubCtrl.text,
      teleponPendamping: _pendampingHpCtrl.text,
      pinCode: _pin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) {
          _handleBackOrExit(context);
        }
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(
                  bottom: BorderSide(color: palette.border, width: palette.borderWidth),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          ElderCompactButton(
                            label: _step > 1 ? 'Kembali' : 'Tutup',
                            icon: Icons.arrow_back_rounded,
                            palette: palette,
                            tone: ElderCompactTone.neutral,
                            onPressed: () => _handleBackOrExit(context),
                          ),
                          StatusBadge(
                            label: 'Langkah $_step dari 4',
                            palette: palette,
                            tone: StatusTone.info,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Daftar Akun Baru', style: palette.pageTitleStyle),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(palette.badgeRadius),
                    child: LinearProgressIndicator(
                      value: _step / 4,
                      minHeight: 10,
                      backgroundColor: palette.surfaceSoft,
                      color: palette.emerald,
                    ),
                  ),
                  SizedBox(height: palette.sectionSpacing),
                  if (_step == 1) _buildStep1(palette),
                  if (_step == 2) _buildStep2(palette),
                  if (_step == 3) _buildStep3(palette),
                  if (_step == 4) _buildStep4(palette),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(JknPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Siapa yang Sedang Mengisi Pendaftaran?', style: palette.sectionTitleStyle),
        const SizedBox(height: 6),
        Text(
          'Kami menyesuaikan bahasa panduan agar terasa nyaman dan tidak membingungkan.',
          style: palette.mutedStyle(16),
        ),
        SizedBox(height: palette.itemSpacing + 4),
        ElderChoiceCard(
          key: const Key('reg-helper-keluarga'),
          title: 'Ditemani Anak / Keluarga',
          subtitle: 'Keluarga membantu mengetik data peserta lansia',
          icon: Icons.family_restroom_rounded,
          selected: _helperRole == RegistrationHelper.keluarga,
          palette: palette,
          onTap: () => setState(() => _helperRole = RegistrationHelper.keluarga),
        ),
        SizedBox(height: palette.itemSpacing),
        ElderChoiceCard(
          key: const Key('reg-helper-petugas'),
          title: 'Dibantu Petugas Klinik / Puskesmas',
          subtitle: 'Petugas membantu aktivasi awal akun JKN',
          icon: Icons.local_hospital_rounded,
          selected: _helperRole == RegistrationHelper.petugas,
          palette: palette,
          onTap: () => setState(() => _helperRole = RegistrationHelper.petugas),
        ),
        SizedBox(height: palette.itemSpacing),
        ElderChoiceCard(
          key: const Key('reg-helper-mandiri'),
          title: 'Saya Lansia Mengisi Sendiri',
          subtitle: 'Panduan lebih pelan dengan tombol contoh data',
          icon: Icons.elderly_rounded,
          selected: _helperRole == RegistrationHelper.mandiri,
          palette: palette,
          onTap: () => setState(() => _helperRole = RegistrationHelper.mandiri),
        ),
        SizedBox(height: palette.sectionSpacing),
        AccessibleButton(
          key: const Key('reg-next-1'),
          label: 'Lanjut ke Data KTP & BPJS',
          icon: Icons.arrow_forward_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: () => setState(() => _step = 2),
        ),
      ],
    );
  }

  Widget _buildStep2(JknPalette palette) {
    final bool hasNama = _namaCtrl.text.trim().isNotEmpty;
    final bool hasNik = _nikCtrl.text.trim().length >= 8;
    final bool hasKartu = _kartuCtrl.text.trim().length >= 6;
    final bool canProceed = hasNama && hasNik && hasKartu;

    final List<String> missing = <String>[
      if (!hasNama) 'Nama Lengkap',
      if (!hasNik) 'NIK minimal 8 angka',
      if (!hasKartu) 'Nomor Kartu BPJS minimal 6 angka',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Data Kartu Peserta Lansia', style: palette.sectionTitleStyle),
        SizedBox(height: palette.itemSpacing),
        ElderCompactButton(
          key: const Key('reg-fill-sample-patient'),
          label: 'Isi Contoh Data (Simulasi)',
          icon: Icons.auto_fix_high_rounded,
          palette: palette,
          fullWidth: true,
          tone: ElderCompactTone.primarySoft,
          onPressed: _fillSamplePatient,
        ),
        SizedBox(height: palette.itemSpacing + 4),
        TextField(
          key: const Key('reg-input-nama'),
          controller: _namaCtrl,
          style: palette.bodyStyle(17),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap Sesuai KTP',
            hintText: 'Contoh: HENDRA WIJAYA',
          ),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        TextField(
          key: const Key('reg-input-nik'),
          controller: _nikCtrl,
          style: palette.tabularNumberStyle(baseSize: 17, weight: FontWeight.w700),
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nomor Induk Kependudukan (NIK)',
            hintText: '16 angka di KTP',
          ),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        TextField(
          key: const Key('reg-input-kartu'),
          controller: _kartuCtrl,
          style: palette.tabularNumberStyle(baseSize: 17, weight: FontWeight.w700),
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nomor Kartu BPJS / JKN',
            hintText: '13 angka di kartu BPJS',
          ),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        TextField(
          controller: _tglLahirCtrl,
          style: palette.bodyStyle(17),
          decoration: const InputDecoration(
            labelText: 'Tanggal Lahir',
            hintText: 'Contoh: 12 Mei 1957',
          ),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        TextField(
          controller: _alamatCtrl,
          style: palette.bodyStyle(17),
          decoration: const InputDecoration(
            labelText: 'Alamat Rumah Saat Ini',
            hintText: 'Nama jalan, RT/RW, Kecamatan',
          ),
        ),
        SizedBox(height: palette.sectionSpacing),
        Text('Pilih Puskesmas / Klinik Utama:', style: palette.cardTitleStyle),
        SizedBox(height: palette.itemSpacing),
        for (int i = 0; i < fktpChoices.length; i++) ...<Widget>[
          ElderChoiceCard(
            title: fktpChoices[i].nama,
            subtitle: '${fktpChoices[i].alamat} • Telp ${fktpChoices[i].telepon}',
            icon: Icons.local_hospital_outlined,
            selected: _selectedFaskes.id == fktpChoices[i].id,
            palette: palette,
            onTap: () => setState(() => _selectedFaskes = fktpChoices[i]),
          ),
          if (i < fktpChoices.length - 1) SizedBox(height: palette.itemSpacing),
        ],
        SizedBox(height: palette.sectionSpacing),
        if (!canProceed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Lengkapi dulu: ${missing.join(', ')}.',
              style: palette.bodyStyle(16).copyWith(color: palette.dangerRed),
            ),
          ),
        AccessibleButton(
          key: const Key('reg-next-2'),
          label: 'Lanjut ke Kontak Keluarga',
          icon: Icons.arrow_forward_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: canProceed ? () => setState(() => _step = 3) : null,
        ),
      ],
    );
  }

  Widget _buildStep3(JknPalette palette) {
    final bool hasNama = _pendampingNamaCtrl.text.trim().isNotEmpty;
    final bool hasHp = _pendampingHpCtrl.text.trim().isNotEmpty;
    final bool canProceed = hasNama && hasHp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Kontak Darurat & Pendamping', style: palette.sectionTitleStyle),
        const SizedBox(height: 6),
        Text(
          'Nomor ini akan diletakkan paling depan di tombol Telepon Keluarga.',
          style: palette.mutedStyle(16),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        ElderCompactButton(
          key: const Key('reg-fill-sample-companion'),
          label: 'Isi Contoh Kontak Keluarga (Simulasi)',
          icon: Icons.auto_fix_high_rounded,
          palette: palette,
          fullWidth: true,
          tone: ElderCompactTone.primarySoft,
          onPressed: _fillSampleCompanion,
        ),
        SizedBox(height: palette.itemSpacing + 4),
        TextField(
          key: const Key('reg-input-pendamping-nama'),
          controller: _pendampingNamaCtrl,
          style: palette.bodyStyle(17),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Nama Keluarga / Pendamping',
            hintText: 'Contoh: Andi Wijaya',
          ),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        TextField(
          controller: _pendampingHubCtrl,
          style: palette.bodyStyle(17),
          decoration: const InputDecoration(
            labelText: 'Hubungan Keluarga',
            hintText: 'Anak Kandung / Menantu / Cucu',
          ),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        TextField(
          key: const Key('reg-input-pendamping-hp'),
          controller: _pendampingHpCtrl,
          style: palette.tabularNumberStyle(baseSize: 17, weight: FontWeight.w700),
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Nomor HP Aktif (WhatsApp / Telepon)',
            hintText: 'Contoh: 0813-2244-8899',
          ),
        ),
        SizedBox(height: palette.sectionSpacing),
        if (!canProceed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Isi Nama Keluarga dan Nomor HP Aktif agar tombol Lanjut aktif.',
              style: palette.bodyStyle(16).copyWith(color: palette.dangerRed),
            ),
          ),
        AccessibleButton(
          key: const Key('reg-next-3'),
          label: 'Lanjut Buat PIN 6 Angka',
          icon: Icons.arrow_forward_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: canProceed ? () => setState(() => _step = 4) : null,
        ),
      ],
    );
  }

  Widget _buildStep4(JknPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: palette.itemSpacing,
          runSpacing: palette.itemSpacing,
          children: <Widget>[
            Text('Buat PIN 6 Angka', style: palette.sectionTitleStyle),
            ElderCompactButton(
              key: const Key('reg-fill-sample-pin'),
              label: 'Contoh PIN (Simulasi)',
              icon: Icons.auto_fix_high_rounded,
              palette: palette,
              tone: ElderCompactTone.primarySoft,
              onPressed: () {
                widget.controller.feedback();
                setState(() => _pin = '120557');
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Misalnya tanggal lahir (contoh: 120557) agar mudah diingat.',
          style: palette.mutedStyle(16),
        ),
        SizedBox(height: palette.itemSpacing + 4),
        ElderPinPad(
          pin: _pin,
          palette: palette,
          initialObscured: false,
          allowVisibilityToggle: true,
          toggleButtonKey: const Key('reg-pin-visibility-toggle'),
          onDigit: (String d) {
            if (_pin.length >= 6) return;
            widget.controller.feedback();
            setState(() => _pin += d);
          },
          onBackspace: () {
            if (_pin.isEmpty) return;
            widget.controller.feedback();
            setState(() => _pin = _pin.substring(0, _pin.length - 1));
          },
          onClear: () {
            widget.controller.feedback();
            setState(() => _pin = '');
          },
        ),
        SizedBox(height: palette.sectionSpacing),
        if (_pin.length < 6)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Masukkan ${6 - _pin.length} angka PIN lagi untuk mengaktifkan akun.',
              style: palette.bodyStyle(16).copyWith(color: palette.dangerRed),
            ),
          ),
        AccessibleButton(
          key: const Key('reg-submit-finish'),
          label: 'Selesai & Aktifkan Akun',
          icon: Icons.check_circle_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: _pin.length == 6 ? _submitFinal : null,
        ),
      ],
    );
  }
}
