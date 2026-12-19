import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'main.dart' show G, Glyph, Grain;
import 'mark.dart' show CassetteMark;

const Identity _id = kCassette;

/// A full-width call to action. [IdButton] is built to sit in a row, so the
/// screens that need one obvious next step use this instead of stretching it.
class _Cta extends StatelessWidget {
  const _Cta(this.label, {this.primary = true, this.icon, this.enabled = true});
  final String label;
  final bool primary;
  final G? icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final Color fg = !enabled
        ? _id.muted
        : (primary ? _id.onAccent : _id.text);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: !enabled
            ? _id.surfaceAlt
            : (primary ? _id.accent : Colors.transparent),
        borderRadius: BorderRadius.circular(_id.radiusSmall + 2),
        border: Border.all(
            color: !enabled ? _id.line : (primary ? _id.accent : _id.line),
            width: _id.borderWidth),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Glyph(icon!, size: 11, color: fg),
            const SizedBox(width: 6),
          ],
          Text(label,
              style: _id.body(12, color: fg, weight: FontWeight.w700, height: 1.1)),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.title, this.trailing, this.back = true});
  final String title;
  final Widget? trailing;
  final bool back;

  @override
  Widget build(BuildContext context) {
    // The title sits dead centre whatever is on either side, so a wide chip on
    // one end cannot push it off the middle of the phone.
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: SizedBox(
        height: 30,
        child: Stack(
          children: <Widget>[
            if (back)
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
// 1. First run — the promise, before anything is asked for.
// =====================================================================
class CassetteWelcomeScreen extends StatelessWidget {
  const CassetteWelcomeScreen({super.key, this.screenHeight = 550});
  final double screenHeight;

  static const List<List<Object>> _promises = <List<Object>>[
    <Object>[G.download, 'بيشتغل من غير نت', 'أي أغنية تنزّلها بتفضل على تليفونك.'],
    <Object>[G.bolt, 'بتعرف تكلفتها', 'قبل ما تشغّل، بتقولك الأغنية هتاخد كام ميجا.'],
    <Object>[G.spark, 'بتفهم العربي', 'اطلب قائمة بكلامك: «حاجة هادية ومصري».'],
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text('كاسيت', style: _id.display(15, height: 1.1)),
                        const SizedBox(width: 8),
                        IdChip(_id, 'أول تشغيل'),
                        const Spacer(),
                        Text('١ من ٣', style: _id.label(9, color: _id.muted)),
                      ],
                    ),
                    const SizedBox(height: 30),
                    // the launcher icon itself, in a frame: a bare square of
                    // slightly-different black reads as a mistake
                    Center(
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: _id.line, width: _id.borderWidth),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: Image.asset('assets/logos/mark.png', fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(child: Text('كاسيت', style: _id.display(44, height: 1.0))),
                    const SizedBox(height: 8),
                    Center(
                      child: Text('كل حاجة على شريط',
                          style: _id.body(12, color: _id.muted, weight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 26),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Column(
                        children: <Widget>[
                          for (final List<Object> p in _promises)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(_id.radiusSmall - 2),
                                      border: Border.all(color: _id.line, width: _id.borderWidth),
                                    ),
                                    child: Center(
                                        child: Glyph(p[0] as G, size: 12, color: _id.accentAlt)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(p[1] as String,
                                            style: _id.body(11,
                                                weight: FontWeight.w700, height: 1.15)),
                                        const SizedBox(height: 2),
                                        Text(p[2] as String,
                                            style: _id.body(9, color: _id.muted, height: 1.25)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const _Cta('يلا نبدأ'),
                    const SizedBox(height: 10),
                    Center(
                      child: Text('عندي حساب · دخول',
                          style: _id.body(10, color: _id.muted, weight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text('مفيش حساب، ومفيش حاجة بتسيب تليفونك.',
                          style: _id.body(8.5, color: _id.muted)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// 2. First run, step two — what do you actually listen to.
// =====================================================================
class CassetteTasteScreen extends StatelessWidget {
  const CassetteTasteScreen({super.key, this.screenHeight = 460});
  final double screenHeight;

  /// picked: the order he tapped them, 0 = not picked.
  static const List<List<Object>> _tiles = <List<Object>>[
    <Object>['assets/covers/amrdiab.jpg', 'عمرو دياب', 1],
    <Object>['assets/covers/hamo1.jpg', 'حمو المرشدي', 2],
    <Object>['assets/covers/tamer.jpg', 'تامر حسني', 0],
    <Object>['', 'مهرجانات', 0],
    <Object>['', 'طرب قديم', 0],
    <Object>['', 'اختاروا لي', 0],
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
                  _Bar(
                    title: 'خطوة ٢ من ٣',
                    trailing: Center(
                      child: Text('عدّي',
                          style: _id.body(9.5, color: _id.muted, weight: FontWeight.w700)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('بتسمع إيه؟', style: _id.display(28, height: 1.05)),
                        const SizedBox(height: 5),
                        Text('اختار ٣ على الأقل. سؤال واحد وخلاص.',
                            style: _id.body(10, color: _id.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: <Widget>[
                        for (int r = 0; r < 2; r++)
                          Padding(
                            padding: EdgeInsets.only(bottom: r == 0 ? 8 : 0),
                            child: Row(
                              children: <Widget>[
                                for (int c = 0; c < 3; c++) ...<Widget>[
                                  if (c > 0) const SizedBox(width: 8),
                                  Expanded(child: _TasteTile(tile: _tiles[r * 3 + c])),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text('٢ من ٦ مختارين',
                                style: _id.body(9.5, color: _id.accentAlt, weight: FontWeight.w700)),
                            const Spacer(),
                            Text('فاضل واحدة و«كمّل» بيشتغل',
                                style: _id.body(9, color: _id.muted)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // off until three are picked: the rule has to be visible
                        const _Cta('اختار ٣ على الأقل', enabled: false),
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

class _TasteTile extends StatelessWidget {
  const _TasteTile({required this.tile});
  final List<Object> tile;

  @override
  Widget build(BuildContext context) {
    final String cover = tile[0] as String;
    final String name = tile[1] as String;
    final int picked = tile[2] as int;
    final bool on = picked > 0;

    return Container(
      height: 104,
      decoration: BoxDecoration(
        color: _id.surfaceAlt,
        borderRadius: BorderRadius.circular(_id.radiusSmall),
        border: Border.all(
          color: on ? _id.accentAlt : _id.line,
          width: on ? 2 : _id.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (cover.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    CassetteMark(
                      width: 46,
                      shell: _id.line,
                      reel: _id.surfaceAlt,
                      ink: _id.bg,
                      ring: _id.surfaceAlt,
                      detail: false,
                    ),
                    const SizedBox(height: 6),
                    Text(name,
                        style: _id.body(9, color: _id.muted, weight: FontWeight.w700)),
                  ],
                ),
              )
            else ...<Widget>[
              Image.asset(cover, fit: BoxFit.cover),
              // a tape label strip, opaque: the artwork prints its own name and
              // two names on top of each other is a mess, not a design
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
                  color: _id.bg.withValues(alpha: 0.94),
                  child: Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _id.body(9, color: _id.text, weight: FontWeight.w700, height: 1.1)),
                ),
              ),
            ],
            if (on)
              Positioned(
                top: 5,
                left: 5,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(color: _id.accentAlt, shape: BoxShape.circle),
                  child: Center(
                    child: Text('${picked == 1 ? '١' : picked == 2 ? '٢' : '٣'}',
                        style: _id.body(9.5, color: _id.bg, weight: FontWeight.w700, height: 1.0)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// 3. An empty library that says the truth instead of decorating it.
// =====================================================================
class CassetteEmptyLibraryScreen extends StatelessWidget {
  const CassetteEmptyLibraryScreen({super.key, this.screenHeight = 470});
  final double screenHeight;

  static const List<List<Object>> _ways = <List<Object>>[
    <Object>[G.download, 'استورد من يوتيوب ميوزيك', 'بلاي ليست أو المكتبة كلها، بنفس الترتيب.'],
    <Object>[G.search, 'دوّر باسم أغنية أو مطرب', 'بالعربي، أو بسطر من الكلمات.'],
    <Object>[G.play, 'شغّل اللي على تليفونك', 'الملفات اللي عندك، من غير نت.'],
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
                  _Bar(title: 'مكتبتي', trailing: IdChip(_id, 'فاضية')),
                  const SizedBox(height: 18),
                  // an empty tape, drawn in the outline colour: nothing recorded yet
                  CassetteMark(
                    width: 168,
                    shell: _id.line,
                    reel: _id.surfaceAlt,
                    ink: _id.bg,
                    ring: _id.surfaceAlt,
                    detail: true,
                  ),
                  const SizedBox(height: 16),
                  Text('مكتبتك لسه فاضية', style: _id.display(26, height: 1.05)),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text('مفيش أغنية واحدة. مش هنحطّلك حاجة من عندنا عشان تبان مليانة.',
                        textAlign: TextAlign.center,
                        style: _id.body(9.5, color: _id.muted, height: 1.35)),
                  ),
                  const SizedBox(height: 18),
                  for (final List<Object> w in _ways)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                        decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(_id.radiusSmall - 2),
                                border: Border.all(color: _id.line, width: _id.borderWidth),
                              ),
                              child: Center(child: Glyph(w[0] as G, size: 13, color: _id.text)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(w[1] as String,
                                      style: _id.body(10.5,
                                          weight: FontWeight.w700, height: 1.15)),
                                  const SizedBox(height: 2),
                                  Text(w[2] as String,
                                      style: _id.body(8.5, color: _id.muted, height: 1.2)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Glyph(G.chevron, size: 11, color: _id.muted),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: <Widget>[
                        Glyph(G.library, size: 10, color: _id.muted),
                        const SizedBox(width: 6),
                        Text('مفيش حاجة بتطلع من تليفونك.',
                            style: _id.body(8.5, color: _id.muted)),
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
// 4. No connection — what still plays, and what honestly does not.
// =====================================================================
class CassetteOfflineScreen extends StatelessWidget {
  const CassetteOfflineScreen({super.key, this.screenHeight = 372});
  final double screenHeight;

  static const List<String> _works = <String>[
    'البحث في اللي متحمّل بس',
    'الكلمات والترجمة محفوظة مع الأغنية',
    'اطلب قائمة بالعربي من مكتبتك',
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
                  _Bar(title: 'من غير نت', trailing: IdChip(_id, 'أوفلاين')),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _id.accentAlt, width: _id.borderWidth),
                          ),
                          child: Center(child: Glyph(G.wifi, size: 16, color: _id.accentAlt)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('الشريط شغال برضه', style: _id.display(20, height: 1.05)),
                              const SizedBox(height: 3),
                              Text('اللي نزّلته مش محتاج نت. الباقي مستني.',
                                  style: _id.body(9, color: _id.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // the one number this screen is about, straight from the downloads screen
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                      decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('١١ أغنية متحمّلة',
                                    style: _id.body(12, weight: FontWeight.w700, height: 1.15)),
                                const SizedBox(height: 3),
                                Row(
                                  children: <Widget>[
                                    Text('٤٧.٨', style: _id.mono(9, color: _id.text)),
                                    Text(' ميجا على تليفونك',
                                        style: _id.body(9, color: _id.muted)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IdButton(_id, 'شغّلهم', icon: G.play),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('شغال من غير نت',
                            style: _id.body(9, color: _id.muted, weight: FontWeight.w700)),
                        const SizedBox(height: 7),
                        for (final String w in _works)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                      color: _id.accentAlt, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(w, style: _id.body(10, height: 1.2)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(_id.radiusSmall),
                        border: Border.all(color: _id.line, width: _id.borderWidth),
                      ),
                      child: Row(
                        children: <Widget>[
                          Glyph(G.signal, size: 11, color: _id.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                                'واقف لحد ما النت يرجع: الجديد، والمقترحات، وأي أغنية مش متحمّلة.',
                                style: _id.body(8.5, color: _id.muted, height: 1.3)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: <Widget>[
                        Text('بيحاول لوحده كل دقيقة', style: _id.body(8.5, color: _id.muted)),
                        const Spacer(),
                        IdButton(_id, 'جرّب تاني', primary: false),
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
