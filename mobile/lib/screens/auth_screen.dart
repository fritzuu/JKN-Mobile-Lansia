import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/jkn_hero_header.dart';
import '../widgets/status_badge.dart';

/// Clean, low-text Login Gate with big readable labels & zero visual clutter.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
    required this.palette,
    required this.onOpenElderSettings,
    required this.onOpenRegister,
  });

  final JknController controller;
  final JknPalette palette;
  final VoidCallback onOpenElderSettings;
  final VoidCallback onOpenRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode _mode = AuthMode.biometrik;
  String _pin = '';
  bool _caregiverSent = false;

  void _appendDigit(String digit) {
    if (_pin.length >= 6) return;
    widget.controller.feedback();
    setState(() {
      _pin += digit;
    });
  }

  void _clearPin() {
    widget.controller.feedback();
    setState(() {
      _pin = '';
    });
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    widget.controller.feedback();
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  void _fillDemoPin() {
    widget.controller.feedback();
    setState(() {
      _pin = widget.controller.account.pinCode;
    });
  }

  Future<void> _submitPin() async {
    await widget.controller.loginWithPin(_pin);
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final Patient patient = widget.controller.patient;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          JknHeroHeader(
            palette: palette,
            eyebrow: 'Selamat datang,',
            headline: 'Masuk atau Daftar Akun JKN',
            onOpenElderSettings: widget.onOpenElderSettings,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: palette.border,
                      width: palette.borderWidth,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(
                          label: patient.nama,
                          palette: palette,
                          tone: StatusTone.success,
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (palette.isJumbo)
                        Column(
                          children: <Widget>[
                            _AuthTabCard(
                              key: const Key('auth-tab-biometrik'),
                              label: 'Sidik Jari',
                              icon: Icons.fingerprint_rounded,
                              selected: _mode == AuthMode.biometrik,
                              palette: palette,
                              onTap: () => setState(() => _mode = AuthMode.biometrik),
                            ),
                            const SizedBox(height: 8),
                            _AuthTabCard(
                              key: const Key('auth-tab-pin'),
                              label: 'PIN Angka',
                              icon: Icons.vpn_key_rounded,
                              selected: _mode == AuthMode.pin,
                              palette: palette,
                              onTap: () => setState(() => _mode = AuthMode.pin),
                            ),
                            const SizedBox(height: 8),
                            _AuthTabCard(
                              key: const Key('auth-tab-pendamping'),
                              label: 'Via Anak',
                              icon: Icons.people_alt_rounded,
                              selected: _mode == AuthMode.pendamping,
                              palette: palette,
                              onTap: () => setState(() => _mode = AuthMode.pendamping),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _AuthTabCard(
                                key: const Key('auth-tab-biometrik'),
                                label: 'Sidik Jari',
                                icon: Icons.fingerprint_rounded,
                                selected: _mode == AuthMode.biometrik,
                                palette: palette,
                                onTap: () => setState(() => _mode = AuthMode.biometrik),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AuthTabCard(
                                key: const Key('auth-tab-pin'),
                                label: 'PIN Angka',
                                icon: Icons.vpn_key_rounded,
                                selected: _mode == AuthMode.pin,
                                palette: palette,
                                onTap: () => setState(() => _mode = AuthMode.pin),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _AuthTabCard(
                                key: const Key('auth-tab-pendamping'),
                                label: 'Via Anak',
                                icon: Icons.people_alt_rounded,
                                selected: _mode == AuthMode.pendamping,
                                palette: palette,
                                onTap: () => setState(() => _mode = AuthMode.pendamping),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),

                      if (_mode == AuthMode.biometrik)
                        _BiometricSection(
                          palette: palette,
                          onLogin: widget.controller.loginBiometric,
                        )
                      else if (_mode == AuthMode.pin)
                        _PinKeypadSection(
                          palette: palette,
                          pin: _pin,
                          onDigit: _appendDigit,
                          onClear: _clearPin,
                          onBackspace: _backspace,
                          onFillDemo: _fillDemoPin,
                          onSubmit: _submitPin,
                        )
                      else
                        _CompanionSection(
                          palette: palette,
                          patient: patient,
                          sent: _caregiverSent,
                          onSendRequest: () {
                            widget.controller.feedback();
                            setState(() => _caregiverSent = true);
                          },
                          onConfirmLogin: widget.controller.loginViaCompanion,
                        ),
                    ],
                  ),
                ),

                SizedBox(height: palette.sectionSpacing),

                // Clean Green Registration CTA Card
                Material(
                  key: const Key('open-register-wizard-button'),
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    onTap: widget.onOpenRegister,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: palette.highContrastBorders
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF10B981),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFF03543F),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 24,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Daftar Akun Lansia Baru',
                              style: palette.titleStyle(18.5),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF10B981)),
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: Color(0xFF03543F),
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
        ],
      ),
    );
  }
}

class _AuthTabCard extends StatelessWidget {
  const _AuthTabCard({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final IconData icon;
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
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? const Color(0xFF08428A) : palette.border,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 22,
                color: selected ? Colors.white : const Color(0xFF0F172A),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15 * palette.fontScaleFactor.clamp(1.0, 1.15),
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BiometricSection extends StatelessWidget {
  const _BiometricSection({
    required this.palette,
    required this.onLogin,
  });

  final JknPalette palette;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF93C5FD)),
                ),
                child: const Icon(
                  Icons.fingerprint_rounded,
                  size: 30,
                  color: Color(0xFF0A56B3),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text('Masuk Sekali Sentuh', style: palette.titleStyle(18.5)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AccessibleButton(
          key: const Key('biometric-login-button'),
          label: 'Masuk Pakai Sidik Jari',
          icon: Icons.verified_user_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.primary,
          onPressed: onLogin,
        ),
      ],
    );
  }
}

class _PinKeypadSection extends StatelessWidget {
  const _PinKeypadSection({
    required this.palette,
    required this.pin,
    required this.onDigit,
    required this.onClear,
    required this.onBackspace,
    required this.onFillDemo,
    required this.onSubmit,
  });

  final JknPalette palette;
  final String pin;
  final ValueChanged<String> onDigit;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback onFillDemo;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final List<String> digits = <String>['1', '2', '3', '4', '5', '6', '7', '8', '9'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text('6 Angka PIN', style: palette.titleStyle(18)),
            ),
            Material(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: const Key('pin-fill-demo-button'),
                onTap: onFillDemo,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF0A56B3)),
                  ),
                  child: const Text(
                    'Isi Demo',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0A56B3),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Row(
          children: List<Widget>.generate(6, (int i) {
            final bool filled = i < pin.length;
            return Expanded(
              child: Container(
                height: 50,
                margin: EdgeInsets.only(right: i < 5 ? 6 : 0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF0A56B3), width: 2),
                ),
                child: Text(
                  filled ? '●' : '',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),

        for (int row = 0; row < 3; row++) ...<Widget>[
          Row(
            children: <Widget>[
              for (int col = 0; col < 3; col++) ...<Widget>[
                if (col > 0) const SizedBox(width: 8),
                Expanded(
                  child: _KeypadButton(
                    label: digits[row * 3 + col],
                    bg: const Color(0xFFF8FAFC),
                    border: palette.border,
                    fg: const Color(0xFF0F172A),
                    onTap: () => onDigit(digits[row * 3 + col]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: <Widget>[
            Expanded(
              child: _KeypadButton(
                label: 'Ulangi',
                bg: const Color(0xFFFEF2F2),
                border: const Color(0xFFFCA5A5),
                fg: const Color(0xFFB91C1C),
                isText: true,
                onTap: onClear,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KeypadButton(
                label: '0',
                bg: const Color(0xFFF8FAFC),
                border: palette.border,
                fg: const Color(0xFF0F172A),
                onTap: () => onDigit('0'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KeypadButton(
                label: 'Hapus',
                bg: Colors.white,
                border: palette.border,
                fg: const Color(0xFF0F172A),
                isText: true,
                onTap: onBackspace,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AccessibleButton(
          key: const Key('pin-submit-button'),
          label: 'Buka Aplikasi',
          icon: Icons.lock_open_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.primary,
          onPressed: pin.length == 6 ? onSubmit : null,
        ),
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
    required this.onTap,
    this.isText = false,
  });

  final String label;
  final Color bg;
  final Color border;
  final Color fg;
  final VoidCallback onTap;
  final bool isText;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isText ? 16 : 22,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompanionSection extends StatelessWidget {
  const _CompanionSection({
    required this.palette,
    required this.patient,
    required this.sent,
    required this.onSendRequest,
    required this.onConfirmLogin,
  });

  final JknPalette palette;
  final Patient patient;
  final bool sent;
  final VoidCallback onSendRequest;
  final VoidCallback onConfirmLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF59E0B)),
          ),
          child: Text(
            'Minta izin masuk lewat HP ${patient.namaPendamping}',
            style: palette.titleStyle(17),
          ),
        ),
        const SizedBox(height: 12),
        if (!sent)
          AccessibleButton(
            label: 'Kirim Izin ke Keluarga',
            palette: palette,
            variant: AccessibleButtonVariant.amber,
            onPressed: onSendRequest,
          )
        else ...<Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Text(
              'Disetujui oleh ${patient.namaPendamping}!',
              style: palette.titleStyle(16.5).copyWith(color: const Color(0xFF03543F)),
            ),
          ),
          const SizedBox(height: 10),
          AccessibleButton(
            key: const Key('companion-login-button'),
            label: 'Masuk Sekarang',
            palette: palette,
            variant: AccessibleButtonVariant.primary,
            onPressed: onConfirmLogin,
          ),
        ],
      ],
    );
  }
}
