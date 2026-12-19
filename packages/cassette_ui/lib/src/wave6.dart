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

// =====================================================================
// 1. Six copies of the same song, one line in the library.
// =====================================================================
class CassetteDuplicatesScreen extends StatelessWidget {
  const CassetteDuplicatesScreen({super.key, this.screenHeight = 492});
  final double screenHeight;

  // name, bitrate, duration, size (duration x bitrate), note
  static const List<List<Object>> _versions = <List<Object>>[
    <Object>['النسخة الأصلية', '١٢٨ كيلو', '٣:٤٤', '٣.٦', 'أحسن نسخة'],
    <Object>['نسخة الريلز', '٩٦ كيلو', '٢:٤٤', '٢.٠', 'أقصر بـ٤٠ ثانية'],
    <Object>['تسجيل حفلة', '١٢٨ كيلو', '٤:١٢', '٤.٠', 'صوت الجمهور عالي'],
    <Object>['ريمكس', '١٢٨ كيلو', '٣:٥٨', '٣.٨', 'إيقاع مختلف'],
    <Object>['نسخة الألبوم التاني', '١٢٨ كيلو', '٣:٤٤', '٣.٦', 'نفس التسجيل'],
    <Object>['نسخة مرفوعة تاني', '٩٦ كيلو', '٣:٤٤', '٢.٧', 'نفس التسجيل'],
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
                  _Bar(title: 'نسخة واحدة', trailing: IdChip(_id, '٦ نسخ')),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(_id.radiusSmall),
                              border: Border.all(color: _id.line, width: _id.borderWidth),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
                              child: Image.asset('assets/covers/amrdiab.jpg', fit: BoxFit.cover),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('تملي معاك',
                                    style: _id.body(13, weight: FontWeight.w700, height: 1.15)),
                                const SizedBox(height: 3),
                                Text('عمرو دياب · ٣:٤٤ · ٣.٦ ميجا',
                                    style: _id.body(8.5, color: _id.muted)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          IdChip(_id, 'أحسن نسخة', filled: true, icon: G.bolt),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: <Widget>[
                        Text('كل النسخ الستة، وواحدة بس اللي بتظهر',
                            style: _id.body(9.5, color: _id.accentAlt, weight: FontWeight.w700)),
                        const Spacer(),
                        Text('٦ نسخ', style: _id.body(9, color: _id.muted, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final List<Object> v in _versions)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_id.radiusSmall),
                          border: Border.all(color: _id.line, width: _id.borderWidth),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(v[0] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: _id.body(9.5, color: _id.text, height: 1.15)),
                                  const SizedBox(height: 2),
                                  Text('${arabicDigits(v[1]!)} · ${arabicDigits(v[4]!)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: _id.body(8, color: _id.muted, height: 1.15)),
                                ],
                              ),
                            ),
                            Text(v[2] as String,
                                style: _id.body(9, color: _id.muted, weight: FontWeight.w700)),
                            const SizedBox(width: 6),
                            Text(v[3] as String,
                                style: _id.body(9, color: _id.muted, weight: FontWeight.w700)),
                            const SizedBox(width: 2),
                            Text('ميجا', style: _id.body(8, color: _id.muted)),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    decoration: BoxDecoration(
                      color: _id.surface,
                      border: Border(top: BorderSide(color: _id.line, width: 0.8)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Glyph(G.library, size: 10, color: _id.muted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('النسخ مش بتتمسح، بتتخبى. تقدر ترجّعها في أي وقت.',
                              style: _id.body(8.5, color: _id.muted)),
                        ),
                        const SizedBox(width: 6),
                        IdButton(_id, 'اعرضهم', primary: false),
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
// 2. Explicit lyrics: one switch, and a number that says what it hides.
// =====================================================================
class CassetteExplicitScreen extends StatelessWidget {
  const CassetteExplicitScreen({super.key, this.screenHeight = 316});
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
                  _Bar(title: 'الكلام الصريح', trailing: IdChip(_id, 'شغال')),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(_id.radiusSmall),
                              border: Border.all(color: _id.accentAlt, width: _id.borderWidth),
                            ),
                            child: Center(child: Glyph(G.text, size: 15, color: _id.accentAlt)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('١٢ أغنية مخفية',
                                    style: _id.body(12.5, weight: FontWeight.w700, height: 1.15)),
                                const SizedBox(height: 3),
                                Text('من ٥٤٠ في مكتبتك. مخفية في كل حاجة: البحث، القوايم، والتشغيل العشوائي.',
                                    style: _id.body(8.5, color: _id.muted, height: 1.25)),
                              ],
                            ),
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
                      child: Text('تعمل إيه فيهم؟', style: _id.label(9, color: _id.muted)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _Choice(
                    title: 'شيلها خالص',
                    hint: 'مش هتظهر في أي مكان، ولا في نتيجة بحث.',
                    on: true,
                  ),
                  _Choice(
                    title: 'سيبها بعلامة',
                    hint: 'بتظهر، وجنبها علامة «صريح» قبل ما تشغّلها.',
                    on: false,
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: <Widget>[
                        Text('الفلتر بيتحسب على الكلمات نفسها، مش على اسم الأغنية.',
                            style: _id.body(8.5, color: _id.muted)),
                        const Spacer(),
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

class _Choice extends StatelessWidget {
  const _Choice({required this.title, required this.hint, required this.on});
  final String title;
  final String hint;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        decoration: BoxDecoration(
          color: on ? _id.surfaceAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(_id.radiusSmall),
          border: Border.all(color: on ? _id.accentAlt : _id.line, width: _id.borderWidth),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: on ? _id.accentAlt : _id.muted, width: _id.borderWidth),
              ),
              child: on
                  ? Center(
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(color: _id.accentAlt, shape: BoxShape.circle),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: _id.body(10.5, weight: FontWeight.w700, height: 1.15)),
                  const SizedBox(height: 2),
                  Text(hint, style: _id.body(9.5, color: _id.muted, height: 1.2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// 3. What his own artists put out this week.
// =====================================================================
class CassetteWeeklyScreen extends StatelessWidget {
  const CassetteWeeklyScreen({super.key, this.screenHeight = 470});
  final double screenHeight;

  static const List<List<Object>> _rows = <List<Object>>[
    <Object>['assets/covers/amrdiab.jpg', 'ليلة', 'عمرو دياب', 'امبارح', '٣:١٢'],
    <Object>['assets/covers/hamo2.jpg', 'الولا حمو جه (نسخة جديدة)', 'حمو المرشدي', 'قبل ٣ أيام', '٣:٤٠'],
    <Object>['assets/covers/hamo1.jpg', 'كلام الناس', 'حمو المرشدي', 'قبل ٣ أيام', '٣:٠٥'],
    <Object>['assets/covers/tamer.jpg', 'على بالي', 'تامر حسني', 'قبل ٥ أيام', '٣:٢٨'],
    <Object>['assets/covers/hamo4.jpg', 'يا ليل', 'حمو المرشدي', 'قبل ٦ أيام', '٣:٥١'],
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
                  _Bar(title: 'جديد مطربينك', trailing: IdChip(_id, 'الأسبوع ده')),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('٥ حاجات نزلت', style: _id.display(24, height: 1.05)),
                          const SizedBox(height: 3),
                          Text('من ٣ مطربين بتسمعهم، من غير ما تدوّر.',
                              style: _id.body(9, color: _id.muted)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final List<Object> r in _rows)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
                        decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                        child: Row(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.asset(r[0] as String,
                                  width: 32, height: 32, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(r[1] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: _id.body(10, weight: FontWeight.w700, height: 1.15)),
                                  const SizedBox(height: 2),
                                  Text('${arabicDigits(r[2]!)} · ${arabicDigits(r[3]!)}',
                                      style: _id.body(8, color: _id.muted, height: 1.15)),
                                ],
                              ),
                            ),
                            Text(r[4] as String,
                                style: _id.body(9, color: _id.muted, weight: FontWeight.w700)),
                            const SizedBox(width: 7),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                  color: _id.accent, shape: BoxShape.circle),
                              child: Center(child: Glyph(G.play, size: 9, color: _id.onAccent)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    decoration: BoxDecoration(
                      color: _id.surface,
                      border: Border(top: BorderSide(color: _id.line, width: 0.8)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Text('بيتحدّث كل يوم', style: _id.label(9, color: _id.muted)),
                        const Spacer(),
                        IdButton(_id, 'اعمل قائمة بالأسبوع'),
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
// 4. Playlists that follow the clock, not a mood tag.
// =====================================================================
class CassetteTimeOfDayScreen extends StatelessWidget {
  const CassetteTimeOfDayScreen({super.key, this.screenHeight = 356});
  final double screenHeight;

  static const List<List<Object>> _parts = <List<Object>>[
    <Object>['الصبح', '٦ لحد ١١', '١٨ أغنية · ٦٤ دقيقة', false, 'أغاني هادية تبدأ بيها'],
    <Object>['بعد الضهر', '١١ لحد ٦', '٢٢ أغنية · ٧٩ دقيقة', false, 'أغاني شغل وطريق'],
    <Object>['بالليل', '٦ لحد ١٢', '١٤ أغنية · ٥٠ دقيقة', true, 'اللي بتسمعه قبل ما تنام'],
    <Object>['بعد ١٢', '١٢ لحد ٦', '٩ أغاني · ٣٨ دقيقة', false, 'أهدى حاجة في مكتبتك'],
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
                  _Bar(title: 'قوائم الوقت', trailing: IdChip(_id, '٧:٥٠ بالليل')),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('كل وقت وليه قايمته', style: _id.display(22, height: 1.05)),
                          const SizedBox(height: 3),
                          Text('بتتبني من اللي بتسمعه في نفس الوقت، وبتتغير لوحدها.',
                              style: _id.body(9, color: _id.muted)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final List<Object> p in _parts)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 7),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                        decoration: BoxDecoration(
                          color: (p[3] as bool) ? _id.surfaceAlt : Colors.transparent,
                          borderRadius: BorderRadius.circular(_id.radiusSmall),
                          border: Border.all(
                              color: (p[3] as bool) ? _id.accentAlt : _id.line,
                              width: _id.borderWidth),
                        ),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 60,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(p[0] as String,
                                      style: _id.body(10.5,
                                          weight: FontWeight.w700, height: 1.15)),
                                  const SizedBox(height: 2),
                                  Text(p[1] as String,
                                      style: _id.body(7.5, color: _id.muted, weight: FontWeight.w700)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(p[2] as String,
                                      style: _id.body(9.5, height: 1.15)),
                                  const SizedBox(height: 2),
                                  Text(p[4] as String,
                                      style: _id.body(8, color: _id.muted, height: 1.15)),
                                ],
                              ),
                            ),
                            if (p[3] as bool)
                              IdChip(_id, 'دلوقتي', filled: true)
                            else
                              Glyph(G.play, size: 12, color: _id.muted),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: <Widget>[
                        Glyph(G.spark, size: 10, color: _id.accentAlt),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('القايمة بتتبني كل أسبوع من سماعك، مش من كلام حد.',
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
// 5. Talking to it in Arabic, and seeing what it understood.
// =====================================================================
class CassetteVoiceScreen extends StatelessWidget {
  const CassetteVoiceScreen({super.key, this.screenHeight = 388});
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
                  _Bar(title: 'بصوتك', trailing: IdChip(_id, 'بيسمع')),
                  const SizedBox(height: 18),
                  // the mic, live
                  Center(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _id.accent,
                        border: Border.all(color: _id.accentAlt, width: 3),
                      ),
                      child: Center(child: Glyph(G.mic, size: 30, color: _id.onAccent)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 5,
                          height: 5,
                          decoration:
                              BoxDecoration(color: _id.accentAlt, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 5),
                        Text('بيسمع… اتكلم عادي',
                            style: _id.body(9, color: _id.accentAlt, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // what it heard, verbatim
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text('«شغّل حاجات هادية لمدة نص ساعة»',
                        textAlign: TextAlign.center,
                        style: _id.display(20, height: 1.35)),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text('فهمت', style: _id.label(9, color: _id.muted)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        IdChip(_id, 'هادي', filled: true, icon: G.moon),
                        IdChip(_id, '٣٠ دقيقة', filled: true),
                        IdChip(_id, 'من مكتبتي', filled: true),
                        IdChip(_id, 'شغّل دلوقتي', icon: G.play),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.asset('assets/covers/hamo1.jpg',
                                width: 28, height: 28, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text('هيبدأ بـ«ليل القاهرة»، ٩ أغاني و٢٩ دقيقة.',
                                style: _id.body(9.5, height: 1.25)),
                          ),
                          Glyph(G.bolt, size: 11, color: _id.accentAlt),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    decoration: BoxDecoration(
                      color: _id.surface,
                      border: Border(top: BorderSide(color: _id.line, width: 0.8)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Text('بيشتغل من غير نت كمان', style: _id.label(9, color: _id.muted)),
                        const Spacer(),
                        IdButton(_id, 'خلاص', primary: false),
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
