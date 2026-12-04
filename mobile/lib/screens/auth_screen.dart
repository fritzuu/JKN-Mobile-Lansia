import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/accessible_button.dart';
import '../widgets/elder_pin_pad.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/elder_segmented_tabs.dart';
import '../widgets/jkn_hero_header.dart';
import '../widgets/status_badge.dart';

/// Clean Login Gate using unified [ElderSegmentedTabs], [ElderPinPad] (with PIN visibility toggle),
/// [ElderSectionCard], and consistent biometric affordances.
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
                ElderSectionCard(
                  palette: palette,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(
                          label: patient.nama,
                          palette: palette,
                          tone: StatusTone.success,
                          icon: Icons.person_rounded,
                        ),
                      ),
                      SizedBox(height: palette.itemSpacing + 4),

                      ElderSegmentedTabs<AuthMode>(
                        selectedValue: _mode,
                        palette: palette,
                        onChanged: (AuthMode next) {
                          widget.controller.feedback();
                          setState(() => _mode = next);
                        },
                        items: const <ElderSegmentedTabItem<AuthMode>>[
                          ElderSegmentedTabItem<AuthMode>(
                            key: Key('auth-tab-biometrik'),
                            value: AuthMode.biometrik,
                            label: 'Sidik Jari',
                            icon: Icons.fingerprint_rounded,
                          ),
                          ElderSegmentedTabItem<AuthMode>(
                            key: Key('auth-tab-pin'),
                            value: AuthMode.pin,
                            label: 'PIN 6 Angka',
                            icon: Icons.dialpad_rounded,
                          ),
                          ElderSegmentedTabItem<AuthMode>(
                            key: Key('auth-tab-pendamping'),
                            value: AuthMode.pendamping,
                            label: 'Dibantu Keluarga',
                            icon: Icons.family_restroom_rounded,
                          ),
                        ],
                      ),
                      SizedBox(height: palette.sectionSpacing),

                      if (_mode == AuthMode.biometrik)
                        _BiometricSection(
                          palette: palette,
                          onLogin: widget.controller.loginBiometric,
                        )
                      else if (_mode == AuthMode.pin) ...<Widget>[
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: palette.itemSpacing,
                          runSpacing: palette.itemSpacing,
                          children: <Widget>[
                            Text('Masukkan 6 Angka PIN', style: palette.cardTitleStyle),
                            ElderCompactButton(
                              key: const Key('pin-fill-demo-button'),
                              label: 'Contoh PIN (Simulasi)',
                              icon: Icons.auto_fix_high_rounded,
                              palette: palette,
                              tone: ElderCompactTone.primarySoft,
                              onPressed: _fillDemoPin,
                            ),
                          ],
                        ),
                        SizedBox(height: palette.itemSpacing + 2),
                        ElderPinPad(
                          pin: _pin,
                          palette: palette,
                          onDigit: _appendDigit,
                          onBackspace: _backspace,
                          onClear: _clearPin,
                          initialObscured: true,
                          allowVisibilityToggle: true,
                          toggleButtonKey: const Key('auth-pin-visibility-toggle'),
                        ),
                        SizedBox(height: palette.itemSpacing + 4),
                        if (_pin.length < 6)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              'Kurang ${6 - _pin.length} angka PIN lagi agar tombol Masuk aktif.',
                              style: palette.mutedStyle(16),
                            ),
                          ),
                        AccessibleButton(
                          key: const Key('pin-submit-button'),
                          label: 'Masuk dengan PIN',
                          icon: Icons.login_rounded,
                          palette: palette,
                          variant: AccessibleButtonVariant.emerald,
                          onPressed: _pin.length == 6 ? _submitPin : null,
                        ),
                      ] else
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

                ElderSectionCard(
                  palette: palette,
                  backgroundColor: palette.surfaceSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Belum punya akun Mobile JKN?',
                        style: palette.cardTitleStyle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Pendaftaran dibuat khusus untuk lansia: 4 langkah mudah atau dibantu keluarga.',
                        style: palette.mutedStyle(16),
                      ),
                      SizedBox(height: palette.itemSpacing + 2),
                      AccessibleButton(
                        key: const Key('open-register-wizard-button'),
                        label: 'Daftar Akun Baru (Panduan 4 Langkah)',
                        icon: Icons.person_add_alt_1_rounded,
                        palette: palette,
                        variant: AccessibleButtonVariant.emerald,
                        onPressed: widget.onOpenRegister,
                      ),
                    ],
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
            color: palette.surfaceSoft,
            borderRadius: BorderRadius.circular(palette.controlRadius),
            border: Border.all(
              color: palette.border,
              width: palette.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: palette.iconBoxSize,
                height: palette.iconBoxSize,
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(palette.iconBoxRadius),
                  border: Border.all(
                    color: palette.primaryBlue,
                    width: palette.borderWidth,
                  ),
                ),
                child: Icon(
                  Icons.fingerprint_rounded,
                  size: 30,
                  color: palette.primaryBlue,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Masuk Sekali Sentuh dengan Sidik Jari',
                  style: palette.cardTitleStyle,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: palette.itemSpacing + 4),
        AccessibleButton(
          key: const Key('biometric-login-button'),
          label: 'Masuk Pakai Sidik Jari',
          icon: Icons.fingerprint_rounded,
          palette: palette,
          variant: AccessibleButtonVariant.primary,
          onPressed: onLogin,
        ),
      ],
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
            color: palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(palette.controlRadius),
            border: Border.all(
              color: palette.amber,
              width: palette.borderWidth,
            ),
          ),
          child: Text(
            'Minta izin masuk lewat HP ${patient.namaPendamping}',
            style: palette.cardTitleStyle,
          ),
        ),
        SizedBox(height: palette.itemSpacing + 2),
        if (!sent)
          AccessibleButton(
            label: 'Kirim Izin ke Keluarga',
            icon: Icons.send_rounded,
            palette: palette,
            variant: AccessibleButtonVariant.amber,
            onPressed: onSendRequest,
          )
        else ...<Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.warmAntiGlare ? palette.surfaceSoft : const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(palette.controlRadius),
              border: Border.all(
                color: palette.emerald,
                width: palette.borderWidth,
              ),
            ),
            child: Text(
              'Disetujui oleh ${patient.namaPendamping}!',
              style: palette.bodyStyle(17).copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.emerald,
                  ),
            ),
          ),
          SizedBox(height: palette.itemSpacing),
          AccessibleButton(
            key: const Key('companion-login-button'),
            label: 'Masuk Sekarang',
            icon: Icons.check_circle_rounded,
            palette: palette,
            variant: AccessibleButtonVariant.primary,
            onPressed: onConfirmLogin,
          ),
        ],
      ],
    );
  }
}
