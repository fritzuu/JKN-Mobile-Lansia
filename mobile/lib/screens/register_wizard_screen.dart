import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/status_badge.dart';

/// Guided 4-Step Elder & Caregiver Account Registration Wizard:
/// 1) Who is helping? (Keluarga / Petugas / Mandiri)
/// 2) Identity (Nama, NIK, No. Kartu JKN, Tanggal Lahir, Alamat, FKTP) + Isi Contoh Data
/// 3) Emergency Contact (Anak / Pendamping + HP) + Isi Contoh Kontak
/// 4) 6-Digit Large PIN Keypad -> SELESAI & AKTIFKAN AKUN.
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
  final TextEditingController _pendampingHubCtrl = TextEditingController(text: 'Anak Kandung');
  final TextEditingController _pendampingHpCtrl = TextEditingController();

  String _pin = '';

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

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.surface,
        leadingWidth: 118,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: TextButton.icon(
            onPressed: _step > 1 ? () => setState(() => _step -= 1) : widget.onCancel,
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(
              _step > 1 ? 'Kembali' : 'Tutup',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        title: Text('Daftar Akun Baru', style: palette.titleStyle(18)),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: StatusBadge(
                label: 'Langkah $_step dari 4',
                palette: palette,
                tone: StatusTone.info,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: <Widget>[
          // Step progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: _step / 4,
              minHeight: 10,
              backgroundColor: palette.surfaceSoft,
              color: palette.emerald,
            ),
          ),
          const SizedBox(height: 18),

          if (_step == 1) _buildStep1(palette),
          if (_step == 2) _buildStep2(palette),
          if (_step == 3) _buildStep3(palette),
          if (_step == 4) _buildStep4(palette),
        ],
      ),
    );
  }

  Widget _buildStep1(JknPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Siapa yang Sedang Mengisi Pendaftaran?', style: palette.titleStyle(21)),
        const SizedBox(height: 6),
        Text(
          'Kami menyesuaikan petunjuk agar mudah diikuti baik oleh lansia sendiri maupun keluarga yang menemani.',
          style: palette.mutedStyle(15),
        ),
        const SizedBox(height: 16),
        _HelperChoiceCard(
          key: const Key('reg-helper-keluarga'),
          title: 'Anak / Cucu / Keluarga Mendampingi',
          subtitle: 'Cara paling cepat & disarankan agar kontak darurat ikut tersimpan.',
          icon: Icons.family_restroom_rounded,
          selected: _helperRole == RegistrationHelper.keluarga,
          palette: palette,
          onTap: () => setState(() => _helperRole = RegistrationHelper.keluarga),
        ),
        const SizedBox(height: 10),
        _HelperChoiceCard(
          key: const Key('reg-helper-petugas'),
          title: 'Petugas Puskesmas / Kader Posyandu',
          subtitle: 'Bantu daftarkan peserta BPJS di loket atau posbindu lansia.',
          icon: Icons.local_hospital_rounded,
          selected: _helperRole == RegistrationHelper.petugas,
          palette: palette,
          onTap: () => setState(() => _helperRole = RegistrationHelper.petugas),
        ),
        const SizedBox(height: 10),
        _HelperChoiceCard(
          key: const Key('reg-helper-mandiri'),
          title: 'Saya Sendiri (Mandiri)',
          subtitle: 'Siapkan KTP atau kartu BPJS fisik di dekat Anda sebelum lanjut.',
          icon: Icons.person_rounded,
          selected: _helperRole == RegistrationHelper.mandiri,
          palette: palette,
          onTap: () => setState(() => _helperRole = RegistrationHelper.mandiri),
        ),
        const SizedBox(height: 22),
        AccessibleButton(
          key: const Key('reg-next-1'),
          label: 'Lanjut ke Data Diri',
          icon: Icons.arrow_forward_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: () => setState(() => _step = 2),
        ),
      ],
    );
  }

  Widget _buildStep2(JknPalette palette) {
    final bool canProceed = _namaCtrl.text.trim().isNotEmpty &&
        _nikCtrl.text.trim().length >= 8 &&
        _kartuCtrl.text.trim().length >= 6;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Data Kartu Peserta Lansia', style: palette.titleStyle(21)),
        const SizedBox(height: 8),
        AccessibleButton(
          key: const Key('reg-fill-sample-patient'),
          label: 'Isi Contoh Data (Demo Cepat)',
          icon: Icons.auto_fix_high_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: _fillSamplePatient,
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('reg-input-nama'),
          controller: _namaCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap Sesuai KTP',
            hintText: 'Contoh: HENDRA WIJAYA',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('reg-input-nik'),
          controller: _nikCtrl,
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nomor Induk Kependudukan (NIK)',
            hintText: '16 angka di KTP',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('reg-input-kartu'),
          controller: _kartuCtrl,
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Nomor Kartu BPJS / JKN',
            hintText: '13 angka di kartu BPJS',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _tglLahirCtrl,
          decoration: const InputDecoration(
            labelText: 'Tanggal Lahir',
            hintText: 'Contoh: 12 Mei 1957',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _alamatCtrl,
          decoration: const InputDecoration(
            labelText: 'Alamat Rumah Saat Ini',
            hintText: 'Nama jalan, RT/RW, Kecamatan',
          ),
        ),
        const SizedBox(height: 14),
        Text('Pilih Puskesmas / Klinik Pertama:', style: palette.titleStyle(16)),
        const SizedBox(height: 8),
        for (final FktpDirectoryItem item in fktpChoices) ...<Widget>[
          _HelperChoiceCard(
            title: item.nama,
            subtitle: '${item.alamat} • Telp ${item.telepon}',
            icon: Icons.local_hospital_outlined,
            selected: _selectedFaskes.id == item.id,
            palette: palette,
            onTap: () => setState(() => _selectedFaskes = item),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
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
    final bool canProceed = _pendampingNamaCtrl.text.trim().isNotEmpty &&
        _pendampingHpCtrl.text.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Kontak Darurat & Pendamping', style: palette.titleStyle(21)),
        const SizedBox(height: 6),
        Text(
          'Nomor ini akan diletakkan paling depan di tombol Telepon Keluarga & Darurat SOS.',
          style: palette.mutedStyle(15),
        ),
        const SizedBox(height: 12),
        AccessibleButton(
          key: const Key('reg-fill-sample-companion'),
          label: 'Isi Contoh Kontak Keluarga',
          icon: Icons.auto_fix_high_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: _fillSampleCompanion,
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('reg-input-pendamping-nama'),
          controller: _pendampingNamaCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Nama Keluarga / Pendamping',
            hintText: 'Contoh: Andi Wijaya',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pendampingHubCtrl,
          decoration: const InputDecoration(
            labelText: 'Hubungan Keluarga',
            hintText: 'Anak Kandung / Menantu / Cucu',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('reg-input-pendamping-hp'),
          controller: _pendampingHpCtrl,
          onChanged: (_) => setState(() {}),
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Nomor HP Aktif (WhatsApp / Telepon)',
            hintText: 'Contoh: 0813-2244-8899',
          ),
        ),
        const SizedBox(height: 22),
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
    final List<String> digits = <String>['1', '2', '3', '4', '5', '6', '7', '8', '9'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Buat PIN 6 Angka yang Mudah Diingat', style: palette.titleStyle(21)),
        const SizedBox(height: 6),
        Text(
          'Misalnya tanggal lahir (contoh: 120557) agar mudah diingat.',
          style: palette.mutedStyle(15),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(6, (int i) {
            final bool filled = i < _pin.length;
            return Container(
              width: 42,
              height: 50,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: filled ? palette.surfaceSoft : palette.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: filled ? palette.emerald : palette.border,
                  width: palette.borderWidth,
                ),
              ),
              child: Text(
                filled ? _pin[i] : '•',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: filled ? palette.emerald : palette.textSecondary,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        for (int row = 0; row < 3; row++) ...<Widget>[
          Row(
            children: <Widget>[
              for (int col = 0; col < 3; col++) ...<Widget>[
                if (col > 0) const SizedBox(width: 10),
                Expanded(
                  child: _PinButton(
                    label: digits[row * 3 + col],
                    palette: palette,
                    onTap: () {
                      if (_pin.length < 6) {
                        setState(() => _pin += digits[row * 3 + col]);
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: <Widget>[
            Expanded(
              child: _PinButton(
                key: const Key('reg-fill-sample-pin'),
                label: 'Demo PIN',
                secondary: true,
                palette: palette,
                onTap: () => setState(() => _pin = '120557'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PinButton(
                label: '0',
                palette: palette,
                onTap: () {
                  if (_pin.length < 6) {
                    setState(() => _pin += '0');
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PinButton(
                label: 'Hapus',
                secondary: true,
                palette: palette,
                onTap: () {
                  if (_pin.isNotEmpty) {
                    setState(() => _pin = _pin.substring(0, _pin.length - 1));
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AccessibleButton(
          key: const Key('reg-submit-finish'),
          label: 'SELESAI & AKTIFKAN AKUN',
          icon: Icons.check_circle_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.emerald,
          onPressed: _pin.length == 6 ? _submitFinal : null,
        ),
      ],
    );
  }
}

class _HelperChoiceCard extends StatelessWidget {
  const _HelperChoiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFECFDF5) : palette.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? palette.emerald : palette.border,
              width: selected ? 2.5 : palette.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 30,
                color: selected ? palette.emerald : palette.primaryBlue,
              ),
              const SizedBox(width: 14),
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
              if (selected)
                Icon(Icons.check_circle_rounded, color: palette.emerald, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinButton extends StatelessWidget {
  const _PinButton({
    super.key,
    required this.label,
    required this.palette,
    required this.onTap,
    this.secondary = false,
  });

  final String label;
  final JknPalette palette;
  final VoidCallback onTap;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: secondary ? palette.surfaceSoft : palette.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border, width: palette.borderWidth),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: secondary ? 15 : 22,
              fontWeight: FontWeight.w800,
              color: palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
