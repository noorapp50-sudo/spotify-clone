import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../models.dart';

/// Small shared helpers for the «كاسيت» screens: numbers, covers and the
/// shell pieces every screen repeats.
///
/// Use Arabic-Indic digits for app-generated numbers in the Arabic face.
class Kit {
  const Kit._();

  /// The song's title without its version suffix, so "Never Gonna Give You Up"
  /// and "Never Gonna Give You Up (2022 Remix)" count as the same song.
  static String baseTitle(String title) {
    return title
        .replaceAll(RegExp(r'\([^)]*\)'), '')
        .replaceAll(RegExp(r'\[[^\]]*\]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toLowerCase();
  }

  /// Indexes of the songs that have more than one version in the list. The
  /// first of each set is the one the design marks «نسخة واحدة»: duplicates
  /// exist, and this is the version kept.
  static Set<int> oneVersionIndexes(List<Track> tracks) {
    final Map<String, List<int>> byBase = <String, List<int>>{};
    for (int i = 0; i < tracks.length; i++) {
      final String key = baseTitle(tracks[i].title);
      if (key.isEmpty) continue;
      byBase.putIfAbsent(key, () => <int>[]).add(i);
    }
    final Set<int> out = <int>{};
    for (final List<int> idx in byBase.values) {
      if (idx.length > 1) out.add(idx.first);
    }
    return out;
  }

  /// True when the text holds Arabic letters.
  static bool hasArabic(String text) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(text);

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
  static String count(int n) => digits(n.toString());

  static String digits(String value) {
    const List<String> digits = <String>[
      '٠',
      '١',
      '٢',
      '٣',
      '٤',
      '٥',
      '٦',
      '٧',
      '٨',
      '٩'
    ];
    return value.split('').map((String d) {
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
