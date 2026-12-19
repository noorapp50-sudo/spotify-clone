import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'main.dart' show G, Glyph, Grain;

const Identity _id = kCassette;

class _Bar extends StatelessWidget {
  const _Bar({required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: SizedBox(
        height: 30,
        child: Stack(
          children: <Widget>[
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  border: Border.all(color: _id.line, width: _id.borderWidth),
                  borderRadius: BorderRadius.circular(_id.radiusSmall),
                ),
                child: Center(child: Glyph(G.chevron, size: 13, color: _id.text, mirror: false)),
              ),
            ),
            Positioned.fill(child: Center(child: Text(title, style: _id.display(16, height: 1.1)))),
            if (trailing != null) Positioned(left: 0, top: 0, child: trailing!),
          ],
        ),
      ),
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot({required this.left, required this.right});
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: _id.surface,
        border: Border(top: BorderSide(color: _id.line, width: 0.8)),
      ),
      child: Row(children: <Widget>[left, const Spacer(), right]),
    );
  }
}

// =====================================================================
// Real stats: what he actually listened to, from this app only.
// =====================================================================
class CassetteStatsScreen extends StatelessWidget {
  const CassetteStatsScreen({super.key, this.screenHeight = 430});
  final double screenHeight;

  // four weeks of days, 0 = nothing, 1..3 = more
  static const List<int> _days = <int>[
    2, 0, 1, 3, 0, 1, 2, //
    0, 3, 3, 1, 0, 2, 1, //
    1, 1, 0, 2, 3, 3, 0, //
    2, 0, 3, 3, 2, 1, 2, //
  ];

  static const List<List<Object>> _top = <List<Object>>[
    <Object>['assets/covers/amrdiab.jpg', 'عمرو دياب', 38],
    <Object>['assets/covers/hamo1.jpg', 'حمو المرشدي', 27],
    <Object>['assets/covers/tamer.jpg', 'تامر حسني', 19],
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'الإحصاءات', trailing: IdChip(_id, 'الشهر ده')),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text('٣٢', style: _id.display(38, height: 0.95)),
                            const SizedBox(width: 5),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Text('ساعة سمعت',
                                  style:
                                      _id.body(11, color: _id.text, weight: FontWeight.w700)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text('٥٤٠ أغنية · ٧ مطربين',
                            style: _id.body(9, color: _id.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text('٤ أسابيع ورا بعض',
                                  style: _id.body(9, color: _id.text, weight: FontWeight.w700)),
                              const Spacer(),
                              Text('${_arabic(_days.where((int d) => d > 0).length)} يوم سمعت فيهم',
                                  style: _id.body(8.5, color: _id.muted)),
                            ],
                          ),
                          const SizedBox(height: 9),
                          // a month of listening, one square per day, filling
                          // from the right the way the week does here
                          for (int r = 0; r < 4; r++)
                            Padding(
                              padding: EdgeInsets.only(bottom: r == 3 ? 0 : 4),
                              child: Row(
                                children: <Widget>[
                                  for (int c = 0; c < 7; c++) ...<Widget>[
                                    if (c > 0) const SizedBox(width: 4),
                                    Expanded(
                                      child: Container(
                                        height: 15,
                                        decoration: BoxDecoration(
                                          color: switch (_days[r * 7 + c]) {
                                            1 => _id.accent.withValues(alpha: 0.35),
                                            2 => _id.accent.withValues(alpha: 0.7),
                                            3 => _id.accent,
                                            _ => _id.line,
                                          },
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              Text('أقل', style: _id.body(7.5, color: _id.muted)),
                              const SizedBox(width: 5),
                              for (final double a in <double>[0.35, 0.7, 1])
                                Padding(
                                  padding: const EdgeInsets.only(left: 3),
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: _id.accent.withValues(alpha: a),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 5),
                              Text('أكتر', style: _id.body(7.5, color: _id.muted)),
                              const Spacer(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text('أكتر حاجة سمعتها',
                          style: _id.label(9, color: _id.muted)),
                    ),
                  ),
                  const SizedBox(height: 7),
                  for (final List<Object> t in _top)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 7),
                      child: Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.asset(t[0] as String, width: 26, height: 26, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 78,
                            child: Text(t[1] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _id.body(9.5, weight: FontWeight.w700)),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                      flex: t[2] as int,
                                      child: Container(height: 5, color: _id.accent)),
                                  Expanded(
                                      flex: 100 - (t[2] as int),
                                      child: Container(height: 5, color: _id.line)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          SizedBox(
                            width: 26,
                            child: Text('${_arabic(t[2] as int)}٪',
                                textAlign: TextAlign.left,
                                style: _id.body(8.5, color: _id.muted, weight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: <Widget>[
                        Glyph(G.library, size: 10, color: _id.muted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('الرقم ده من التطبيق بس، مش من كل حاجة سمعتها.',
                              style: _id.body(8.5, color: _id.muted)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Ringtone from any part of any song.
// =====================================================================
class CassetteRingtoneScreen extends StatelessWidget {
  const CassetteRingtoneScreen({super.key, this.screenHeight = 372});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'اعملها نغمة', trailing: IdChip(_id, 'نغمة')),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(_id.radiusSmall),
                            border: Border.all(color: _id.line, width: _id.borderWidth),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
                            child: Image.asset('assets/covers/hamo3.jpg', fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('عيال جديدة لانج',
                                  style: _id.body(12.5, weight: FontWeight.w700, height: 1.15)),
                              const SizedBox(height: 3),
                              Text('حمو المرشدي · اسحب على الشريط تختار الجزء',
                                  style: _id.body(8.5, color: _id.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // the tape, with the part that will become the ringtone lit
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 14, 11, 12),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Column(
                        children: <Widget>[
                          SizedBox(
                            height: 46,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                for (int i = 0; i < 34; i++) ...<Widget>[
                                  Expanded(
                                    child: Container(
                                      height: 10 + ((i * 23) % 34).toDouble(),
                                      // i counts from the right: 0:42 of a
                                      // 3:51 song starts 18% in, ends 28% in
                                      color: (i >= 6 && i <= 9)
                                          ? _id.accentAlt
                                          : _id.muted.withValues(alpha: 0.45),
                                    ),
                                  ),
                                  if (i < 33) const SizedBox(width: 2),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              // "٠:٤٢ لحد ١:٠٤": a word, because an arrow
                              // points the wrong way the moment it is Arabic
                              Text('٠:٤٢',
                                  style: _id.body(9.5,
                                      color: _id.accentAlt, weight: FontWeight.w700)),
                              const SizedBox(width: 5),
                              Text('لحد', style: _id.body(9, color: _id.muted)),
                              const SizedBox(width: 5),
                              Text('١:٠٤',
                                  style: _id.body(9.5,
                                      color: _id.accentAlt, weight: FontWeight.w700)),
                              const Spacer(),
                              IdChip(_id, '٢٢ ثانية', filled: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        IdChip(_id, 'الكورس', icon: G.bolt),
                        IdChip(_id, 'من الأول'),
                        IdChip(_id, 'آخر ٣٠ ثانية'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: <Widget>[
                        Glyph(G.signal, size: 10, color: _id.muted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('الموبايل بيقبل ٣٠ ثانية أو أقل، والمقطع ده ٢٢.',
                              style: _id.body(8.5, color: _id.muted)),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _Foot(
                    left: IdButton(_id, 'اسمع المقطع', icon: G.play, primary: false),
                    right: IdButton(_id, 'احفظها نغمة', icon: G.download),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// A playlist out of a screenshot someone sent you.
// =====================================================================
class CassetteFromImageScreen extends StatelessWidget {
  const CassetteFromImageScreen({super.key, this.screenHeight = 468});
  final double screenHeight;

  /// the four thumbnails of the fake capture
  static const List<String> _shots = <String>[
    'assets/covers/amrdiab.jpg',
    'assets/covers/hamo3.jpg',
    'assets/covers/tamer.jpg',
    'assets/covers/hamo1.jpg',
  ];

  static const List<List<Object>> _rows = <List<Object>>[
    <Object>['assets/covers/amrdiab.jpg', 'تملي معاك', 'عمرو دياب', true],
    <Object>['assets/covers/hamo3.jpg', 'عيال جديدة لانج', 'حمو المرشدي', true],
    <Object>['assets/covers/tamer.jpg', 'يا ساتر يا رب', 'تامر حسني', true],
    <Object>['', 'مكتوبة غلط في الصورة', 'سطر مش مفهوم', false],
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'قائمة من صورة', trailing: IdChip(_id, 'صورة')),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Row(
                        children: <Widget>[
                          // the screenshot itself, drawn as a small phone capture
                          Container(
                            width: 78,
                            height: 100,
                            padding: const EdgeInsets.fromLTRB(5, 5, 5, 4),
                            decoration: BoxDecoration(
                              color: _id.bg,
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: _id.line, width: _id.borderWidth),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                // a header, so it reads as a capture and not a
                                // loading skeleton
                                Row(
                                  children: <Widget>[
                                    Container(width: 9, height: 9, color: _id.muted),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Container(
                                            width: 26, height: 3, color: _id.muted),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                for (int i = 0; i < 4; i++)
                                  Padding(
                                    padding: EdgeInsets.only(bottom: i == 3 ? 0 : 3),
                                    child: Row(
                                      children: <Widget>[
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(2),
                                          child: i == 3
                                              ? Container(
                                                  width: 14,
                                                  height: 14,
                                                  color: _id.surfaceAlt,
                                                )
                                              : Image.asset(_shots[i],
                                                  width: 14, height: 14, fit: BoxFit.cover),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Container(
                                                  height: 3,
                                                  color: i == 3 ? _id.line : _id.text),
                                              const SizedBox(height: 2),
                                              Container(height: 3, width: 20, color: _id.line),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('لقيت ٩ أغاني', style: _id.display(21, height: 1.05)),
                                const SizedBox(height: 4),
                                Text('و٢ في الصورة مش عارف أقراهم.',
                                    style: _id.body(9, color: _id.muted)),
                                const SizedBox(height: 8),
                                Row(
                                  children: <Widget>[
                                    IdChip(_id, '٩ اتعرّفوا', icon: G.spark),
                                    const SizedBox(width: 5),
                                    IdChip(_id, '٢ مش واضحين'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text('اللي هيتضاف', style: _id.label(9, color: _id.muted)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final List<Object> r in _rows)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
                        decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                        child: Row(
                          children: <Widget>[
                            if ((r[0] as String).isEmpty)
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: _id.accent.withValues(alpha: 0.6),
                                      width: _id.borderWidth),
                                ),
                                child: Center(
                                    child: Glyph(G.search, size: 12, color: _id.accent)),
                              )
                            else
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Image.asset(r[0] as String,
                                    width: 28, height: 28, fit: BoxFit.cover),
                              ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(r[1] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: _id.body(9.5,
                                          weight: FontWeight.w700, height: 1.15)),
                                  const SizedBox(height: 2),
                                  Text(r[2] as String,
                                      style: _id.body(8, color: _id.muted, height: 1.15)),
                                ],
                              ),
                            ),
                            Text((r[3] as bool) ? 'هيتضاف' : 'مش لاقيه',
                                style: _id.body(8,
                                    color: (r[3] as bool) ? _id.accentAlt : _id.muted,
                                    weight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: <Widget>[
                        Text('الصورة بتتقرا على تليفونك ومش بتترفع.',
                            style: _id.body(8.5, color: _id.muted)),
                        const Spacer(),
                        IdButton(_id, 'ضيف الـ٩'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// A song's memories: not a diary, just what the app knows and can prove.
// =====================================================================
class CassetteMemoriesScreen extends StatelessWidget {
  const CassetteMemoriesScreen({super.key, this.screenHeight = 322});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'ذكريات الأغنية', trailing: IdChip(_id, '١٤ مرة')),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(_id.radiusSmall),
                            border: Border.all(color: _id.line, width: _id.borderWidth),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
                            child: Image.asset('assets/covers/hamo3.jpg', fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('عيال جديدة لانج',
                                  style: _id.body(13, weight: FontWeight.w700, height: 1.15)),
                              const SizedBox(height: 3),
                              Text('حمو المرشدي · سمعتها ١٤ مرة',
                                  style: _id.body(9, color: _id.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text('أول مرة', style: _id.body(8.5, color: _id.muted)),
                              const Spacer(),
                              Text('٣ مارس', style: _id.body(9.5, weight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: <Widget>[
                              Text('آخر مرة', style: _id.body(8.5, color: _id.muted)),
                              const Spacer(),
                              Text('امبارح ١١:٤٠ بالليل',
                                  style: _id.body(9.5, weight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: <Widget>[
                              Text('أكتر وقت بتسمعها فيه',
                                  style: _id.body(8.5, color: _id.muted)),
                              const Spacer(),
                              Text('بعد ١١ بالليل، ٦ مرات',
                                  style: _id.body(9.5, weight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                      decoration: BoxDecoration(
                        color: _id.accentAlt,
                        borderRadius: BorderRadius.circular(_id.radiusCard),
                      ),
                      child: Row(
                        children: <Widget>[
                          Glyph(G.spark, size: 13, color: _id.bg),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('١٢ أكتوبر سمعتها ٤ مرات في يوم واحد.',
                                style: _id.body(10, color: _id.bg, weight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: <Widget>[
                        Glyph(G.library, size: 10, color: _id.muted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('ده محسوب من التطبيق، ومفيش حاجة منه بتطلع من تليفونك.',
                              style: _id.body(8.5, color: _id.muted)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// The monthly data cap: one number, and the switches that keep it.
// =====================================================================
class CassetteBudgetScreen extends StatelessWidget {
  const CassetteBudgetScreen({super.key, this.screenHeight = 376});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'حد الشهر', trailing: IdChip(_id, 'بيانات')),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Column(
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Text('١.٤',
                                  style: _id.body(21,
                                      weight: FontWeight.w700, height: 1.0)),
                              const SizedBox(width: 5),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('من ٢ جيجا',
                                    style: _id.body(10, color: _id.muted)),
                              ),
                              const Spacer(),
                              IdChip(_id, 'فاضل ٣٠٪', icon: G.bolt),
                            ],
                          ),
                          const SizedBox(height: 9),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                    flex: 70, child: Container(height: 7, color: _id.accent)),
                                Expanded(
                                    flex: 30, child: Container(height: 7, color: _id.line)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              Text('فاضل ٠.٦ جيجا لحد آخر الشهر',
                                  style: _id.body(8.5, color: _id.muted)),
                              const Spacer(),
                              Text('٧٠٪ مستخدم',
                                  style: _id.body(8.5, color: _id.muted, weight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text('اللي بيحمي الحد',
                          style: _id.label(9, color: _id.muted)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _SwitchRow(
                    title: 'تحميل على الواي فاي بس',
                    hint: 'مفيش تحميل على بيانات الموبايل خالص.',
                    on: true,
                  ),
                  _SwitchRow(
                    title: 'وقّف التحميل عند الحد',
                    hint: 'لما توصل ٢ جيجا، التحميل يقف لوحده.',
                    on: true,
                  ),
                  _SwitchRow(
                    title: 'وضع البيانات القليلة',
                    hint: 'جودة أقل، ونفس الباقة تسمّعك أكتر.',
                    on: false,
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: <Widget>[
                        Text('الحد بيتصفّر أول كل شهر.',
                            style: _id.body(8.5, color: _id.muted)),
                        const Spacer(),
                        IdButton(_id, 'غيّر الحد', primary: false),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Latin digits in the data model, Arabic-Indic on the screen: the same
/// system the rest of the stats page uses.
String _arabic(int n) {
  const List<String> d = <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((String c) => d[int.parse(c)]).join();
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.title, required this.hint, required this.on});
  final String title;
  final String hint;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
        decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: _id.body(10, weight: FontWeight.w700, height: 1.15)),
                  const SizedBox(height: 2),
                  Text(hint, style: _id.body(8.5, color: _id.muted, height: 1.2)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 34,
              height: 19,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: on ? _id.accentAlt : _id.line,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Align(
                alignment: on ? Alignment.centerLeft : Alignment.centerRight,
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: on ? _id.bg : _id.muted,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
