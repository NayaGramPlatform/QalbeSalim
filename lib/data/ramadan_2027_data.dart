/// Ramadan 2027 (1448 AH) Special Islamic Experience Data Model & Content.
///
/// Scholarly Integrity Rules:
/// - The 10-10-10 division (Mercy / Forgiveness / Liberation) is presented
///   explicitly as an educational and devotional framework — NOT claimed to be
///   established by Sahih Hadith.
/// - Every Quranic ayah cites exact Surah:Ayah; every Hadith cites collection,
///   number, and grading.
/// - Dates are computed dynamically from the tabular Hijri calendar adjusted by
///   the user's moon-sighting offset (-2..+2 days), never hardcoded as final.

class RamadanVerseRef {
  final String arabic;
  final String translationBn;
  final String translationEn;
  final String reference;

  const RamadanVerseRef({
    required this.arabic,
    required this.translationBn,
    required this.translationEn,
    required this.reference,
  });
}

class RamadanHadithRef {
  final String textBn;
  final String textEn;
  final String source;
  final String gradeBn;
  final String gradeEn;

  const RamadanHadithRef({
    required this.textBn,
    required this.textEn,
    required this.source,
    required this.gradeBn,
    required this.gradeEn,
  });
}

class RamadanDuaItem {
  final String titleBn;
  final String titleEn;
  final String arabic;
  final String pronunciationBn;
  final String meaningBn;
  final String meaningEn;
  final String sourceNoteBn;
  final String sourceNoteEn;

  const RamadanDuaItem({
    required this.titleBn,
    required this.titleEn,
    required this.arabic,
    required this.pronunciationBn,
    required this.meaningBn,
    required this.meaningEn,
    required this.sourceNoteBn,
    required this.sourceNoteEn,
  });
}

class RamadanAmalItem {
  final String id;
  final String titleBn;
  final String titleEn;

  const RamadanAmalItem({
    required this.id,
    required this.titleBn,
    required this.titleEn,
  });
}

class RamadanStage2027 {
  final String id;
  final int stageNumber;
  final int startDay;
  final int endDay;
  final String titleBn;
  final String titleEn;
  final String arabicTitle;
  final String daysLabelBn;
  final String daysLabelEn;
  final int gradientStartHex;
  final int gradientEndHex;
  final RamadanVerseRef verse;
  final List<RamadanHadithRef> hadiths;
  final List<RamadanDuaItem> duas;
  final String reflectionTitleBn;
  final String reflectionTitleEn;
  final String reflectionBn;
  final String reflectionEn;
  final List<RamadanAmalItem> dailyAmals;

  const RamadanStage2027({
    required this.id,
    required this.stageNumber,
    required this.startDay,
    required this.endDay,
    required this.titleBn,
    required this.titleEn,
    required this.arabicTitle,
    required this.daysLabelBn,
    required this.daysLabelEn,
    required this.gradientStartHex,
    required this.gradientEndHex,
    required this.verse,
    required this.hadiths,
    required this.duas,
    required this.reflectionTitleBn,
    required this.reflectionTitleEn,
    required this.reflectionBn,
    required this.reflectionEn,
    required this.dailyAmals,
  });
}

class LaylatulQadrItem {
  final String titleBn;
  final String titleEn;
  final String detailBn;
  final String detailEn;
  final String ref;

  const LaylatulQadrItem({
    required this.titleBn,
    required this.titleEn,
    required this.detailBn,
    required this.detailEn,
    required this.ref,
  });
}

const String kRamadanThreeStagesDisclaimerBn =
    'শিক্ষামূলক কাঠামো ও দলিলগত নোট: রমজানকে ১০-১০-১০ দিন (রহমত, মাগফিরাত ও নাজাত) হিসেবে সাজানো এখানে একটি শিক্ষামূলক ও আত্মশুদ্ধিমূলক বিন্যাস মাত্র — এটি সহীহ হাদীস দ্বারা নির্ধারিত কোনো বাধ্যতামূলক ভাগ নয়। প্রচলিত যে বর্ণনায় এই তিন ভাগের উল্লেখ পাওয়া যায় (ইবনে খুযাইমা, শু‘আবুল ঈমান), বহু মুহাদ্দিস সেটিকে সনদগতভাবে দুর্বল (দঈফ) বলেছেন। বরং রমজানের প্রতিটি দিন ও রাতই মহান আল্লাহর রহমত, ক্ষমা ও জাহান্নাম থেকে মুক্তির সুযোগ।';

const String kRamadanThreeStagesDisclaimerEn =
    'Educational Framework & Hadith Note: Organizing Ramadan into three 10-day themes (Mercy, Forgiveness, Liberation) is presented solely as an educational and devotional structure — NOT as a classification established by Sahih Hadith. Scholars have graded the widely quoted three-Ashra narration (Ibn Khuzaymah / Shu‘ab al-Iman) as weak in its chain. Every single day and night of Ramadan carries Allah’s mercy, forgiveness, and deliverance.';

const List<RamadanStage2027> kRamadan2027Stages = [
  RamadanStage2027(
    id: 'stage_1_rahmat',
    stageNumber: 1,
    startDay: 1,
    endDay: 10,
    titleBn: 'প্রথম ১০ দিন — রহমত',
    titleEn: 'First 10 Days — Mercy',
    arabicTitle: 'رَحْمَة',
    daysLabelBn: '১–১০ রমজান (শিক্ষামূলক বিন্যাস)',
    daysLabelEn: '1–10 Ramadan (Educational Frame)',
    gradientStartHex: 0xFF0D47A1,
    gradientEndHex: 0xFF0284C7,
    verse: RamadanVerseRef(
      arabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا كُتِبَ عَلَيْكُمُ الصِّيَامُ كَمَا كُتِبَ عَلَى الَّذِينَ مِن قَبْلِكُمْ لَعَلَّكُمْ تَتَّقُونَ',
      translationBn:
          'হে মুমিনগণ! তোমাদের ওপর রোজা ফরজ করা হয়েছে, যেমন তোমাদের পূর্ববর্তীদের ওপর ফরজ করা হয়েছিল, যাতে তোমরা তাকওয়া অর্জন করতে পারো।',
      translationEn:
          'O believers! Fasting has been prescribed for you as it was for those before you, so that you may attain Taqwa.',
      reference: 'সূরা আল-বাকারা ২:১৮৩',
    ),
    hadiths: [
      RamadanHadithRef(
        textBn:
            'যে ব্যক্তি ঈমান ও সওয়াবের আশায় রমজানের রোজা রাখবে, তার পূর্ববর্তী গুনাহসমূহ ক্ষমা করে দেওয়া হবে।',
        textEn:
            'Whoever fasts Ramadan out of sincere faith and hoping for reward, his past sins will be forgiven.',
        source: 'সহীহ আল-বুখারী ১৯০১; সহীহ মুসলিম ৭৬০',
        gradeBn: 'মুত্তাফাকুন আলাইহি (সহীহ)',
        gradeEn: 'Agreed Upon (Sahih)',
      ),
      RamadanHadithRef(
        textBn:
            'রমজান মাস এলে জান্নাতের দরজাসমূহ খুলে দেওয়া হয়, জাহান্নামের দরজাসমূহ বন্ধ করা হয় এবং শয়তানদের শৃঙ্খলিত করা হয়।',
        textEn:
            'When Ramadan arrives, the gates of Paradise are opened, the gates of Hell are closed, and the devils are chained.',
        source: 'সহীহ আল-বুখারী ১৮৯৯; সহীহ মুসলিম ১০৭৯',
        gradeBn: 'মুত্তাফাকুন আলাইহি (সহীহ)',
        gradeEn: 'Agreed Upon (Sahih)',
      ),
    ],
    duas: [
      RamadanDuaItem(
        titleBn: 'ক্ষমা ও রহমত প্রার্থনার কুরআনী দোয়া',
        titleEn: 'Quranic Dua for Mercy & Forgiveness',
        arabic: 'رَبِّ اغْفِرْ وَارْحَمْ وَأَنْتَ خَيْرُ الرَّاحِمِينَ',
        pronunciationBn: 'রব্বিগফির ওয়ারহাম ওয়া আনতা খাইরুর রাহিমীন',
        meaningBn: 'হে আমার প্রতিপালক! ক্ষমা করুন ও দয়া করুন; আপনিই সর্বশ্রেষ্ঠ দয়ালু।',
        meaningEn: 'My Lord, forgive and have mercy; You are the best of the merciful.',
        sourceNoteBn: 'সূরা আল-মুমিনূন ২৩:১১৮ (কুরআনী দোয়া — কোনো নির্দিষ্ট দশকের জন্য নির্ধারিত নয়)',
        sourceNoteEn: 'Surah Al-Mu’minun 23:118 (general Quranic dua, beneficial anytime)',
      ),
      RamadanDuaItem(
        titleBn: 'ইফতারের সময় সুন্নাহ দোয়া',
        titleEn: 'Authentic Iftar Dua',
        arabic: 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
        pronunciationBn: 'যাহাবায যামাউ ওয়াবতাল্লাতিল ‘উরূকু ওয়া ছাবাতাল আজরু ইনশাআল্লাহ',
        meaningBn: 'পিপাসা দূর হয়েছে, শিরা-উপশিরা সিক্ত হয়েছে এবং ইনশাআল্লাহ প্রতিদান নিশ্চিত হয়েছে।',
        meaningEn: 'The thirst has gone, the veins are moistened, and the reward is assured, if Allah wills.',
        sourceNoteBn: 'সুনান আবু দাউদ ২৩৫৭ (হাসান / সহীহ)',
        sourceNoteEn: 'Sunan Abi Dawud 2357 (Hasan/Sahih)',
      ),
    ],
    reflectionTitleBn: 'রোজার প্রথম শিক্ষা: তাকওয়া ও সংযম',
    reflectionTitleEn: 'Core Lesson: Taqwa & Restraint',
    reflectionBn:
        'রোজা কেবল ক্ষুধা ও তৃষ্ণা সহ্য করা নয়; এটি চোখ, কান, জিহ্বা ও অন্তরের সংযমের প্রশিক্ষণ। প্রথম দশকে নিয়মিত ফরজ সালাত, সময়মতো সাহরি ও ইফতার, অল্প হলেও দৈনিক কুরআন তিলাওয়াত এবং কারও সাথে অযথা তর্ক ও গীবত থেকে নিজেকে বাঁচিয়ে রাখার অভ্যাস গড়ে তুলুন।',
    reflectionEn:
        'Fasting is not merely abstaining from food and water; it trains the eyes, ears, tongue, and heart. During the opening days, build steady habits: punctual obligatory prayers, regular Quran reading, guarding the tongue from gossip, and gentle kindness toward family.',
    dailyAmals: [
      RamadanAmalItem(id: 'r27_s1_fajr', titleBn: 'জামাআত বা ওয়াক্তমতো ৫ ওয়াক্ত ফরজ সালাত আদায়', titleEn: 'Pray all 5 daily fard prayers on time'),
      RamadanAmalItem(id: 'r27_s1_quran', titleBn: 'অর্থসহ অন্তত ১ রুকু / ৫–১০ পৃষ্ঠা কুরআন তিলাওয়াত', titleEn: 'Read Quran daily with meaning (at least 1 ruku)'),
      RamadanAmalItem(id: 'r27_s1_tongue', titleBn: 'গীবত, মিথ্যা ও অযথা তর্ক থেকে জিহ্বাকে রক্ষা করা', titleEn: 'Guard tongue from gossip, lies & harsh speech'),
      RamadanAmalItem(id: 'r27_s1_sadaqah', titleBn: 'পরিবার বা অভাবীর প্রতি অল্প হলেও সদকা ও সহযোগিতা', titleEn: 'Give small daily charity or help someone in need'),
      RamadanAmalItem(id: 'r27_s1_parents', titleBn: 'পিতা-মাতা ও আত্মীয়দের সাথে সদাচরণ ও খোঁজখবর নেওয়া', titleEn: 'Show kindness and check in on parents/relatives'),
    ],
  ),
  RamadanStage2027(
    id: 'stage_2_maghfirat',
    stageNumber: 2,
    startDay: 11,
    endDay: 20,
    titleBn: 'দ্বিতীয় ১০ দিন — মাগফিরাত',
    titleEn: 'Second 10 Days — Forgiveness',
    arabicTitle: 'مَغْفِرَة',
    daysLabelBn: '১১–২০ রমজান (শিক্ষামূলক বিন্যাস)',
    daysLabelEn: '11–20 Ramadan (Educational Frame)',
    gradientStartHex: 0xFF0284C7,
    gradientEndHex: 0xFF059669,
    verse: RamadanVerseRef(
      arabic: 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا',
      translationBn:
          'বলুন, হে আমার বান্দাগণ, যারা নিজেদের ওপর জুলুম করেছ! তোমরা আল্লাহর রহমত থেকে নিরাশ হয়ো না। নিশ্চয়ই আল্লাহ সমস্ত গুনাহ ক্ষমা করে দেন।',
      translationEn:
          'Say, O My servants who have transgressed against themselves: do not despair of the mercy of Allah. Indeed, Allah forgives all sins.',
      reference: 'সূরা আয-যুমার ৩৯:৫৩',
    ),
    hadiths: [
      RamadanHadithRef(
        textBn:
            'আল্লাহর শপথ! আমি প্রতিদিন আল্লাহর কাছে ৭০ বারেরও বেশি ইস্তিগফার (ক্ষমা প্রার্থনা) ও তাওবা করি।',
        textEn:
            'By Allah, I seek Allah’s forgiveness and turn to Him in repentance more than seventy times each day.',
        source: 'সহীহ আল-বুখারী ৬৩০৭',
        gradeBn: 'সহীহ',
        gradeEn: 'Sahih',
      ),
      RamadanHadithRef(
        textBn:
            'যে ব্যক্তি মিথ্যা কথা ও সে অনুযায়ী কাজ পরিত্যাগ করে না, তার পানাহার ত্যাগ করায় আল্লাহর কোনো প্রয়োজন নেই।',
        textEn:
            'Whoever does not give up false speech and acting upon it, Allah has no need of him giving up food and drink.',
        source: 'সহীহ আল-বুখারী ১৯০৩',
        gradeBn: 'সহীহ',
        gradeEn: 'Sahih',
      ),
    ],
    duas: [
      RamadanDuaItem(
        titleBn: 'সাইয়্যিদুল ইস্তিগফার (সর্বশ্রেষ্ঠ ক্ষমা প্রার্থনা)',
        titleEn: 'Sayyidul Istighfar (Master Supplication for Forgiveness)',
        arabic:
            'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
        pronunciationBn:
            'আল্লাহুম্মা আনতা রাব্বী লা ইলাহা ইল্লা আনতা, খালাকতানী ওয়া আনা আবদুকা... ফাগফিরলী ফা-ইন্নাহু লা ইয়াগফিরুয যুনূবা ইল্লা আনতা।',
        meaningBn:
            'হে আল্লাহ! আপনিই আমার প্রতিপালক, আপনি ছাড়া কোনো সত্য উপাস্য নেই। আপনি আমাকে সৃষ্টি করেছেন এবং আমি আপনার বান্দা... অতএব আমাকে ক্ষমা করুন; নিশ্চয়ই আপনি ছাড়া গুনাহ ক্ষমা করার কেউ নেই।',
        meaningEn:
            'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant... forgive me, for none forgives sins except You.',
        sourceNoteBn: 'সহীহ আল-বুখারী ৬৩০৬ (সহীহ)',
        sourceNoteEn: 'Sahih al-Bukhari 6306 (Sahih)',
      ),
      RamadanDuaItem(
        titleBn: 'নিজেদের ওপর জুলুম স্বীকার করে কুরআনী দোয়া',
        titleEn: 'Quranic Dua of Repentance (Adam & Hawwa)',
        arabic: 'رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
        pronunciationBn: 'রাব্বানা যালামনা আনফুসানা ওয়া ইল্লাম তাগফির লানা ওয়া তারহামনা লানাকূনান্না মিনাল খাসিরীন',
        meaningBn:
            'হে আমাদের প্রতিপালক! আমরা নিজেদের ওপর জুলুম করেছি; আপনি যদি আমাদের ক্ষমা না করেন ও দয়া না করেন, তবে আমরা ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হব।',
        meaningEn:
            'Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy upon us, we will surely be among the losers.',
        sourceNoteBn: 'সূরা আল-আ‘রাফ ৭:২৩ (কুরআনী দোয়া)',
        sourceNoteEn: 'Surah Al-A‘raf 7:23 (Quranic dua)',
      ),
    ],
    reflectionTitleBn: 'আত্মসমালোচনা ও মানুষের হক আদায়',
    reflectionTitleEn: 'Self-Accountability & Restoring Rights',
    reflectionBn:
        'মাঝের দিনগুলোতে অলসতা আসতে পারে। এই সময় নিজের অতীত ভুলগুলো স্মরণ করে খাঁটি তাওবা করুন — গুনাহ ছেড়ে দিন, অনুতপ্ত হোন এবং ভবিষ্যতে না ফেরার দৃঢ় সংকল্প করুন। কারও মনে কষ্ট দিয়ে থাকলে বা পাওনা বাকি থাকলে তা পরিশোধ ও ক্ষমা চাওয়ার চেষ্টা করুন।',
    reflectionEn:
        'Mid-Ramadan fatigue is natural. Use these days for sincere Tawbah: stop the sin, feel remorse, and resolve not to return. Where you have wronged another person or owe a right, seek forgiveness and settle obligations.',
    dailyAmals: [
      RamadanAmalItem(id: 'r27_s2_istighfar', titleBn: 'সকাল-সন্ধ্যা সাইয়্যিদুল ইস্তিগফার ও ১০০ বার ইস্তিগফার', titleEn: 'Recite Sayyidul Istighfar & daily istighfar'),
      RamadanAmalItem(id: 'r27_s2_tawbah', titleBn: 'একটি খারাপ অভ্যাস ত্যাগ করার দৃঢ় অঙ্গীকার ও অনুসরণ', titleEn: 'Actively leave one harmful habit today'),
      RamadanAmalItem(id: 'r27_s2_rights', titleBn: 'কারও হক বা মনোমালিন্য মিটিয়ে ক্ষমাশীলতা দেখানো', titleEn: 'Mend a strained tie or forgive someone'),
      RamadanAmalItem(id: 'r27_s2_taraweeh', titleBn: 'মনোযোগ ও খুশু সহকারে তারাবিহ / কিয়ামুল লাইল আদায়', titleEn: 'Offer Taraweeh / Qiyam with focus and calm'),
      RamadanAmalItem(id: 'r27_s2_dua_iftar', titleBn: 'ইফতারের আগে অন্তত ৫ মিনিট একাগ্রচিত্তে দোয়া করা', titleEn: 'Spend 5 focused minutes making dua before Iftar'),
    ],
  ),
  RamadanStage2027(
    id: 'stage_3_najat',
    stageNumber: 3,
    startDay: 21,
    endDay: 30,
    titleBn: 'শেষ ১০ দিন — নাজাত ও লাইলাতুল কদর',
    titleEn: 'Last 10 Days — Refuge & Laylatul Qadr',
    arabicTitle: 'نَجَاة',
    daysLabelBn: '২১–৩০ রমজান (বিজোড় রাতে কদর অনুসন্ধান)',
    daysLabelEn: '21–30 Ramadan (Seek Qadr on Odd Nights)',
    gradientStartHex: 0xFF0A2A66,
    gradientEndHex: 0xFF7C3AED,
    verse: RamadanVerseRef(
      arabic: 'إِنَّا أَنزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ ۝ وَمَا أَدْرَاكَ مَا لَيْلَةُ الْقَدْرِ ۝ لَيْلَةُ الْقَدْرِ خَيْرٌ مِّنْ أَلْفِ شَهْرٍ',
      translationBn:
          'নিশ্চয়ই আমি এটি (কুরআন) অবতীর্ণ করেছি কদরের রাতে। আপনি কি জানেন কদরের রাত কী? কদরের রাত এক হাজার মাসের চেয়েও উত্তম।',
      translationEn:
          'Indeed, We sent it (the Quran) down during the Night of Decree. And what can make you know what the Night of Decree is? The Night of Decree is better than a thousand months.',
      reference: 'সূরা আল-কদর ৯৭:১–৩',
    ),
    hadiths: [
      RamadanHadithRef(
        textBn:
            'শেষ দশক শুরু হলে রাসূলুল্লাহ ﷺ কোমর বেঁধে নিতেন, রাত জাগতেন এবং তাঁর পরিবারকে জাগিয়ে দিতেন।',
        textEn:
            'When the last ten days entered, the Prophet ﷺ tightened his waist belt, stayed awake at night, and woke his family.',
        source: 'সহীহ আল-বুখারী ২০২৪; সহীহ মুসলিম ১১৭৪',
        gradeBn: 'মুত্তাফাকুন আলাইহি (সহীহ)',
        gradeEn: 'Agreed Upon (Sahih)',
      ),
      RamadanHadithRef(
        textBn:
            'তোমরা রমজানের শেষ দশকের বিজোড় রাতগুলোতে লাইলাতুল কদর অনুসন্ধান করো।',
        textEn:
            'Seek Laylatul Qadr among the odd nights of the last ten nights of Ramadan.',
        source: 'সহীহ আল-বুখারী ২০১৭',
        gradeBn: 'সহীহ',
        gradeEn: 'Sahih',
      ),
    ],
    duas: [
      RamadanDuaItem(
        titleBn: 'লাইলাতুল কদরের সহীহ দোয়া',
        titleEn: 'Authentic Dua for Laylatul Qadr',
        arabic: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
        pronunciationBn: 'আল্লাহুম্মা ইন্নাকা ‘আফুউউন তুহিব্বুল ‘আফওয়া ফা‘ফু ‘আন্নী',
        meaningBn:
            'হে আল্লাহ! আপনি পরম ক্ষমাশীল, ক্ষমা পছন্দ করেন; অতএব আমাকে ক্ষমা করে দিন।',
        meaningEn:
            'O Allah, You are Most Pardoning and love to pardon, so pardon me.',
        sourceNoteBn: 'জামে আত-তিরমিযী ৩৫১৩; ইবনে মাজাহ ৩৮৫০ (সহীহ)',
        sourceNoteEn: 'Jami at-Tirmidhi 3513; Ibn Majah 3850 (Sahih)',
      ),
      RamadanDuaItem(
        titleBn: 'দুনিয়া ও আখিরাতের কল্যাণ ও জাহান্নাম থেকে মুক্তির দোয়া',
        titleEn: 'Dua for Good in Both Worlds & Refuge from Fire',
        arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        pronunciationBn: 'রাব্বানা আতিনা ফিদ্দুনইয়া হাসানাতাঁও ওয়া ফিল আখিরাতি হাসানাতাঁও ওয়াকিনা আযাবান নার',
        meaningBn:
            'হে আমাদের প্রতিপালক! আমাদের দুনিয়াতে কল্যাণ দান করুন, আখিরাতেও কল্যাণ দান করুন এবং জাহান্নামের আজাব থেকে আমাদের রক্ষা করুন।',
        meaningEn:
            'Our Lord, grant us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
        sourceNoteBn: 'সূরা আল-বাকারা ২:২০১ (সহীহ আল-বুখারী ও মুসলিমে বর্ণিত)',
        sourceNoteEn: 'Surah Al-Baqarah 2:201 (Bukhari & Muslim)',
      ),
    ],
    reflectionTitleBn: 'শেষ দশক: ইবাদতের চূড়ান্ত প্রস্তুতি ও স্থায়ী পরিবর্তন',
    reflectionTitleEn: 'Finishing Strong & Carrying Ramadan Forward',
    reflectionBn:
        'একটি বছর চলে যাওয়ার আগে শেষ দশক আমাদের জন্য সুবর্ণ সুযোগ। সম্ভব হলে ইতিকাফ করুন, নতুবা প্রতিদিন কিছু সময় দুনিয়াবি ব্যস্ততা কমিয়ে একান্তে কুরআন, তাহাজ্জুদ ও দোয়ায় কাটান। ঈদের আগেই সদকাতুল ফিতর আদায় নিশ্চিত করুন এবং রমজানের ভালো অভ্যাস সারা বছর ধরে রাখার পরিকল্পনা করুন।',
    reflectionEn:
        'The final ten nights are the spiritual summit of the year. Observe I‘tikaf if possible, or carve out quiet hours away from screens for Tahajjud, Quran, and heartfelt dua. Ensure Zakat al-Fitr is paid before Eid prayer, and pick 2 habits to carry beyond Ramadan.',
    dailyAmals: [
      RamadanAmalItem(id: 'r27_s3_odd_nights', titleBn: 'বিজোড় রাতগুলোতে (২১, ২৩, ২৫, ২৭, ২৯) অতিরিক্ত কিয়াম ও দোয়া', titleEn: 'Increase Qiyam & dua on odd nights (21, 23, 25, 27, 29)'),
      RamadanAmalItem(id: 'r27_s3_qadr_dua', titleBn: '“আল্লাহুম্মা ইন্নাকা আফুউউন...” দোয়াটি বেশি বেশি পাঠ করা', titleEn: 'Frequently recite the Laylatul Qadr dua'),
      RamadanAmalItem(id: 'r27_s3_quran_khatm', titleBn: 'কুরআন তিলাওয়াত ও অনুধাবনে বাড়তি সময় দেওয়া', titleEn: 'Dedicate extra quiet time to Quran recitation'),
      RamadanAmalItem(id: 'r27_s3_fitr', titleBn: 'ঈদের আগেই সদকাতুল ফিতর ও জাকাতের হিসাব সম্পন্ন করা', titleEn: 'Prepare Zakat al-Fitr & charity obligations early'),
      RamadanAmalItem(id: 'r27_s3_consistency', titleBn: 'রমজানের পর ধরে রাখার মতো ২টি স্থায়ী নেক আমল ঠিক করা', titleEn: 'Commit to 2 sustainable habits to continue after Eid'),
    ],
  ),
];

const List<LaylatulQadrItem> kLaylatulQadrGuide = [
  LaylatulQadrItem(
    titleBn: 'বিজোড় রাতগুলোতে অনুসন্ধান',
    titleEn: 'Seek on the Odd Nights',
    detailBn: '২১, ২৩, ২৫, ২৭ ও ২৯তম রাতে বিশেষভাবে সতর্ক থাকুন। কেবল ২৭তম রাতকেই চূড়ান্ত ধরে নেবেন না।',
    detailEn: 'Pay special devotion to the 21st, 23rd, 25th, 27th, and 29th nights — do not restrict worship to the 27th alone.',
    ref: 'সহীহ আল-বুখারী ২০১৭',
  ),
  LaylatulQadrItem(
    titleBn: 'মাগরিবের পর থেকেই প্রস্তুতি',
    titleEn: 'Start After Maghrib',
    detailBn: 'ইসলামী দিন সূর্যাস্ত থেকে শুরু হয়। অযথা মোবাইল স্ক্রল ও বাজারের ভিড় এড়িয়ে এশা ও তারাবিহ থেকে শুরু করে ফজর পর্যন্ত সময়টি কাজে লাগান।',
    detailEn: 'Islamic nights begin at sunset. Reduce distractions and pace yourself calmly from Isha/Taraweeh through Fajr.',
    ref: 'সূরা আল-কদর ৯৭:৫',
  ),
  LaylatulQadrItem(
    titleBn: 'ইতিকাফ ও একান্ত নির্জনতা',
    titleEn: 'I‘tikaf & Quiet Reflection',
    detailBn: 'সামর্থ্য থাকলে সুন্নত ইতিকাফ করুন; আর ঘরে থাকলে পরিবারের জন্য আলাদা শান্ত পরিবেশ তৈরি করে নিন।',
    detailEn: 'Observe Sunnah I‘tikaf if able; otherwise arrange quiet, device-free moments at home for prayer and reflection.',
    ref: 'সহীহ আল-বুখারী ২০২৬',
  ),
  LaylatulQadrItem(
    titleBn: 'অর্থ বুঝে দোয়া ও ক্ষমা প্রার্থনা',
    titleEn: 'Heartfelt Dua & Forgiveness',
    detailBn: 'নিজের, পরিবারের, পিতা-মাতার ও সমগ্র উম্মাহর কল্যাণ চেয়ে সহীহ দোয়া — “আল্লাহুম্মা ইন্নাকা আফুউউন তুহিব্বুল আফওয়া ফা‘ফু আন্নী” বেশি বেশি পড়ুন।',
    detailEn: 'Pray for yourself, parents, family, and humanity, especially repeating the authentic pardon dua taught to Aishah (RA).',
    ref: 'তিরমিযী ৩৫১৩ (সহীহ)',
  ),
];

/// Computes the tabular Hijri year/month/day for a Gregorian date shifted by [dayOffset].
({int year, int month, int day}) _tabularHijri(DateTime date, int dayOffset) {
  final adjusted = date.add(Duration(days: dayOffset));
  int day = adjusted.day;
  int month = adjusted.month;
  int year = adjusted.year;
  if (month < 3) {
    year -= 1;
    month += 12;
  }
  final int a = year ~/ 100;
  final int b = 2 - a + (a ~/ 4);
  final int jd = (365.25 * (year + 4716)).floor() +
      (30.6001 * (month + 1)).floor() +
      day +
      b -
      1524;
  int l = jd - 1948440 + 10632;
  final int n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final int j = (((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719)) +
      ((l ~/ 5670) * ((43 * l) ~/ 15238));
  l = l -
      (((30 - j) ~/ 15) * ((17719 * j) ~/ 50)) -
      ((j ~/ 16) * ((15238 * j) ~/ 43)) +
      29;
  final int hMonth = (24 * l) ~/ 709;
  final int hDay = l - ((709 * hMonth) ~/ 24);
  final int hYear = 30 * n + j - 30;
  return (year: hYear, month: hMonth, day: hDay);
}

/// Estimates the Gregorian start date of Ramadan 1448 AH (2027) using the tabular
/// Hijri calendar shifted by [moonOffsetDays] (-2..+2). Always subject to local moon sighting.
DateTime estimateRamadan2027Start({int moonOffsetDays = 0}) {
  final clamped = moonOffsetDays.clamp(-2, 2);
  for (int i = 0; i < 65; i++) {
    final candidate = DateTime(2027, 1, 20).add(Duration(days: i));
    final h = _tabularHijri(candidate, clamped);
    if (h.year == 1448 && h.month == 9 && h.day == 1) {
      return candidate;
    }
  }
  return DateTime(2027, 2, 8).subtract(Duration(days: clamped));
}

/// Returns total number of checkable Ramadan 2027 daily amal items.
int get totalRamadan2027AmalCount {
  int total = 0;
  for (final s in kRamadan2027Stages) {
    total += s.dailyAmals.length;
  }
  return total;
}
