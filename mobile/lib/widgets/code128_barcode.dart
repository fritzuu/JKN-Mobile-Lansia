import 'package:flutter/material.dart';

/// Deterministic ISO/IEC 15417 Code 128B barcode widget & painter for KIS JKN card numbers.
class Code128Barcode extends StatelessWidget {
  const Code128Barcode({
    super.key,
    required this.data,
    this.height = 68,
    this.backgroundColor = Colors.white,
    this.barColor = const Color(0xFF0F172A),
  });

  final String data;
  final double height;
  final Color backgroundColor;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Barcode kartu BPJS Kesehatan nomor $data',
      child: Container(
        width: double.infinity,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _Code128Painter(data: data, barColor: barColor),
          ),
        ),
      ),
    );
  }
}

class _EncodedCode128 {
  const _EncodedCode128(this.moduleRuns, this.totalModules);

  final List<int> moduleRuns;
  final int totalModules;
}

class _Code128Painter extends CustomPainter {
  _Code128Painter({
    required this.data,
    required this.barColor,
  }) : _encoded = _getOrComputeEncoded(data);

  final String data;
  final Color barColor;
  final _EncodedCode128 _encoded;

  static final Map<String, _EncodedCode128> _cache = <String, _EncodedCode128>{};
  static final RegExp _whitespaceRe = RegExp(r'\s+');

  // ISO/IEC 15417 Code 128 patterns (indices 0..106)
  static const List<String> _patterns = <String>[
    '212222', '222122', '222221', '121223', '121322', '131222', '122213', '122312',
    '132212', '221213', '221312', '231212', '112232', '122132', '122231', '113222',
    '123122', '123221', '223211', '221132', '221231', '213212', '223112', '312131',
    '311222', '321122', '321221', '312212', '322112', '322211', '212123', '212321',
    '232121', '111323', '131123', '131321', '112313', '132113', '132311', '211313',
    '231113', '231311', '112133', '112331', '132131', '113123', '113321', '133121',
    '313121', '211331', '231131', '213113', '213311', '213131', '311123', '311321',
    '331121', '312113', '312311', '332111', '314111', '221411', '431111', '111224',
    '111422', '121124', '121421', '141122', '141221', '112214', '112412', '122114',
    '122411', '142112', '142211', '241211', '221114', '413111', '241112', '134111',
    '111242', '121142', '121241', '114212', '124112', '124211', '411212', '421112',
    '421211', '212141', '214121', '412121', '111143', '111341', '131141', '114113',
    '114311', '411113', '411311', '113141', '114131', '311141', '411131', '211412',
    '211214', '211232', '2331112',
  ];

  static const int _startCodeB = 104;
  static const int _stopCode = 106;

  static _EncodedCode128 _getOrComputeEncoded(String raw) {
    final _EncodedCode128? cached = _cache[raw];
    if (cached != null) return cached;

    final String clean = raw.replaceAll(_whitespaceRe, '');
    final String safe = clean.isEmpty ? '0000' : clean;
    final List<int> codes = <int>[_startCodeB];
    int checksum = _startCodeB;
    for (int i = 0; i < safe.length; i++) {
      final int ascii = safe.codeUnitAt(i);
      final int value = (ascii >= 32 && ascii <= 126) ? ascii - 32 : 16;
      codes.add(value);
      checksum += value * (i + 1);
    }
    codes.add(checksum % 103);
    codes.add(_stopCode);

    final List<int> runs = <int>[];
    int totalModules = 0;
    for (final int code in codes) {
      final String pattern = _patterns[code];
      for (int i = 0; i < pattern.length; i++) {
        final int w = pattern.codeUnitAt(i) - 48; // ASCII '0' = 48
        runs.add(w);
        totalModules += w;
      }
    }

    if (_cache.length > 24) {
      _cache.clear();
    }
    final _EncodedCode128 encoded = _EncodedCode128(runs, totalModules);
    _cache[raw] = encoded;
    return encoded;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (_encoded.totalModules <= 0) return;

    // Include 10-module quiet zones on left & right per Code 128 spec.
    const int quietModules = 10;
    final double moduleWidth =
        size.width / (_encoded.totalModules + quietModules * 2);
    final Paint paint = Paint()..color = barColor;

    double cursor = quietModules * moduleWidth;
    final List<int> runs = _encoded.moduleRuns;
    for (int i = 0; i < runs.length; i++) {
      final double barWidth = runs[i] * moduleWidth;
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(cursor, 0, barWidth, size.height),
          paint,
        );
      }
      cursor += barWidth;
    }
  }

  @override
  bool shouldRepaint(covariant _Code128Painter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.barColor != barColor;
}
