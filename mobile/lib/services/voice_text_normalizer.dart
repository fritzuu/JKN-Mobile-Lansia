/// Normalizes Indonesian JKN abbreviations, queue codes, and time ranges so
/// TTS engines read them naturally instead of spelling raw symbols.
String normalizeSpeechText(String raw) {
  String text = raw.trim();
  if (text.isEmpty) return '';

  // Queue codes: "P-009" -> "P, 9", "A-014" -> "A, 14".
  text = text.replaceAllMapped(
    RegExp(r'\b([A-Za-z])-0*(\d+)\b'),
    (Match m) => '${m.group(1)!.toUpperCase()}, ${int.parse(m.group(2)!)}',
  );

  // Time ranges: "08:00 - 11:30 WIB" or "pukul 08:00 - 11:30 WIB" -> "pukul 8 sampai 11 lewat 30"
  text = text.replaceAllMapped(
    RegExp(
      r'(?:\bpukul\s+)?(\d{1,2}):(\d{2})\s*[-–]\s*(\d{1,2}):(\d{2})(?:\s*WIB)?\b',
      caseSensitive: false,
    ),
    (Match m) {
      final String start = _formatSpokenClock(m.group(1)!, m.group(2)!);
      final String end = _formatSpokenClock(m.group(3)!, m.group(4)!);
      return 'pukul $start sampai $end';
    },
  );

  // Single clock values: "08:40 WIB" or "pukul 08:40 WIB" -> "pukul 8 lewat 40"
  text = text.replaceAllMapped(
    RegExp(r'(?:\bpukul\s+)?(\d{1,2}):(\d{2})(?:\s*WIB)?\b', caseSensitive: false),
    (Match m) => 'pukul ${_formatSpokenClock(m.group(1)!, m.group(2)!)}',
  );

  // Medical titles, facility acronyms, and separators.
  final List<(RegExp, String)> replacements = <(RegExp, String)>[
    (RegExp(r'\bs/d\b', caseSensitive: false), 'sampai dengan'),
    (RegExp(r'\bdr\.(?=\s|$)', caseSensitive: false), 'dokter'),
    (RegExp(r'\bdr\b', caseSensitive: false), 'dokter'),
    (RegExp(r'\bSp\.PD\b', caseSensitive: false), 'spesialis penyakit dalam'),
    (RegExp(r'\bSp\.JP\b', caseSensitive: false), 'spesialis jantung'),
    (RegExp(r'\bSp\.N\b', caseSensitive: false), 'spesialis saraf'),
    (RegExp(r'\bSp\.M\b', caseSensitive: false), 'spesialis mata'),
    (RegExp(r'\bFKRTL\b', caseSensitive: false), 'Rumah Sakit'),
    (RegExp(r'\bFKTP\b', caseSensitive: false), 'Klinik'),
    (RegExp(r'\bRSUD\b', caseSensitive: false), 'Rumah Sakit Umum Daerah'),
    (RegExp(r'\bRS\b', caseSensitive: false), 'Rumah Sakit'),
    (RegExp(r'\bWIB\b', caseSensitive: false), 'waktu Indonesia barat'),
    (RegExp(r'\s*[•—–]\s*'), ', '),
  ];

  for (final (RegExp pattern, String replacement) in replacements) {
    text = text.replaceAll(pattern, replacement);
  }

  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _formatSpokenClock(String hourStr, String minStr) {
  final int hour = int.tryParse(hourStr) ?? 0;
  final int min = int.tryParse(minStr) ?? 0;
  if (min == 0) return '$hour';
  return '$hour lewat $min';
}
