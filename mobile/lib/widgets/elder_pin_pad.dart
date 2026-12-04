import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';
import 'elder_section_card.dart';

/// Unified 6-digit PIN display and 3x4 numeric keypad shared by Auth and Registration.
class ElderPinPad extends StatefulWidget {
  const ElderPinPad({
    super.key,
    required this.pin,
    required this.palette,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    this.initialObscured = true,
    this.allowVisibilityToggle = true,
    this.toggleButtonKey,
    this.semanticDescription = 'Masukkan 6 angka PIN',
  });

  final String pin;
  final JknPalette palette;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final bool initialObscured;
  final bool allowVisibilityToggle;
  final Key? toggleButtonKey;
  final String semanticDescription;

  @override
  State<ElderPinPad> createState() => _ElderPinPadState();
}

class _ElderPinPadState extends State<ElderPinPad> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.initialObscured;
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final double gap = palette.itemSpacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          label: '${widget.semanticDescription}. Terisi ${widget.pin.length} dari 6 angka.',
          child: Row(
            children: List<Widget>.generate(6, (int index) {
              final bool filled = index < widget.pin.length;
              final bool isLast = index == 5;
              final String slotText = !filled
                  ? ''
                  : (_obscured ? '●' : widget.pin[index]);

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : 6),
                  child: Container(
                    constraints: BoxConstraints(minHeight: palette.minButtonHeight),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: filled ? palette.surfaceSoft : palette.surface,
                      borderRadius: BorderRadius.circular(palette.controlRadius),
                      border: Border.all(
                        color: filled ? palette.primaryBlue : palette.border,
                        width: filled ? palette.activeBorderWidth : palette.borderWidth,
                      ),
                    ),
                    child: Text(
                      slotText,
                      style: palette.tabularNumberStyle(
                        baseSize: 22,
                        weight: FontWeight.w900,
                        color: palette.deepNavy,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (widget.allowVisibilityToggle) ...<Widget>[
          SizedBox(height: gap),
          Align(
            alignment: Alignment.centerLeft,
            child: ElderCompactButton(
              key: widget.toggleButtonKey,
              label: _obscured ? 'Lihat Angka PIN' : 'Sembunyikan Angka PIN',
              icon: _obscured ? Icons.visibility_rounded : Icons.visibility_off_rounded,
              palette: palette,
              tone: ElderCompactTone.neutral,
              onPressed: () => setState(() => _obscured = !_obscured),
            ),
          ),
        ],
        SizedBox(height: gap + 2),
        for (final List<String> row in const <List<String>>[
          <String>['1', '2', '3'],
          <String>['4', '5', '6'],
          <String>['7', '8', '9'],
        ]) ...<Widget>[
          Row(
            children: List<Widget>.generate(row.length, (int idx) {
              final String digit = row[idx];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: idx == row.length - 1 ? 0 : gap),
                  child: _KeypadKey(
                    label: digit,
                    palette: palette,
                    isAction: false,
                    onTap: () => widget.onDigit(digit),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: gap),
        ],
        Row(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: gap),
                child: _KeypadKey(
                  label: 'Bersihkan',
                  palette: palette,
                  isAction: true,
                  onTap: widget.onClear,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: gap),
                child: _KeypadKey(
                  label: '0',
                  palette: palette,
                  isAction: false,
                  onTap: () => widget.onDigit('0'),
                ),
              ),
            ),
            Expanded(
              child: _KeypadKey(
                label: 'Hapus',
                palette: palette,
                isAction: true,
                onTap: widget.onBackspace,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeypadKey extends StatefulWidget {
  const _KeypadKey({
    required this.label,
    required this.palette,
    required this.isAction,
    required this.onTap,
  });

  final String label;
  final JknPalette palette;
  final bool isAction;
  final VoidCallback onTap;

  @override
  State<_KeypadKey> createState() => _KeypadKeyState();
}

class _KeypadKeyState extends State<_KeypadKey> {
  DateTime? _lastTapAt;

  void _handleTap() {
    if (widget.palette.largeTouchSpacing) {
      final DateTime now = DateTime.now();
      if (_lastTapAt != null &&
          now.difference(_lastTapAt!) < const Duration(milliseconds: 220)) {
        return;
      }
      _lastTapAt = now;
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);

    return Semantics(
      button: true,
      label: widget.label,
      child: Material(
        color: widget.isAction ? palette.surfaceSoft : palette.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: _handleTap,
          borderRadius: radius,
          child: Container(
            constraints: BoxConstraints(minHeight: palette.minButtonHeight),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: palette.border,
                width: palette.borderWidth,
              ),
            ),
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: widget.isAction
                  ? palette.bodyStyle(16).copyWith(
                        fontWeight: FontWeight.w800,
                        color: palette.primaryBlue,
                      )
                  : palette.tabularNumberStyle(
                        baseSize: 22,
                        weight: FontWeight.w900,
                        color: palette.textPrimary,
                      ),
            ),
          ),
        ),
      ),
    );
  }
}
