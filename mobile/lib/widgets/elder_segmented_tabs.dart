import 'package:flutter/material.dart';

import '../theme/jkn_theme.dart';

class ElderSegmentedTabItem<T> {
  const ElderSegmentedTabItem({
    required this.value,
    required this.label,
    this.key,
    this.icon,
  });

  final T value;
  final String label;
  final Key? key;
  final IconData? icon;
}

/// Unified segmented pill switcher used across Auth, Ticket, Help/SOS, Card, and Settings.
/// Automatically stacks vertically in Jumbo mode or when >2 tabs on narrow viewports.
class ElderSegmentedTabs<T> extends StatelessWidget {
  const ElderSegmentedTabs({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.palette,
    required this.onChanged,
  });

  final List<ElderSegmentedTabItem<T>> items;
  final T selectedValue;
  final JknPalette palette;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool stackVertically = palette.isJumbo || items.length > 2;
    final double gap = palette.itemSpacing;

    if (stackVertically) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List<Widget>.generate(items.length, (int index) {
          final ElderSegmentedTabItem<T> item = items[index];
          return Padding(
            padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : gap),
            child: _SegmentPill<T>(
              key: item.key,
              item: item,
              selected: item.value == selectedValue,
              palette: palette,
              onTap: () => onChanged(item.value),
            ),
          );
        }),
      );
    }

    return Row(
      children: List<Widget>.generate(items.length, (int index) {
        final ElderSegmentedTabItem<T> item = items[index];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == items.length - 1 ? 0 : gap),
            child: _SegmentPill<T>(
              key: item.key,
              item: item,
              selected: item.value == selectedValue,
              palette: palette,
              onTap: () => onChanged(item.value),
            ),
          ),
        );
      }),
    );
  }
}

class _SegmentPill<T> extends StatelessWidget {
  const _SegmentPill({
    super.key,
    required this.item,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final ElderSegmentedTabItem<T> item;
  final bool selected;
  final JknPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(palette.controlRadius);
    final Color bg = selected ? palette.primaryBlue : palette.surface;
    final Color fg = selected ? Colors.white : palette.textPrimary;
    final Color borderColor = selected
        ? (palette.highContrastBorders ? const Color(0xFF0F172A) : palette.primaryBlue)
        : palette.border;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Material(
        color: bg,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: BoxConstraints(minHeight: palette.minButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: borderColor,
                width: selected ? palette.activeBorderWidth : palette.borderWidth,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (item.icon != null) ...<Widget>[
                  Icon(
                    item.icon,
                    size: 20 * palette.fontScaleFactor.clamp(1.0, 1.25),
                    color: fg,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    item.label,
                    textAlign: TextAlign.center,
                    style: palette.bodyStyle(16).copyWith(
                          fontWeight: FontWeight.w800,
                          color: fg,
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
