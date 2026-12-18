# كاسيت — حزمة الهوية والشاشات

حزمة Flutter جاهزة للتركيب: الهوية كاملة (ألوان، خطوط، مقاسات، أيقونات، لوجو)، والمكوّنات، و٣٤ شاشة، وكل الأصول. كل الشاشات اترندرت واتصوّرت على ٣٦٠ عرض × ٢ واتعرضت على صاحب التطبيق.

## التركيب

```yaml
# pubspec.yaml في تطبيق المحرك
dependencies:
  cassette_ui:
    path: packages/cassette_ui
```

```dart
import 'package:cassette_ui/cassette_ui.dart';
```

الخطوط والأصول معرّفة جوّه `pubspec.yaml` بتاع الحزمة نفسه، فمش محتاج تضيفها في التطبيق. المطلوب بس إن `flutter pub get` تشتغل.

## الهوية — `lib/src/identity.dart`

`const Identity kCassette` هو المصدر الوحيد لكل قيمة بصرية. مفيش رقم أو لون مكتوب بالإيد في أي شاشة.

| الرمز | القيمة | الاستخدام |
| --- | --- | --- |
| `bg` | `#0B0B0D` | خلفية كل الشاشات (أسفلت) |
| `surface` / `surfaceAlt` | `#141417` / `#1B1B20` | الكروت والصفوف |
| `text` | `#F2E7CF` | النص الأساسي (رملي) |
| `muted` | `#8C8A85` | النص التاني |
| `accent` | `#FF2E7E` | فوشيا: التشغيل، الاختيار، الأزرار الأساسية |
| `accentAlt` | `#D8FF4A` | أخضر ليموني: التأكيد، الحالة الشغالة، الأرقام المهمة |
| `onAccent` | `#0B0B0D` | النص فوق الفوشيا |
| `line` | `#2A2A30` | الحدود |
| `radius` / `radiusSmall` | ١٨ / ١٢ | الكروت / الصفوف والأزرار |
| `borderWidth` | ١.٢ | كل الحدود |

الخطوط: **Lalezar** للعناوين الكبيرة (`display`)، **IBM Plex Sans Arabic** للنص (`body`, `label`)، **JetBrains Mono** للاتيني التقني بس. النص العربي كله بخط عربي.

## الأيقونات

`Glyph(G.play)` وأخواتها. كلها مرسومة بـ`CustomPaint` في `main.dart`، مش صور، فبتكبر بأي مقاس وبتاخد أي لون. الأيقونات اللي ليها اتجاه (`chevron`, `next`) بتتعكس لوحدها في RTL.

## اللوجو

- `CassetteMark` — العلامة الصغيرة: أيقونة التطبيق، الهيدر، أي مكان صغير.
- `assets/logos/logo-b.png` — نسخة السبلاش بالحجم الكامل بس.
- الشكل: شريط كاسيت مبسّط جوّه مربع، بحدود سميكة، فوشيا + ليموني.

## الشاشات — ٣٤

كل شاشة widget مستقل، `StatelessWidget`، بتفرض RTL جوّاها (`Directionality(textDirection: rtl)`)، وبتحط نفسها في عرض ٣٦٠ وارتفاع متغيّر `screenHeight` (كل شاشة ليها ارتفاعها المضبوط عشان مفيش فراغ ولا قص). عشان تحطها في تطبيق حقيقي، حطّها جوّه `Scaffold` وخلّي `screenHeight` = ارتفاع الشاشة المتاح، أو استخدم `Expanded`.

| # | الشاشة | الكلاس | الملف |
| --- | --- | --- | --- |
| ١ | السبلاش | `CassetteSplash` | `splash.dart` |
| ٢ | الرئيسية | `CassetteHome` | `home.dart` |
| ٣ | البحث (فاضي) | `CassetteSearchEmptyScreen` | `search.dart` |
| ٤ | البحث (نتايج) | `CassetteSearchScreen` | `search.dart` |
| ٥ | المكتبة | `CassetteLibraryScreen` | `library.dart` |
| ٦ | البلاي ليست | `CassettePlaylistScreen` | `wave2.dart` |
| ٧ | الأرتست | `CassetteArtistScreen` | `wave2.dart` |
| ٨ | القايمة الجاية | `CassetteQueueScreen` | `wave2.dart` |
| ٩ | التحميلات | `CassetteDownloadsScreen` | `wave2.dart` |
| ١٠ | الإعدادات | `CassetteSettingsScreen` | `wave2.dart` |
| ١١ | المشغل الكامل | `CassettePlayerScreen` | `player.dart` |
| ١٢ | الكاريوكي (كلمات) | `CassetteKaraokeScreen` | `wave3.dart` |
| ١٣ | اسأل الأغنية | `CassetteAskScreen` | `wave3.dart` |
| ١٤ | خمّن الأغنية | `CassetteGuessScreen` | `wave3.dart` |
| ١٥ | اسمعها مع أصحابك | `CassetteTogetherScreen` | `wave3.dart` |
| ١٦ | كارت المشاركة | `CassetteShareCardScreen` | `wave3.dart` |
| ١٧ | مؤقت النوم | `CassetteSleepSheet` | `wave3.dart` |
| ١٨ | أول تشغيل | `CassetteWelcomeScreen` | `wave4.dart` |
| ١٩ | اختيار الطعم | `CassetteTasteScreen` | `wave4.dart` |
| ٢٠ | مكتبة فاضية | `CassetteEmptyLibraryScreen` | `wave4.dart` |
| ٢١ | من غير نت | `CassetteOfflineScreen` | `wave4.dart` |
| ٢٢ | الإحصاءات | `CassetteStatsScreen` | `wave5.dart` |
| ٢٣ | اعملها نغمة | `CassetteRingtoneScreen` | `wave5.dart` |
| ٢٤ | قائمة من صورة | `CassetteFromImageScreen` | `wave5.dart` |
| ٢٥ | ذكريات الأغنية | `CassetteMemoriesScreen` | `wave5.dart` |
| ٢٦ | حد الشهر | `CassetteBudgetScreen` | `wave5.dart` |
| ٢٧ | نسخة واحدة | `CassetteDuplicatesScreen` | `wave6.dart` |
| ٢٨ | الكلام الصريح | `CassetteExplicitScreen` | `wave6.dart` |
| ٢٩ | جديد مطربينك | `CassetteWeeklyScreen` | `wave6.dart` |
| ٣٠ | قوائم الوقت | `CassetteTimeOfDayScreen` | `wave6.dart` |
| ٣١ | بصوتك | `CassetteVoiceScreen` | `wave6.dart` |
| ٣٢ | صانع الريلز | `CassetteReelMaker` | `reels.dart` |
| ٣٣ | الإذاعات | — | **اتشالت بقرار صاحب التطبيق، ومفيش بديل** |
| ٣٤ | الهيدر والتنقّل | `CassetteHomeSystem` | `main.dart` |

## البيانات

الشاشات **مش متوصّلة بأي داتا**، وكلها فيها بيانات تجريبية مكتوبة جوّاها (أسماء أغاني، أرقام، صور من `assets/covers/`). كل رقم في أي شاشة متسق مع باقي أرقامها (المدد × الجودة = الأحجام، عدد الأغاني × متوسط المدة = الدقايق، النسب = ١٠٠٪)، فلو غيّرت رقم لازم تعدّل اللي بيتحسب منه. أول حاجة يعملها المحرك: يستبدل الثوابت دي بالداتا الحقيقية. الصور في `assets/covers/` صور تجريبية، بتتبدل بصور الأغاني الحقيقية.

## القواعد — `RULES.md`

فيها كل قواعد الاتجاه والنصوص والأرقام (RTL، المرايا، الأرقام العربي-هندي، إن كل رقم لازم يتطابق مع اللي حواليه، وإن مفيش مطرب أو أغنية مش موجودة في الأصول).

## الاختبارات

`test/render_all.dart` بيرندر كل الشاشة على ٢x في `test/shots/`:

```bash
flutter test --update-goldens test/render_all.dart
```

ده نفس اللي اتصوّر واتعرض. أي تغيير في الشكل هيبان هنا.
