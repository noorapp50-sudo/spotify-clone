import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

/// Small shared helpers for the «كاسيت» screens: numbers, covers and the
/// shell pieces every screen repeats.
///
/// Number rules, from RULES.md: times, durations and sizes are Latin digits in
/// the mono face; counts written in prose are Arabic-Indic in the body face.
class Kit {
  const Kit._();

  /// "٣:٤٣", Arabic-Indic digits, for a duration in milliseconds.
  static String duration(int ms) {
    if (ms <= 0) return '٠:٠٠';
    final int total = (ms / 1000).round();
    final int m = total ~/ 60;
    final int s = total % 60;
    if (m >= 60) {
      final int h = m ~/ 60;
      return '${count(h)}:${count(m % 60).padLeft(2, '٠')}:${count(s).padLeft(2, '٠')}';
    }
    return '${count(m)}:${count(s).padLeft(2, '٠')}';
  }

  /// The data a track costs at 128 kbit/s, in megabytes to one decimal,
  /// written in Arabic-Indic digits like every other number on the screen.
  static String megabytes(int ms) {
    if (ms <= 0) return '٠.٠';
    final double bytes = (ms / 1000) * 128 * 1000 / 8;
    final int tenths = ((bytes / (1024 * 1024)) * 10).round();
    return '${count(tenths ~/ 10)}.${count(tenths % 10)}';
  }

  /// "١٢" for a count written in prose.
  static String count(int n) {
    const List<String> digits = <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((String d) {
      final int? v = int.tryParse(d);
      return v == null ? d : digits[v];
    }).join();
  }

  /// Two digits for row indices, in the same digits as everything else.
  static String index(int i) => count(i + 1).padLeft(2, '٠');

  /// A Latin run inside an Arabic line, kept in reading order.
  static Widget latin(String text, {TextStyle? style}) => Directionality(
        textDirection: TextDirection.ltr,
        child: Text(text, style: style ?? kCassette.mono(11)),
      );
}
