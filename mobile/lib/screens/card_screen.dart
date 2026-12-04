import 'package:flutter/material.dart';

import '../data/mock_patient_data.dart';
import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/status_badge.dart';

/// Upright Portrait KIS Digital Card Screen matching Web CardScreen 1:1:
/// - Family selector buttons (BUDI SANTOSO | SITI RAHAYU)
/// - White bordered KIS card (`2px #0A56B3`) with blue gradient header strip,
///   `STATUS: AKTIF` badge, dark-bordered PortraitBarcode box, and divided details
/// - Mode Loket fullscreen overlay
/// - Bottom Ubah Klinik Utama / Alamat card.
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
          backgroundColor: Colors.white,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFF0A56B3),
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Text(
                            'TUNJUKKAN KE PETUGAS LOKET',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF0F172A), width: 3),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          patient.nama,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF0F172A), width: 2),
                          ),
                          child: Column(
                            children: <Widget>[
                              SizedBox(
                                height: 64,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _KisBarcodePainter(seedText: patient.nomorKartu),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SelectableText(
                                patient.nomorKartu,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'NIK: ${patient.nik}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Klinik Utama: ${patient.faskesPertama}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0A56B3),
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
        Text('Kartu Indonesia Sehat (BPJS)', style: palette.titleStyle(22)),
        const SizedBox(height: 14),

        // Family Member Switcher (matches Web CardScreen)
        if (members.length > 1) ...<Widget>[
          if (palette.isJumbo)
            Column(
              children: members
                  .map((Patient item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _MemberChip(
                          label: item.nama,
                          selected: item.id == member.id,
                          palette: palette,
                          onTap: () => setState(() => _selectedMemberId = item.id),
                        ),
                      ))
                  .toList(),
            )
          else
            Row(
              children: <Widget>[
                for (int i = 0; i < members.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _MemberChip(
                      label: members[i].nama,
                      selected: members[i].id == member.id,
                      palette: palette,
                      onTap: () => setState(() => _selectedMemberId = members[i].id),
                    ),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 16),
        ],

        // Exact Web KIS Card: White card (`2px #0A56B3`) + Blue Header Bar
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: palette.highContrastBorders
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF0A56B3),
              width: 2.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header Strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: <Color>[Color(0xFF0A56B3), Color(0xFF0284C7)],
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const <Widget>[
                          Text(
                            'BPJS KESEHATAN',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: Color(0xFFE0F2FE),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Kartu Indonesia Sehat',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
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

              // Body
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    StatusBadge(
                      label: member.statusAktif ? 'STATUS: AKTIF' : 'STATUS: NONAKTIF',
                      palette: palette,
                      tone: member.statusAktif ? StatusTone.success : StatusTone.danger,
                    ),
                    const SizedBox(height: 14),

                    // PortraitBarcode Box matching Web
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF0F172A), width: 2),
                      ),
                      child: Column(
                        children: <Widget>[
                          SizedBox(
                            height: 52,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _KisBarcodePainter(seedText: member.nomorKartu),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            member.nomorKartu,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.8,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    _CardDetailRow(
                      label: 'Nama Peserta',
                      value: member.nama,
                      palette: palette,
                      isLarge: true,
                    ),
                    const Divider(color: Color(0xFFE2E8F0), thickness: 1.5),
                    _CardDetailRow(
                      label: 'NIK',
                      value: member.nik,
                      palette: palette,
                      mono: true,
                    ),
                    const Divider(color: Color(0xFFE2E8F0), thickness: 1.5),
                    _CardDetailRow(
                      label: 'Tanggal Lahir',
                      value: '${member.tanggalLahir} (${member.usiaTahun} Tahun)',
                      palette: palette,
                    ),
                    const Divider(color: Color(0xFFE2E8F0), thickness: 1.5),
                    _CardDetailRow(
                      label: 'Dokter / Klinik Utama',
                      value: '${member.faskesPertama} (${member.alamatFaskes})',
                      palette: palette,
                      valueColor: const Color(0xFF0A56B3),
                    ),
                    const Divider(color: Color(0xFFE2E8F0), thickness: 1.5),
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
        const SizedBox(height: 16),

        // 3 Action Buttons matching Web order
        AccessibleButton(
          key: const Key('card-loket-mode-button'),
          label: 'Perbesar untuk Loket (Mode Kasir)',
          icon: Icons.open_in_full_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.primary,
          onPressed: () => _openLoketMode(context, member, palette),
        ),
        const SizedBox(height: 10),
        AccessibleButton(
          key: const Key('card-speak-button'),
          label: 'Bacakan Data Kartu',
          icon: Icons.volume_up_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: () => widget.controller.speak(
            'Kartu Indonesia Sehat atas nama ${member.nama}, nomor kartu ${member.nomorKartu}, Klinik Utama ${member.faskesPertama}.',
          ),
        ),
        const SizedBox(height: 10),
        AccessibleButton(
          label: 'Salin Nomor Kartu BPJS',
          icon: Icons.copy_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.secondary,
          onPressed: widget.controller.copyCardNumber,
        ),
        SizedBox(height: palette.sectionSpacing),

        // Edit FKTP & Address Card matching Web
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border, width: palette.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('Ubah Klinik Utama / Alamat', style: palette.titleStyle(17.5)),
                  ),
                  if (!_isEditing)
                    OutlinedButton.icon(
                      key: const Key('card-edit-toggle-button'),
                      onPressed: () {
                        setState(() {
                          _syncFromPatient(activeProfile);
                          _isEditing = true;
                        });
                      },
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Ubah Data'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (!_isEditing)
                RichText(
                  text: TextSpan(
                    style: palette.mutedStyle(15),
                    children: <InlineSpan>[
                      const TextSpan(text: 'Klinik saat ini: '),
                      TextSpan(
                        text: activeProfile.faskesPertama,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                )
              else ...<Widget>[
                Text('Pilih Klinik / Puskesmas Utama:', style: palette.titleStyle(15.5)),
                const SizedBox(height: 8),
                for (final FktpDirectoryItem item in fktpChoices) ...<Widget>[
                  Material(
                    color: _selectedFktp?.id == item.id
                        ? const Color(0xFFEFF6FF)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      key: Key('fktp-choice-${item.id}'),
                      onTap: () => setState(() => _selectedFktp = item),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _selectedFktp?.id == item.id
                                ? const Color(0xFF0A56B3)
                                : palette.border,
                            width: _selectedFktp?.id == item.id ? 2 : 1.5,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item.nama,
                                    style: palette.titleStyle(15.5).copyWith(
                                          color: _selectedFktp?.id == item.id
                                              ? const Color(0xFF0A56B3)
                                              : const Color(0xFF0F172A),
                                        ),
                                  ),
                                  Text(item.alamat, style: palette.mutedStyle(13.5)),
                                ],
                              ),
                            ),
                            if (_selectedFktp?.id == item.id)
                              const Icon(Icons.check_circle_rounded, color: Color(0xFF0A56B3)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                TextField(
                  key: const Key('card-edit-alamat-input'),
                  controller: _alamatCtrl,
                  decoration: const InputDecoration(labelText: 'Alamat Domisili'),
                ),
                const SizedBox(height: 12),
                AccessibleButton(
                  key: const Key('card-save-edit-button'),
                  label: 'Simpan Perubahan Data',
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
                const SizedBox(height: 8),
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

class _MemberChip extends StatelessWidget {
  const _MemberChip({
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

class _CardDetailRow extends StatelessWidget {
  const _CardDetailRow({
    required this.label,
    required this.value,
    required this.palette,
    this.isLarge = false,
    this.mono = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final JknPalette palette;
  final bool isLarge;
  final bool mono;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: palette.mutedStyle(14)),
          const SizedBox(height: 2),
          Text(
            value,
            style: palette.titleStyle(isLarge ? 20 : 16.5).copyWith(
                  fontFamily: mono ? 'monospace' : null,
                  color: valueColor ?? const Color(0xFF0F172A),
                ),
          ),
        ],
      ),
    );
  }
}

class _KisBarcodePainter extends CustomPainter {
  _KisBarcodePainter({required this.seedText});

  final String seedText;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = const Color(0xFF0F172A);
    final List<int> codes = seedText.codeUnits;
    if (codes.isEmpty) return;

    const int barCount = 46;
    final double slotWidth = size.width / barCount;
    for (int i = 0; i < barCount; i++) {
      final int digit = codes[i % codes.length];
      final bool drawBar = (i + digit) % 3 != 0 || i == 0 || i == barCount - 1;
      if (drawBar) {
        final double width = ((digit + i) % 2 == 0) ? slotWidth * 0.72 : slotWidth * 0.42;
        canvas.drawRect(
          Rect.fromLTWH(i * slotWidth, 2, width, size.height - 4),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KisBarcodePainter oldDelegate) =>
      oldDelegate.seedText != seedText;
}
