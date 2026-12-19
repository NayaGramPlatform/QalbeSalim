import 'source_registry.dart';

class AkhirahSectionItem {
  final String headingBn;
  final String headingEn;
  final String contentBn;

  const AkhirahSectionItem({
    required this.headingBn,
    required this.headingEn,
    required this.contentBn,
  });
}

class AkhirahChapterEntry {
  final String id;
  final String titleBn;
  final String titleEn;
  final String subtitleBn;
  final String subtitleEn;
  final String introductionBn;
  final String quranSurahRef;
  final String quranArabic;
  final String quranPronunciationBn;
  final String quranTranslationBn;
  final String hadithSource;
  final String hadithGrade;
  final String hadithTextBn;
  final List<AkhirahSectionItem> sections;
  final List<String> actionableLessonsBn;
  final String duaArabic;
  final String duaMeaningBn;
  final String referenceBook;
  final String scholarlyNoteBn;
  final ContentVerificationStatus verificationStatus;
  final TranslationStatus translationStatus;

  const AkhirahChapterEntry({
    required this.id,
    required this.titleBn,
    required this.titleEn,
    required this.subtitleBn,
    required this.subtitleEn,
    required this.introductionBn,
    required this.quranSurahRef,
    required this.quranArabic,
    required this.quranPronunciationBn,
    required this.quranTranslationBn,
    required this.hadithSource,
    required this.hadithGrade,
    required this.hadithTextBn,
    required this.sections,
    required this.actionableLessonsBn,
    required this.duaArabic,
    required this.duaMeaningBn,
    required this.referenceBook,
    required this.scholarlyNoteBn,
    this.verificationStatus = ContentVerificationStatus.researcherReviewed,
    this.translationStatus = TranslationStatus.nativeSource,
  });
}

const List<AkhirahChapterEntry> kAkhirahJourneyChapters = [
  AkhirahChapterEntry(
    id: 'creation_and_dunya',
    titleBn: '১. মানুষের সৃষ্টি ও দুনিয়ার জীবন',
    titleEn: '1. Purpose of Creation & Dunya',
    subtitleBn: 'অস্থায়ী পরীক্ষার ক্ষেত্র এবং চিরস্থায়ী আখিরাতের প্রারম্ভিক সোপান',
    subtitleEn: 'A temporary proving ground preparing for eternal life',
    introductionBn:
      'মহান আল্লাহ তাআলা মানুষকে কেবল বিনোদন বা অস্থায়ী ভোগের জন্য নয়, বরং কে কর্মে শ্রেষ্ঠ তা পরীক্ষার জন্য সৃষ্টি করেছেন। দুনিয়ার জীবন আখিরাতের শস্যক্ষেত্র — এখানে যা বপন করা হবে, পরকালে তাই কাটতে হবে।',
    quranSurahRef: 'সূরা আল-মুলক · ৬৭:২',
    quranArabic: 'الَّذِي خَلَقَ الْمَوْتَ وَالْحَيَاةَ لِيَبْلُوَكُمْ أَيُّكُمْ أَحْسَنُ عَمَلًا ۚ وَهُوَ الْعَزِيزُ الْغَفُورُ',
    quranPronunciationBn: 'আল্লাযী খালাক্বাল মাওতা ওয়াল হায়াতা লিইয়াবলুওয়াকুম আইয়্যুকুম আহসানু ‘আমালা; ওয়া হুওয়াল ‘আযীযুল গফূর।',
    quranTranslationBn: 'যিনি মৃত্যু ও জীবন সৃষ্টি করেছেন—যাতে তিনি পরীক্ষা করতে পারেন তোমাদের মধ্যে কে কর্মে শ্রেষ্ঠ। আর তিনি পরাক্রমশালী, পরম ক্ষমাশীল।',
    hadithSource: 'সহিহ বুখারি · ৬৪১৬',
    hadithGrade: 'সহিহ',
    hadithTextBn: 'রাসূলুল্লাহ (সা.) ইবনে উমর (রা.)-এর কাঁধে হাত রেখে বললেন: “দুনিয়াতে এমনভাবে থাকো যেন তুমি একজন অপরিচিত মুসাফির অথবা পথচারী।”',
    sections: [
      AkhirahSectionItem(
        headingBn: 'দুনিয়ার প্রকৃত স্বরূপ',
        headingEn: 'The Reality of This World',
        contentBn: 'কুরআনুল কারীমে দুনিয়ার জীবনকে ক্ষণস্থায়ী সামগ্রী বলা হয়েছে। ঈমানদার ব্যক্তি দুনিয়ার বৈধ নেয়ামত কৃতজ্ঞতার সাথে গ্রহণ করেন, তবে কখনো দুনিয়াকে চিরস্থায়ী ঠিকানা মনে করেন না।',
      ),
      AkhirahSectionItem(
        headingBn: 'পরীক্ষা ও নিয়তের মূল্য',
        headingEn: 'Purpose of Life’s Tests',
        contentBn: 'মানুষের সুখ-দুঃখ, সচ্ছলতা ও অভাব—সবই আল্লাহর পরীক্ষা। সচ্ছলতায় শোকর আর বিপদে সবর—এই দুই গুণই মুমিনের পরকালের পাথেয় বাড়ায়।',
      ),
    ],
    actionableLessonsBn: [
      'প্রতিদিন ফজরের পর ভাবুন: আজকের দিনটিই হয়তো আখিরাতের প্রস্তুতির শেষ সুযোগ।',
      'দুনিয়ার মোহে অন্ধ না হয়ে নিয়মিত ফরজ ইবাদত ও গোপন সদকার অভ্যাস গড়ে তুলুন।',
    ],
    duaArabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    duaMeaningBn: 'হে আমাদের রব! আমাদেরকে দুনিয়াতে কল্যাণ দান করুন এবং আখিরাতেও কল্যাণ দান করুন এবং জাহান্নামের আযাব থেকে রক্ষা করুন। (সূরা আল-বাকারাহ ২:২০১)',
    referenceBook: 'আল-কুরআনুল কারীম (৬৭:২) · সহিহ বুখারি (৬৪১৬) · তাফসির ইবনে কাসির',
    scholarlyNoteBn: 'ধ্রুপদী ও প্রামাণ্য উৎস থেকে সংকলিত। ব্যক্তিগত জটিল মাসআলায় যোগ্য আলেমের পরামর্শ নিন।',
  ),
  AkhirahChapterEntry(
    id: 'death_and_barzakh',
    titleBn: '২. মৃত্যু ও বারযাখ জীবন',
    titleEn: '2. Death & The Life of Barzakh',
    subtitleBn: 'রূহের প্রস্থান, কবরের প্রথম মঞ্জিল ও মুনকার-নাকিরের প্রশ্নোত্তর',
    subtitleEn: 'Departure of the soul and the first stage of the Hereafter',
    introductionBn:
      'মৃত্যু কারো জন্যই অপেক্ষা করে না; নির্ধারিত মুহূর্তে প্রতিটি প্রাণীকে মৃত্যুর স্বাদ গ্রহণ করতে হবে। মৃত্যুর পর শুরু হয় বারযাখ—দুনিয়া ও কিয়ামতের মধ্যবর্তী অন্তর্বর্তীকালীন জগৎ।',
    quranSurahRef: 'সূরা আল-মুমিনূন · ২৩:৯৯-১০০',
    quranArabic: 'حَتَّىٰ إِذَا جَاءَ أَحَدَهُمُ الْمَوْتُ قَالَ رَبِّ ارْجِعُونِ ۝ لَعَلِّي أَعْمَلُ صَالِحًا فِيمَا تَرَكْتُ',
    quranPronunciationBn: 'হাত্তা ইযা জাআ আহাদাহুমুল মাওতু ক্বালা রাব্বিরজি‘ঊন; লা‘আল্লী আ‘মালু সালিহান ফীমা তারাকতু।',
    quranTranslationBn: 'অবশেষে যখন তাদের কারো নিকট মৃত্যু উপস্থিত হয়, তখন সে বলে: “হে আমার রব! আমাকে ফিরিয়ে দিন, যাতে আমি যে সৎকর্ম পেছনে রেখে এসেছি তা করতে পারি।”',
    hadithSource: 'সুনান আত-তিরমিযী · ২৩০৮ (হাসান)',
    hadithGrade: 'হাসান',
    hadithTextBn: 'উসমান (রা.) কবরের পাশে দাঁড়ালে কাঁদতেন এবং বলতেন, রাসূলুল্লাহ (সা.) বলেছেন: “কবর হলো আখিরাতের মঞ্জিলসমূহের প্রথম মঞ্জিল। কেউ এখান থেকে মুক্তি পেলে পরবর্তী ধাপগুলো সহজ হয়, আর মুক্তি না পেলে পরবর্তী ধাপগুলো আরও কঠিন হয়।”',
    sections: [
      AkhirahSectionItem(
        headingBn: 'কবরের তিনটি মৌলিক প্রশ্ন',
        headingEn: 'The Three Questions in the Grave',
        contentBn: 'দাফনের পর ফেরেশতাদ্বয় এসে তিনটি প্রশ্ন করবেন: (১) তোমার রব কে? (২) তোমার দ্বীন কী? (৩) এই নবী (মুহাম্মদ সা.) সম্পর্কে তোমার পরিচয় কী? দুনিয়ার আমল ও ঈমানের ওপর ভিত্তি করেই সেদিন জবাব দেওয়া সম্ভব হবে।',
      ),
      AkhirahSectionItem(
        headingBn: 'নেককার ও অবাধ্যদের অবস্থান',
        headingEn: 'Peace vs. Distress in the Grave',
        contentBn: 'মুমিনের কবর দৃষ্টির শেষ সীমা পর্যন্ত প্রশস্ত ও আলোকিত করা হয় এবং জান্নাতের বাতাস বইতে থাকে। আর অবাধ্যদের জন্য কবর সংকীর্ণ ও শাস্তিময় হয়ে ওঠে।',
      ),
    ],
    actionableLessonsBn: [
      'মৃত্যুকে বেশি বেশি স্মরণ করা—হাদিসে একে “স্বাদ ও ভোগবিলাস ছিন্নকারী স্মরণ” বলা হয়েছে।',
      'নিয়মিত সূরা আল-মুলক পাঠ করা এবং প্রতি নামাজের শেষে কবরের আযাব থেকে পানাহ চাওয়া।',
    ],
    duaArabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ وَمِنْ عَذَابِ جَهَنَّمَ',
    duaMeaningBn: 'হে আল্লাহ! আমি আপনার কাছে কবরের আযাব ও জাহান্নামের আযাব থেকে আশ্রয় চাই। (সহিহ বুখারি ও মুসলিম)',
    referenceBook: 'আত-তাযকিরাহ (ইমাম কুরতুবি রহ.) · কিতাবুর রূহ (ইবনুল কাইয়্যিম রহ.)',
    scholarlyNoteBn: 'বারযাখের বিবরণ কেবল ওহীর মাধ্যমেই জানা যায়; তাই সহিহ দলীলের সীমার মধ্যেই থাকা আবশ্যক।',
  ),
  AkhirahChapterEntry(
    id: 'signs_and_trumpet',
    titleBn: '৩. কিয়ামতের আলামত ও শিংগাধ্বনি',
    titleEn: '3. Signs of the Hour & The Trumpet',
    subtitleBn: 'মহাপ্রলয়, হযরত ইসরাফীল (আ.)-এর শিংগায় ফুঁক ও নতুন জগৎ',
    subtitleEn: 'The cosmic upheaval and the blowing of the Horn',
    introductionBn:
      'একদিন এই সুশৃঙ্খল পৃথিবী ও আকাশমণ্ডলী আল্লাহর হুকুমে ভেঙে পড়বে। ইসরাফীল (আ.) আল্লাহর আদেশে শিংগায় ফুঁক দেবেন এবং প্রথম ফুঁকেই মহাপ্রলয় সংঘটিত হবে।',
    quranSurahRef: 'সূরা আয-যুমার · ৩৯:৬৮',
    quranArabic: 'وَنُفِخَ فِي الصُّورِ فَصَعِقَ مَن فِي السَّمَاوَاتِ وَمَن فِي الْأَرْضِ إِلَّا مَن شَاءَ اللَّهُ ۖ ثُمَّ نُفِخَ فِيهِ أُخْرَىٰ فَإِذَا هُمْ قِيَامٌ يَنظُرُونَ',
    quranPronunciationBn: 'ওয়া নুফিখা ফিস সূরি ফাসা‘ইক্বা মান ফিস সামাওয়াতি ওয়া মান ফিল আরদি ইল্লা মান শাআল্লাহু, ছুম্মা নুফিখা ফীহি উখরা ফাইযা হুম ক্বিয়ামু ইয়ানযুরূন।',
    quranTranslationBn: 'আর শিংগায় ফুঁক দেওয়া হবে, ফলে আসমানসমূহ ও জমিনে যারা আছে সবাই অচেতন হয়ে পড়বে—আল্লাহ যাকে ইচ্ছা করেন সে ব্যতীত। অতঃপর আবারও শিংগায় ফুঁক দেওয়া হবে, তখনই তারা দাঁড়িয়ে তাকাতে থাকবে।',
    hadithSource: 'জামে আত-তিরমিযী · ২৪৩১ (সহিহ)',
    hadithGrade: 'সহিহ',
    hadithTextBn: 'রাসূলুল্লাহ (সা.) বলেছেন: “আমি কীভাবে নিশ্চিন্তে আনন্দ করব, যখন শিংগাবহনকারী ফেরেশতা শিংগা মুখে তুলে নিয়েছেন, কপাল ঝুঁকিয়ে কান পেতে আছেন কখন নির্দেশ আসে আর তিনি ফুঁক দেবেন!”',
    sections: [
      AkhirahSectionItem(
        headingBn: 'অস্থায়ী জগতের সমাপ্তি',
        headingEn: 'End of the Temporary Universe',
        contentBn: 'সেদিন সূর্য নিভে যাবে, নক্ষত্র খসে পড়বে, পাহাড় ধুনিত তুলার মতো উড়বে এবং সমুদ্র উত্তাল অগ্নিকুণ্ডে পরিণত হবে। দুনিয়ার ক্ষমতা ও অর্থ-সম্পদ কোনো কাজে আসবে না।',
      ),
      AkhirahSectionItem(
        headingBn: 'ভয় নয়, সজাগ প্রস্তুতি',
        headingEn: 'Awake Preparation Over Panic',
        contentBn: 'কিয়ামতের আলোচনা মুমিনকে অহেতুক আতঙ্কিত করার জন্য নয়, বরং অহংকার ত্যাগ করে আল্লাহর দিকে ফিরে আসার ও সময়কে কাজে লাগানোর প্রেরণা দেয়।',
      ),
    ],
    actionableLessonsBn: [
      'সময় নষ্ট করা ও পরনিন্দা ছেড়ে প্রতিদিন অন্তত কিছু নেক কাজ স্থায়ীভাবে নিয়মিত করুন।',
      'হযরত রাসূল (সা.)-এর শিক্ষা অনুযায়ী অন্তরের অহংকার দূর করে বিনয় অবলম্বন করুন।',
    ],
    duaArabic: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    duaMeaningBn: 'হে অন্তরসমূহের পরিবর্তনকারী! আমার অন্তরকে আপনার দ্বীনের ওপর অবিচল রাখুন। (তিরমিযী)',
    referenceBook: 'আল-বিদায়া ওয়ান-নিহায়া (ফিতান ও আশরাতুস সা‘আহ) · সহিহ মুসলিম',
    scholarlyNoteBn: 'কিয়ামতের নির্দিষ্ট তারিখ একমাত্র আল্লাহই জানেন; কেউ তারিখ নির্ধারণ করলে তা বিশ্বাস করা যাবে না।',
  ),
  AkhirahChapterEntry(
    id: 'resurrection_and_hashar',
    titleBn: '৪. পুনরুত্থান ও হাশরের ময়দান',
    titleEn: '4. Resurrection & Field of Gathering',
    subtitleBn: 'সকল সৃষ্টির মহা-সমাবেশ, সূর্যের নিকটবর্তী তাপ এবং শাফায়াতুল কুবরা',
    subtitleEn: 'The Great Gathering, intense heat, and Supreme Intercession',
    introductionBn:
      'দ্বিতীয় শিংগাধ্বনির পর আদম (আ.) থেকে শেষ মানুষ পর্যন্ত সবাইকে এক বিশাল সমতল ময়দানে একত্রিত করা হবে। সেদিন মানুষের একমাত্র চিন্তা হবে নিজেদের আমল ও হিসাব-নিকাশ।',
    quranSurahRef: 'সূরা ত্বহা · ২০:১০৫-১০৭',
    quranArabic: 'وَيَسْأَلُونَكَ عَنِ الْجِبَالِ فَقُلْ يَنسِفُهَا رَبِّي نَسْفًا ۝ فَيَذَرُهَا قَاعًا صَفْصَفًا',
    quranPronunciationBn: 'ওয়া ইয়াসআলূনাকা ‘আনিল জিবালি ফাক্বুল ইয়ানসিফুহা রাব্বী নাসফা; ফাইয়াযারুহা ক্বা‘আন সাফসফা।',
    quranTranslationBn: 'তারা আপনাকে পাহাড়সমূহ সম্পর্কে জিজ্ঞেস করে। বলুন: আমার রব সেগুলোকে চূর্ণ-বিচূর্ণ করে উড়িয়ে দেবেন; অতঃপর জমিনকে এক সমতল মসৃণ ময়দানে পরিণত করবেন।',
    hadithSource: 'সহিহ বুখারি · ৬৫৩১ ও সহিহ মুসলিম · ২৮৬৪',
    hadithGrade: 'সহিহ',
    hadithTextBn: 'কিয়ামতের দিন সূর্য মানুষের অত্যন্ত নিকটে নিয়ে আসা হবে এবং মানুষ তাদের কর্ম অনুযায়ী ঘামে ডুবে থাকবে; আর আরশের ছায়া ব্যতীত কোনো ছায়া থাকবে না।',
    sections: [
      AkhirahSectionItem(
        headingBn: 'আরশের ছায়ায় ৭ শ্রেণির সৌভাগ্যবান',
        headingEn: 'Seven Under the Shade of Allah’s Throne',
        contentBn: 'সহিহ বুখারির হাদিস অনুযায়ী ন্যায়পরায়ণ শাসক, ইবাদতে বেড়ে ওঠা যুবক, মসজিদে হৃদয়-বাঁধা ব্যক্তি, আল্লাহর জন্য ভালোবাসাকারী দুজন, পাপের প্রলোভন প্রত্যাখ্যানকারী, গোপন দানকারী এবং নির্জনে আল্লাহর ভয়ে ক্রন্দনকারী আরশের ছায়া পাবেন।',
      ),
      AkhirahSectionItem(
        headingBn: 'শাফায়াতুল কুবরা (মহা-সুপারিশ)',
        headingEn: 'The Supreme Intercession',
        contentBn: 'দীর্ঘ অপেক্ষার পর নবী মুহাম্মদ (সা.) আরশের নিচে সিজদায় পড়ে আল্লাহর প্রশংসা করবেন এবং তাঁর উম্মত ও মানবজাতির বিচার শুরু হওয়ার জন্য শাফায়াত করবেন।',
      ),
    ],
    actionableLessonsBn: [
      'আরশের ছায়া লাভের ৭টি গুণের অন্তত কয়েকটি (গোপন দান, নির্জনে কান্না, মসজিদের সাথে সম্পর্ক) আজই শুরু করুন।',
      'আজানের পর নিয়মিত ওসীলার দোয়া পড়ুন—এতে নবীজী (সা.)-এর শাফায়াত নসিব হওয়ার সুসংবাদ রয়েছে।',
    ],
    duaArabic: 'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ',
    duaMeaningBn: 'হে আল্লাহ! এই পরিপূর্ণ আহ্বান ও প্রতিষ্ঠিত নামাজের রব! মুহাম্মদ (সা.)-কে ওসীলা ও শ্রেষ্ঠ মর্যাদা দান করুন। (সহিহ বুখারি ৬১৪)',
    referenceBook: 'সহিহ বুখারি (৬৬০, ৬৫৩১) · আল-বিদায়া ওয়ান-নিহায়া',
    scholarlyNoteBn: 'শাফায়াত কেবল আল্লাহর অনুমতি ও সন্তুষ্টির পরই কার্যকর হবে (সূরা আল-বাকারাহ ২:২৫৫)।',
  ),
  AkhirahChapterEntry(
    id: 'hisab_mizan_sirat',
    titleBn: '৫. হিসাব-নিকাশ, আমলনামা, মীযান ও পুলসিরাত',
    titleEn: '5. Accounts, Records, Scales & Sirat',
    subtitleBn: 'ডান বা বাম হাতে আমলনামা, সূক্ষ্ম ওজন এবং জাহান্নামের ওপর সেতু পারাপার',
    subtitleEn: 'Divine justice, weighing of deeds, and crossing the Bridge',
    introductionBn:
      'মহান আল্লাহ সম্পূর্ণ ন্যায়বিচারের সাথে প্রতিটি মানুষের ক্ষুদ্র থেকে বৃহৎ আমলের হিসাব নেবেন। কারো ওপর বিন্দুমাত্র জুলুম করা হবে না।',
    quranSurahRef: 'সূরা আল-আম্বিয়া · ২১:৪৭',
    quranArabic: 'وَنَضَعُ الْمَوَازِينَ الْقِسْطَ لِيَوْمِ الْقِيَامَةِ فَلَا تُظْلَمُ نَفْسٌ شَيْئًا',
    quranPronunciationBn: 'ওয়া নাদা‘উল মাওয়াযীনাল ক্বিসতা লিইয়াউমিল ক্বিয়ামাতি ফালা তুযলামু নাফসুন শাইআ।',
    quranTranslationBn: 'আর আমি কিয়ামতের দিন ন্যায়বিচারের দাঁড়িপাল্লা স্থাপন করব; সুতরাং কারো প্রতি বিন্দুমাত্র অবিচার করা হবে না।',
    hadithSource: 'সহিহ মুসলিম · ২৮৭ ও সহিহ বুখারি · ৬৪০৬',
    hadithGrade: 'সহিহ',
    hadithTextBn: '“দুটি বাক্য যা জিহ্বায় উচ্চারণে হালকা, মীযানের পাল্লায় অত্যন্ত ভারী এবং দয়াময় আল্লাহর নিকট অতি প্রিয়: সুবহানাল্লাহি ওয়া বিহামদিহি, সুবহানাল্লাহিল আযীম।”',
    sections: [
      AkhirahSectionItem(
        headingBn: 'ডান ও বাম হাতে আমলনামা',
        headingEn: 'Book of Deeds in Right or Left Hand',
        contentBn: 'যাদের ডান হাতে আমলনামা দেওয়া হবে তাদের হিসাব সহজ হবে এবং তারা আনন্দের সাথে পরিবারে ফিরে যাবে। আর বান্দার হক নষ্ট না করে নিজেকে মুক্ত রাখা সবচেয়ে জরুরি।',
      ),
      AkhirahSectionItem(
        headingBn: 'মীযান ও পুলসিরাত',
        headingEn: 'The Scale & The Bridge Over Hellfire',
        contentBn: 'মীযানে সুন্দর চরিত্র (হুসনুল খুলুক) এবং যিকির-তাসবিহ সবচেয়ে ভারী হবে। এরপর ঈমান ও নেক আমলের আলো অনুযায়ী মুমিনরা বিদ্যুতের গতিতে বা দৌড়ে পুলসিরাত পার হবেন।',
      ),
    ],
    actionableLessonsBn: [
      'প্রতিদিন সকাল-সন্ধ্যা “সুবহানাল্লাহি ওয়া বিহামদিহি, সুবহানাল্লাহিল আযীম” নিয়মিত পাঠ করুন।',
      'কারো ঋণ, আমানত বা মনে কষ্ট দিয়ে থাকলে দুনিয়াতেই মাফ চেয়ে ও হক আদায় করে পরিষ্কার হোন।',
    ],
    duaArabic: 'اللَّهُمَّ حَاسِبْنِي حِسَابًا يَسِيرًا',
    duaMeaningBn: 'হে আল্লাহ! আমার হিসাব সহজ করে দিন। (মুসনাদে আহমদ — হাদিস অনুযায়ী রাসূল সা.-এর দোয়া)',
    referenceBook: 'সহিহ বুখারি (৬৪০৬) · সহিহ মুসলিম (২৮৭) · আত-তাযকিরাহ',
    scholarlyNoteBn: 'হক্কুল ইবাদ (মানুষের প্রাপ্য অধিকার) ক্ষমা না করা পর্যন্ত বাকি থেকে যায়; তাই হক ফিরিয়ে দেওয়া জরুরি।',
  ),
  AkhirahChapterEntry(
    id: 'jannah_eternal_bliss',
    titleBn: '৬. জান্নাত ও মহান আল্লাহর সন্তুষ্টি',
    titleEn: '6. Eternal Paradise & Vision of Allah',
    subtitleBn: 'চিরস্থায়ী সুখ, নূর, প্রিয়জনদের মিলন এবং রবের দিদারের মহা-নেয়ামত',
    subtitleEn: 'Everlasting peace, reunion of righteous families, and Allah’s pleasure',
    introductionBn:
      'পুলসিরাত অতিক্রমের পর মুমিনদের চূড়ান্ত গন্তব্য হবে জান্নাতুল ফিরদাউস—যেখানে কোনো মৃত্যু, রোগ, ভয়, ক্লান্তি কিংবা বিষণ্ণতা থাকবে না।',
    quranSurahRef: 'সূরা আয-যুমার · ৩৯:৭৩',
    quranArabic: 'وَسِيقَ الَّذِينَ اتَّقَوْا رَبَّهُمْ إِلَى الْجَنَّةِ زُمَرًا',
    quranPronunciationBn: 'ওয়া সীক্বাল্লাযীনাত তাক্বাও রাব্বাহুম ইলাল জান্নাতি যুমারা।',
    quranTranslationBn: 'আর যারা তাদের রবকে ভয় করত, তাদেরকে দলবদ্ধভাবে জান্নাতের দিকে নিয়ে যাওয়া হবে।',
    hadithSource: 'সহিহ বুখারি · ৩২৪৪ ও সহিহ মুসলিম · ১৮১',
    hadithGrade: 'সহিহ',
    hadithTextBn: 'আল্লাহ তাআলা বলেছেন: “আমি আমার নেককার বান্দাদের জন্য এমন নেয়ামত প্রস্তুত করে রেখেছি, যা কোনো চোখ কখনো দেখেনি, কোনো কান কখনো শোনেনি এবং কোনো মানুষের হৃদয়েও যার কল্পনা আসেনি।”',
    sections: [
      AkhirahSectionItem(
        headingBn: 'জান্নাতের সর্বশ্রেষ্ঠ উপহার',
        headingEn: 'The Highest Reward in Jannah',
        contentBn: 'জান্নাতের প্রাসাদ, ঝরনা ও অমর জীবনের চেয়েও বড় পাওয়া হবে মহান আল্লাহ তাআলার চিরন্তন সন্তুষ্টি ঘোষণা এবং তাঁর পবিত্র দিদার বা দর্শন লাভ।',
      ),
      AkhirahSectionItem(
        headingBn: 'সালাম ও প্রশান্তির আবাস',
        headingEn: 'Abode of Peace & Pure Hearts',
        contentBn: 'জান্নাতে হিংসা-বিদ্বেষ বা কটু কথা থাকবে না; চারদিক থেকে কেবল “সালামুন আলাইকুম” ধ্বনি শোনা যাবে।',
      ),
    ],
    actionableLessonsBn: [
      'দোয়ায় সরাসরি “জান্নাতুল ফিরদাউসুল আ‘লা” চাইতে রাসূল (সা.) শিক্ষা দিয়েছেন।',
      'নিয়মিত ১২ রাকাত সুন্নতে মুয়াক্কাদাহ, দান এবং পিতামাতার খেদমতের মাধ্যমে জান্নাতের পথ সুগম করুন।',
    ],
    duaArabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَأَعُوذُ بِكَ مِنَ النَّارِ',
    duaMeaningBn: 'হে আল্লাহ! আমি আপনার কাছে জান্নাত প্রার্থনা করছি এবং জাহান্নাম থেকে আপনার আশ্রয় চাই। (আবু দাউদ ৭৯২)',
    referenceBook: 'সহিহ বুখারি (৩২৪৪, ৭৪২৩) · সহিহ মুসলিম (১৮১) · হাদিল আরওয়াহ (ইবনুল কাইয়্যিম)',
    scholarlyNoteBn: 'জান্নাত প্রবেশ কেবল নিজের আমলের দম্ভে নয়, বরং আল্লাহর রহমতে ও নেক আমলের বরকতে হবে।',
  ),
  AkhirahChapterEntry(
    id: 'jahannam_refuge_taubah',
    titleBn: '৭. জাহান্নাম থেকে পানাহ ও খাঁটি তাওবা',
    titleEn: '7. Refuge from Hellfire & Sincere Taubah',
    subtitleBn: 'অহংকার, জুলুম ও শিরক থেকে রক্ষা এবং আল্লাহর অসীম ক্ষমায় প্রত্যাবর্তন',
    subtitleEn: 'Guarding against ruin and returning to Allah’s boundless mercy',
    introductionBn:
      'জাহান্নামের ভয়াবহতা বর্ণনা করার মূল উদ্দেশ্য হলো মানুষ যেন অহংকার, জুলুম, শিরক ও পাপাচার থেকে সতর্ক হয়ে দয়াময় আল্লাহর ক্ষমার ছায়ায় ফিরে আসে।',
    quranSurahRef: 'সূরা আয-যুমার · ৩৯:৫৩',
    quranArabic: 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا',
    quranPronunciationBn: 'ক্বুল ইয়া ‘ইবাদিয়াল্লাযীনা আসরাফূ ‘আলা আনফুসিহিম লা তাক্বনাতূ মির রাহমাতিল্লাহ; ইন্নাল্লাহা ইয়াগফিরুয যুনূবা জামী‘আ।',
    quranTranslationBn: 'বলুন: হে আমার বান্দাগণ, যারা নিজেদের ওপর সীমালঙ্ঘন করেছ! তোমরা আল্লাহর রহমত থেকে নিরাশ হয়ো না; নিশ্চয়ই আল্লাহ সমস্ত গুনাহ ক্ষমা করে দেন।',
    hadithSource: 'সহিহ মুসলিম · ২৭৪৭ ও ২৭৫৮',
    hadithGrade: 'সহিহ',
    hadithTextBn: 'রাসূলুল্লাহ (সা.) বলেছেন: “আল্লাহ তাআলা তাঁর বান্দার তাওবায় সেই হারিয়ে যাওয়া বাহন ফিরে পাওয়া মরুভূমির পথিকের চেয়েও বেশি খুশি হন।”',
    sections: [
      AkhirahSectionItem(
        headingBn: 'খাঁটি তাওবার (তাওবাতুন নাসূহ) ৪ শর্ত',
        headingEn: 'Four Pillars of Sincere Repentance',
        contentBn: 'ইমাম আন-নববী (রহ.) উল্লেখ করেছেন: (১) তৎক্ষণাৎ গুনাহ বর্জন, (২) আন্তরিক অনুতাপ, (৩) পুনরায় না করার দৃঢ় সংকল্প, এবং (৪) কোনো মানুষের হক নষ্ট করে থাকলে তা ফেরত দেওয়া বা ক্ষমা চাওয়া।',
      ),
      AkhirahSectionItem(
        headingBn: 'নিরাশা নয়, আশার আলো',
        headingEn: 'Hope Before the Final Breath',
        contentBn: 'মৃত্যুর যন্ত্রণা শুরু হওয়ার আগ পর্যন্ত আল্লাহর ক্ষমার দরজা খোলা থাকে। প্রতিদিন সায়্যিদুল ইস্তিগফার পড়া জাহান্নাম থেকে মুক্তির শক্তিশালী আমল।',
      ),
    ],
    actionableLessonsBn: [
      'প্রতিদিন সকাল-সন্ধ্যায় “সায়্যিদুল ইস্তিগফার” অর্থ বুঝে পাঠ করুন।',
      'গুনাহ হয়ে গেলে শয়তানের ধোঁকায় নামাজ ছাড়বেন না—তওবা করে তৎক্ষণাৎ আল্লাহর পথে ফিরে আসুন।',
    ],
    duaArabic: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيَّ الْقَيُّومَ وَأَتُوبُ إِلَيْهِ',
    duaMeaningBn: 'আমি মহামহিম আল্লাহর কাছে ক্ষমা প্রার্থনা করছি, যিনি ব্যতীত কোনো সত্য উপাস্য নেই, যিনি চিরঞ্জীব ও সর্বসত্তার ধারক, এবং আমি তাঁর দিকেই ফিরে আসছি।',
    referenceBook: 'তাফসির ইবনে কাসির (৩৯:৫৩) · রিয়াদুস সালেহীন (বাবুত তাওবা)',
    scholarlyNoteBn: 'জটিল পারিবারিক, আর্থিক বা হক্কুল ইবাদ সংক্রান্ত তাওবার ক্ষেত্রে নির্ভরযোগ্য স্থানীয় আলেমের পরামর্শ নেওয়া উচিত।',
  ),
];
