import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

/// Small shared helpers for the «كاسيت» screens: numbers, covers and the
/// shell pieces every screen repeats.
///
/// Number rules, from RULES.md: times, durations and sizes are Latin digits in
/// the mono face; counts written in prose are Arabic-Indic in the body face.
class Kit {
  const Kit._();

  /// "3:43", Latin digits, for a duration in milliseconds.
  static String duration(int ms) {
    if (ms <= 0) return '0:00';
    final int total = (ms / 1000).round();
    final int m = total ~/ 60;
    final int s = total % 60;
    if (m >= 60) {
      final int h = m ~/ 60;
      return '$h:${(m % 60).toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// The data a track costs at 128 kbit/s, in megabytes to one decimal.
  static String megabytes(int ms) {
    if (ms <= 0) return '0.0';
    final double bytes = (ms / 1000) * 128 * 1000 / 8;
    return (bytes / (1024 * 1024)).toStringAsFixed(1);
  }

  /// "١٢" for a count written in prose.
  static String count(int n) {
    const List<String> digits = <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((String d) {
      final int? v = int.tryParse(d);
      return v == null ? d : digits[v];
    }).join();
  }

  /// Two digits, Latin, for row indices.
  static String index(int i) => (i + 1).toString().padLeft(2, '0');

  /// A Latin run inside an Arabic line, kept in reading order.
  static Widget latin(String text, {TextStyle? style}) => Directionality(
        textDirection: TextDirection.ltr,
        child: Text(text, style: style ?? kCassette.mono(11)),
      );
}
