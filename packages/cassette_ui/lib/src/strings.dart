/// The Arabic string layer. One place for every word the app says, so the app
/// speaks Arabic everywhere and no screen invents its own wording.
///
/// Rules followed here:
/// - Egyptian Arabic for anything spoken to the user, formal Arabic for labels.
/// - Numbers stay Latin inside sentences (as Egyptians write them in apps),
///   except where a word reads better than a digit.
/// - No English anywhere. Units are Arabic words: ميجا، دقيقة، أغنية.
class Ar {
  const Ar._();

  // ---------------------------------------------------------------------
  // Shell
  // ---------------------------------------------------------------------
  static const String appFallbackName = 'الموسيقى';
  static const String home = 'الرئيسية';
  static const String search = 'بحث';
  static const String library = 'مكتبتي';
  static const String navTogether = 'مع بعض';
  static const String radios = 'إذاعات';
  static const String settings = 'الإعدادات';
  static const String more = 'كل حاجة';
  static const String back = 'رجوع';
  static const String close = 'قفل';
  static const String done = 'تم';
  static const String cancel = 'إلغاء';
  static const String retry = 'جرّب تاني';
  static const String seeAll = 'شوف الكل';

  // ---------------------------------------------------------------------
  // Greetings and the no-account promise
  // ---------------------------------------------------------------------
  static const String hello = 'أهلاً يا سيف';
  static const String tagline = 'كل حاجة على شريط';
  static const String noAccount = 'من غير حساب';
  static const String noAccountLong = 'مفيش حساب، ومفيش حاجة بتسيب تليفونك.';
  static const String goodMorning = 'صباح الخير';
  static const String goodEvening = 'مساء الخير';

  // ---------------------------------------------------------------------
  // Home
  // ---------------------------------------------------------------------
  static const String tapeOfDay = 'شريط اليوم';
  static const String tapePicks = 'مختارات الشريط';
  static const String askInArabic = 'اكتب أغنية، أو اطلب قائمة بالعربي';
  static const String egyptRadios = 'إذاعات مصر';
  static const String live = 'حيّة';
  static const String liveNow = 'مباشر';
  static const String allRadios = 'كل الإذاعات';
  static const String pull = 'اسحب';
  static const String regenerate = 'غيّرها';
  static const String songsCount = '٣٤ أغنية';
  static const String tonightPick = 'اختيار الليلة';
  static const String chapters = 'فصول';
  static const String readyLists = 'قوائم جاهزة';
  static const String byArabic = 'بالعربي';
  static const String stations = 'محطات';
  static const String stationsSub = 'مدينة · جيل · لهجة';
  static const String sortedByData = 'مرتبة بالبيانات';
  static const String picks = 'مختارات';
  static const String lastSevenDays = 'آخر ٧ أيام';
  static const String minutesShort = 'دقيقة';
  static const String hoursShort = 'ساعات';

  // ---------------------------------------------------------------------
  // Data cost — the app's own idea, so its words matter most
  // ---------------------------------------------------------------------
  static const String dataSaverOn = 'وضع التوفير شغال';
  static const String dataSaverOff = 'وضع التوفير';
  static const String dataToday = '٤٨ ميجا النهارده بدل ٢١٠';
  static const String dataMonth = 'بيانات الشهر';
  static const String dataSaved = 'وفّرت ٧٧% الشهر ده';
  static const String dataAtPlay = 'عند التشغيل';
  static const String dataDetails = 'تفاصيل';
  static const String megabyte = 'ميجا';
  static const String megabytes = 'ميجا';
  static const String costBeforePlay = 'تكلفة الأغنية';
  static const String lowData = 'وضع البيانات القليلة';
  static const String lowDataHint = 'بيشغّل بجودة أقل، وتقدر تسمع أكتر بنفس الباقة.';
  static const String dataBudget = 'حد الشهر';
  static const String dataBudgetHint = 'لما توصل للحد، التطبيق يوقّف التحميل لوحده.';

  // ---------------------------------------------------------------------
  // Playing
  // ---------------------------------------------------------------------
  static const String play = 'شغّل';
  static const String pause = 'وقف';
  static const String next = 'التالي';
  static const String previous = 'اللي قبله';
  static const String fromChorus = 'من الكورس';
  static const String startFromChorus = 'ابدأ من الكورس';
  static const String lyrics = 'كلمات';
  static const String karaoke = 'كاريوكي';
  static const String syncedLyrics = 'كلمات متزامنة';
  static const String translateLyrics = 'ترجمة الكلمات';
  static const String explainLine = 'فسّر السطر';
  static const String slangMeaning = 'معنى الكلام';
  static const String queue = 'قائمة التشغيل';
  static const String nowPlaying = 'بيشتغل دلوقتي';
  static const String oneVersion = 'نسخة واحدة';
  static const String preview30 = '٣٠ ثانية';
  static const String preview30Hint = 'المتاح من الأغنية دي ٣٠ ثانية بس، مش الأغنية كاملة.';
  static const String oneVersionHint = 'شيلنا النسخ المكررة، دي أحسن نسخة.';
  static const String speed = 'السرعة';
  static const String volumeLevel = 'تسوية الصوت';
  static const String volumeLevelHint = 'كل الأغاني بنفس الصوت، مفيش أغنية عالية وأغنية واطية.';
  static const String sleepTimer = 'مؤقت النوم';
  static const String sleepFade = 'الصوت يخف بالتدريج';
  static const String download = 'تحميل';
  static const String downloaded = 'متحمّلة';
  static const String share = 'شارك';
  static const String shareCard = 'كارت الأغنية';
  static const String makeRingtone = 'اعملها نغمة';
  static const String ringtoneHint = 'اختار أي جزء من الأغنية وخليه نغمة موبايلك.';
  static const String reelsClip = 'كليب للريلز';
  static const String reelsHint = 'مقطع رأسي بكلمات متحركة، جاهز للنشر.';

  // ---------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------
  static const String searchHint = 'اكتب أغنية أو مطرب';
  static const String searchByLyric = 'دوّر بسطر من الكلمات';
  static const String searchByLyricHint = 'افتكر كلمة واحدة بس، وإحنا نلاقي الأغنية.';
  static const String searchByScreenshot = 'قائمة من صورة';
  static const String searchByScreenshotHint = 'صوّر شاشة قائمة أغاني، وإحنا نعملها قائمة عندك.';
  static const String searchByVoice = 'اتكلم';
  static const String searchArabicLatin = 'بين العربي والإنجليزي';
  static const String searchArabicLatinHint = 'تكتب «حمو» أو «Hamo»، نفس النتيجة.';
  static const String noResults = 'مفيش نتايج، جرّب كلمة تانية.';
  static const String searching = 'بندوّر…';
  static const String askPlaylist = 'اطلب قائمة بالعربي';
  static const String askPlaylistExample = '«حاجات هادية للسواقة»';
  static const String playlistReady = 'القائمة جاهزة';
  static const String searchEmptyTitle = 'دوّر على أي حاجة';
  static const String recentSearches = 'اللي بتدوّره كتير';
  static const String otherWays = 'طرق تانية تدوّر بيها';
  static const String voiceHint = 'قول اسم الأغنية بالعربي، وهو بيفهم.';
  static const String searchEmptyHint = 'اكتب أغنية أو مطرب، أو قولها بصوتك';
  static const String searchLatinHint = 'حمو أو Hamo، نفس النتيجة';
  static const String librarySub = 'مكتبتك';
  static const String sortNewest = 'الأحدث';
  static const String sortMost = 'الأكثر سماعًا';
  static const String sortAlpha = 'أبجدي';
  static const String downloadWifi = 'واي فاي بس';
  static const String downloadedCount = '٤١ أغنية على الجهاز';
  static const String playlistsCount = '٥ قوائم';
  static const String likedCount = '٤٢ أغنية';
  static const String deepCutsCount = '٩ أغاني';

  // ---------------------------------------------------------------------
  // Library
  // ---------------------------------------------------------------------
  static const String liked = 'اللي بتحبه';
  static const String downloads = 'التحميلات';
  static const String yourLists = 'قوائمك';
  static const String recentlyPlayed = 'آخر ما سمعت';
  static const String stats = 'إحصاءاتك';
  static const String listeningCalendar = 'تقويم السماع';
  static const String memories = 'ذكريات الأغاني';
  static const String memoriesHint = 'كل أغنية وانت سمعتها أول مرة فين ومع مين.';
  static const String deepCuts = 'حاجات منسية';
  static const String deepCutsHint = 'حبيتها وما اشتغلتش من ٦ شهور، أو ما اشتغلتش خالص.';
  static const String growingList = 'قائمة بتكبر لوحدها';
  static const String growingListHint = 'بتتعلّم من اللي بتسمعه وتزوّد لوحدها.';
  static const String newFromArtists = 'جديد مطربينك';
  static const String listenTogether = 'اسمعوا مع بعض';
  static const String listenTogetherHint = 'أغنية واحدة بتشتغل عندك وعند صحابك في نفس اللحظة.';
  static const String guessSong = 'خمّن الأغنية';
  static const String guessSongHint = '٥ ثواني من الأغنية، وخمّن.';
  static const String timeOfDay = 'على حسب الوقت';
  static const String timeOfDayHint = 'الصبح غير بالليل غير وقت السواقة.';
  static const String explicitFilter = 'فلتر الكلام';
  static const String explicitFilterHint = 'يشيل الأغاني اللي فيها كلام خارج.';

  // ---------------------------------------------------------------------
  // Radio
  // ---------------------------------------------------------------------
  static const String radioByCity = 'إذاعات المدن';
  static const String radioByEra = 'زمن الطرب';
  static const String radioByDialect = 'باللهجة';
  static const String cityTarab = 'طرب المدينة';
  static const String onAir = 'على الهوا';

  // ---------------------------------------------------------------------
  // Playback failure — the same words everywhere, so nothing reads as a crash
  // ---------------------------------------------------------------------
  static const String errPlayback =
      'مش قادر أشغّل الأغنية دي من الشبكة دي دلوقتي، جرّب أغنية تانية أو شبكة تانية.';
  static const String errNetwork = 'مش قادر أوصل للنت دلوقتي، جرّب تاني.';
  static const String errCatalogue = 'مش قادر أجيب الأغاني دلوقتي، جرّب تاني بعد شوية.';
  static const String errGone = 'الأغنية دي مش موجودة في الكتالوج، دوّر عليها تاني.';
  static const String errNoAudio = 'مش قادر أشغّل الأغنية دي دلوقتي، جرّب أغنية تانية.';
  static const String emptyTitle = 'مفيش حاجة هنا لسه';
  static const String emptyHint = 'دوّر على أغنية وابدأ.';

  // ---------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------
  static const String settingsData = 'البيانات';
  static const String settingsPlayback = 'التشغيل';
  static const String settingsLibrary = 'المكتبة';
  static const String wifiOnly = 'التحميل على الواي فاي بس';
  static const String monthlyCap = 'حد التحميل الشهري';
  static const String downloadQuality = 'جودة التحميل';
  static const String about = 'عن التطبيق';
  static const String version = 'الإصدار';
  static const String madeInEgypt = 'متعمول في مصر';

  // ---------------------------------------------------------------------
  // Feature names — the thirty, named once so no screen renames them
  // ---------------------------------------------------------------------
  static const List<String> featureNames = <String>[
    'سعر الأغنية بالبيانات',
    'وضع البيانات القليلة',
    'بحث عربي وإنجليزي',
    'أغنية واحدة بدون تكرار',
    'ابدأ من الكورس',
    'إذاعات بالمدينة والجيل واللهجة',
    'قائمة بالكلام العادي',
    'كلمات متزامنة وكاريوكي',
    'تحميل ومؤقت نوم بيخف',
    'كارت أغنية للمشاركة',
    'إحصاءات حقيقية',
    'بحث بسطر من الكلمات',
    'قائمة من صورة',
    'نغمة من أي جزء',
    'كليب رأسي بكلمات متحركة',
    'ترجمة الكلمات',
    'شرح الكلام المصري',
    'فلتر الكلام الخارج',
    'حد التحميل الشهري',
    'تحميل على الواي فاي بس',
    'تسوية الصوت',
    'سرعة مع ثبات الطبقة',
    'تقويم السماع',
    'جديد مطربينك أسبوعيًا',
    'قائمة بتكبر لوحدها',
    'اسمعوا مع بعض',
    'خمّن الأغنية',
    'حاجات منسية',
    'قوائم على حسب الوقت',
    'أوامر صوتية بالعربي',
  ];
}
