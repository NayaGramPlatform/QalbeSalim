import 'ramadan_science_data.dart';

/// Structured data layer for the dedicated "QS ডকুমেন্টারি" (QS Documentary) feature.
/// All research documentaries live here cleanly so they stay organized and extensible.
/// Quranic verses include authentic Arabic script, Bengali pronunciation, and meaning.

class QsQuranVerse {
  final String arabic;
  final String transliterationBn;
  final String meaningBn;
  final String meaningEn;
  final String reference;
  final String referenceEn;

  const QsQuranVerse({
    required this.arabic,
    required this.transliterationBn,
    required this.meaningBn,
    required this.meaningEn,
    required this.reference,
    this.referenceEn = '',
  });
}

class QsDocumentaryChapter {
  final String id;
  final int number;
  final String titleKey;
  final String previewBn;
  final String bodyBn;
  final String previewEn;
  final String bodyEn;
  final int readMinutes;
  final String? coverAssetPath;
  final List<QsQuranVerse> verses;

  const QsDocumentaryChapter({
    required this.id,
    required this.number,
    required this.titleKey,
    required this.previewBn,
    required this.bodyBn,
    required this.previewEn,
    required this.bodyEn,
    required this.readMinutes,
    this.coverAssetPath,
    this.verses = const [],
  });
}

class QsDocumentarySeries {
  final String id;
  final String titleKey;
  final String subtitleKey;
  final String tagKey;
  final int gradientStartHex;
  final int gradientEndHex;
  final String? coverAssetPath;
  final List<QsDocumentaryChapter> chapters;

  const QsDocumentarySeries({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.tagKey,
    required this.gradientStartHex,
    required this.gradientEndHex,
    this.coverAssetPath,
    required this.chapters,
  });

  int get totalReadMinutes =>
      chapters.fold<int>(0, (sum, c) => sum + c.readMinutes);
}

const List<QsDocumentaryChapter> _civilizationChapters = [
  QsDocumentaryChapter(
    id: 'qs_civ_ch1',
    number: 1,
    titleKey: 'qs_doc_civ_ch1_title',
    readMinutes: 3,
    previewBn:
        'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ। আজকের ডকুমেন্টারিতে আলোচনা করা হবে—কীভাবে বিশ্বাস, জ্ঞান ও যুক্তি মিলে একটি সভ্যতাকে গড়ে তোলে, আর ঠিক কোন মুহূর্তে মানুষ তার আসল দিক হারায়। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই লেখাটি পড়ছেন, তবে আজকের Qalbe Salim-এর গবেষণায় জানতে পারবেন—ইতিহাসের পাতায় আলো ছড়ানো জ্ঞানচর্চার ধারাটি কীভাবে শুরু হয়েছিল, আর আজকের ডিজিটাল কোলাহলে সেই চেতনা কীভাবে আমাদের অন্তরকে বাঁচাতে পারে।',
    bodyBn:
        'কখনো কি ভেবেছেন, একটি সভ্যতা ঠিক কোন জায়গা থেকে ভেঙে পড়তে শুরু করে? বাহ্যিক পরাজয় সবসময় শেষ দৃশ্য নয়; অনেক সময় আসল ক্ষয় শুরু হয় ভেতরে—যখন সত্য জানার আগ্রহ কমে যায়, আর অনুমান বা অহংকার জায়গা করে নেয়।\n\n'
        'আজকের পৃথিবীতে তথ্যের অভাব নেই, কিন্তু শান্তি ও প্রজ্ঞার বড় সংকট চলছে। ঠিক এই জায়গাতেই Qalbe Salim আমাদের ফিরিয়ে নিতে চায় সেই মৌলিক প্রশ্নের কাছে, যার শুরু হয়েছিল ওহীর প্রথম নির্দেশ দিয়ে। কুরআনের সূরা আল-আলাক-এর প্রথম আয়াতে বলা হয়েছে, «পড়ো, তোমার রবের নামে, যিনি সৃষ্টি করেছেন» (৯৬:১)। এই আহ্বান কেবল অক্ষর চেনার নয়; এটি সৃষ্টির শৃঙ্খলা, ইতিহাস ও নিজের সীমাবদ্ধতাকে বোঝার আমন্ত্রণ।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলো ইলমের মর্যাদা ও সত্য যাচাইয়ের গুরুত্ব তুলে ধরে। তবে ইতিহাসের অনেক বর্ণনা নিয়ে সতর্ক থাকা প্রয়োজন; যেমন বায়তুল হিকমাহের গ্রন্থাগার ধ্বংস বা নির্দিষ্ট কোনো শাসকের হাতে বই পুড়িয়ে দেওয়ার কিছু গল্প সম্পর্কে ঐতিহাসিকদের মধ্যে ভিন্নমত রয়েছে। কিছু গবেষক দাবি করেন, দীর্ঘমেয়াদি রাজনৈতিক অস্থিরতা ও যুদ্ধের ক্ষয়ক্ষতি এর পেছনে বড় ভূমিকা রেখেছিল; আবার মূলধারার একাডেমিক মতামত অনুযায়ী, সব ঘটনার পূর্ণাঙ্গ প্রত্যক্ষদর্শী বিবরণ সমানভাবে সংরক্ষিত নেই।\n\n'
        'আজকের Qalbe Salim-এর এই গবেষণার প্রথম ধাপে আমরা দেখব, কেন জ্ঞানচর্চার আসল শক্তি কেবল তথ্যের স্তূপে নয়—বরং নৈতিকতা, বিনয় ও যাচাই করার সাহসে।',
    previewEn:
        'Assalamu Alaikum wa Rahmatullah. This documentary explores how faith, knowledge, and reason build a civilization — and the subtle moment people begin losing their true direction inside digital noise.',
    bodyEn:
        'External defeat is rarely the final scene of decline; often erosion starts within when curiosity for truth fades and arrogance takes its place.\n\n'
        'Today information is abundant, yet peace and wisdom are scarce. The first command of revelation in Surah Al-Alaq (96:1) invites us to read in the name of our Lord — not merely recognizing letters, but understanding creation, history, and our own limits.\n\n'
        'Authentic narrations in Sahih al-Bukhari and Sahih Muslim honor knowledge and verification. At the same time, historians advise caution regarding sweeping narratives about lost libraries or single turning points, since eyewitness records vary.\n\n'
        'In this opening part, we reflect on why true scholarship rests not in piles of information, but in ethics, humility, and the courage to verify.',
    verses: [
      QsQuranVerse(
        arabic: 'اقْرَأْ بِاسْمِ رَبِّكَ الَّذِي خَلَقَ',
        transliterationBn: 'ইকরা বিসমি রাব্বিকাল্লাযী খালাক',
        meaningBn: 'পড়ো তোমার রবের নামে, যিনি সৃষ্টি করেছেন।',
        meaningEn: 'Read in the name of your Lord who created.',
        reference: 'সূরা আল-আলাক ৯৬:১',
        referenceEn: 'Surah Al-Alaq 96:1',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_civ_ch2',
    number: 2,
    titleKey: 'qs_doc_civ_ch2_title',
    readMinutes: 4,
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার দ্বিতীয় অংশে আমরা দেখব, কীভাবে প্রাচীন সভ্যতাগুলোর জ্ঞান কেবল সংরক্ষিতই হয়নি, বরং নতুন ভাষা, নতুন প্রশ্ন ও নতুন কাঠামোর ভেতর দিয়ে পুনর্জন্ম লাভ করেছে। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানে জানতে পারবেন অনুবাদ আন্দোলন কীভাবে মানুষের চিন্তার সীমানা বাড়িয়েছিল, আর প্রত্নতাত্ত্বিক ও ঐতিহাসিক প্রমাণের ক্ষেত্রে কোথায় আমাদের সতর্ক থাকতে হয়।',
    bodyBn:
        'আব্বাসীয় যুগের অনুবাদ আন্দোলনকে প্রায়ই কেবল একমুখী কপি-পেস্টের কাজ ভেবে ভুল করা হয়। বাস্তবে বিষয়টি ছিল অনেক বেশি সৃজনশীল ও যাচাইনির্ভর। গ্রিক, সিরিয়াক, ফারসি ও সংস্কৃত পাণ্ডুলিপিগুলো আরবিতে রূপান্তরিত হওয়ার সময় অনুবাদক ও গবেষকরা শুধু শব্দ বদলাননি; তাঁরা পরিভাষা যাচাই করেছেন, টীকা যুক্ত করেছেন এবং আগের তত্ত্বগুলোর সীমাবদ্ধতা চিহ্নিত করেছেন। কুরআনের সূরা আল-বাকারা-এর ২ নম্বর আয়াতে যে তাকওয়া ও সত্যের পথনির্দেশের কথা বলা হয়েছে, তারই এক বুদ্ধিবৃত্তিক প্রতিফলন দেখা যায় আমানতদারিতার এই ঐতিহ্যে—যেখানে অন্যের কাজকে নিজের নামে চালিয়ে দেওয়ার চেয়ে উৎস স্বীকার করাকে মর্যাদার বিষয় মনে করা হতো।\n\n'
        'সহিহ হাদিসের উসুল বা যাচাইপদ্ধতি—যেমন সনদ ও মতনের সমালোচনা—পরবর্তীকালে ঐতিহাসিক ও পাণ্ডুলিপিগত গবেষণায় এক ধরনের মানসিক শৃঙ্খলা তৈরি করেছিল। তবে বায়তুল হিকমাহের প্রাতিষ্ঠানিক রূপ ও তার কার্যক্রম নিয়ে আধুনিক গবেষকদের মধ্যে বিতর্ক আছে। কিছু গবেষক দাবি করেন, এটি ছিল রাষ্ট্রীয় পৃষ্ঠপোষকতায় পরিচালিত এক পূর্ণাঙ্গ গবেষণাগার ও গ্রন্থাগার; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, এর সাংগঠনিক কাঠামো ও দৈনন্দিন কর্মকাণ্ডের সব দিক সমানভাবে প্রমাণিত নয়, এবং এটি হয়তো একক আধুনিক বিশ্ববিদ্যালয়ের মতো না হয়ে ছিল রাজদরবার, অনুবাদকদল ও পাঠাগারের এক জটিল সমন্বয়।\n\n'
        'প্রত্নতাত্ত্বিক ও পাণ্ডুলিপিগত অনুসন্ধানে আরেকটি বাস্তবতা হলো ক্ষয় ও বিচ্ছিন্নতা। প্রাচীন চামড়া বা কাগজের পাণ্ডুলিপি আগুনে পুড়ে যাওয়া, আর্দ্রতায় নষ্ট হওয়া কিংবা যুদ্ধের সময় ছড়িয়ে পড়ার ফলে ইতিহাসের অনেক অধ্যায় অসম্পূর্ণ রয়ে গেছে। তাই কোনো একটি ধ্বংসাবশেষ বা অসম্পূর্ণ শিলালিপি দেখে চূড়ান্ত সিদ্ধান্তে পৌঁছানো একাডেমিকভাবে দায়িত্বশীল নয়।\n\n'
        'পরের অংশে আমরা আলোকবিজ্ঞান, গণিত ও আধুনিক বিজ্ঞানের ধারাবাহিকতা নিয়ে আলোচনা করব।',
    previewEn:
        'In this second part, we examine how ancient knowledge was preserved, tested, and renewed through the Abbasid translation movement — and where historians exercise caution with incomplete manuscripts.',
    bodyEn:
        'Translating Greek, Syriac, Persian, and Sanskrit works into Arabic was far more than copying. Scholars verified terms, added commentaries, and credited earlier sources — reflecting the intellectual honesty aligned with Surah Al-Baqarah (2:2).\n\n'
        'The discipline of Hadith verification (examining chains and texts) nurtured rigor in history and manuscript study. Modern historians continue debating the exact institutional shape of Bayt al-Hikmah — whether a unified academy or a dynamic network of court scholars, translators, and libraries.\n\n'
        'Because parchment and paper decay through fire, humidity, and conflict, responsible research avoids absolute conclusions from fragmentary ruins alone.',
    verses: [
      QsQuranVerse(
        arabic: 'ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ',
        transliterationBn: 'যালিকাল কিতাবু লা রাইবা ফীহি হুদাল্লিল মুত্তাকীন',
        meaningBn: 'এটি সেই কিতাব, যাতে কোনো সন্দেহ নেই; মুত্তাকীদের জন্য পথনির্দেশ।',
        meaningEn: 'This is the Book about which there is no doubt, a guidance for the mindful.',
        reference: 'সূরা আল-বাকারা ২:২',
        referenceEn: 'Surah Al-Baqarah 2:2',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_civ_ch3',
    number: 3,
    titleKey: 'qs_doc_civ_ch3_title',
    readMinutes: 4,
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার তৃতীয় অংশে আমরা দেখব, কীভাবে প্রাচীন পর্যবেক্ষণ ও গাণিতিক শৃঙ্খলা আধুনিক বিজ্ঞানের অনেক ভিত্তিকে প্রস্তুত করেছিল, আর একই সাথে কেন বিজ্ঞান নিজেই চূড়ান্ত নৈতিক উত্তর দিতে পারে না। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানে জানতে পারবেন—আলো, সংখ্যা ও পরিমাপের ইতিহাসে কীভাবে যুক্তি আর বিনয় পাশাপাশি চলেছে।',
    bodyBn:
        'কুরআনের সূরা আন-নূর-এর ৩৫ নম্বর আয়াতে «নূর» বা আলোর উপমা আমাদের মনে করিয়ে দেয় যে, আলো কেবল ভৌত তরঙ্গ নয়; এটি দৃষ্টি ও বোধশক্তিরও প্রতীক। আর সূরা আর-রহমান-এর ৭ থেকে ৯ নম্বর আয়াতে আকাশের ভারসাম্য ও মিজান বা পরিমাপের কথা উল্লেখ করা হয়েছে। প্রকৃতির নিয়মে যে শৃঙ্খলা ও সামঞ্জস্য রয়েছে, তা বোঝার চেষ্টা থেকেই গণিত, জ্যোতির্বিজ্ঞান ও পরীক্ষামূলক পদ্ধতির গুরুত্ব আরও স্পষ্ট হয়ে ওঠে।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে সত্যের প্রতি অঙ্গীকার, হিসাব-নিকাশ ও সচেতনতার যে চর্চা শেখানো হয়েছে, তা জ্ঞানের ক্ষেত্রে খামখেয়ালিপনা নয়—বরং পরিমিতিবোধের শিক্ষা দেয়। তবে ঐতিহাসিক কৃতিত্বের ক্ষেত্রে বাড়াবাড়ি করা একাডেমিকভাবে ঠিক নয়; যেমন কোনো একক মুসলিম মনীষীই আধুনিক বিজ্ঞানের সব শাখার একক জনক—এই বিষয়ে ভিন্নমত রয়েছে। কিছু গবেষক দাবি করেন, আলোকবিজ্ঞান, বীজগণিত ও অ্যালগরিদমিক চিন্তায় মধ্যযুগের পণ্ডিতদের অবদান ছিল যুগান্তকারী; আবার মূলধারার একাডেমিক মতামত অনুযায়ী, বৈজ্ঞানিক পদ্ধতি ও আধুনিক তত্ত্বগুলো বহু শতাব্দী ধরে বিভিন্ন সংস্কৃতি, ভাষা ও গবেষকের ধারাবাহিক সংশোধনের মধ্য দিয়ে বিকশিত হয়েছে।\n\n'
        'আধুনিক বিজ্ঞানের শক্তি হলো এটি কীভাবে কাজ করে তা ব্যাখ্যা করতে পারে—যেমন প্রতিসরণ, তরঙ্গদৈর্ঘ্য বা মহাকর্ষীয় প্রভাব। কিন্তু কেন এই নিয়মগুলো এমনভাবে কাজ করে, আর মানুষের জীবনের অর্থ কী—এই প্রশ্নগুলোর উত্তর বিজ্ঞানের যন্ত্র দিয়ে মাপা যায় না।\n\n'
        'পরের অংশে আমরা সমাজবিজ্ঞান, নৈতিক পতন ও সভ্যতার রূপান্তর নিয়ে আলোচনা করব।',
    previewEn:
        'In part three, we explore how observation, balance, and mathematics prepared foundations for modern science — and why empirical tools alone cannot answer life\'s ultimate moral questions.',
    bodyEn:
        'Surah An-Nur (24:35) invokes the parable of Light (Nur), while Surah Ar-Rahman (55:7–9) highlights cosmic balance and fair measure (Mizan). Observing order in nature nourished inquiry in optics, astronomy, and mathematics.\n\n'
        'Academic integrity also guards against exaggeration: medieval scholars made transformative contributions in optics, algebra, and algorithmic thinking, while modern science emerged cumulatively across many cultures and generations.\n\n'
        'Science excels at measuring how refraction or gravity operates, yet ultimate purpose and moral meaning lie beyond laboratory instruments.',
    verses: [
      QsQuranVerse(
        arabic: 'اللَّهُ نُورُ السَّمَاوَاتِ وَالْأَرْضِ',
        transliterationBn: 'আল্লাহু নূরুস সামাওয়াতি ওয়াল আরদ',
        meaningBn: 'আল্লাহ আসমানসমূহ ও জমিনের নূর (আলো)।',
        meaningEn: 'Allah is the Light of the heavens and the earth.',
        reference: 'সূরা আন-নূর ২৪:৩৫ (প্রথমাংশ)',
        referenceEn: 'Surah An-Nur 24:35 (opening)',
      ),
      QsQuranVerse(
        arabic: 'وَالسَّمَاءَ رَفَعَهَا وَوَضَعَ الْمِيزَانَ ۝ أَلَّا تَطْغَوْا فِي الْمِيزَانِ ۝ وَأَقِيمُوا الْوَزْنَ بِالْقِسْطِ وَلَا تُخْسِرُوا الْمِيزَانَ',
        transliterationBn: 'ওয়াস সামাআ রাফাআহা ওয়া ওয়াদাআল মীযান; আল্লা তাতগাও ফিল মীযান; ওয়া আকীমুল ওয়াযনা বিল কিসতি ওয়া লা তুখসিরুল মীযান',
        meaningBn: 'তিনি আকাশকে সমুন্নত করেছেন এবং স্থাপন করেছেন মানদণ্ড, যাতে তোমরা পরিমাপে সীমালঙ্ঘন না করো। ন্যায্যভাবে ওজন প্রতিষ্ঠা করো এবং ওজনে কম দিও না।',
        meaningEn: 'And the heaven He raised and imposed the balance, that you not transgress within the balance; establish weight in justice and do not make deficient the balance.',
        reference: 'সূরা আর-রহমান ৫৫:৭–৯',
        referenceEn: 'Surah Ar-Rahman 55:7–9',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_civ_ch4',
    number: 4,
    titleKey: 'qs_doc_civ_ch4_title',
    readMinutes: 4,
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার চতুর্থ অংশে আমরা দেখব, কীভাবে কোনো সমাজের জ্ঞান ও প্রযুক্তিগত সক্ষমতা থাকলেও নৈতিক ভিত্তি দুর্বল হয়ে পড়লে সভ্যতার ভেতর থেকে ফাটল ধরতে শুরু করে। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানে জানতে পারবেন—ইতিহাস ও সমাজবিজ্ঞানের চোখে সভ্যতার রূপান্তর কীভাবে ঘটে, আর কেন আত্মশুদ্ধি ছাড়া উন্নতি দীর্ঘস্থায়ী হয় না।',
    bodyBn:
        'কুরআনের সূরা আর-রাদ-এর ১১ নম্বর আয়াতে আল্লাহ তাআলা স্পষ্ট করে দিয়েছেন যে, কোনো জাতি নিজের অবস্থার পরিবর্তন না ঘটানো পর্যন্ত আল্লাহ তার অবস্থা পরিবর্তন করেন না। এই আয়াত সমাজবিজ্ঞানের এক গভীর বাস্তবতাকে তুলে ধরে: প্রতিষ্ঠান, গ্রন্থাগার বা অবকাঠামো নিজে থেকে টিকে থাকে না; টিকে থাকে সেই মানুষের চরিত্র, আমানতদারিতা ও পারস্পরিক আস্থা, যারা সেগুলোকে বাঁচিয়ে রাখে। একইভাবে সূরা আল-হাশর-এর ১৮ নম্বর আয়াতে আত্মসমালোচনা ও আগামী দিনের প্রস্তুতির কথা স্মরণ করিয়ে দেওয়া হয়েছে।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে জুলুম, মিথ্যা সাক্ষ্য, অহংকার ও দায়িত্বহীনতার বিরুদ্ধে কঠোর সতর্কতা এসেছে—কারণ নৈতিক ক্ষয় যখন সামাজিকভাবে স্বাভাবিক হয়ে যায়, তখন রাষ্ট্রীয় ও প্রাতিষ্ঠানিক শক্তিও তাকে ঠেকাতে পারে না। তবে ইতিহাসের বড় পতনগুলোর কারণ নিয়ে সমাজবিজ্ঞানী ও ঐতিহাসিকদের মধ্যে একক কোনো সমীকরণ নেই। কিছু গবেষক দাবি করেন, অর্থনৈতিক সংকট, বৈষম্য ও প্রশাসনিক অদক্ষতাই সভ্যতার পতনের প্রধান চালিকাশক্তি; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, পরিবেশগত পরিবর্তন, বহিরাগত আঘাত, অভ্যন্তরীণ বিভাজন এবং সাংস্কৃতিক ক্লান্তি একসাথে কাজ করে, কোনো একটি কারণকে আলাদা করা সবসময় সঠিক নয়।\n\n'
        'সমসাময়িক গবেষণায় দেখা যাচ্ছে, আজকের ডিজিটাল যুগে আমরা আগের চেয়ে দ্রুত যোগাযোগ করতে পারি, কিন্তু গভীর মনোযোগ, ধৈর্য ও নৈতিক সাহস অনেক জায়গায় কমে গেছে। যখন জ্ঞান শুধু প্রতিযোগিতা বা প্রদর্শনের হাতিয়ার হয়ে ওঠে, তখন সত্যের জায়গা নেয় মেরুকরণ।\n\n'
        'পরের অংশে আমরা আত্মসমালোচনা, Qalbe Salim-এর চূড়ান্ত শিক্ষা এবং আল্লাহর রহমতের আশা নিয়ে শেষ করব।',
    previewEn:
        'In part four, we reflect on sociology, moral decline, and how societies weaken from within even when technical capacity stays high.',
    bodyEn:
        'Surah Ar-Ra\'d (13:11) teaches that Allah does not change a people\'s condition until they change what is within themselves. Libraries and institutions do not sustain themselves; integrity, trust, and accountability keep them alive.\n\n'
        'Historians note that civilizational decline rarely stems from one single factor — economic strain, internal division, environmental shifts, and external pressures interact together.\n\n'
        'In our hyper-connected age, speed often crowds out patience and deep focus. When knowledge becomes mere competition or display, polarization replaces truth.',
    verses: [
      QsQuranVerse(
        arabic: 'إِنَّ اللَّهَ لَا يُغَيِّرُ مَا بِقَوْمٍ حَتَّىٰ يُغَيِّرُوا مَا بِأَنفُسِهِمْ',
        transliterationBn: 'ইন্নাল্লাহা লা ইউগাইয়িরু মা বিকওমিন হাত্তা ইউগাইয়িরূ মা বিআনফুসিহিম',
        meaningBn: 'নিশ্চয়ই আল্লাহ কোনো জাতির অবস্থা পরিবর্তন করেন না, যতক্ষণ না তারা নিজেদের ভেতরের অবস্থা পরিবর্তন করে।',
        meaningEn: 'Indeed, Allah will not change the condition of a people until they change what is in themselves.',
        reference: 'সূরা আর-রাদ ১৩:১১',
        referenceEn: 'Surah Ar-Ra’d 13:11',
      ),
      QsQuranVerse(
        arabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا اتَّقُوا اللَّهَ وَلْتَنظُرْ نَفْسٌ مَّا قَدَّمَتْ لِغَدٍ',
        transliterationBn: 'ইয়া আইয়্যুহাল্লাযীনা আমানুত্তাকুল্লাহা ওয়াল তানযুর নাফসুম মা কাদ্দামাত লিগাদ',
        meaningBn: 'হে মুমিনগণ! আল্লাহকে ভয় করো এবং প্রত্যেকে যেন চিন্তা করে আগামীকালের জন্য সে কী অগ্রিম পাঠিয়েছে।',
        meaningEn: 'O believers, be mindful of Allah, and let every soul look to what it has put forth for tomorrow.',
        reference: 'সূরা আল-হাশর ৫৯:১৮',
        referenceEn: 'Surah Al-Hashr 59:18',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_civ_ch5',
    number: 5,
    titleKey: 'qs_doc_civ_ch5_title',
    readMinutes: 3,
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার সর্বশেষ অংশে আমরা এই দীর্ঘ যাত্রার সারমর্ম খুঁজব—যেখানে ইতিহাস, বিজ্ঞান ও যুক্তির সীমানা পেরিয়ে সবচেয়ে জরুরি হয়ে ওঠে নিজের অন্তরের দিকে তাকানো। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই শেষ পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানের শেষে একটি সহজ কিন্তু কঠিন সত্য আপনার সামনে আসবে: জ্ঞান আমাদের তখনই বাঁচায়, যখন তা আমাদের বিনয়ী করে।',
    bodyBn:
        'কুরআনের সূরা আশ-শুআরা-এর ৮৮ ও ৮৯ নম্বর আয়াতে সেই দিনের কথা স্মরণ করিয়ে দেওয়া হয়েছে, যেদিন ধন-সম্পদ বা সন্তান-সন্ততি কোনো কাজে আসবে না—কাজে আসবে কেবল «ক্বালবে সালিম», অর্থাৎ সুস্থ ও প্রশান্ত অন্তর। আর সূরা আয-যুমার-এর ৫৩ নম্বর আয়াতে আল্লাহ তাআলা হতাশার বদলে আশার দরজা খুলে দিয়েছেন, জানিয়েছেন যে তাঁর রহমত থেকে নিরাশ হওয়ার কিছু নেই।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে তাওবা, ইস্তিগফার ও আমলের ধারাবাহিকতার যে শিক্ষা দেওয়া হয়েছে, তা কোনো নিখুঁত দাবি নয়—বরং ভুল স্বীকার করে ফিরে আসার এক মানবিক পথ। তবে নিজের ত্রুটি ও সভ্যতার সীমাবদ্ধতা স্বীকার করার ধরন নিয়ে মানুষের মধ্যে পার্থক্য দেখা যায়; কিছু গবেষক বা চিন্তাবিদ মনে করেন, আত্মসমালোচনা কেবল ব্যক্তিগত নৈতিকতার বিষয়, আবার এই বিষয়ে ভিন্নমত রয়েছে—অনেকের মতে, সামাজিক ও প্রাতিষ্ঠানিক সংস্কার ছাড়া কেবল একক অনুশোচনা দীর্ঘস্থায়ী পরিবর্তন আনতে পারে না।\n\n'
        'সবশেষে আমাদের স্বীকার করতেই হবে আমাদের গবেষণা অসম্পূর্ণ, আমাদের জানা সীমিত, আর ইতিহাসের প্রতিটি অধ্যায়েই মানুষ ভুল করেছে। তাই Qalbe Salim-এর এই প্রয়াস কোনো চূড়ান্ত রায় নয়; বরং সত্যের পথে হাঁটার এক আন্তরিক চেষ্টা।\n\n'
        'হে আল্লাহ, আমাদের ভুলত্রুটি ক্ষমা করুন, আমাদের জ্ঞানকে অহংকারমুক্ত ও কল্যাণকর করুন, এবং আমাদের অন্তরকে ক্বালবে সালিম হিসেবে কবুল করুন। আমিন।',
    previewEn:
        'In this closing chapter, history, science, and reason give way to the deepest question: looking inward toward a sound, humble heart (Qalbe Salim) and never despairing of Allah\'s mercy.',
    bodyEn:
        'Surah Ash-Shu\'ara (26:88–89) reminds us of the Day when neither wealth nor children benefit — only the one who comes to Allah with a sound heart (Qalbin Salim). And Surah Az-Zumar (39:53) opens wide the door of hope in Allah\'s mercy.\n\n'
        'Thinkers note that honest self-accountability works best alongside social and institutional care. Ultimately, human knowledge remains limited; every effort to seek truth should make us more humble.\n\n'
        'O Allah, forgive our shortcomings, keep our knowledge free of arrogance, make it beneficial, and grant us a Qalbe Salim. Ameen.',
    verses: [
      QsQuranVerse(
        arabic: 'يَوْمَ لَا يَنفَعُ مَالٌ وَلَا بَنُونَ ۝ إِلَّا مَنْ أَتَى اللَّهَ بِقَلْبٍ سَلِيمٍ',
        transliterationBn: 'ইয়াওমা লা ইয়ানফাউ মালুওঁ ওয়া লা বানূন, ইল্লা মান আতাল্লাহা বিকালবিন সালীম',
        meaningBn: 'সেদিন ধন-সম্পদ ও সন্তান-সন্ততি কোনো উপকারে আসবে না; কেবল সেই ব্যক্তিই উপকৃত হবে, যে আল্লাহর কাছে বিশুদ্ধ অন্তর (ক্বালবে সালীম) নিয়ে আসবে।',
        meaningEn: 'The Day when neither wealth nor children will benefit, except one who comes to Allah with a sound heart.',
        reference: 'সূরা আশ-শুআরা ২৬:৮৮–৮৯',
        referenceEn: 'Surah Ash-Shu’ara 26:88–89',
      ),
      QsQuranVerse(
        arabic: 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا',
        transliterationBn: 'কুল ইয়া ইবাদিয়াল্লাযীনা আসরাফূ আলা আনফুসিহিম লা তাকনাতূ মির রাহমাতিল্লাহ; ইন্নাল্লাহা ইয়াগফিরুয যুনূবা জামীআ',
        meaningBn: 'বলুন, হে আমার বান্দাগণ, যারা নিজেদের ওপর বাড়াবাড়ি করেছ! আল্লাহর রহমত থেকে নিরাশ হয়ো না। নিশ্চয়ই আল্লাহ সমস্ত গুনাহ ক্ষমা করেন।',
        meaningEn: 'Say, O My servants who have transgressed against themselves: do not despair of the mercy of Allah. Indeed, Allah forgives all sins.',
        reference: 'সূরা আয-যুমার ৩৯:৫৩',
        referenceEn: 'Surah Az-Zumar 39:53',
      ),
    ],
  ),
];

/// Reuses [kRamadanScienceChapters] without duplicating text so every documentary
/// lives together inside QS ডকুমেন্টারি.
const List<QsDocumentaryChapter> _kWaterChapters = [
  QsDocumentaryChapter(
    id: 'qs_water_ch1',
    number: 1,
    titleKey: 'qs_doc_water_ch1_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_water_ch1_life.jpg',
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণায় আমরা আলোচনা করব—পানি আসলে কেবল তৃষ্ণা মেটানোর সাধারণ কোনো উপাদান নয়, বরং কীভাবে এটি জীবন, ভূগোল, ইতিহাস ও নৈতিক দায়িত্বের সাথে জড়িয়ে আছে। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের Qalbe Salim-এর গবেষণায় জানতে পারবেন—নদী ও মরুভূমির ছায়ায় সভ্যতা কীভাবে গড়ে ওঠে, আর আজকের জল-সংকট আমাদের কোন সতর্কবার্তা দিচ্ছে।',
    bodyBn:
        'কখনো কি ভেবেছেন, যে এক গ্লাস স্বচ্ছ পানি আপনি মুহূর্তেই পান করে ফেলেন, তা আকাশ, পাহাড়, মাটি ও শতাব্দীর চক্র পেরিয়ে ঠিক কীভাবে আপনার হাতে এসে পৌঁছায়? আমরা প্রায়ই পানির উপস্থিতিকে স্বাভাবিক ধরে নিই, কিন্তু যখন খরা নামে বা নদীর বুক শুকিয়ে যায়, তখনই বোঝা যায়—পানি আসলে কোনো ভোগ্যপণ্য নয়, এটি এক আমানত।\n\n'
        'কুরআনের সূরা আল-আম্বিয়া-এর ৩০ নম্বর আয়াতে আল্লাহ তাআলা জানিয়েছেন যে, তিনি পানি থেকে প্রতিটি জীবন্ত জিনিস সৃষ্টি করেছেন। আর সূরা আল-ফুরকান-এর ৫৪ নম্বর আয়াতে মানুষ ও বংশধারার সৃষ্টিতে পানির শৃঙ্খলা ও কুদরতের কথা স্মরণ করিয়ে দেওয়া হয়েছে। এই আয়াতগুলো কেবল প্রাকৃতিক বিবরণ নয়; বরং জীবনের উৎস নিয়ে বিনয়ী হওয়ার আহ্বান।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে পানির অপচয় রোধ, কূপ বা জলাধারের অধিকার এবং পিপাসার্ত প্রাণীর প্রতি দয়ার কথা স্পষ্টভাবে এসেছে। তবে পানির ইতিহাস বা প্রাচীন সভ্যতার পতন নিয়ে আলোচনা করার সময় সতর্ক থাকা জরুরি; যেমন কোনো একটি প্রাচীন সেচব্যবস্থার ধ্বংস বা নদীপথ পরিবর্তনের একক কারণ নিয়ে প্রত্নতাত্ত্বিক ও ঐতিহাসিকদের মধ্যে ভিন্নমত রয়েছে। কিছু গবেষক দাবি করেন, দীর্ঘমেয়াদি খরা ও জলবায়ু পরিবর্তনই মূল আঘাত হেনেছিল; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, অতিরিক্ত ভূগর্ভস্থ উত্তোলন, লবণাক্ততা, যুদ্ধ ও দুর্বল ব্যবস্থাপনা একসাথে কাজ করেছে।\n\n'
        'আজকের Qalbe Salim-এর এই প্রথম ধাপে আমরা দেখব, কেন পানির শৃঙ্খলা বোঝা মানেই প্রকৃতির সীমানা ও নিজেদের জবাবদিহিকে চিনে নেওয়া।\n\n'
        'পরের অংশে আমরা কুরআনের আয়াত, সহিহ হাদিস ও তাফসিরের আলোকে পানির এই নিদর্শন আরও গভীরে দেখব।',
    previewEn:
        'In this Qalbe Salim research series, we explore how water is far more than something to quench thirst—it shapes life, geography, history, and moral responsibility. Read on to see how civilizations rose along rivers and oases, and what today’s water crisis warns us about.',
    bodyEn:
        'We rarely pause to trace how a single glass of clear water passes through sky, mountain, soil, and centuries before reaching our hands. Only during drought or when a riverbed dries up do we realize that water is not merely a commodity—it is a sacred trust.\n\n'
        'In Surah Al-Anbiya (21:30), Allah reminds humanity that He made every living thing from water, while Surah Al-Furqan (25:54) reflects on the order and wisdom of creation from water. Authentic hadiths in Sahih al-Bukhari and Sahih Muslim emphasize preventing waste, honoring water rights, and showing mercy to thirsty creatures. Historically, scholars note that ancient irrigation collapses were rarely caused by a single factor; drought, salinity, over-extraction, conflict, and weak governance often worked together.\n\n'
        'In the next chapter, we examine the discipline and ethics of water through Quranic verses, authentic hadiths, and classical tafsir.',
    verses: [
      QsQuranVerse(
        arabic: 'وَجَعَلْنَا مِنَ الْمَاءِ كُلَّ شَيْءٍ حَيٍّ ۖ أَفَلَا يُؤْمِنُونَ',
        transliterationBn:
            'ওয়া জা‘আলনা মিনাল মা-ই কুল্লা শাইয়িন হাইয়্যিন; আফালা ইউ’মিনূন',
        meaningBn:
            'এবং আমি পানি থেকে প্রতিটি জীবন্ত জিনিস সৃষ্টি করেছি। তবুও কি তারা বিশ্বাস করবে না?',
        meaningEn:
            'And We made from water every living thing. Then will they not believe?',
        reference: 'সূরা আল-আম্বিয়া ২১:৩০ (প্রাসঙ্গিক অংশ)',
        referenceEn: 'Surah Al-Anbiya 21:30 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'وَهُوَ الَّذِي خَلَقَ مِنَ الْمَاءِ بَشَرًا فَجَعَلَهُ نَسَبًا وَصِهْرًا ۗ وَكَانَ رَبُّكَ قَدِيرًا',
        transliterationBn:
            'ওয়া হুয়াল্লাযী খালাক্বা মিনাল মা-ই বাশারান ফাজা‘আলাহু নাসাবান ওয়া সিহরা; ওয়া কানা রাব্বুকা ক্বাদীরা',
        meaningBn:
            'আর তিনিই পানি থেকে মানুষ সৃষ্টি করেছেন, অতঃপর তাকে বংশগত ও বৈবাহিক সম্পর্কে যুক্ত করেছেন। আর আপনার প্রতিপালক সর্বশক্তিমান।',
        meaningEn:
            'And it is He who has created from water a human being and made him a relative by lineage and marriage. And ever is your Lord competent over all things.',
        reference: 'সূরা আল-ফুরকান ২৫:৫৪',
        referenceEn: 'Surah Al-Furqan 25:54',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_water_ch2',
    number: 2,
    titleKey: 'qs_doc_water_ch2_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_water_ch2_rain.jpg',
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার দ্বিতীয় অংশে আমরা দেখব, কীভাবে ওহীর বর্ণনায় পানি কেবল জীববিজ্ঞানের একটি উপাদান নয়, বরং মানুষের কৃতজ্ঞতা, রিজিক ও পরীক্ষার এক সূক্ষ্ম মানদণ্ড। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানে জানতে পারবেন—কুরআনের আয়াত, সহিহ হাদিসের সতর্কতা এবং প্রাচীন মুফাসসিরদের ব্যাখ্যা কীভাবে আমাদের প্রকৃতির সামনে দায়িত্বশীল করে তোলে।',
    bodyBn:
        'কুরআনের সূরা আল-ওয়াকিয়াহ-এর ৬৮ থেকে ৭০ নম্বর আয়াতে আল্লাহ তাআলা প্রশ্ন তুলেছেন—তোমরা যে পানি পান করো, তা কি তোমরা মেঘ থেকে নামিয়ে আনো, নাকি তিনিই তা বর্ষণ করেন? একইভাবে সূরা আল-মুলক-এর ৩০ নম্বর আয়াতে বলা হয়েছে, যদি তোমাদের পানি ভূগর্ভের গভীরে চলে যায়, তবে কে তোমাদের জন্য বহমান ঝরনাধারা এনে দেবে? সূরা হুদ-এর ৭ নম্বর আয়াতে আরশের ওপর পানির অবস্থানের কথা এবং সূরা আন-নাহল-এর ১০ নম্বর আয়াতে আকাশ থেকে নেমে আসা পানির বহুমুখী উপকারের কথা স্মরণ করিয়ে দেওয়া হয়েছে। এই আয়াতগুলো মানুষকে মনে করিয়ে দেয় যে, পানির প্রবাহ কোনো স্বয়ংক্রিয় অধিকার নয়; এটি স্রষ্টার দান ও অনুগ্রহ।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে পানির সংরক্ষণ ও ন্যায্য বণ্টনের শিক্ষা অত্যন্ত স্পষ্ট। প্রবহমান নদীর তীরে অজু করলেও অপচয় না করার নির্দেশ, পিপাসার্ত কুকুরকে পানি পান করানোর মাধ্যমে ক্ষমার সুসংবাদ এবং উদ্বৃত্ত পানি অন্যকে দিতে বাধা না দেওয়ার সতর্কতা—এসবই ইসলামি নৈতিকতায় পানিকে সামাজিক আমানত হিসেবে প্রতিষ্ঠিত করেছে। তবে পানির ফজিলত নিয়ে সমাজে প্রচলিত সব বর্ণনা সমান মানের নয়; যেমন নির্দিষ্ট কোনো কূপ বা ঝরনার অলৌকিক উৎপত্তি নিয়ে অনেক লোককাহিনি বা দুর্বল রেওয়ায়েত প্রচলিত রয়েছে, যেগুলোর সনদ ও ঐতিহাসিক ভিত্তি নিয়ে মুহাদ্দিসদের মধ্যে সতর্কতা রয়েছে।\n\n'
        'তাফসিরের ঐতিহ্যে দেখা যায়, মুফাসসিররা পানির মাধ্যমে একদিকে যেমন দুনিয়ার জীবন ও কৃষির বাস্তবতা বুঝিয়েছেন, অন্যদিকে কিয়ামতের আগে ওহী বা স্মরণের মাধ্যমে অন্তরকে সজীব করার রূপকও তুলে ধরেছেন। তবে গায়েবি বা অদৃশ্য বিষয়ের ব্যাখ্যায় কুরআন ও সহিহ হাদিসের সীমা ছাড়িয়ে যাওয়া দায়িত্বশীল নয়।\n\n'
        'পরের অংশে আমরা জলচক্র, ভূগোল ও প্রাচীন সেচব্যবস্থার প্রত্নতাত্ত্বিক বিতর্ক নিয়ে আলোচনা করব।',
    previewEn:
        'In the second part, we reflect on how revelation portrays water not only as a biological necessity, but as a measure of gratitude, provision, and human responsibility before nature.',
    bodyEn:
        'Surah Al-Waqi’ah (56:68–70) asks whether humans send rain from the clouds or whether Allah does—reminding us He could make it bitter if He willed. Surah Al-Mulk (67:30) asks who could restore flowing water if it sank deep underground. Surah Hud (11:7) and Surah An-Nahl (16:10) deepen this reflection on divine grace.\n\n'
        'Authentic prophetic teachings warn against wasting water even beside a flowing river, praise mercy shown to thirsty animals, and forbid withholding surplus water from others. At the same time, scholars advise verifying popular folklore about specific wells or springs against authentic chains of transmission, and keeping reflections on unseen matters strictly within the Quran and Sahih Sunnah.\n\n'
        'Next, we examine the water cycle, geography, and archaeological debates surrounding ancient irrigation systems.',
    verses: [
      QsQuranVerse(
        arabic:
            'أَفَرَأَيْتُمُ الْمَاءَ الَّذِي تَشْرَبُونَ ۝ أَأَنتُمْ أَنزَلْتُمُوهُ مِنَ الْمُزْنِ أَمْ نَحْنُ الْمُنزِلُونَ ۝ لَوْ نَشَاءُ جَعَلْنَاهُ أُجَاجًا فَلَوْلَا تَشْكُرُونَ',
        transliterationBn:
            'আফারাআইতুমুল মা-আল্লাযী তাশরাবূন। আ-আনতুম আনযালতুমূহু মিনাল মুযনি আম নাহনুল মুনযিলূন। লাও নাশা-উ জা‘আলনাহু উজাজান ফালাওলা তাশকুরূন',
        meaningBn:
            'তোমরা কি সেই পানি সম্পর্কে ভেবে দেখেছ যা তোমরা পান করো? তোমরা কি তা মেঘ থেকে বর্ষণ করো, নাকি আমিই তা বর্ষণকারী? আমি ইচ্ছা করলে তা লবণাক্ত করে দিতে পারতাম; তবুও কেন তোমরা কৃতজ্ঞতা প্রকাশ করো না?',
        meaningEn:
            'Have you seen the water that you drink? Is it you who brought it down from the clouds, or is it We who bring it down? If We willed, We could make it bitter, so why are you not grateful?',
        reference: 'সূরা আল-ওয়াকিয়াহ ৫৬:৬৮–৭০',
        referenceEn: 'Surah Al-Waqi’ah 56:68–70',
      ),
      QsQuranVerse(
        arabic:
            'قُلْ أَرَأَيْتُمْ إِنْ أَصْبَحَ مَاؤُكُمْ غَوْرًا فَمَن يَأْتِيكُم بِمَاءٍ مَّعِينٍ',
        transliterationBn:
            'ক্বুল আরাআইতুম ইন আসবাহা মা-উকুম গাওরান ফামাইঁ ইয়া’তীকুম বিমা-ইম মা‘ঈন',
        meaningBn:
            'বলুন, তোমরা ভেবে দেখেছ কি—যদি তোমাদের পানি ভূগর্ভে নেমে যায়, তবে কে তোমাদের জন্য বহমান ঝরনাধারার পানি এনে দেবে?',
        meaningEn:
            'Say, “Have you considered: if your water was to become sunken into the earth, then who could bring you flowing water?”',
        reference: 'সূরা আল-মুলক ৬৭:৩০',
        referenceEn: 'Surah Al-Mulk 67:30',
      ),
      QsQuranVerse(
        arabic:
            'وَهُوَ الَّذِي خَلَقَ السَّمَاوَاتِ وَالْأَرْضَ فِي سِتَّةِ أَيَّامٍ وَكَانَ عَرْشُهُ عَلَى الْمَاءِ',
        transliterationBn:
            'ওয়া হুয়াল্লাযী খালাক্বাস সামাওয়াতি ওয়াল আরদা ফী সিত্তাতি আইয়্যামিন ওয়া কানা ‘আরশুহু ‘আলাল মা-ই',
        meaningBn:
            'আর তিনিই ছয় দিনে আসমান ও জমিন সৃষ্টি করেছেন, এবং তাঁর আরশ ছিল পানির ওপর।',
        meaningEn:
            'And it is He who created the heavens and the earth in six days—and His Throne had been upon water.',
        reference: 'সূরা হুদ ১১:৭ (প্রথমাংশ)',
        referenceEn: 'Surah Hud 11:7 (opening)',
      ),
      QsQuranVerse(
        arabic:
            'هُوَ الَّذِي أَنزَلَ مِنَ السَّمَاءِ مَاءً ۖ لَّكُم مِّنْهُ شَرَابٌ وَمِنْهُ شَجَرٌ فِيهِ تُسِيمُونَ',
        transliterationBn:
            'হুয়াল্লাযী আনযালা মিনাস সামা-ই মা-আন লাকুম মিনহু শারাবুন ওয়া মিনহু শাজারুন ফীহি তুসীমূন',
        meaningBn:
            'তিনিই আকাশ থেকে পানি বর্ষণ করেন; তা তোমাদের জন্য পানীয় এবং তা থেকে গাছপালা জন্মে যাতে তোমরা পশু চরাও।',
        meaningEn:
            'It is He who sends down rain from the sky; from it is drink and from it is foliage in which you pasture animals.',
        reference: 'সূরা আন-নাহল ১৬:১০',
        referenceEn: 'Surah An-Nahl 16:10',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_water_ch3',
    number: 3,
    titleKey: 'qs_doc_water_ch3_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_water_ch3_cycle.jpg',
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার তৃতীয় অংশে আমরা দেখব, কীভাবে মেঘ, পাহাড়, নদী ও ভূগর্ভের স্তর পেরিয়ে পানি পৃথিবীকে সচল রাখে, আর কীভাবে প্রাচীন সেচব্যবস্থার ধ্বংসাবশেষ আমাদের ইতিহাসের সবচেয়ে কঠিন প্রশ্নগুলোর সামনে দাঁড় করায়। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানে জানতে পারবেন—জলচক্রের শৃঙ্খলা, নদীকেন্দ্রিক সভ্যতার উত্থান এবং প্রত্নতাত্ত্বিক প্রমাণের সীমাবদ্ধতা কীভাবে একসাথে কাজ করে।',
    bodyBn:
        'কুরআনের সূরা আয-যুমার-এর ২১ নম্বর আয়াতে আল্লাহ তাআলা জানিয়েছেন যে, তিনি আকাশ থেকে পানি বর্ষণ করেন, তারপর তা জমিনের ঝরনাধারায় প্রবাহিত করেন, আর তার মাধ্যমে নানা রঙের ফসল উৎপন্ন করেন। সূরা আল-হিজর-এর ২২ নম্বর আয়াতে বায়ু ও বর্ষণের ব্যবস্থার কথা এসেছে। এই আয়াতগুলোকে আধুনিক হাইড্রোলজির কোনো পাঠ্যবইয়ের সমতুল্য হিসেবে না দেখে বরং সৃষ্টির ধারাবাহিকতা ও সূক্ষ্ম ভারসাম্যের নিদর্শন হিসেবে বোঝাই অধিকতর দায়িত্বশীল।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে ভূমি, জলাধার ও কৃষিকাজের অধিকারের ক্ষেত্রে ন্যায়বিচার ও ক্ষতির প্রতিরোধের নীতি এসেছে। ইতিহাসের দিকে তাকালে মেসোপটেমিয়া, নীলনদ, সিন্ধু ও প্রাচীন আরবের খাল-ব্যবস্থা দেখায় যে, পানি নিয়ন্ত্রণের দক্ষতা ছাড়া নগর সভ্যতা টিকে থাকতে পারেনি। তবে প্রাচীন সেচব্যবস্থার পতন ও মরুভূমিকরণের কারণ নিয়ে গবেষকদের মধ্যে বিতর্ক আছে। কিছু গবেষক দাবি করেন, মাটির লবণাক্ততা বৃদ্ধি ও খালের পলি জমে যাওয়াই কৃষিধ্বংসের প্রধান কারণ; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, দীর্ঘমেয়াদি আঞ্চলিক জলবায়ু পরিবর্তন, যুদ্ধ, প্রশাসনিক ভাঙন এবং ভূমি ব্যবহারের অনিয়ম মিলেই চূড়ান্ত সংকট তৈরি করেছিল।\n\n'
        'প্রত্নতাত্ত্বিক অনুসন্ধানে আরেকটি বড় সীমাবদ্ধতা হলো সংরক্ষণের অসমতা: প্রাচীন বাঁধ বা কূপের ধ্বংসাবশেষ টিকে থাকলেও, সেগুলোর দৈনন্দিন বণ্টন-আইন বা সামাজিক বিরোধের সব নথি আজ আর পাওয়া যায় না। তাই একটি শুকনো খালের রেখা দেখে পুরো সভ্যতার ইতিহাস চূড়ান্ত করা যায় না।\n\n'
        'পরের অংশে আমরা আধুনিক জল-সংকট, দূষণ ও ভূগর্ভস্থ সম্পদের নৈতিক বাস্তবতা নিয়ে আলোচনা করব।',
    previewEn:
        'In part three, we trace how clouds, mountains, rivers, and underground springs keep the Earth alive—and why archaeological ruins of ancient canals raise sobering historical questions.',
    bodyEn:
        'Surah Az-Zumar (39:21) describes rain flowing into underground springs and producing crops of varied colors, while Surah Al-Hijr (15:22) speaks of fertilizing winds and rain beyond human hoarding. Scholars wisely read these verses as signs of cosmic order and balance rather than modern hydrology textbooks.\n\n'
        'From Mesopotamia and the Nile to the Indus and ancient Arabian channels, urban civilizations depended on water stewardship. Yet historians debate why ancient irrigation networks failed—balancing salinity and siltation against regional climate shifts, conflict, and administrative decay. Incomplete archaeological records remind us to stay humble before history.\n\n'
        'Next, we turn to the modern water crisis, pollution, and the ethics of shared groundwater.',
    verses: [
      QsQuranVerse(
        arabic:
            'أَلَمْ تَرَ أَنَّ اللَّهَ أَنزَلَ مِنَ السَّمَاءِ مَاءً فَسَلَكَهُ يَنَابِيعَ فِي الْأَرْضِ ثُمَّ يُخْرِجُ بِهِ زَرْعًا مُّخْتَلِفًا أَلْوَانُهُ',
        transliterationBn:
            'আলাম তারা আন্নাল্লাহা আনযালা মিনাস সামা-ই মা-আন ফাসালাকাহু ইয়ানাবী‘আ ফিল আরদি ছুম্মা ইউখরিজু বিহী যার‘আম মুখতালিফান আলওয়ানুহু',
        meaningBn:
            'তুমি কি দেখোনি যে, আল্লাহ আকাশ থেকে পানি বর্ষণ করেন, অতঃপর তা ভূমির ঝরনাধারায় প্রবাহিত করেন, তারপর তা দিয়ে বিচিত্র রঙের ফসল উৎপন্ন করেন?',
        meaningEn:
            'Do you not see that Allah sends down rain from the sky and makes it flow as springs in the earth; then He produces thereby crops of varying colors.',
        reference: 'সূরা আয-যুমার ৩৯:২১ (প্রথমাংশ)',
        referenceEn: 'Surah Az-Zumar 39:21 (opening)',
      ),
      QsQuranVerse(
        arabic:
            'وَأَرْسَلْنَا الرِّيَاحَ لَوَاقِحَ فَأَنزَلْنَا مِنَ السَّمَاءِ مَاءً فَأَسْقَيْنَاكُمُوهُ وَمَا أَنتُمْ لَهُ بِخَازِنِينَ',
        transliterationBn:
            'ওয়া আরসালনার রিয়াহা লাওয়াক্বিহা ফাআনযালনা মিনাস সামা-ই মা-আন ফাআসক্বাইনাকুমূহু ওয়া মা আনতুম লাহু বিখাযিনীন',
        meaningBn:
            'আর আমি বৃষ্টিবাহী বায়ু প্রেরণ করি, অতঃপর আকাশ থেকে পানি বর্ষণ করি এবং তোমাদেরকে তা পান করাই; অথচ তোমরা এর সংরক্ষক নও।',
        meaningEn:
            'And We have sent the fertilizing winds and sent down water from the sky and given you drink from it. And you are not its retainers.',
        reference: 'সূরা আল-হিজর ১৫:২২',
        referenceEn: 'Surah Al-Hijr 15:22',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_water_ch4',
    number: 4,
    titleKey: 'qs_doc_water_ch4_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_water_ch4_crisis.jpg',
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার চতুর্থ অংশে আমরা দেখব, কীভাবে আধুনিক শিল্পায়ন, নগরায়ন ও অপরিকল্পিত উত্তোলন একসময় «অফুরন্ত» মনে হওয়া পানির উৎসকে আজ ভঙ্গুর করে তুলেছে। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানে জানতে পারবেন—নদী-দূষণ, ভূগর্ভস্থ পানির স্তর নেমে যাওয়া এবং আন্তঃসীমান্ত জলের রাজনীতি কীভাবে আমাদের নৈতিক সাহস ও আমানতদারিতাকে পরীক্ষা করছে।',
    bodyBn:
        'কুরআনের সূরা আর-রূম-এর ৪১ নম্বর আয়াতে আল্লাহ তাআলা স্পষ্ট করে দিয়েছেন যে, মানুষের নিজেদের কৃতকর্মের কারণে স্থলে ও জলে বিপর্যয় ছড়িয়ে পড়ে, যাতে তিনি তাদের কিছু কাজের স্বাদ আস্বাদন করাতে পারেন—সম্ভবত তারা ফিরে আসবে। সূরা আল-বাকারা-এর ৬০ নম্বর আয়াতে পানির বণ্টনে সীমালঙ্ঘন না করার ইঙ্গিতও আমাদের মনে করিয়ে দেয় যে, প্রাকৃতিক সম্পদ ভোগের সাথে সংযম ও ন্যায়বিচার অঙ্গাঙ্গীভাবে জড়িত।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে জলাধার দূষিত করা, অন্যের ক্ষতি করা এবং জনস্বার্থের বিরুদ্ধে কাজ করার বিরুদ্ধে কঠোর নীতিগত অবস্থান রয়েছে। তবে আধুনিক জল-সংকটের সমাধান ও দায়বদ্ধতা নিয়ে নীতি-বিশ্লেষক ও গবেষকদের মধ্যে ভিন্নমত আছে। কিছু গবেষক দাবি করেন, বাজারভিত্তিক মূল্য নির্ধারণ ও উন্নত প্রযুক্তির ব্যবহারই পানির অপচয় কমানোর সবচেয়ে কার্যকর পথ; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, কেবল প্রযুক্তি বা বাণিজ্যিক সমাধান যথেষ্ট নয়, বরং স্থানীয় জনগোষ্ঠীর অংশগ্রহণ, দূষণ নিয়ন্ত্রণ আইন, ন্যায্য বণ্টন এবং দীর্ঘমেয়াদি পরিবেশগত সংরক্ষণ ছাড়া সংকট গভীরতর হতে পারে।\n\n'
        'নদী অববাহিকার বাস্তবতায় আরেকটি জটিল দিক হলো উজান ও ভাটির ভারসাম্যহীনতা। যখন কোনো নদীর প্রবাহে অতিরিক্ত হস্তক্ষেপ হয় বা শিল্পবর্জ্য মিশে যায়, তখন তার প্রভাব কেবল দূরের মানচিত্রে নয়—স্থানীয় কৃষক, জেলে ও সাধারণ মানুষের জীবিকা ও স্বাস্থ্যে সরাসরি পড়ে।\n\n'
        'পরের অংশে আমরা সমাজবিজ্ঞান, পবিত্রতা ও পানির প্রতীকী নৈতিকতা নিয়ে আলোচনা করব।',
    previewEn:
        'In part four, we confront how industrialization, rapid urban growth, and unchecked extraction have made once-abundant water sources fragile—testing our fairness and stewardship.',
    bodyEn:
        'Surah Ar-Rum (30:41) warns that corruption spreads across land and sea because of human hands, inviting reflection and return. Surah Al-Baqarah (2:60) reminds communities to partake from divine provision without spreading abuse on the earth.\n\n'
        'Prophetic ethics forbid polluting shared water or harming public well-being. Today, policy thinkers debate whether pricing and technology alone can solve scarcity; mainstream consensus stresses combining innovation with community participation, pollution laws, fair distribution across upstream and downstream basins, and long-term ecological protection.\n\n'
        'Next, we reflect on sociology, ritual purity, and the symbolic ethics of water.',
    verses: [
      QsQuranVerse(
        arabic:
            'ظَهَرَ الْفَسَادُ فِي الْبَرِّ وَالْبَحْرِ بِمَا كَسَبَتْ أَيْدِي النَّاسِ لِيُذِيقَهُم بَعْضَ الَّذِي عَمِلُوا لَعَلَّهُمْ يَرْجِعُونَ',
        transliterationBn:
            'যাহারাল ফাসাদু ফিল বাররি ওয়াল বাহরি বিমা কাসাবাত আইদিন নাসি লিইউযীক্বাহুম বা‘দাল্লাযী ‘আমিলূ লা‘আল্লাহুম ইয়ারজি‘ঊন',
        meaningBn:
            'মানুষের কৃতকর্মের কারণে স্থলে ও জলে বিপর্যয় দেখা দিয়েছে, যাতে তিনি তাদের কিছু কাজের ফল আস্বাদন করান—যাতে তারা ফিরে আসে।',
        meaningEn:
            'Corruption has appeared throughout the land and sea by what the hands of people have earned so He may let them taste part of what they have done that perhaps they will return.',
        reference: 'সূরা আর-রূম ৩০:৪১',
        referenceEn: 'Surah Ar-Rum 30:41',
      ),
      QsQuranVerse(
        arabic:
            'كُلُوا وَاشْرَبُوا مِن رِّزْقِ اللَّهِ وَلَا تَعْثَوْا فِي الْأَرْضِ مُفْسِدِينَ',
        transliterationBn:
            'কুলূ ওয়াশরাবূ মির রিযক্বিল্লাহি ওয়া লা তা‘ছাও ফিল আরদি মুফসিদীন',
        meaningBn:
            'আল্লাহর রিজিক থেকে খাও ও পান করো এবং পৃথিবীতে বিপর্যয় সৃষ্টি করে বেড়িও না।',
        meaningEn:
            'Eat and drink from the provision of Allah, and do not commit abuse on the earth, spreading corruption.',
        reference: 'সূরা আল-বাকারা ২:৬০ (শেষাংশ)',
        referenceEn: 'Surah Al-Baqarah 2:60 (closing)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_water_ch5',
    number: 5,
    titleKey: 'qs_doc_water_ch5_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_water_ch5_purity.jpg',
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার পঞ্চম অংশে আমরা দেখব, কীভাবে মানুষের সমাজে পানি কেবল শরীরের তৃষ্ণা নয়, বরং পবিত্রতা, আতিথেয়তা ও নৈতিক শৃঙ্খলার এক গভীর সাংস্কৃতিক ভাষা হয়ে উঠেছে। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানে জানতে পারবেন—অজু ও শুদ্ধতার চেতনা কীভাবে দৈনন্দিন আচরণে শৃঙ্খলা আনে, আর কেন পবিত্রতার প্রতীক ব্যবহার করেও সমাজে অন্যায় থেকে যাওয়া এক বড় স্ববিরোধ।',
    bodyBn:
        'কুরআনের সূরা আল-মায়িদাহ-এর ৬ নম্বর আয়াতে পবিত্রতা ও অজুর বিধানের কথা এসেছে, আর সূরা আল-ফুরকান-এর ৪৮ নম্বর আয়াতে আল্লাহ তাআলা আকাশ থেকে বিশুদ্ধ পানি বর্ষণের কথা উল্লেখ করেছেন—যাতে তিনি মৃত জমিনকে সজীব করতে পারেন এবং তাঁর সৃষ্ট বহু জীবজন্তু ও মানুষকে তা পান করাতে পারেন। এই আয়াতগুলো আমাদের মনে করিয়ে দেয় যে, পবিত্রতার অনুশীলন কেবল বাহ্যিক পরিচ্ছন্নতার মধ্যে সীমাবদ্ধ নয়; তা মানুষের দায়িত্ববোধ ও কৃতজ্ঞতার সাথে যুক্ত।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে পবিত্রতা, আমানতদারিতা ও প্রতিবেশীর অধিকারের কথা স্পষ্টভাবে এসেছে। তবে ইতিহাস ও সমাজবিজ্ঞানে পবিত্র জলাধার বা ধর্মীয় প্রতীকী ব্যবহারের প্রভাব নিয়ে গবেষকদের মধ্যে ভিন্নমত রয়েছে। কিছু গবেষক দাবি করেন, পবিত্রতার ধারণা সমাজে পরিচ্ছন্নতা ও সামষ্টিক সংযম গড়ে তুলতে শক্তিশালী ভূমিকা রাখে; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, কেবল প্রতীকী বা আনুষ্ঠানিক পবিত্রতা অনেক সময় দূষণ রোধ, স্যানিটেশন বা ন্যায্য বণ্টনের নিশ্চয়তা দেয় না, যদি না তার সাথে কার্যকর প্রাতিষ্ঠানিক নীতি ও নাগরিক সচেতনতা যুক্ত থাকে।\n\n'
        'সমসাময়িক সমাজে আরেকটি বাস্তবতা হলো অসমতা: একদিকে নিরাপদ পানির সংকটে থাকা জনগোষ্ঠী দৈনন্দিন স্বাস্থ্যঝুঁকিতে পড়ে, অন্যদিকে বিলাসিতা ও অসচেতনতায় বিপুল পরিমাণ পানি নষ্ট হয়। যখন সমাজের নৈতিক ভারসাম্য নষ্ট হয়, তখন পবিত্রতার সবচেয়ে সহজ উপাদানটিও বঞ্চনার চিহ্নে পরিণত হয়।\n\n'
        'পরের অংশে আমরা আত্মসমালোচনা, Qalbe Salim-এর চূড়ান্ত শিক্ষা এবং আল্লাহর রহমতের আশা নিয়ে এই সিরিজের সমাপ্তি টানব।',
    previewEn:
        'In part five, we explore how water evolved into a deep cultural language of purity, hospitality, and moral discipline—and why symbolism must be paired with justice and sanitation.',
    bodyEn:
        'Surah Al-Ma’idah (5:6) establishes ritual purification (wudu), and Surah Al-Furqan (25:48–49) honors pure rainwater that revives barren land for people and livestock alike. Purity is never merely external; it connects directly to responsibility and gratitude.\n\n'
        'Sociologists note that sacred concepts of purity can inspire restraint, yet symbolism alone cannot stop pollution or inequality without civic responsibility and fair public infrastructure. When communities waste water in excess while others face health risks from unsafe supply, the simplest emblem of purity becomes a mirror of imbalance.\n\n'
        'In the final chapter, we turn inward toward self-reflection, Qalbe Salim, and hope in Allah’s mercy.',
    verses: [
      QsQuranVerse(
        arabic:
            'يَا أَيُّهَا الَّذِينَ آمَنُوا إِذَا قُمْتُمْ إِلَى الصَّلَاةِ فَاغْسِلُوا وُجُوهَكُمْ وَأَيْدِيَكُمْ إِلَى الْمَرَافِقِ وَامْسَحُوا بِرُءُوسِكُمْ وَأَرْجُلَكُمْ إِلَى الْكَعْبَيْنِ',
        transliterationBn:
            'ইয়া আইয়্যুহাল্লাযীনা আমানূ ইযা ক্বুমতুম ইলাস সালাতি ফাগসিলূ উজূহাকুম ওয়া আইদিয়াকুম ইলাল মারাফিক্বি ওয়ামসাহূ বিরুঊসিকুম ওয়া আরজুলাকুম ইলাল কা‘বাইন',
        meaningBn:
            'হে মুমিনগণ! যখন তোমরা সালাতের জন্য দাঁড়াবে, তখন তোমাদের মুখমণ্ডল ও কনুই পর্যন্ত হাত ধৌত করো, মাথা মাসেহ করো এবং টাখনু পর্যন্ত পা ধৌত করো।',
        meaningEn:
            'O you who have believed, when you rise to prayer, wash your faces and your forearms to the elbows and wipe over your heads and wash your feet to the ankles.',
        reference: 'সূরা আল-মায়িদাহ ৫:৬ (প্রথমাংশ)',
        referenceEn: 'Surah Al-Ma’idah 5:6 (opening)',
      ),
      QsQuranVerse(
        arabic:
            'وَهُوَ الَّذِي أَرْسَلَ الرِّيَاحَ بُشْرًا بَيْنَ يَدَيْ رَحْمَتِهِ ۚ وَأَنزَلْنَا مِنَ السَّمَاءِ مَاءً طَهُورًا ۝ لِّنُحْيِيَ بِهِ بَلْدَةً مَّيْتًا وَنُسْقِيَهُ مِمَّا خَلَقْنَا أَنْعَامًا وَأَنَاسِيَّ كَثِيرًا',
        transliterationBn:
            'ওয়া হুয়াল্লাযী আরসালার রিয়াহা বুশরাম বাইনা ইয়াদাই রাহমাতিহী; ওয়া আনযালনা মিনাস সামা-ই মা-আন তাহূরা। লিনুহয়িয়া বিহী বালদাতাম মাইতান ওয়া নুসক্বিয়াহু মিম্মা খালাক্বনা আন‘আমান ওয়া আনাসিয়্যা কাছীরা',
        meaningBn:
            'আর তিনিই তাঁর রহমতের পূর্বে সুসংবাদস্বরূপ বায়ু প্রেরণ করেন এবং আকাশ থেকে আমি বিশুদ্ধ পানি বর্ষণ করি—যাতে তার দ্বারা মৃত জনপদকে সজীব করি এবং আমার সৃষ্ট বহু পশু ও মানুষকে তা পান করাই।',
        meaningEn:
            'And it is He who sends the winds as good tidings before His mercy, and We send down from the sky pure water—that We may bring to life thereby a dead land and give it as drink to numerous livestock and people.',
        reference: 'সূরা আল-ফুরকান ২৫:৪৮–৪৯',
        referenceEn: 'Surah Al-Furqan 25:48–49',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_water_ch6',
    number: 6,
    titleKey: 'qs_doc_water_ch6_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_water_ch6_mercy.jpg',
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণার ষষ্ঠ ও সর্বশেষ অংশে আমরা পানি, জীবন ও সভ্যতার এই দীর্ঘ যাত্রার সারমর্ম খুঁজব—যেখানে নদী, মেঘ, বাঁধ ও ইতিহাসের পাতা পেরিয়ে সবচেয়ে জরুরি হয়ে ওঠে নিজের অন্তরের হিসাব নেওয়া। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই শেষ পর্বটি পড়ছেন, তবে আজকের অনুসন্ধানের শেষে একটি শান্ত কিন্তু দৃঢ় সত্য আপনার সামনে আসবে: প্রকৃতিকে বাঁচানোর আগে আমাদের নিজেদের ভেতরের লোভ, অহংকার ও গাফিলতিকে চিনতে হবে।',
    bodyBn:
        'কুরআনের সূরা আশ-শুআরা-এর ৮৮ ও ৮৯ নম্বর আয়াতে আল্লাহ তাআলা সেই দিনের কথা স্মরণ করিয়ে দিয়েছেন, যেদিন ধন-সম্পদ বা সন্তান-সন্ততি কোনো কাজে আসবে না—কাজে আসবে কেবল «ক্বালবে সালিম», অর্থাৎ সুস্থ ও প্রশান্ত অন্তর। আর সূরা আয-যুমার-এর ৫৩ নম্বর আয়াতে হতাশার বদলে আশার দরজা খুলে দিয়ে বলা হয়েছে, আল্লাহর রহমত থেকে নিরাশ হয়ো না; তিনি সব গুনাহ ক্ষমা করতে পারেন।\n\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে তাওবা, ইস্তিগফার ও আমলের ধারাবাহিকতার যে শিক্ষা এসেছে, তা কোনো নিখুঁত মানুষের দাবি নয়—বরং ভুল স্বীকার করে রবের দিকে ফিরে আসার মানবিক পথ। গায়েবি বিষয় বা আখিরাতের দৃশ্য নিয়ে কল্পনানির্ভর বর্ণনা থেকে আমাদের অবশ্যই দূরে থাকতে হবে; কেবল কুরআন ও সহিহ হাদিসের সীমার ভেতরেই থাকতে হবে। একইভাবে, পরিবেশগত ও নৈতিক সংকট মোকাবিলার ধরন নিয়ে চিন্তাবিদদের মধ্যে ভিন্নমত রয়েছে: কিছু গবেষক দাবি করেন, ব্যক্তিগত আত্মশুদ্ধি ও সংযমই মূল ভিত্তি; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, ন্যায্য শাসন, প্রাতিষ্ঠানিক সংস্কার ও সমষ্টিগত জবাবদিহি ছাড়া কেবল একক অনুশোচনা দীর্ঘস্থায়ী সমাধান দিতে পারে না।\n\n'
        'সবশেষে আমাদের বিনয়ের সাথে স্বীকার করতেই হবে—আমাদের গবেষণা অসম্পূর্ণ, আমাদের জানা সীমিত, আর ইতিহাসের প্রতিটি অধ্যায়েই মানুষ ভুল করেছে। তাই Qalbe Salim-এর এই প্রয়াস কোনো চূড়ান্ত রায় নয়; বরং সত্য, বিনয় ও আমানতের পথে হাঁটার এক দায়িত্বশীল চেষ্টা।\n\n'
        'হে আল্লাহ, আমাদের অপচয়, অবহেলা ও ভুলত্রুটি ক্ষমা করুন, আমাদের জ্ঞানকে অহংকারমুক্ত ও কল্যাণকর করুন, এবং আমাদের অন্তরকে ক্বালবে সালিম হিসেবে কবুল করুন। আমিন।',
    previewEn:
        'In the final chapter, we gather the meaning of this journey: before saving rivers and ecosystems, we must confront greed, arrogance, and negligence within our own hearts.',
    bodyEn:
        'Surah Ash-Shu’ara (26:88–89) reminds us of the Day when neither wealth nor children will benefit anyone—only coming to Allah with a sound heart (Qalbe Salim). Surah Az-Zumar (39:53) opens the door of mercy and forbids despair.\n\n'
        'Personal repentance and institutional accountability belong together. Acknowledging the limits of our knowledge with humility, we pray: O Allah, forgive our waste and neglect, make our knowledge free from arrogance and beneficial to others, and grant us a sound heart. Ameen.',
    verses: [
      QsQuranVerse(
        arabic:
            'يَوْمَ لَا يَنفَعُ مَالٌ وَلَا بَنُونَ ۝ إِلَّا مَنْ أَتَى اللَّهَ بِقَلْبٍ سَلِيمٍ',
        transliterationBn:
            'ইয়াওমা লা ইয়ানফা‘উ মালুন ওয়া লা বানূন। ইল্লা মান আতাল্লাহা বিক্বালবিন সালীম',
        meaningBn:
            'সেদিন ধন-সম্পদ ও সন্তান-সন্ততি কোনো কাজে আসবে না—কাজে আসবে কেবল সে, যে আল্লাহর কাছে উপস্থিত হবে প্রশান্ত ও সুস্থ অন্তর (ক্বালবে সালিম) নিয়ে।',
        meaningEn:
            'The Day when there will not benefit anyone wealth or children, except one who comes to Allah with a sound heart.',
        reference: 'সূরা আশ-শুআরা ২৬:৮৮–৮৯',
        referenceEn: 'Surah Ash-Shu’ara 26:88–89',
      ),
      QsQuranVerse(
        arabic:
            'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا',
        transliterationBn:
            'ক্বুল ইয়া ‘ইবাদিয়াল্লাযীনা আসরাফূ ‘আলা আনফুসিহিম লা তাক্বনাতূ মির রাহমাতিল্লাহ; ইন্নাল্লাহা ইয়াগফিরুয যুনূবা জামী‘আ',
        meaningBn:
            'বলুন, হে আমার বান্দাগণ যারা নিজেদের ওপর সীমালঙ্ঘন করেছ, তোমরা আল্লাহর রহমত থেকে নিরাশ হয়ো না। নিশ্চয় আল্লাহ সকল গুনাহ ক্ষমা করেন।',
        meaningEn:
            'Say, “O My servants who have transgressed against themselves, do not despair of the mercy of Allah. Indeed, Allah forgives all sins.”',
        reference: 'সূরা আয-যুমার ৩৯:৫৩ (প্রথমাংশ)',
        referenceEn: 'Surah Az-Zumar 39:53 (opening)',
      ),
    ],
  ),
];

const List<QsDocumentaryChapter> _kSabaChapters = [
  QsDocumentaryChapter(
    id: 'qs_saba_ch1',
    number: 1,
    titleKey: 'qs_doc_saba_ch1_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_saba_ch1_gardens.jpg',
    previewBn:
        'আচ্ছা, কখনো কি ভেবে দেখেছেন, আল্লাহ যে নিয়ামতটি আজ আপনাকে সবচেয়ে বেশি দিয়েছেন, অকৃতজ্ঞ হলে সেটিই একদিন আপনার পরীক্ষা হয়ে উঠতে পারে?\n\n'
        'কল্পনা করুন, আরবের দক্ষিণ প্রান্ত। রুক্ষ পাহাড়, তপ্ত বালু। আর তার মাঝখানে যত দূর চোখ যায় সবুজ আর সবুজ। ডানে বাগান, বামে বাগান। মরুভূমির বুকে এমন দৃশ্য কীভাবে সম্ভব? আর সম্ভবই যদি হলো, তবে সেই সবুজ হারিয়ে গেল কেন?',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা খুলব ইতিহাসের এমন এক পাতা, যেখানে কুরআনের বর্ণনার পাশে কথা বলে প্রাচীন শিলালিপি, প্রত্নতত্ত্ব আর পানি-প্রকৌশল। আজকের গল্প সাবা জাতির।\n\n'
        'কে ছিল এই সাবা\n'
        'বন্ধুরা, সাবা ছিল প্রাচীন ইয়েমেনের এক শক্তিশালী সভ্যতা। এর প্রাণকেন্দ্র ছিল মারিব। সুগন্ধি দ্রব্যের বাণিজ্যপথ এই অঞ্চলকে সমৃদ্ধ করেছিল। এটি কেবল লোককথা নয়। সাবায়ীরা পাথরে লিখে রেখে গেছে তাদের রাজা, মন্দির আর নির্মাণকাজের কথা। খ্রিস্টপূর্ব অষ্টম শতাব্দীর আসিরীয় নথিতেও সাবার শাসকদের নাম পাওয়া যায়।\n\n'
        'মরুভূমিতে বাগান হলো কীভাবে\n'
        'এখানেই লুকিয়ে আছে বিস্ময়। বছরের নির্দিষ্ট সময়ে পাহাড়ে বৃষ্টি হতো, আর প্রবল ঢল নেমে আসত ওয়াদি আযানা ধরে। সাবার মানুষ সেই পানিকে বয়ে যেতে দেয়নি। তারা গড়ে তুলল মারিবের বিখ্যাত বাঁধ। বাঁধটি পানির স্তর উঁচু করত, তারপর কপাট আর নালার ভেতর দিয়ে সেই পানি পৌঁছে যেত খেতে খেতে। ভাবুন তো, আধুনিক যন্ত্রপাতি ছাড়াই পানিকে এভাবে পথ দেখানো!\n\n'
        'কুরআন সেই সমৃদ্ধির কথা বলছে: «তোমাদের রবের দেওয়া রিজিক খাও এবং তাঁর শোকর করো। উত্তম নগরী, আর ক্ষমাশীল রব।» (সূরা সাবা, ৩৪:১৫, ভাবানুবাদ, অংশবিশেষ)। লক্ষ্য করুন, আল্লাহ তাদের কাছে কী চাইলেন? কেবল শোকর।\n\n'
        'যখন মানুষ মুখ ফিরিয়ে নিল\n'
        'কিন্তু বন্ধুরা, প্রাচুর্যের একটি নীরব বিপদ আছে। মানুষ ধীরে ধীরে ভাবতে শুরু করে, এসব তো আমারই। আমার বুদ্ধি, আমার বাঁধ, আমার বাগান। কুরআন বলছে, তারা মুখ ফিরিয়ে নিল। তখন এলো «সাইলুল আরিম», বাঁধভাঙা প্লাবন। আর সেই দুই বাগানের জায়গায় রইল তেতো ফল, ঝাউ গাছ আর সামান্য কিছু কুল (৩৪:১৬)।\n\n'
        'তাদের জনপদগুলোর মাঝে ভ্রমণ ছিল সহজ ও নিরাপদ। কিন্তু তারা বলল, হে আমাদের রব, আমাদের সফরের দূরত্ব বাড়িয়ে দিন। তারা নিজেদের ওপরই জুলুম করল, আর একসময় ছিন্নভিন্ন হয়ে ছড়িয়ে পড়ল (৩৪:১৮–১৯)।\n\n'
        'প্রত্নতত্ত্ব কী বলে\n'
        'শিলালিপি থেকে জানা যায়, মারিবের বাঁধ একাধিকবার ভেঙেছে, আবার মেরামতও হয়েছে। ষষ্ঠ শতাব্দীতে বড় মেরামতের বিবরণ পাওয়া যায়। শেষ পর্যন্ত বাঁধটি পরিত্যক্ত হয়। তবে সততার সঙ্গে বলতে হবে, কুরআনে বর্ণিত প্লাবনটি ঠিক কোন বছরের ভাঙন, তা নিয়ে গবেষকদের মধ্যে ভিন্নমত রয়েছে। আমরা নিশ্চিত না হয়ে কোনো তারিখ বসিয়ে দেব না।\n\n'
        'আপনার বাঁধটি কোথায়\n'
        'বন্ধু, গল্পটি কেবল ইয়েমেনের নয়। আপনারও বাগান আছে। সুস্থ শরীর, মায়ের দোয়া, ঘরের শান্তি, দুই বেলার খাবার। আর আপনারও একটি বাঁধ আছে, যা এই নিয়ামতগুলো ধরে রাখে। সেটি হলো শোকর, আল্লাহর আনুগত্য আর বিনয়। বাঁধে ফাটল একদিনে বড় হয় না। এক ওয়াক্ত অবহেলা, একটু অহংকার, একটু অকৃতজ্ঞতা। তাই আজ রাতেই একবার থামুন, তিনটি নিয়ামতের নাম নিন, আর বলুন—আলহামদুলিল্লাহ।\n\n'
        'পরের পর্বে: এই সাবারই এক রাণীর কাছে পৌঁছাল একটি চিঠি, যার শুরু «বিসমিল্লাহির রাহমানির রাহিম» দিয়ে। কী করলেন তিনি? যুদ্ধ, নাকি আত্মসমর্পণ? ততক্ষণ ভালো থাকুন। আল্লাহ হাফেজ।',
    previewEn:
        'Have you ever wondered whether the very blessing Allah gives you most generously today could become your test if gratitude fades?\n\n'
        'Picture the southern edge of Arabia—harsh mountains, burning sand—and right in its heart, green stretching as far as the eye can see. Two lush gardens, on the right and on the left. How did such abundance bloom in a desert, and why did it vanish?',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we open a page of history where Quranic narrative meets stone inscriptions, archaeology, and water engineering: the story of Saba.\n\n'
        'Saba was a powerful ancient civilization in Yemen centered around Marib and enriched by the incense trade routes. Far from myth, Sabaean stone inscriptions record kings, temples, and construction works, and 8th-century BCE Assyrian records name Sabaean rulers.\n\n'
        'How did gardens thrive in the desert? Seasonal rains rushed down Wadi Adhanah, and the people of Saba built the famed Dam of Marib to raise the floodwater and guide it through sluices and canals across terraced fields—without modern machinery. The Quran describes this blessing warmly and asks for one thing in return: gratitude (Surah Saba 34:15).\n\n'
        'Yet abundance carries a quiet danger. Hearts begin whispering: this is all mine—my intellect, my dam, my gardens. When they turned away, Sailul Arim—the flood of the dam—arrived, replacing their lush gardens with bitter fruit, tamarisk, and sparse lote trees (34:16). Even their safe, effortless travel gave way to dispersion (34:18–19).\n\n'
        'Inscriptions show the Dam of Marib broke and was repaired multiple times—including major 6th-century restorations—before being abandoned. Honest scholarship admits we cannot pin the Quranic flood to one exact year. Yet your own life also holds gardens—health, a mother’s prayer, peace at home—protected by a dam called gratitude, obedience, and humility. Pause tonight, name three blessings, and say Alhamdulillah.\n\n'
        'Next episode: A letter arrives for a queen of Saba beginning with “In the name of Allah, the Most Gracious, the Most Merciful.” War—or surrender?',
    verses: [
      QsQuranVerse(
        arabic:
            'لَقَدْ كَانَ لِسَبَإٍ فِي مَسْكَنِهِمْ آيَةٌ ۖ جَنَّتَانِ عَن يَمِينٍ وَشِمَالٍ ۖ كُلُوا مِن رِّزْقِ رَبِّكُمْ وَاشْكُرُوا لَهُ ۚ بَلْدَةٌ طَيِّبَةٌ وَرَبٌّ غَفُورٌ',
        transliterationBn:
            'লাক্বাদ কানা লিসাবা-ইন ফী মাসকানিহিম আয়াতুন; জান্নাতানি ‘আন ইয়ামীনিন ওয়া শিমাল; কুলূ মির রিযক্বি রাব্বিকুম ওয়াশকুরূ লাহু; বালদাতুন ত্বায়্যিবাতুন ওয়া রাব্বুন গাফূর।',
        meaningBn:
            'নিশ্চয় সাবা জাতির জন্য তাদের বাসভূমিতে ছিল একটি নিদর্শন—ডান ও বাম পাশে দুটি বাগান। তোমাদের রবের দেওয়া রিজিক খাও এবং তাঁর শোকর করো। উত্তম নগরী, আর ক্ষমাশীল রব।',
        meaningEn:
            'There was for Saba in their dwelling place a sign: two gardens on the right and on the left. Eat from the provision of your Lord and be grateful to Him. A good land, and a forgiving Lord.',
        reference: 'সূরা সাবা ৩৪:১৫',
        referenceEn: 'Surah Saba 34:15',
      ),
      QsQuranVerse(
        arabic:
            'فَأَعْرَضُوا فَأَرْسَلْنَا عَلَيْهِمْ سَيْلَ الْعَرِمِ وَبَدَّلْنَاهُم بِجَنَّتَيْهِمْ جَنَّتَيْنِ ذَوَاتَيْ أُكُلٍ خَمْطٍ وَأَثْلٍ وَشَيْءٍ مِّن سِدْرٍ قَلِيلٍ',
        transliterationBn:
            'ফাআ’রাদূ ফাআরসালনা ‘আলাইহিম সাইলাল ‘আরিম, ওয়া বাদ্দালনাহুম বিজান্নাতাইহিম জান্নাতাইনি যাওয়াতাই উকুলিন খামত্বিন ওয়া আছলিন ওয়া শাইয়িম মিন সিদরিন ক্বালীল।',
        meaningBn:
            'কিন্তু তারা মুখ ফিরিয়ে নিল, ফলে আমি তাদের ওপর পাঠালাম বাঁধভাঙা প্লাবন এবং তাদের দুটি বাগানকে বদলে দিলাম এমন দুটি বাগানে যাতে ছিল বিস্বাদ ফল, ঝাউগাছ আর সামান্য কিছু কুলগাছ।',
        meaningEn:
            'But they turned away, so We sent upon them the flood of the dam, and We replaced their two gardens with gardens of bitter fruit, tamarisks, and a few sparse lote trees.',
        reference: 'সূরা সাবা ৩৪:১৬',
        referenceEn: 'Surah Saba 34:16',
      ),
      QsQuranVerse(
        arabic:
            'لَيْسَتْ بِأَرْضٍ وَلَا امْرَأَةٍ، وَلَكِنَّهُ رَجُلٌ وَلَدَ عَشَرَةً مِنَ الْعَرَبِ',
        transliterationBn:
            'লাইসাত বিআরদিন ওয়া লামরাআতিন, ওয়া লাকিন্নাহু রাজুলুন ওয়ালাদা আশারাতাম মিনাল আরাব।',
        meaningBn:
            'এটি কোনো ভূখণ্ড নয়, নারীও নয়; বরং একজন পুরুষ, যার থেকে দশটি আরব শাখার জন্ম।',
        meaningEn:
            'It is not a land nor a woman, rather a man from whom ten branches of the Arabs were born.',
        reference: 'জামে তিরমিজি ৩২২২ (হাদিসের অংশ — হাসান গরীব)',
        referenceEn: 'Jami’ at-Tirmidhi 3222 (Hadith — Hasan Gharib)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_saba_ch2',
    number: 2,
    titleKey: 'qs_doc_saba_ch2_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_saba_ch2_hoopoe.jpg',
    previewBn:
        'ভাবুন তো, একটি পাখি রাজদরবারে এসে এমন এক খবর দিল, যা একটি পুরো সাম্রাজ্যের ইতিহাস বদলে দিল? আর সেই খবরের শুরুটাই ছিল একটি অনুপস্থিতি দিয়ে।',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা প্রবেশ করব সুলাইমান আলাইহিস সালামের দরবারে, যেখানে সাবার গল্পের সঙ্গে জুড়ে যাচ্ছে আরেকটি অধ্যায়।\n\n'
        'দরবারে একটি শূন্য আসন\n'
        'কুরআন জানায়, সুলাইমান আলাইহিস সালাম পাখিদের খোঁজ নিলেন। বললেন, হুদহুদকে দেখছি না কেন? সে কি অনুপস্থিত? (সূরা আন-নামল, ২৭:২০)। লক্ষ্য করুন, একজন নবী ও শাসকের দৃষ্টি কত সূক্ষ্ম। বিশাল সৈন্যদলের ভেতরেও তিনি একটি ক্ষুদ্র প্রাণীর অনুপস্থিতি টের পান। তবে তিনি তাড়াহুড়ো করে শাস্তি ঘোষণা করেননি। বললেন, হয় সে সুস্পষ্ট কারণ দেখাবে, নইলে কঠিন শাস্তি পাবে (২৭:২১)। ন্যায়বিচারের শুরু হয় শোনা দিয়ে।\n\n'
        'হুদহুদ যা বলল\n'
        'খানিক পরেই হুদহুদ এসে বলল, আমি এমন কিছু জেনে এসেছি, যা আপনি জানেন না। আমি সাবা থেকে এনেছি নিশ্চিত সংবাদ (২৭:২২)। সে দেখেছে, এক নারী তাদের শাসন করছেন। তাঁকে সবকিছু দেওয়া হয়েছে, আছে এক বিশাল সিংহাসন। কিন্তু সেই জাতি আল্লাহকে ছেড়ে সূর্যকে সিজদা করছে (২৭:২৩–২৪)। পাখিটির কণ্ঠে ছিল বিস্ময়ের চেয়ে বেশি কিছু, ছিল বেদনা। যে তাওহিদ সে জানে, তা থেকে একটি পুরো জাতি বঞ্চিত।\n\n'
        'যাচাই, তারপর পদক্ষেপ\n'
        'সুলাইমান আলাইহিস সালাম এক কথায় বিশ্বাসও করলেন না, উড়িয়েও দিলেন না। বললেন, আমরা দেখব, তুমি সত্য বলছ, নাকি মিথ্যাবাদীদের একজন (২৭:২৭)। আজকের দিনে প্রতিটি খবর আমাদের হাতে হাতে ঘোরে। এই আয়াত আমাদের শেখায়, খবর যত চমকপ্রদই হোক, আগে যাচাই। (সূরা আল-হুজুরাত ৪৯:৬-এর শিক্ষাও এটিই।)\n\n'
        'তারপর তিনি একটি চিঠি দিলেন। হুদহুদকে বললেন, এটি নিয়ে যাও, তাদের কাছে ফেলে দাও, তারপর একটু সরে গিয়ে দেখো তারা কী উত্তর দেয় (২৭:২৮)।\n\n'
        'সেই চিঠির প্রথম লাইন\n'
        'সাবার রাণী চিঠি পেয়ে দরবারে বললেন, আমার কাছে একটি সম্মানিত চিঠি এসেছে: «এটি সুলাইমানের পক্ষ থেকে, আর এটি শুরু হয়েছে পরম করুণাময়, অসীম দয়ালু আল্লাহর নামে» (সূরা আন-নামল, ২৭:৩০)। একজন প্রবল ক্ষমতাধর শাসকের চিঠি, অথচ শুরুতে হুমকি নেই, আছে আল্লাহর রহমতের নাম। কুরআনে সূরা তাওবা ছাড়া প্রতিটি সূরার শুরুতেই «বিসমিল্লাহ» আছে। আর সূরা আন-নামলে এটি আরেকবার এসেছে এই চিঠির মধ্যে।\n\n'
        'আপনার জন্য প্রশ্ন: আপনি আজ কত কাজ শুরু করেছেন «বিসমিল্লাহ» বলে? একটি ছোট শব্দ, কিন্তু এটি মনে করিয়ে দেয়, এই কাজের চাবি আমার হাতে নয়।\n\n'
        'পরের পর্বে: চিঠি পড়ে রাণী কী করলেন? যুদ্ধ? আপসের পথ? আর সুলাইমান আলাইহিস সালামের কাছে যখন উপহার গেল, তিনি কী বললেন? আল্লাহ হাফেজ।',
    previewEn:
        'Imagine a small bird arriving at a royal court with news that reshapes the fate of an empire—and the story beginning with an empty spot in the ranks.',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we enter the court of Prophet Sulaiman (peace be upon him), where another remarkable chapter joins the story of Saba.\n\n'
        'Surah An-Naml (27:20–21) tells us Sulaiman inspected the birds and noticed the hoopoe was missing. Even within a vast army, his leadership missed nothing—yet he did not rush to punish before hearing a clear reason. Justice begins with listening.\n\n'
        'The hoopoe soon returned with certain news from Saba: a woman ruling a prosperous kingdom with a magnificent throne, yet a nation prostrating to the sun instead of Allah (27:22–24). Rather than reacting impulsively, Sulaiman answered: we shall see whether you spoke the truth or lied (27:27)—a timeless lesson in verifying news before acting, echoed in Surah Al-Hujurat (49:6).\n\n'
        'He sent a letter with the hoopoe, and when the Queen read it before her council, its opening carried mercy rather than mere intimidation: “Indeed, it is from Solomon, and it begins: In the name of Allah, the Most Gracious, the Most Merciful” (27:30). How many tasks did you begin today with “Bismillah”—reminding yourself the key is in Allah’s hands?\n\n'
        'Next episode: How did the Queen respond—and what did Sulaiman say when royal gifts arrived?',
    verses: [
      QsQuranVerse(
        arabic:
            'إِنَّهُ مِن سُلَيْمَانَ وَإِنَّهُ بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        transliterationBn:
            'ইন্নাহূ মিন সুলাইমানা ওয়া ইন্নাহূ বিসমিল্লাহির রাহমানির রাহিম।',
        meaningBn:
            'এটি সুলাইমানের পক্ষ থেকে, আর এটি শুরু হয়েছে পরম করুণাময়, অসীম দয়ালু আল্লাহর নামে।',
        meaningEn:
            'Indeed, it is from Solomon, and indeed, it reads: In the name of Allah, the Entirely Merciful, the Especially Merciful.',
        reference: 'সূরা আন-নামল ২৭:৩০',
        referenceEn: 'Surah An-Naml 27:30',
      ),
      QsQuranVerse(
        arabic:
            'يَا أَيُّهَا الَّذِينَ آمَنُوا إِن جَاءَكُمْ فَاسِقٌ بِنَبَإٍ فَتَبَيَّنُوا',
        transliterationBn:
            'ইয়া আইয়্যুহাল্লাযীনা আমানূ ইন জা-আকুম ফাসিক্বুম বিনাবা-ইন ফাতাবাইয়্যানূ।',
        meaningBn:
            'হে মুমিনগণ, যদি কোনো ফাসিক তোমাদের কাছে কোনো সংবাদ নিয়ে আসে, তবে তা যাচাই করে নাও।',
        meaningEn:
            'O you who believe, if a wicked person comes to you with news, verify it clearly.',
        reference: 'সূরা আল-হুজুরাত ৪৯:৬ (প্রথমাংশ)',
        referenceEn: 'Surah Al-Hujurat 49:6 (opening)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_saba_ch3',
    number: 3,
    titleKey: 'qs_doc_saba_ch3_title',
    readMinutes: 3,
    coverAssetPath: 'assets/images/doc_saba_ch3_council.jpg',
    previewBn:
        'আপনার হাতে যদি এমন এক শক্তিশালী শাসকের চিঠি আসে, আপনি কী করবেন? সবাই যখন যুদ্ধের কথা বলছে, তখন একজন নারী কেন বেছে নিলেন ভিন্ন পথ?',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা দেখব, সাবার রাণীর প্রজ্ঞা আর সুলাইমান আলাইহিস সালামের অবিচলতা।\n\n'
        'পরামর্শ সভা\n'
        'চিঠি পড়ে রাণী একাই সিদ্ধান্ত নিলেন না। তিনি বললেন, হে আমার পারিষদবর্গ, আমার বিষয়ে তোমরা পরামর্শ দাও। তোমাদের উপস্থিতি ছাড়া আমি কোনো সিদ্ধান্ত নিই না (সূরা আন-নামল, ২৭:৩২)। এখানে আমরা একটি পরামর্শভিত্তিক নেতৃত্বের চিত্র দেখি। কুরআনের অন্যত্রও মুমিনদের গুণ হিসেবে বলা হয়েছে, তাদের কাজ হয় পরস্পর পরামর্শে (সূরা আশ-শূরা, ৪২:৩৮)। পারিষদরা বলল, আমরা শক্তিশালী, যুদ্ধে দক্ষ। তবে সিদ্ধান্ত আপনার, ভেবে দেখুন কী আদেশ করবেন (২৭:৩৩)।\n\n'
        'রাণীর দূরদর্শিতা\n'
        'রাণী বললেন, রাজারা যখন কোনো জনপদে প্রবেশ করে, তখন তা বিপর্যস্ত করে দেয় এবং সম্মানিত অধিবাসীদের অপদস্থ করে (২৭:৩৪)। তিনি যুদ্ধের পরিণতি দেখতে পেলেন। জয়ী হলেও ক্ষতি হয় সাধারণ মানুষের। তাই তিনি বললেন, আমি তাঁর কাছে উপহার পাঠাব, তারপর দেখব দূতেরা কী নিয়ে ফিরে আসে (২৭:৩৫)। কুরআন তাঁর সিদ্ধান্তের সমালোচনা করেনি। বরং তাঁর বিচক্ষণতা বর্ণনা করেছে।\n\n'
        'উপহার ও প্রত্যাখ্যান\n'
        'দূত যখন উপহার নিয়ে সুলাইমান আলাইহিস সালামের কাছে পৌঁছাল, তিনি বললেন, তোমরা কি আমাকে সম্পদ দিয়ে সাহায্য করতে চাও? আল্লাহ আমাকে যা দিয়েছেন, তা তোমাদের দেওয়া সবকিছুর চেয়ে উত্তম। বরং তোমরাই নিজেদের উপহার নিয়ে আনন্দিত থাকো (২৭:৩৬)। নবী সম্পদ দিয়ে কেনা যান না। তাঁর দাওয়াত পণ্য নয়। তিনি আরও বললেন, ফিরে যাও। আমরা এমন সৈন্য নিয়ে আসব, যাদের মোকাবিলা তারা করতে পারবে না (২৭:৩৭)। এটি ছিল স্পষ্ট বার্তা, কিন্তু রাণীর আগেই আসার সুযোগও খোলা রাখা হয়েছিল।\n\n'
        'ইতিহাসের প্রশ্ন\n'
        'আপনি হয়তো শুনেছেন, রাণীর নাম বিলকিস। তবে কুরআন বা সহিহ হাদিসে তাঁর নাম নেই। এই নাম এসেছে পরবর্তী কিছু তাফসির ও ঐতিহাসিক বর্ণনায়, যেগুলোর ভিত্তি নিয়ে আলেমদের মধ্যে আলোচনা আছে। তাই আমরা কেবল «সাবার রাণী» বলছি। আবার প্রত্নতত্ত্বে সাবার শাসকদের অনেক শিলালিপি থাকলেও এই রাণী ও সুলাইমান আলাইহিস সালামের সাক্ষাতের সরাসরি কোনো শিলালিপি আমরা নিশ্চিতভাবে পাইনি। কেউ কেউ বাইবেলের বর্ণনার সঙ্গে সময় মেলাতে চান। এটি অনুমান, নিশ্চিত প্রমাণ নয়।\n\n'
        'শিক্ষা: পরামর্শ নিন। রাগের মাথায় সিদ্ধান্ত নেবেন না। আর যে সত্য আপনি জেনেছেন, তা কোনো উপহারের বিনিময়ে ছেড়ে দেবেন না।\n\n'
        'পরের পর্বে: রাণী নিজে এলেন। আর তাঁর আসার আগেই এক অবিশ্বাস্য ঘটনা ঘটল—সিংহাসনটি পৌঁছে গেল চোখের পলকে। আল্লাহ হাফেজ।',
    previewEn:
        'If a powerful ruler’s letter landed in your hands, what would you do? When everyone around you speaks of strength and war, why did a queen choose a wiser path?',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we reflect on the wisdom of the Queen of Saba and the unshakable integrity of Prophet Sulaiman (peace be upon him).\n\n'
        'Rather than deciding alone, the Queen gathered her council and asked for counsel (Surah An-Naml 27:32)—mirroring a quality the Quran praises in believers: conducting affairs through mutual consultation (Surah Ash-Shura 42:38). Her advisors boasted of military strength, yet she foresaw the human cost of war and chose to test intentions with a diplomatic gift first (27:34–35).\n\n'
        'When the gifts reached Sulaiman, he refused them firmly: “What Allah has given me is better than what He has given you; rather, you rejoice in your gift” (27:36). A prophet cannot be bought, and the message of truth is not merchandise. He sent a clear warning while leaving the door open for peace (27:37).\n\n'
        'Historical honesty matters here: the name “Bilqis” does not appear in the Quran or authentic Hadith, so we simply call her the Queen of Saba. Likewise, archaeology has not yet uncovered a direct inscription naming her meeting with Sulaiman—remaining careful where evidence is silent. Take counsel, stay calm, and never trade known truth for worldly gifts.\n\n'
        'Next episode: The Queen journeys in person—and before she arrives, her throne crosses the horizon in the blink of an eye.',
    verses: [
      QsQuranVerse(
        arabic: 'وَأَمْرُهُمْ شُورَىٰ بَيْنَهُمْ',
        transliterationBn: 'ওয়া আমরুহুম শূরা বাইনাহুম।',
        meaningBn: 'এবং তাদের কাজকর্ম পরস্পরের পরামর্শের মাধ্যমে সম্পন্ন হয়।',
        meaningEn: 'And whose affair is determined by consultation among themselves.',
        reference: 'সূরা আশ-শূরা ৪২:৩৮ (অংশবিশেষ)',
        referenceEn: 'Surah Ash-Shura 42:38 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'فَمَا آتَانِيَ اللَّهُ خَيْرٌ مِّمَّا آتَاكُم بَلْ أَنتُم بِهَدِيَّتِكُمْ تَفْرَحُونَ',
        transliterationBn:
            'ফামা আতানিয়াল্লাহু খাইরুম মিম্মা আতাকুম, বাল আনতুম বিহাদিয়্যাতিকুম তাফরাহূন।',
        meaningBn:
            'আল্লাহ আমাকে যা দিয়েছেন, তা তোমাদের দেওয়া সবকিছুর চেয়ে উত্তম। বরং তোমরাই নিজেদের উপহার নিয়ে আনন্দিত থাকো।',
        meaningEn:
            'What Allah has given me is better than what He has given you. Rather, it is you who rejoice in your gift.',
        reference: 'সূরা আন-নামল ২৭:৩৬ (অংশবিশেষ)',
        referenceEn: 'Surah An-Naml 27:36 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_saba_ch4',
    number: 4,
    titleKey: 'qs_doc_saba_ch4_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_saba_ch4_palace.jpg',
    previewBn:
        'একটি নারী রাজপ্রাসাদে প্রবেশ করলেন, মেঝে দেখে ভাবলেন পানির জলাশয়। তিনি কাপড় তুলে নিলেন। আর ঠিক সেই এক মুহূর্তে বদলে গেল তাঁর জীবনের গল্প। কীভাবে?',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ সাবার গল্পের সবচেয়ে বিস্ময়কর মুহূর্ত।\n\n'
        'সিংহাসন যেভাবে এলো\n'
        'সুলাইমান আলাইহিস সালাম তাঁর সভাসদদের বললেন, তারা আত্মসমর্পণ করে আসার আগে কে আমার কাছে তাঁর সিংহাসন নিয়ে আসবে? (সূরা আন-নামল, ২৭:৩৮)। এক শক্তিশালী জিন বলল, আপনি আপনার জায়গা থেকে ওঠার আগেই আমি তা এনে দেব (২৭:৩৯)। কিন্তু তখন কিতাবের জ্ঞানসম্পন্ন একজন বলল, আপনার চোখের পলক ফেলার আগেই আমি তা এনে দেব (২৭:৪০)। এই ব্যক্তি কে ছিলেন, তা কুরআনে নির্দিষ্ট করা নেই। মুফাসসিরদের মধ্যে এ নিয়ে একাধিক মত আছে। আর এটি কীভাবে ঘটল, তা আমরা কল্পনা করে বর্ণনা করব না। কেবল এটুকু বলি, আল্লাহর ইচ্ছায় তা ঘটল।\n\n'
        'সুলাইমানের প্রতিক্রিয়া\n'
        'সিংহাসন সামনে দেখে তিনি গর্ব করেননি। বললেন: «এটি আমার রবের অনুগ্রহ, তিনি আমাকে পরীক্ষা করছেন, আমি কৃতজ্ঞ হই, না অকৃতজ্ঞ» (সূরা আন-নামল, ২৭:৪০)। চোখের সামনে এমন ক্ষমতার প্রকাশ, তবু ভাবনাটি ছিল পরীক্ষার। সাবার কাহিনিতে অকৃতজ্ঞ জাতির পাশে এই কৃতজ্ঞ বান্দার ছবিটি রাখুন।\n\n'
        'কাচের মেঝে\n'
        'রাণী আসার পর তাঁকে বলা হলো, প্রাসাদে প্রবেশ করুন। তিনি মেঝেকে পানির জলাশয় ভেবে পায়ের কাপড় তুললেন। সুলাইমান আলাইহিস সালাম বললেন, এটি তো কাচে বাঁধানো প্রাসাদ (২৭:৪৪)। অনেক মুফাসসির বলেছেন, এটি ছিল এমন এক ঘটনা, যা তাঁকে বুঝিয়ে দিল, বাহ্যিক দৃষ্টিতে যা দেখা যায়, সত্য কখনো তার বেশি হতে পারে। তিনি যে শক্তিকে দেখে বিস্মিত, তা মানুষের হাতে গড়া নয়। এটি একটি ব্যাখ্যা, আয়াতে কারণ স্পষ্ট বলা নেই।\n\n'
        'আত্মসমর্পণের মুহূর্ত\n'
        'রাণী বললেন: «হে আমার রব, আমি নিজের ওপর জুলুম করেছি। আমি সুলাইমানের সঙ্গে সমগ্র জগতের রব আল্লাহর কাছে আত্মসমর্পণ করলাম» (সূরা আন-নামল, ২৭:৪৪)। লক্ষ্য করুন, তিনি সুলাইমানের কাছে নয়, আল্লাহর কাছে আত্মসমর্পণ করলেন। আর ভুল স্বীকার করলেন নিজের মুখে।\n\n'
        'আপনার জন্য প্রশ্ন: ভুল বুঝতে পেরেও কতবার আমরা অহংকারে থেমে যাই? আজ কোন বিষয়ে আপনার বলা দরকার, «আমি ভুল করেছি»?\n\n'
        'পরের পর্বে: এবার ফিরে যাই মারিবে, সাবা জাতির সেই বাঁধের কাছে। প্রত্নতত্ত্ব, শিলালিপি আর বাণিজ্যপথের সাক্ষ্য কী বলে? আল্লাহ হাফেজ।',
    previewEn:
        'A queen stepped into a palace, saw the floor gleaming like deep water, and gathered her robe. In that single instant, the entire direction of her life changed.',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we arrive at the most astonishing moment in the story of Saba.\n\n'
        'Before the Queen arrived, Sulaiman asked who could bring her throne (Surah An-Naml 27:38). A powerful jinn offered to bring it before he rose from his seat, while one possessing knowledge of the Scripture offered to bring it within the blink of an eye (27:39–40). The Quran does not name this person or detail the mechanism; we simply affirm it happened by Allah’s will.\n\n'
        'Seeing the throne appear, Sulaiman felt no pride—only accountability: “This is from the favor of my Lord to test me whether I will be grateful or ungrateful” (27:40). Place that portrait of a grateful servant beside an ungrateful nation.\n\n'
        'When the Queen entered the palace, she mistook its smooth glass courtyard for water. Told it was glass, she realized truth can run deeper than appearances—and surrendered not to Sulaiman, but directly to Allah: “My Lord, indeed I have wronged myself, and I submit with Solomon to Allah, Lord of the worlds” (27:44). How often does pride stop us from saying “I was wrong”?\n\n'
        'Next episode: We return to Marib to hear what ancient stone inscriptions, trade routes, and engineering tell us.',
    verses: [
      QsQuranVerse(
        arabic:
            'هَٰذَا مِن فَضْلِ رَبِّي لِيَبْلُوَنِي أَأَشْكُرُ أَمْ أَكْفُرُ',
        transliterationBn:
            'হাযা মিন ফাদলি রাব্বি, লিইয়াবলুওয়ানি আআশকুরু আম আকফুর।',
        meaningBn:
            'এটি আমার রবের অনুগ্রহ, তিনি আমাকে পরীক্ষা করছেন, আমি কৃতজ্ঞ হই, না অকৃতজ্ঞ।',
        meaningEn:
            'This is from the favor of my Lord to test me whether I will be grateful or ungrateful.',
        reference: 'সূরা আন-নামল ২৭:৪০ (আয়াতের অংশ)',
        referenceEn: 'Surah An-Naml 27:40 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'رَبِّ إِنِّي ظَلَمْتُ نَفْسِي وَأَسْلَمْتُ مَعَ سُلَيْمَانَ لِلَّهِ رَبِّ الْعَالَمِينَ',
        transliterationBn:
            'রাব্বি ইন্নি যালামতু নাফসি ওয়া আসলামতু মাআ সুলাইমানা লিল্লাহি রাব্বিল আলামিন।',
        meaningBn:
            'হে আমার রব, আমি নিজের ওপর জুলুম করেছি। আমি সুলাইমানের সঙ্গে সমগ্র জগতের রব আল্লাহর কাছে আত্মসমর্পণ করলাম।',
        meaningEn:
            'My Lord, indeed I have wronged myself, and I submit with Solomon to Allah, Lord of the worlds.',
        reference: 'সূরা আন-নামল ২৭:৪৪ (আয়াতের অংশ)',
        referenceEn: 'Surah An-Naml 27:44 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_saba_ch5',
    number: 5,
    titleKey: 'qs_doc_saba_ch5_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_saba_ch2_dam.jpg',
    previewBn:
        'আপনি যদি আজ ইয়েমেনের মারিবে দাঁড়ান, কী দেখবেন? ধুলোমাখা প্রান্তরে দাঁড়িয়ে থাকা বিশাল পাথরের কাঠামো, আর তার গায়ে খোদাই করা এমন লেখা, যা ১৫০০ বছরেরও বেশি পুরোনো। সেই পাথর আমাদের কী বলে?',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা শুনব পাথরের ভাষা।\n\n'
        'সুগন্ধির পথ\n'
        'প্রাচীন আরবের দক্ষিণাঞ্চলে জন্মাত লোবান ও গন্ধরস, যা মন্দির, চিকিৎসা ও আভিজাত্যের জন্য দূর দূর দেশে চাহিদা পেত। এই পণ্য বহন করে যেত কাফেলা, আর সেই পথ ধরেই গড়ে উঠেছিল সাবার সম্পদ। ইতিহাসবিদেরা একে «ধূপের পথ» নামে ডাকেন। কুরআন সেই নিরাপদ যাত্রার কথা বলে: «আমি তাদের ও যে জনপদগুলোকে বরকত দিয়েছিলাম, তাদের মাঝে দৃশ্যমান বহু জনপদ স্থাপন করেছিলাম এবং সেগুলোর মধ্যে ভ্রমণ নির্ধারণ করেছিলাম। বলেছিলাম, তোমরা এগুলোর মধ্যে নিরাপদে ভ্রমণ করো, রাত ও দিনে» (সূরা সাবা, ৩৪:১৮, ভাবানুবাদ)।\n\n'
        'মারিবের বাঁধ\n'
        'মারিবের বাঁধ নির্মাণ ও মেরামতের ইতিহাস কয়েক শতাব্দীজুড়ে বিস্তৃত। গবেষকদের একটি অংশের মতে এর সূচনা খ্রিস্টপূর্ব প্রথম সহস্রাব্দে। এই বাঁধ দিয়ে ঢলের পানি নিয়ন্ত্রণ করে বিশাল এলাকায় সেচ দেওয়া হতো। সময়কাল নিয়ে গবেষকদের মধ্যে মতভেদ রয়েছে। ষষ্ঠ শতাব্দীর একটি সাবায়ী শিলালিপি আছে, যা সাধারণত আবরাহার নামে পরিচিত। এতে বাঁধ ভাঙা ও মেরামতের কথা লেখা। আধুনিক গবেষকেরা এটিকে বাঁধ ভাঙনের লিখিত প্রমাণের মধ্যে অন্যতম মনে করেন। তাই বলা যায়, কুরআন যে ভাঙনের কথা বলে, তার ঐতিহাসিক পটভূমি ইয়েমেনের এই বাঁধের সঙ্গে মিলিয়ে দেখা হয়। তবে শিলালিপির কোন ভাঙনটি কুরআনের বর্ণিত ঘটনা, তা আমরা নিশ্চিত করে বলতে পারি না। এই বিষয়ে ভিন্নমত রয়েছে।\n\n'
        'ভাঙনের পর\n'
        'বাঁধ ভাঙার পর সেচ ব্যবস্থা ভেঙে পড়ল। কৃষি ধ্বংস হলো। মানুষ ছড়িয়ে পড়ল নানা দিকে। আরবি ভাষায় এ থেকেই একটি প্রবাদের জন্ম বলা হয়, «সাবার মানুষের মতো ছিন্নভিন্ন হওয়া»। কুরআনও বলছে: «অতঃপর আমি তাদের কাহিনিতে পরিণত করলাম এবং তাদের সম্পূর্ণরূপে ছিন্নভিন্ন করে দিলাম» (সূরা সাবা, ৩৪:১৯)। «আহাদিস» মানে গল্প। একদিন যারা ইতিহাস গড়ছিল, তারা হয়ে গেল ইতিহাসের গল্প।\n\n'
        'বিজ্ঞান কী বলে\n'
        'আধুনিক প্রকৌশল বলে, যে অবকাঠামো নিয়মিত রক্ষণাবেক্ষণ হয় না, তা এক সময় ধসে পড়তে পারে। অনেক গবেষক মনে করেন, মারিবের পতনের পেছনে বাঁধের পলি জমা, রক্ষণাবেক্ষণের ঘাটতি, বাণিজ্যপথের পরিবর্তন ও রাজনৈতিক অস্থিরতার মিশ্র ভূমিকা থাকতে পারে। এতে কুরআনের বর্ণনা অসত্য হয়ে যায় না। বিশ্বাসীর দৃষ্টিতে প্রাকৃতিক কারণ আল্লাহর নির্ধারিত ব্যবস্থারই অংশ। আর কুরআন এখানে মূল কারণ হিসেবে দেখিয়েছে অকৃতজ্ঞতা।\n\n'
        'শিক্ষা: প্রযুক্তি, সম্পদ, বুদ্ধি সবই নিয়ামত। কিন্তু এগুলো যখন আল্লাহকে ভুলিয়ে দেয়, তখন নিয়ামতই হয়ে ওঠে পরীক্ষা।\n\n'
        'পরের পর্বে: সমাপনী পর্বে আমরা সব কাহিনি এক সুতোয় গাঁথব, আর নিজেদের জিজ্ঞেস করব—আমাদের বাঁধ কি এখনো শক্ত? আল্লাহ হাফেজ।',
    previewEn:
        'Stand in Marib, Yemen today, and you see massive stone ruins etched with inscriptions over 1,500 years old rising from dusty plains. What do those stones tell us?',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we listen to the voice of ancient stone.\n\n'
        'Frankincense and myrrh from southern Arabia moved along the famed Incense Route, enriching Saba and connecting visible towns with safe travel by night and day (Surah Saba 34:18). Over centuries—beginning, many researchers suggest, in the first millennium BCE—the Dam of Marib controlled seasonal floods for vast irrigation.\n\n'
        'A 6th-century Sabaean inscription commonly associated with Abrahah documents breach and repair of the dam, standing among key written testimonies of its history. Yet honest scholarship avoids forcing certainty about which specific inscribed breach corresponds to the Quranic flood. After the final failure, irrigation collapsed and people dispersed—becoming a proverb in Arabic: “scattered like the people of Saba.” The Quran calls them “ahadith”—tales told after those who once made history (34:19).\n\n'
        'Modern engineering notes sediment buildup, neglected maintenance, shifting trade routes, and instability—physical causes that sit within Allah’s order rather than contradicting revelation. Revelation highlights the deeper root: ingratitude.\n\n'
        'Next episode: Our closing reflection—is our own dam still strong?',
    verses: [
      QsQuranVerse(
        arabic:
            'وَجَعَلْنَا بَيْنَهُمْ وَبَيْنَ الْقُرَى الَّتِي بَارَكْنَا فِيهَا قُرًى ظَاهِرَةً وَقَدَّرْنَا فِيهَا السَّيْرَ ۖ سِيرُوا فِيهَا لَيَالِيَ وَأَيَّامًا آمِنِينَ',
        transliterationBn:
            'ওয়া জা‘আলনা বাইনাহুম ওয়া বাইনাল ক্বুরাল্লাতী বারাকনা ফীহা ক্বুরান যাহিরাতান ওয়া ক্বাদ্দারনা ফীহাস সাইর; সীরূ ফীহা লায়ালিয়া ওয়া আইয়্যামান আমিনীন।',
        meaningBn:
            'আমি তাদের ও যে জনপদগুলোকে বরকত দিয়েছিলাম, তাদের মাঝে দৃশ্যমান বহু জনপদ স্থাপন করেছিলাম এবং সেগুলোর মধ্যে ভ্রমণ নির্ধারণ করেছিলাম। বলেছিলাম, তোমরা এগুলোর মধ্যে নিরাপদে ভ্রমণ করো, রাত ও দিনে।',
        meaningEn:
            'And We placed between them and the cities which We had blessed many visible cities and determined between them the journey, saying: Travel between them by night and day in safety.',
        reference: 'সূরা সাবা ৩৪:১৮',
        referenceEn: 'Surah Saba 34:18',
      ),
      QsQuranVerse(
        arabic: 'فَجَعَلْنَاهُمْ أَحَادِيثَ وَمَزَّقْنَاهُمْ كُلَّ مُمَزَّقٍ',
        transliterationBn:
            'ফাজাআলনাহুম আহাদিসা ওয়া মাযযাকনাহুম কুল্লা মুমাযযাক।',
        meaningBn:
            'অতঃপর আমি তাদের কাহিনিতে পরিণত করলাম এবং তাদের সম্পূর্ণরূপে ছিন্নভিন্ন করে দিলাম।',
        meaningEn:
            'So We made them histories and dispersed them in total dispersion.',
        reference: 'সূরা সাবা ৩৪:১৯ (আয়াতের অংশ)',
        referenceEn: 'Surah Saba 34:19 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_saba_ch6',
    number: 6,
    titleKey: 'qs_doc_saba_ch6_title',
    readMinutes: 4,
    coverAssetPath: 'assets/images/doc_saba_ch3_gratitude.jpg',
    previewBn:
        'আল্লাহ কুরআনে এমন একটি কথা বলেছেন, যা পড়ে আমাদের থেমে যাওয়া উচিত: আমার বান্দাদের মধ্যে কৃতজ্ঞ খুব কমই। আপনি কি সেই অল্প মানুষের একজন?',
    bodyBn:
        'আসসালামু আলাইকুম। Qalbe Salim-এর এই সিরিজের শেষ পর্বে আমরা নিজেদের মুখোমুখি হব, ইনশাআল্লাহ।\n\n'
        'ছয় পর্বের গল্প এক নজরে\n'
        'আমরা দেখলাম দুই বাগানের জনপদ, যারা শোকর ভুলে গিয়েছিল। দেখলাম হুদহুদের খবর, চিঠি, রাণীর প্রজ্ঞা আর কাচের প্রাসাদের মুহূর্ত। আর শেষে দেখলাম মারিবের পাথর, যা আজও নীরবে সাক্ষ্য দেয়। এই গল্পে এক দিকে আছে অকৃতজ্ঞ জাতি, অন্য দিকে আছে কৃতজ্ঞ নবী ও আত্মসমর্পিত এক রাণী।\n\n'
        'কুরআনের সতর্কবাণী\n'
        '«আমার বান্দাদের মধ্যে কৃতজ্ঞ অল্পই» (সূরা সাবা, ৩৪:১৩)। এই কথাটি এসেছে দাউদ আলাইহিস সালামের পরিবারকে উদ্দেশ্য করে বলা আয়াতে, যেখানে কৃতজ্ঞতার সঙ্গে আমল করতে বলা হয়েছে। কৃতজ্ঞতা কেবল মুখের কথা নয়।\n\n'
        'কৃতজ্ঞতার প্রতিশ্রুতি\n'
        '«যদি তোমরা কৃতজ্ঞ হও, তবে আমি অবশ্যই তোমাদের আরও বাড়িয়ে দেব» (সূরা ইবরাহিম, ১৪:৭)। এই আয়াতের পরবর্তী অংশে অকৃতজ্ঞতার ব্যাপারে কঠোর সতর্কবাণীও আছে। আশা ও ভয়, দুটোই একসঙ্গে।\n\n'
        'নবীদের দোয়া\n'
        'সুলাইমান আলাইহিস সালামের একটি দোয়া সূরা আন-নামলে এসেছে: «হে আমার রব, আমাকে সামর্থ্য দিন, যেন আমি আপনার সেই নিয়ামতের শোকর করতে পারি, যা আপনি আমাকে ও আমার পিতামাতাকে দিয়েছেন» (সূরা আন-নামল, ২৭:১৯)। শোকরের ক্ষমতাও আল্লাহর দান, তাই নবী সেটিও চেয়েছেন।\n\n'
        'আত্মসমালোচনার পাঁচ প্রশ্ন\n'
        '১. আমার জীবনের কোন নিয়ামতটিকে আমি স্বাভাবিক ধরে নিয়েছি?\n'
        '২. কোন «বাঁধ» রক্ষণাবেক্ষণ ছাড়াই ফেলে রেখেছি—সালাত, কুরআন, পরিবারের হক?\n'
        '৩. সাফল্য পেলে আমার মুখে কী আসে—«আমার বুদ্ধি», নাকি «আমার রবের অনুগ্রহ»?\n'
        '৪. কার কাছে আমি ক্ষমা চাইতে দেরি করছি?\n'
        '৫. আজ কাকে একটি নিয়ামত ভাগ করে দিতে পারি?\n\n'
        'আজকের আমল\n'
        'তিনটি নিয়ামত লিখুন, সূরা আন-নামলের ১৯ নম্বর আয়াতের দোয়াটি অর্থসহ পড়ুন, আর একজনের জন্য কিছু দান বা সেবার নিয়ত করুন।\n\n'
        'শেষ কথা\n'
        'সাবার জনপদ ফিরে আসেনি। কিন্তু আপনার সামনে এখনো সময় আছে। আল্লাহ বলেছেন, তাঁর রহমত থেকে নিরাশ হয়ো না (সূরা আয-যুমার, ৩৯:৫৩)। হে আল্লাহ, আমাদের শোকরগুজার বান্দাদের অন্তর্ভুক্ত করুন, আমাদের নিয়ামতকে আপনার সন্তুষ্টির পথে ব্যবহারের তাওফিক দিন, আর আমাদের ভুলগুলো ক্ষমা করুন। আমিন। আল্লাহ হাফেজ।',
    previewEn:
        'Allah shares a line in the Quran that should stop us in our tracks: “Few of My servants are grateful.” Are you among those few?',
    bodyEn:
        'Assalamu Alaikum. In the final episode of this Qalbe Salim series, we turn the mirror toward our own hearts.\n\n'
        'Across six episodes we witnessed a thriving land that forgot gratitude, a hoopoe’s verified report, a queen’s wise council, a glass courtyard of surrender, and stones in Marib still speaking across centuries. On one side stands an ungrateful nation; on the other, grateful prophets and a humble queen.\n\n'
        'Surah Saba (34:13) reminds us gratitude is action, not only speech. Surah Ibrahim (14:7) pairs promise with warning: “If you are grateful, I will surely increase you.” And Prophet Sulaiman himself asked Allah for the very ability to be grateful (Surah An-Naml 27:19).\n\n'
        'Five questions for reflection: Which blessing have I taken for granted? Which dam—prayer, Quran, family duty—have I left unmaintained? When success arrives, do I credit myself or my Lord? Whom have I delayed asking forgiveness? With whom can I share a blessing today?\n\n'
        'Saba did not return—yet you still have time. Never despair of Allah’s mercy (Surah Az-Zumar 39:53). O Allah, count us among the grateful, help us use our blessings in Your obedience, and forgive our shortcomings. Ameen.',
    verses: [
      QsQuranVerse(
        arabic: 'وَقَلِيلٌ مِّنْ عِبَادِيَ الشَّكُورُ',
        transliterationBn: 'ওয়া কালিলুম মিন ইবাদিয়াশ শাকুর।',
        meaningBn: 'আমার বান্দাদের মধ্যে কৃতজ্ঞ অল্পই।',
        meaningEn: 'And few of My servants are grateful.',
        reference: 'সূরা সাবা ৩৪:১৩ (আয়াতের অংশ)',
        referenceEn: 'Surah Saba 34:13 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
        transliterationBn: 'লাইন শাকারতুম লাআযিদান্নাকুম।',
        meaningBn:
            'যদি তোমরা কৃতজ্ঞ হও, তবে আমি অবশ্যই তোমাদের আরও বাড়িয়ে দেব।',
        meaningEn: 'If you are grateful, I will surely increase you.',
        reference: 'সূরা ইবরাহিম ১৪:৭ (আয়াতের অংশ)',
        referenceEn: 'Surah Ibrahim 14:7 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَىٰ وَالِدَيَّ',
        transliterationBn:
            'রাব্বি আউযি‘নি আন আশকুরা নি‘মাতাকাল্লাতি আন‘আমতা আলাইয়া ওয়া আলা ওয়ালিদাইয়া।',
        meaningBn:
            'হে আমার রব, আমাকে সামর্থ্য দিন, যেন আমি আপনার সেই নিয়ামতের শোকর করতে পারি, যা আপনি আমাকে ও আমার পিতামাতাকে দিয়েছেন।',
        meaningEn:
            'My Lord, enable me to be grateful for Your favor which You have bestowed upon me and upon my parents.',
        reference: 'সূরা আন-নামল ২৭:১৯ (আয়াতের অংশ)',
        referenceEn: 'Surah An-Naml 27:19 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ',
        transliterationBn: 'লা তাক্বনাতূ মির রাহমাতিল্লাহ।',
        meaningBn: 'আল্লাহর রহমত থেকে নিরাশ হয়ো না।',
        meaningEn: 'Do not despair of the mercy of Allah.',
        reference: 'সূরা আয-যুমার ৩৯:৫৩ (আয়াতের অংশ)',
        referenceEn: 'Surah Az-Zumar 39:53 (excerpt)',
      ),
    ],
  ),
];

final List<QsDocumentarySeries> kQsDocumentaries = [
  QsDocumentarySeries(
    id: 'qs_doc_saba',
    titleKey: 'qs_doc_saba_title',
    subtitleKey: 'qs_doc_saba_subtitle',
    tagKey: 'qs_doc_saba_tag',
    gradientStartHex: 0xFF92400E,
    gradientEndHex: 0xFF047857,
    coverAssetPath: 'assets/images/doc_saba_ch1_gardens.jpg',
    chapters: _kSabaChapters,
  ),

  QsDocumentarySeries(
    id: 'qs_doc_water',
    titleKey: 'qs_doc_water_title',
    subtitleKey: 'qs_doc_water_subtitle',
    tagKey: 'qs_doc_water_tag',
    gradientStartHex: 0xFF0369A1,
    gradientEndHex: 0xFF059669,
    coverAssetPath: 'assets/images/doc_water_ch1_life.jpg',
    chapters: _kWaterChapters,
  ),

  const QsDocumentarySeries(
    id: 'qs_doc_civilization',
    titleKey: 'qs_doc_civ_title',
    subtitleKey: 'qs_doc_civ_subtitle',
    tagKey: 'qs_doc_civ_tag',
    gradientStartHex: 0xFF0A2A66,
    gradientEndHex: 0xFF0284C7,
    chapters: _civilizationChapters,
  ),
  QsDocumentarySeries(
    id: 'qs_doc_ramadan_science',
    coverAssetPath: 'assets/images/quran_science_cosmos.jpg',
    titleKey: 'ramadan_science_title',
    subtitleKey: 'ramadan_science_subtitle',
    tagKey: 'ramadan_science_tab',
    gradientStartHex: 0xFF0E7490,
    gradientEndHex: 0xFF059669,
    chapters: [
      QsDocumentaryChapter(
        id: kRamadanScienceChapters[0].id,
        number: kRamadanScienceChapters[0].number,
        titleKey: kRamadanScienceChapters[0].titleKey,
        previewBn: kRamadanScienceChapters[0].previewBn,
        bodyBn: kRamadanScienceChapters[0].bodyBn,
        previewEn: kRamadanScienceChapters[0].previewEn,
        bodyEn: kRamadanScienceChapters[0].bodyEn,
        readMinutes: kRamadanScienceChapters[0].readMinutes,
        verses: const [
          QsQuranVerse(
            arabic: 'وَأَن تَصُومُوا خَيْرٌ لَّكُمْ إِن كُنتُمْ تَعْلَمُونَ',
            transliterationBn: 'ওয়া আন তাসূমূ খাইরুল লাকুম ইন কুনতুম তা‘লামূন',
            meaningBn: 'আর যদি তোমরা রোজা রাখো, তবে তা তোমাদের জন্য অধিক কল্যাণকর—যদি তোমরা জানতে।',
            meaningEn: 'And to fast is best for you, if you only knew.',
            reference: 'সূরা আল-বাকারা ২:১৮৪',
            referenceEn: 'Surah Al-Baqarah 2:184',
          ),
        ],
      ),
      QsDocumentaryChapter(
        id: kRamadanScienceChapters[1].id,
        number: kRamadanScienceChapters[1].number,
        titleKey: kRamadanScienceChapters[1].titleKey,
        previewBn: kRamadanScienceChapters[1].previewBn,
        bodyBn: kRamadanScienceChapters[1].bodyBn,
        previewEn: kRamadanScienceChapters[1].previewEn,
        bodyEn: kRamadanScienceChapters[1].bodyEn,
        readMinutes: kRamadanScienceChapters[1].readMinutes,
        verses: const [
          QsQuranVerse(
            arabic: 'فَبِأَيِّ آلَاءِ رَبِّكُمَا تُكَذِّبَانِ',
            transliterationBn: 'ফাবিআইয়্যি আলা-ই রাব্বিকুমা তুকাযযিবান',
            meaningBn: 'অতএব, তোমরা তোমাদের প্রতিপালকের কোন কোন নেয়ামতকে অস্বীকার করবে?',
            meaningEn: 'So which of the favors of your Lord would you deny?',
            reference: 'সূরা আর-রহমান ৫৫:১৩',
            referenceEn: 'Surah Ar-Rahman 55:13',
          ),
        ],
      ),
      QsDocumentaryChapter(
        id: kRamadanScienceChapters[2].id,
        number: kRamadanScienceChapters[2].number,
        titleKey: kRamadanScienceChapters[2].titleKey,
        previewBn: kRamadanScienceChapters[2].previewBn,
        bodyBn: kRamadanScienceChapters[2].bodyBn,
        previewEn: kRamadanScienceChapters[2].previewEn,
        bodyEn: kRamadanScienceChapters[2].bodyEn,
        readMinutes: kRamadanScienceChapters[2].readMinutes,
        verses: const [
          QsQuranVerse(
            arabic: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
            transliterationBn: 'আলা বিযিকরিল্লাহি তাতমাইন্নুল কুলূব',
            meaningBn: 'জেনে রেখো, আল্লাহর স্মরণের মাধ্যমেই অন্তরসমূহ প্রশান্ত হয়।',
            meaningEn: 'Unquestionably, by the remembrance of Allah hearts are assured.',
            reference: 'সূরা আর-রাদ ১৩:২৮',
            referenceEn: 'Surah Ar-Ra’d 13:28',
          ),
        ],
      ),
      QsDocumentaryChapter(
        id: kRamadanScienceChapters[3].id,
        number: kRamadanScienceChapters[3].number,
        titleKey: kRamadanScienceChapters[3].titleKey,
        previewBn: kRamadanScienceChapters[3].previewBn,
        bodyBn: kRamadanScienceChapters[3].bodyBn,
        previewEn: kRamadanScienceChapters[3].previewEn,
        bodyEn: kRamadanScienceChapters[3].bodyEn,
        readMinutes: kRamadanScienceChapters[3].readMinutes,
      ),
    ],
  ),
];
