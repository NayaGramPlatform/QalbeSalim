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
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_water_ch1_life.jpg',
    previewBn:
        'আজকের Qalbe Salim-এর গবেষণায় আমরা আলোচনা করব—পানি আসলে কেবল তৃষ্ণা মেটানোর সাধারণ কোনো উপাদান নয়, বরং কীভাবে এটি জীবন, ভূগোল, ইতিহাস ও নৈতিক দায়িত্বের সাথে জড়িয়ে আছে। আপনি যদি এখন Qalbe Salim অ্যাপের ভেতরে বসে এই পর্বটি পড়ছেন, তবে আজকের Qalbe Salim-এর গবেষণায় জানতে পারবেন—নদী ও মরুভূমির ছায়ায় সভ্যতা কীভাবে গড়ে ওঠে, আর আজকের জল-সংকট আমাদের কোন সতর্কবার্তা দিচ্ছে।',
    bodyBn:
        'কখনো কি ভেবেছেন, যে এক গ্লাস স্বচ্ছ পানি আপনি মুহূর্তেই পান করে ফেলেন, তা আকাশ, পাহাড়, মাটি ও শতাব্দীর চক্র পেরিয়ে ঠিক কীভাবে আপনার হাতে এসে পৌঁছায়? আমরা প্রায়ই পানির উপস্থিতিকে স্বাভাবিক ধরে নিই, কিন্তু যখন খরা নামে বা নদীর বুক শুকিয়ে যায়, তখনই বোঝা যায়—পানি আসলে কোনো ভোগ্যপণ্য নয়, এটি এক আমানত।\n'
        '\n'
        'কুরআনের সূরা আল-আম্বিয়া-এর ৩০ নম্বর আয়াতে আল্লাহ তাআলা জানিয়েছেন যে, তিনি পানি থেকে প্রতিটি জীবন্ত জিনিস সৃষ্টি করেছেন। আর সূরা আল-ফুরকান-এর ৫৪ নম্বর আয়াতে মানুষ ও বংশধারার সৃষ্টিতে পানির শৃঙ্খলা ও কুদরতের কথা স্মরণ করিয়ে দেওয়া হয়েছে। এই আয়াতগুলো কেবল প্রাকৃতিক বিবরণ নয়; বরং জীবনের উৎস নিয়ে বিনয়ী হওয়ার আহ্বান।\n'
        '\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে পানির অপচয় রোধ, কূপ বা জলাধারের অধিকার এবং পিপাসার্ত প্রাণীর প্রতি দয়ার কথা স্পষ্টভাবে এসেছে। তবে পানির ইতিহাস বা প্রাচীন সভ্যতার পতন নিয়ে আলোচনা করার সময় সতর্ক থাকা জরুরি; যেমন কোনো একটি প্রাচীন সেচব্যবস্থার ধ্বংস বা নদীপথ পরিবর্তনের একক কারণ নিয়ে প্রত্নতাত্ত্বিক ও ঐতিহাসিকদের মধ্যে ভিন্নমত রয়েছে। কিছু গবেষক দাবি করেন, দীর্ঘমেয়াদি খরা ও জলবায়ু পরিবর্তনই মূল আঘাত হেনেছিল; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, অতিরিক্ত ভূগর্ভস্থ উত্তোলন, লবণাক্ততা, যুদ্ধ ও দুর্বল ব্যবস্থাপনা একসাথে কাজ করেছে।\n'
        '\n'
        'আজকের Qalbe Salim-এর এই প্রথম ধাপে আমরা দেখব, কেন পানির শৃঙ্খলা বোঝা মানেই প্রকৃতির সীমানা ও নিজেদের জবাবদিহিকে চিনে নেওয়া।\n'
        '\n'
        'ওহীর দৃষ্টিতে পানির নিদর্শন\n'
        'কুরআনের সূরা আল-ওয়াকিয়াহ-এর ৬৮ থেকে ৭০ নম্বর আয়াতে আল্লাহ তাআলা প্রশ্ন তুলেছেন—তোমরা যে পানি পান করো, তা কি তোমরা মেঘ থেকে নামিয়ে আনো, নাকি তিনিই তা বর্ষণ করেন? একইভাবে সূরা আল-মুলক-এর ৩০ নম্বর আয়াতে বলা হয়েছে, যদি তোমাদের পানি ভূগর্ভের গভীরে চলে যায়, তবে কে তোমাদের জন্য বহমান ঝরনাধারা এনে দেবে? সূরা হুদ-এর ৭ নম্বর আয়াতে আরশের ওপর পানির অবস্থানের কথা এবং সূরা আন-নাহল-এর ১০ নম্বর আয়াতে আকাশ থেকে নেমে আসা পানির বহুমুখী উপকারের কথা স্মরণ করিয়ে দেওয়া হয়েছে। এই আয়াতগুলো মানুষকে মনে করিয়ে দেয় যে, পানির প্রবাহ কোনো স্বয়ংক্রিয় অধিকার নয়; এটি স্রষ্টার দান ও অনুগ্রহ।\n'
        '\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে পানির সংরক্ষণ ও ন্যায্য বণ্টনের শিক্ষা অত্যন্ত স্পষ্ট। প্রবহমান নদীর তীরে অজু করলেও অপচয় না করার নির্দেশ, পিপাসার্ত কুকুরকে পানি পান করানোর মাধ্যমে ক্ষমার সুসংবাদ এবং উদ্বৃত্ত পানি অন্যকে দিতে বাধা না দেওয়ার সতর্কতা—এসবই ইসলামি নৈতিকতায় পানিকে সামাজিক আমানত হিসেবে প্রতিষ্ঠিত করেছে। তবে পানির ফজিলত নিয়ে সমাজে প্রচলিত সব বর্ণনা সমান মানের নয়; যেমন নির্দিষ্ট কোনো কূপ বা ঝরনার অলৌকিক উৎপত্তি নিয়ে অনেক লোককাহিনি বা দুর্বল রেওয়ায়েত প্রচলিত রয়েছে, যেগুলোর সনদ ও ঐতিহাসিক ভিত্তি নিয়ে মুহাদ্দিসদের মধ্যে সতর্কতা রয়েছে।\n'
        '\n'
        'তাফসিরের ঐতিহ্যে দেখা যায়, মুফাসসিররা পানির মাধ্যমে একদিকে যেমন দুনিয়ার জীবন ও কৃষির বাস্তবতা বুঝিয়েছেন, অন্যদিকে কিয়ামতের আগে ওহী বা স্মরণের মাধ্যমে অন্তরকে সজীব করার রূপকও তুলে ধরেছেন। তবে গায়েবি বা অদৃশ্য বিষয়ের ব্যাখ্যায় কুরআন ও সহিহ হাদিসের সীমা ছাড়িয়ে যাওয়া দায়িত্বশীল নয়।',
    previewEn:
        'In this Qalbe Salim research series, we explore how water is far more than something to quench thirst—it shapes life, geography, history, and moral responsibility. Read on to see how civilizations rose along rivers and oases, and what today’s water crisis warns us about.',
    bodyEn:
        'We rarely pause to trace how a single glass of clear water passes through sky, mountain, soil, and centuries before reaching our hands. Only during drought or when a riverbed dries up do we realize that water is not merely a commodity—it is a sacred trust.\n'
        '\n'
        'In Surah Al-Anbiya (21:30), Allah reminds humanity that He made every living thing from water, while Surah Al-Furqan (25:54) reflects on the order and wisdom of creation from water. Authentic hadiths in Sahih al-Bukhari and Sahih Muslim emphasize preventing waste, honoring water rights, and showing mercy to thirsty creatures. Historically, scholars note that ancient irrigation collapses were rarely caused by a single factor; drought, salinity, over-extraction, conflict, and weak governance often worked together.\n'
        '\n'
        'In the next chapter, we examine the discipline and ethics of water through Quranic verses, authentic hadiths, and classical tafsir.\n'
        '\n'
        'Water in Revelation\n'
        'Surah Al-Waqi’ah (56:68–70) asks whether humans send rain from the clouds or whether Allah does—reminding us He could make it bitter if He willed. Surah Al-Mulk (67:30) asks who could restore flowing water if it sank deep underground. Surah Hud (11:7) and Surah An-Nahl (16:10) deepen this reflection on divine grace.\n'
        '\n'
        'Authentic prophetic teachings warn against wasting water even beside a flowing river, praise mercy shown to thirsty animals, and forbid withholding surplus water from others. At the same time, scholars advise verifying popular folklore about specific wells or springs against authentic chains of transmission, and keeping reflections on unseen matters strictly within the Quran and Sahih Sunnah.\n'
        '\n'
        'Next, we examine the water cycle, geography, and archaeological debates surrounding ancient irrigation systems.',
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
    id: 'qs_water_ch2',
    number: 2,
    titleKey: 'qs_doc_water_ch2_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_water_ch3_cycle.jpg',
    previewBn:
        'কুরআনের সূরা আয-যুমার-এর ২১ নম্বর আয়াতে আল্লাহ তাআলা জানিয়েছেন যে, তিনি আকাশ থেকে পানি বর্ষণ করেন, তারপর তা জমিনের ঝরনাধারায় প্রবাহিত করেন, আর তার মাধ্যমে নানা রঙের ফসল উৎপন্ন করেন। সূরা আল-হিজর-এর ২২ নম্বর আয়াতে বায়ু ও বর্ষণের ব্যবস্থার কথা এসেছে। এই আয়াতগুলোকে আধুনিক হাইড্রোলজির কোনো পাঠ্যবইয়ের সমতুল্য হিসেবে না দেখে বরং সৃষ্টির ধারাবাহিকতা ও সূক্ষ্ম ভারসাম্যের নিদর্শন হিসেবে বোঝাই অধিকতর দায়িত্বশীল।',
    bodyBn:
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে ভূমি, জলাধার ও কৃষিকাজের অধিকারের ক্ষেত্রে ন্যায়বিচার ও ক্ষতির প্রতিরোধের নীতি এসেছে। ইতিহাসের দিকে তাকালে মেসোপটেমিয়া, নীলনদ, সিন্ধু ও প্রাচীন আরবের খাল-ব্যবস্থা দেখায় যে, পানি নিয়ন্ত্রণের দক্ষতা ছাড়া নগর সভ্যতা টিকে থাকতে পারেনি। তবে প্রাচীন সেচব্যবস্থার পতন ও মরুভূমিকরণের কারণ নিয়ে গবেষকদের মধ্যে বিতর্ক আছে। কিছু গবেষক দাবি করেন, মাটির লবণাক্ততা বৃদ্ধি ও খালের পলি জমে যাওয়াই কৃষিধ্বংসের প্রধান কারণ; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, দীর্ঘমেয়াদি আঞ্চলিক জলবায়ু পরিবর্তন, যুদ্ধ, প্রশাসনিক ভাঙন এবং ভূমি ব্যবহারের অনিয়ম মিলেই চূড়ান্ত সংকট তৈরি করেছিল।\n'
        '\n'
        'প্রত্নতাত্ত্বিক অনুসন্ধানে আরেকটি বড় সীমাবদ্ধতা হলো সংরক্ষণের অসমতা: প্রাচীন বাঁধ বা কূপের ধ্বংসাবশেষ টিকে থাকলেও, সেগুলোর দৈনন্দিন বণ্টন-আইন বা সামাজিক বিরোধের সব নথি আজ আর পাওয়া যায় না। তাই একটি শুকনো খালের রেখা দেখে পুরো সভ্যতার ইতিহাস চূড়ান্ত করা যায় না।\n'
        '\n'
        'জল-সংকট ও নৈতিক বাস্তবতা\n'
        'কুরআনের সূরা আর-রূম-এর ৪১ নম্বর আয়াতে আল্লাহ তাআলা স্পষ্ট করে দিয়েছেন যে, মানুষের নিজেদের কৃতকর্মের কারণে স্থলে ও জলে বিপর্যয় ছড়িয়ে পড়ে, যাতে তিনি তাদের কিছু কাজের স্বাদ আস্বাদন করাতে পারেন—সম্ভবত তারা ফিরে আসবে। সূরা আল-বাকারা-এর ৬০ নম্বর আয়াতে পানির বণ্টনে সীমালঙ্ঘন না করার ইঙ্গিতও আমাদের মনে করিয়ে দেয় যে, প্রাকৃতিক সম্পদ ভোগের সাথে সংযম ও ন্যায়বিচার অঙ্গাঙ্গীভাবে জড়িত।\n'
        '\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে জলাধার দূষিত করা, অন্যের ক্ষতি করা এবং জনস্বার্থের বিরুদ্ধে কাজ করার বিরুদ্ধে কঠোর নীতিগত অবস্থান রয়েছে। তবে আধুনিক জল-সংকটের সমাধান ও দায়বদ্ধতা নিয়ে নীতি-বিশ্লেষক ও গবেষকদের মধ্যে ভিন্নমত আছে। কিছু গবেষক দাবি করেন, বাজারভিত্তিক মূল্য নির্ধারণ ও উন্নত প্রযুক্তির ব্যবহারই পানির অপচয় কমানোর সবচেয়ে কার্যকর পথ; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, কেবল প্রযুক্তি বা বাণিজ্যিক সমাধান যথেষ্ট নয়, বরং স্থানীয় জনগোষ্ঠীর অংশগ্রহণ, দূষণ নিয়ন্ত্রণ আইন, ন্যায্য বণ্টন এবং দীর্ঘমেয়াদি পরিবেশগত সংরক্ষণ ছাড়া সংকট গভীরতর হতে পারে।\n'
        '\n'
        'নদী অববাহিকার বাস্তবতায় আরেকটি জটিল দিক হলো উজান ও ভাটির ভারসাম্যহীনতা। যখন কোনো নদীর প্রবাহে অতিরিক্ত হস্তক্ষেপ হয় বা শিল্পবর্জ্য মিশে যায়, তখন তার প্রভাব কেবল দূরের মানচিত্রে নয়—স্থানীয় কৃষক, জেলে ও সাধারণ মানুষের জীবিকা ও স্বাস্থ্যে সরাসরি পড়ে।',
    previewEn:
        'Surah Az-Zumar (39:21) describes rain flowing into underground springs and producing crops of varied colors, while Surah Al-Hijr (15:22) speaks of fertilizing winds and rain beyond human hoarding. Scholars wisely read these verses as signs of cosmic order and balance rather than modern hydrology textbooks.',
    bodyEn:
        'From Mesopotamia and the Nile to the Indus and ancient Arabian channels, urban civilizations depended on water stewardship. Yet historians debate why ancient irrigation networks failed—balancing salinity and siltation against regional climate shifts, conflict, and administrative decay. Incomplete archaeological records remind us to stay humble before history.\n'
        '\n'
        'Next, we turn to the modern water crisis, pollution, and the ethics of shared groundwater.\n'
        '\n'
        'The Water Crisis & Moral Duty\n'
        'Surah Ar-Rum (30:41) warns that corruption spreads across land and sea because of human hands, inviting reflection and return. Surah Al-Baqarah (2:60) reminds communities to partake from divine provision without spreading abuse on the earth.\n'
        '\n'
        'Prophetic ethics forbid polluting shared water or harming public well-being. Today, policy thinkers debate whether pricing and technology alone can solve scarcity; mainstream consensus stresses combining innovation with community participation, pollution laws, fair distribution across upstream and downstream basins, and long-term ecological protection.\n'
        '\n'
        'Next, we reflect on sociology, ritual purity, and the symbolic ethics of water.',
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
    id: 'qs_water_ch3',
    number: 3,
    titleKey: 'qs_doc_water_ch3_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_water_ch6_mercy.jpg',
    previewBn:
        'কুরআনের সূরা আল-মায়িদাহ-এর ৬ নম্বর আয়াতে পবিত্রতা ও অজুর বিধানের কথা এসেছে, আর সূরা আল-ফুরকান-এর ৪৮ নম্বর আয়াতে আল্লাহ তাআলা আকাশ থেকে বিশুদ্ধ পানি বর্ষণের কথা উল্লেখ করেছেন—যাতে তিনি মৃত জমিনকে সজীব করতে পারেন এবং তাঁর সৃষ্ট বহু জীবজন্তু ও মানুষকে তা পান করাতে পারেন। এই আয়াতগুলো আমাদের মনে করিয়ে দেয় যে, পবিত্রতার অনুশীলন কেবল বাহ্যিক পরিচ্ছন্নতার মধ্যে সীমাবদ্ধ নয়; তা মানুষের দায়িত্ববোধ ও কৃতজ্ঞতার সাথে যুক্ত।',
    bodyBn:
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে পবিত্রতা, আমানতদারিতা ও প্রতিবেশীর অধিকারের কথা স্পষ্টভাবে এসেছে। তবে ইতিহাস ও সমাজবিজ্ঞানে পবিত্র জলাধার বা ধর্মীয় প্রতীকী ব্যবহারের প্রভাব নিয়ে গবেষকদের মধ্যে ভিন্নমত রয়েছে। কিছু গবেষক দাবি করেন, পবিত্রতার ধারণা সমাজে পরিচ্ছন্নতা ও সামষ্টিক সংযম গড়ে তুলতে শক্তিশালী ভূমিকা রাখে; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, কেবল প্রতীকী বা আনুষ্ঠানিক পবিত্রতা অনেক সময় দূষণ রোধ, স্যানিটেশন বা ন্যায্য বণ্টনের নিশ্চয়তা দেয় না, যদি না তার সাথে কার্যকর প্রাতিষ্ঠানিক নীতি ও নাগরিক সচেতনতা যুক্ত থাকে।\n'
        '\n'
        'সমসাময়িক সমাজে আরেকটি বাস্তবতা হলো অসমতা: একদিকে নিরাপদ পানির সংকটে থাকা জনগোষ্ঠী দৈনন্দিন স্বাস্থ্যঝুঁকিতে পড়ে, অন্যদিকে বিলাসিতা ও অসচেতনতায় বিপুল পরিমাণ পানি নষ্ট হয়। যখন সমাজের নৈতিক ভারসাম্য নষ্ট হয়, তখন পবিত্রতার সবচেয়ে সহজ উপাদানটিও বঞ্চনার চিহ্নে পরিণত হয়।\n'
        '\n'
        'সমাপ্তি ও ক্বালবে সালীমের শিক্ষা\n'
        'কুরআনের সূরা আশ-শুআরা-এর ৮৮ ও ৮৯ নম্বর আয়াতে আল্লাহ তাআলা সেই দিনের কথা স্মরণ করিয়ে দিয়েছেন, যেদিন ধন-সম্পদ বা সন্তান-সন্ততি কোনো কাজে আসবে না—কাজে আসবে কেবল «ক্বালবে সালিম», অর্থাৎ সুস্থ ও প্রশান্ত অন্তর। আর সূরা আয-যুমার-এর ৫৩ নম্বর আয়াতে হতাশার বদলে আশার দরজা খুলে দিয়ে বলা হয়েছে, আল্লাহর রহমত থেকে নিরাশ হয়ো না; তিনি সব গুনাহ ক্ষমা করতে পারেন।\n'
        '\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হাদিসগুলোতে তাওবা, ইস্তিগফার ও আমলের ধারাবাহিকতার যে শিক্ষা এসেছে, তা কোনো নিখুঁত মানুষের দাবি নয়—বরং ভুল স্বীকার করে রবের দিকে ফিরে আসার মানবিক পথ। গায়েবি বিষয় বা আখিরাতের দৃশ্য নিয়ে কল্পনানির্ভর বর্ণনা থেকে আমাদের অবশ্যই দূরে থাকতে হবে; কেবল কুরআন ও সহিহ হাদিসের সীমার ভেতরেই থাকতে হবে। একইভাবে, পরিবেশগত ও নৈতিক সংকট মোকাবিলার ধরন নিয়ে চিন্তাবিদদের মধ্যে ভিন্নমত রয়েছে: কিছু গবেষক দাবি করেন, ব্যক্তিগত আত্মশুদ্ধি ও সংযমই মূল ভিত্তি; আবার এই বিষয়ে ভিন্নমত রয়েছে—মূলধারার একাডেমিক মতামত অনুযায়ী, ন্যায্য শাসন, প্রাতিষ্ঠানিক সংস্কার ও সমষ্টিগত জবাবদিহি ছাড়া কেবল একক অনুশোচনা দীর্ঘস্থায়ী সমাধান দিতে পারে না।\n'
        '\n'
        'সবশেষে আমাদের বিনয়ের সাথে স্বীকার করতেই হবে—আমাদের গবেষণা অসম্পূর্ণ, আমাদের জানা সীমিত, আর ইতিহাসের প্রতিটি অধ্যায়েই মানুষ ভুল করেছে। তাই Qalbe Salim-এর এই প্রয়াস কোনো চূড়ান্ত রায় নয়; বরং সত্য, বিনয় ও আমানতের পথে হাঁটার এক দায়িত্বশীল চেষ্টা।\n'
        '\n'
        'হে আল্লাহ, আমাদের অপচয়, অবহেলা ও ভুলত্রুটি ক্ষমা করুন, আমাদের জ্ঞানকে অহংকারমুক্ত ও কল্যাণকর করুন, এবং আমাদের অন্তরকে ক্বালবে সালিম হিসেবে কবুল করুন। আমিন।',
    previewEn:
        'Surah Al-Ma’idah (5:6) establishes ritual purification (wudu), and Surah Al-Furqan (25:48–49) honors pure rainwater that revives barren land for people and livestock alike. Purity is never merely external; it connects directly to responsibility and gratitude.',
    bodyEn:
        'Sociologists note that sacred concepts of purity can inspire restraint, yet symbolism alone cannot stop pollution or inequality without civic responsibility and fair public infrastructure. When communities waste water in excess while others face health risks from unsafe supply, the simplest emblem of purity becomes a mirror of imbalance.\n'
        '\n'
        'In the final chapter, we turn inward toward self-reflection, Qalbe Salim, and hope in Allah’s mercy.\n'
        '\n'
        'Closing Reflection & Prayer\n'
        'Surah Ash-Shu’ara (26:88–89) reminds us of the Day when neither wealth nor children will benefit anyone—only coming to Allah with a sound heart (Qalbe Salim). Surah Az-Zumar (39:53) opens the door of mercy and forbids despair.\n'
        '\n'
        'Personal repentance and institutional accountability belong together. Acknowledging the limits of our knowledge with humility, we pray: O Allah, forgive our waste and neglect, make our knowledge free from arrogance and beneficial to others, and grant us a sound heart. Ameen.',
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
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_saba_ch1_gardens.jpg',
    previewBn:
        'আচ্ছা, কখনো কি ভেবে দেখেছেন, আল্লাহ যে নিয়ামতটি আজ আপনাকে সবচেয়ে বেশি দিয়েছেন, অকৃতজ্ঞ হলে সেটিই একদিন আপনার পরীক্ষা হয়ে উঠতে পারে?\n'
        '\n'
        'কল্পনা করুন, আরবের দক্ষিণ প্রান্ত। রুক্ষ পাহাড়, তপ্ত বালু। আর তার মাঝখানে যত দূর চোখ যায় সবুজ আর সবুজ। ডানে বাগান, বামে বাগান। মরুভূমির বুকে এমন দৃশ্য কীভাবে সম্ভব? আর সম্ভবই যদি হলো, তবে সেই সবুজ হারিয়ে গেল কেন?',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা খুলব ইতিহাসের এমন এক পাতা, যেখানে কুরআনের বর্ণনার পাশে কথা বলে প্রাচীন শিলালিপি, প্রত্নতত্ত্ব আর পানি-প্রকৌশল। আজকের গল্প সাবা জাতির।\n'
        '\n'
        'কে ছিল এই সাবা\n'
        'বন্ধুরা, সাবা ছিল প্রাচীন ইয়েমেনের এক শক্তিশালী সভ্যতা। এর প্রাণকেন্দ্র ছিল মারিব। সুগন্ধি দ্রব্যের বাণিজ্যপথ এই অঞ্চলকে সমৃদ্ধ করেছিল। এটি কেবল লোককথা নয়। সাবায়ীরা পাথরে লিখে রেখে গেছে তাদের রাজা, মন্দির আর নির্মাণকাজের কথা। খ্রিস্টপূর্ব অষ্টম শতাব্দীর আসিরীয় নথিতেও সাবার শাসকদের নাম পাওয়া যায়।\n'
        '\n'
        'মরুভূমিতে বাগান হলো কীভাবে\n'
        'এখানেই লুকিয়ে আছে বিস্ময়। বছরের নির্দিষ্ট সময়ে পাহাড়ে বৃষ্টি হতো, আর প্রবল ঢল নেমে আসত ওয়াদি আযানা ধরে। সাবার মানুষ সেই পানিকে বয়ে যেতে দেয়নি। তারা গড়ে তুলল মারিবের বিখ্যাত বাঁধ। বাঁধটি পানির স্তর উঁচু করত, তারপর কপাট আর নালার ভেতর দিয়ে সেই পানি পৌঁছে যেত খেতে খেতে। ভাবুন তো, আধুনিক যন্ত্রপাতি ছাড়াই পানিকে এভাবে পথ দেখানো!\n'
        '\n'
        'কুরআন সেই সমৃদ্ধির কথা বলছে: «তোমাদের রবের দেওয়া রিজিক খাও এবং তাঁর শোকর করো। উত্তম নগরী, আর ক্ষমাশীল রব।» (সূরা সাবা, ৩৪:১৫, ভাবানুবাদ, অংশবিশেষ)। লক্ষ্য করুন, আল্লাহ তাদের কাছে কী চাইলেন? কেবল শোকর।\n'
        '\n'
        'যখন মানুষ মুখ ফিরিয়ে নিল\n'
        'কিন্তু বন্ধুরা, প্রাচুর্যের একটি নীরব বিপদ আছে। মানুষ ধীরে ধীরে ভাবতে শুরু করে, এসব তো আমারই। আমার বুদ্ধি, আমার বাঁধ, আমার বাগান। কুরআন বলছে, তারা মুখ ফিরিয়ে নিল। তখন এলো «সাইলুল আরিম», বাঁধভাঙা প্লাবন। আর সেই দুই বাগানের জায়গায় রইল তেতো ফল, ঝাউ গাছ আর সামান্য কিছু কুল (৩৪:১৬)।\n'
        '\n'
        'তাদের জনপদগুলোর মাঝে ভ্রমণ ছিল সহজ ও নিরাপদ। কিন্তু তারা বলল, হে আমাদের রব, আমাদের সফরের দূরত্ব বাড়িয়ে দিন। তারা নিজেদের ওপরই জুলুম করল, আর একসময় ছিন্নভিন্ন হয়ে ছড়িয়ে পড়ল (৩৪:১৮–১৯)।\n'
        '\n'
        'প্রত্নতত্ত্ব কী বলে\n'
        'শিলালিপি থেকে জানা যায়, মারিবের বাঁধ একাধিকবার ভেঙেছে, আবার মেরামতও হয়েছে। ষষ্ঠ শতাব্দীতে বড় মেরামতের বিবরণ পাওয়া যায়। শেষ পর্যন্ত বাঁধটি পরিত্যক্ত হয়। তবে সততার সঙ্গে বলতে হবে, কুরআনে বর্ণিত প্লাবনটি ঠিক কোন বছরের ভাঙন, তা নিয়ে গবেষকদের মধ্যে ভিন্নমত রয়েছে। আমরা নিশ্চিত না হয়ে কোনো তারিখ বসিয়ে দেব না।\n'
        '\n'
        'আপনার বাঁধটি কোথায়\n'
        'বন্ধু, গল্পটি কেবল ইয়েমেনের নয়। আপনারও বাগান আছে। সুস্থ শরীর, মায়ের দোয়া, ঘরের শান্তি, দুই বেলার খাবার। আর আপনারও একটি বাঁধ আছে, যা এই নিয়ামতগুলো ধরে রাখে। সেটি হলো শোকর, আল্লাহর আনুগত্য আর বিনয়। বাঁধে ফাটল একদিনে বড় হয় না। এক ওয়াক্ত অবহেলা, একটু অহংকার, একটু অকৃতজ্ঞতা। তাই আজ রাতেই একবার থামুন, তিনটি নিয়ামতের নাম নিন, আর বলুন—আলহামদুলিল্লাহ।\n'
        '\n'
        'একটি ছোট পাখি, একটি বড় খবর\n'
        'দরবারে একটি শূন্য আসন\n'
        'কুরআন জানায়, সুলাইমান আলাইহিস সালাম পাখিদের খোঁজ নিলেন। বললেন, হুদহুদকে দেখছি না কেন? সে কি অনুপস্থিত? (সূরা আন-নামল, ২৭:২০)। লক্ষ্য করুন, একজন নবী ও শাসকের দৃষ্টি কত সূক্ষ্ম। বিশাল সৈন্যদলের ভেতরেও তিনি একটি ক্ষুদ্র প্রাণীর অনুপস্থিতি টের পান। তবে তিনি তাড়াহুড়ো করে শাস্তি ঘোষণা করেননি। বললেন, হয় সে সুস্পষ্ট কারণ দেখাবে, নইলে কঠিন শাস্তি পাবে (২৭:২১)। ন্যায়বিচারের শুরু হয় শোনা দিয়ে।\n'
        '\n'
        'হুদহুদ যা বলল\n'
        'খানিক পরেই হুদহুদ এসে বলল, আমি এমন কিছু জেনে এসেছি, যা আপনি জানেন না। আমি সাবা থেকে এনেছি নিশ্চিত সংবাদ (২৭:২২)। সে দেখেছে, এক নারী তাদের শাসন করছেন। তাঁকে সবকিছু দেওয়া হয়েছে, আছে এক বিশাল সিংহাসন। কিন্তু সেই জাতি আল্লাহকে ছেড়ে সূর্যকে সিজদা করছে (২৭:২৩–২৪)। পাখিটির কণ্ঠে ছিল বিস্ময়ের চেয়ে বেশি কিছু, ছিল বেদনা। যে তাওহিদ সে জানে, তা থেকে একটি পুরো জাতি বঞ্চিত।\n'
        '\n'
        'যাচাই, তারপর পদক্ষেপ\n'
        'সুলাইমান আলাইহিস সালাম এক কথায় বিশ্বাসও করলেন না, উড়িয়েও দিলেন না। বললেন, আমরা দেখব, তুমি সত্য বলছ, নাকি মিথ্যাবাদীদের একজন (২৭:২৭)। আজকের দিনে প্রতিটি খবর আমাদের হাতে হাতে ঘোরে। এই আয়াত আমাদের শেখায়, খবর যত চমকপ্রদই হোক, আগে যাচাই। (সূরা আল-হুজুরাত ৪৯:৬-এর শিক্ষাও এটিই।)\n'
        '\n'
        'তারপর তিনি একটি চিঠি দিলেন। হুদহুদকে বললেন, এটি নিয়ে যাও, তাদের কাছে ফেলে দাও, তারপর একটু সরে গিয়ে দেখো তারা কী উত্তর দেয় (২৭:২৮)।\n'
        '\n'
        'সেই চিঠির প্রথম লাইন\n'
        'সাবার রাণী চিঠি পেয়ে দরবারে বললেন, আমার কাছে একটি সম্মানিত চিঠি এসেছে: «এটি সুলাইমানের পক্ষ থেকে, আর এটি শুরু হয়েছে পরম করুণাময়, অসীম দয়ালু আল্লাহর নামে» (সূরা আন-নামল, ২৭:৩০)। একজন প্রবল ক্ষমতাধর শাসকের চিঠি, অথচ শুরুতে হুমকি নেই, আছে আল্লাহর রহমতের নাম। কুরআনে সূরা তাওবা ছাড়া প্রতিটি সূরার শুরুতেই «বিসমিল্লাহ» আছে। আর সূরা আন-নামলে এটি আরেকবার এসেছে এই চিঠির মধ্যে।\n'
        '\n'
        'আপনার জন্য প্রশ্ন: আপনি আজ কত কাজ শুরু করেছেন «বিসমিল্লাহ» বলে? একটি ছোট শব্দ, কিন্তু এটি মনে করিয়ে দেয়, এই কাজের চাবি আমার হাতে নয়।',
    previewEn:
        'Have you ever wondered whether the very blessing Allah gives you most generously today could become your test if gratitude fades?\n'
        '\n'
        'Picture the southern edge of Arabia—harsh mountains, burning sand—and right in its heart, green stretching as far as the eye can see. Two lush gardens, on the right and on the left. How did such abundance bloom in a desert, and why did it vanish?',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we open a page of history where Quranic narrative meets stone inscriptions, archaeology, and water engineering: the story of Saba.\n'
        '\n'
        'Saba was a powerful ancient civilization in Yemen centered around Marib and enriched by the incense trade routes. Far from myth, Sabaean stone inscriptions record kings, temples, and construction works, and 8th-century BCE Assyrian records name Sabaean rulers.\n'
        '\n'
        'How did gardens thrive in the desert? Seasonal rains rushed down Wadi Adhanah, and the people of Saba built the famed Dam of Marib to raise the floodwater and guide it through sluices and canals across terraced fields—without modern machinery. The Quran describes this blessing warmly and asks for one thing in return: gratitude (Surah Saba 34:15).\n'
        '\n'
        'Yet abundance carries a quiet danger. Hearts begin whispering: this is all mine—my intellect, my dam, my gardens. When they turned away, Sailul Arim—the flood of the dam—arrived, replacing their lush gardens with bitter fruit, tamarisk, and sparse lote trees (34:16). Even their safe, effortless travel gave way to dispersion (34:18–19).\n'
        '\n'
        'Inscriptions show the Dam of Marib broke and was repaired multiple times—including major 6th-century restorations—before being abandoned. Honest scholarship admits we cannot pin the Quranic flood to one exact year. Yet your own life also holds gardens—health, a mother’s prayer, peace at home—protected by a dam called gratitude, obedience, and humility. Pause tonight, name three blessings, and say Alhamdulillah.\n'
        '\n'
        'A Small Bird, A Great Message\n'
        'Surah An-Naml (27:20–21) tells us Sulaiman inspected the birds and noticed the hoopoe was missing. Even within a vast army, his leadership missed nothing—yet he did not rush to punish before hearing a clear reason. Justice begins with listening.\n'
        '\n'
        'The hoopoe soon returned with certain news from Saba: a woman ruling a prosperous kingdom with a magnificent throne, yet a nation prostrating to the sun instead of Allah (27:22–24). Rather than reacting impulsively, Sulaiman answered: we shall see whether you spoke the truth or lied (27:27)—a timeless lesson in verifying news before acting, echoed in Surah Al-Hujurat (49:6).\n'
        '\n'
        'He sent a letter with the hoopoe, and when the Queen read it before her council, its opening carried mercy rather than mere intimidation: “Indeed, it is from Solomon, and it begins: In the name of Allah, the Most Gracious, the Most Merciful” (27:30). How many tasks did you begin today with “Bismillah”—reminding yourself the key is in Allah’s hands?',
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
    id: 'qs_saba_ch2',
    number: 2,
    titleKey: 'qs_doc_saba_ch2_title',
    readMinutes: 7,
    coverAssetPath: 'assets/images/doc_saba_ch4_palace.jpg',
    previewBn:
        'পরামর্শ সভা\n'
        'চিঠি পড়ে রাণী একাই সিদ্ধান্ত নিলেন না। তিনি বললেন, হে আমার পারিষদবর্গ, আমার বিষয়ে তোমরা পরামর্শ দাও। তোমাদের উপস্থিতি ছাড়া আমি কোনো সিদ্ধান্ত নিই না (সূরা আন-নামল, ২৭:৩২)। এখানে আমরা একটি পরামর্শভিত্তিক নেতৃত্বের চিত্র দেখি। কুরআনের অন্যত্রও মুমিনদের গুণ হিসেবে বলা হয়েছে, তাদের কাজ হয় পরস্পর পরামর্শে (সূরা আশ-শূরা, ৪২:৩৮)। পারিষদরা বলল, আমরা শক্তিশালী, যুদ্ধে দক্ষ। তবে সিদ্ধান্ত আপনার, ভেবে দেখুন কী আদেশ করবেন (২৭:৩৩)।',
    bodyBn:
        'রাণীর দূরদর্শিতা\n'
        'রাণী বললেন, রাজারা যখন কোনো জনপদে প্রবেশ করে, তখন তা বিপর্যস্ত করে দেয় এবং সম্মানিত অধিবাসীদের অপদস্থ করে (২৭:৩৪)। তিনি যুদ্ধের পরিণতি দেখতে পেলেন। জয়ী হলেও ক্ষতি হয় সাধারণ মানুষের। তাই তিনি বললেন, আমি তাঁর কাছে উপহার পাঠাব, তারপর দেখব দূতেরা কী নিয়ে ফিরে আসে (২৭:৩৫)। কুরআন তাঁর সিদ্ধান্তের সমালোচনা করেনি। বরং তাঁর বিচক্ষণতা বর্ণনা করেছে।\n'
        '\n'
        'উপহার ও প্রত্যাখ্যান\n'
        'দূত যখন উপহার নিয়ে সুলাইমান আলাইহিস সালামের কাছে পৌঁছাল, তিনি বললেন, তোমরা কি আমাকে সম্পদ দিয়ে সাহায্য করতে চাও? আল্লাহ আমাকে যা দিয়েছেন, তা তোমাদের দেওয়া সবকিছুর চেয়ে উত্তম। বরং তোমরাই নিজেদের উপহার নিয়ে আনন্দিত থাকো (২৭:৩৬)। নবী সম্পদ দিয়ে কেনা যান না। তাঁর দাওয়াত পণ্য নয়। তিনি আরও বললেন, ফিরে যাও। আমরা এমন সৈন্য নিয়ে আসব, যাদের মোকাবিলা তারা করতে পারবে না (২৭:৩৭)। এটি ছিল স্পষ্ট বার্তা, কিন্তু রাণীর আগেই আসার সুযোগও খোলা রাখা হয়েছিল।\n'
        '\n'
        'ইতিহাসের প্রশ্ন\n'
        'আপনি হয়তো শুনেছেন, রাণীর নাম বিলকিস। তবে কুরআন বা সহিহ হাদিসে তাঁর নাম নেই। এই নাম এসেছে পরবর্তী কিছু তাফসির ও ঐতিহাসিক বর্ণনায়, যেগুলোর ভিত্তি নিয়ে আলেমদের মধ্যে আলোচনা আছে। তাই আমরা কেবল «সাবার রাণী» বলছি। আবার প্রত্নতত্ত্বে সাবার শাসকদের অনেক শিলালিপি থাকলেও এই রাণী ও সুলাইমান আলাইহিস সালামের সাক্ষাতের সরাসরি কোনো শিলালিপি আমরা নিশ্চিতভাবে পাইনি। কেউ কেউ বাইবেলের বর্ণনার সঙ্গে সময় মেলাতে চান। এটি অনুমান, নিশ্চিত প্রমাণ নয়।\n'
        '\n'
        'শিক্ষা: পরামর্শ নিন। রাগের মাথায় সিদ্ধান্ত নেবেন না। আর যে সত্য আপনি জেনেছেন, তা কোনো উপহারের বিনিময়ে ছেড়ে দেবেন না।\n'
        '\n'
        'সিংহাসন, কাচের প্রাসাদ ও আত্মসমর্পণ\n'
        'সিংহাসন যেভাবে এলো\n'
        'সুলাইমান আলাইহিস সালাম তাঁর সভাসদদের বললেন, তারা আত্মসমর্পণ করে আসার আগে কে আমার কাছে তাঁর সিংহাসন নিয়ে আসবে? (সূরা আন-নামল, ২৭:৩৮)। এক শক্তিশালী জিন বলল, আপনি আপনার জায়গা থেকে ওঠার আগেই আমি তা এনে দেব (২৭:৩৯)। কিন্তু তখন কিতাবের জ্ঞানসম্পন্ন একজন বলল, আপনার চোখের পলক ফেলার আগেই আমি তা এনে দেব (২৭:৪০)। এই ব্যক্তি কে ছিলেন, তা কুরআনে নির্দিষ্ট করা নেই। মুফাসসিরদের মধ্যে এ নিয়ে একাধিক মত আছে। আর এটি কীভাবে ঘটল, তা আমরা কল্পনা করে বর্ণনা করব না। কেবল এটুকু বলি, আল্লাহর ইচ্ছায় তা ঘটল।\n'
        '\n'
        'সুলাইমানের প্রতিক্রিয়া\n'
        'সিংহাসন সামনে দেখে তিনি গর্ব করেননি। বললেন: «এটি আমার রবের অনুগ্রহ, তিনি আমাকে পরীক্ষা করছেন, আমি কৃতজ্ঞ হই, না অকৃতজ্ঞ» (সূরা আন-নামল, ২৭:৪০)। চোখের সামনে এমন ক্ষমতার প্রকাশ, তবু ভাবনাটি ছিল পরীক্ষার। সাবার কাহিনিতে অকৃতজ্ঞ জাতির পাশে এই কৃতজ্ঞ বান্দার ছবিটি রাখুন।\n'
        '\n'
        'কাচের মেঝে\n'
        'রাণী আসার পর তাঁকে বলা হলো, প্রাসাদে প্রবেশ করুন। তিনি মেঝেকে পানির জলাশয় ভেবে পায়ের কাপড় তুললেন। সুলাইমান আলাইহিস সালাম বললেন, এটি তো কাচে বাঁধানো প্রাসাদ (২৭:৪৪)। অনেক মুফাসসির বলেছেন, এটি ছিল এমন এক ঘটনা, যা তাঁকে বুঝিয়ে দিল, বাহ্যিক দৃষ্টিতে যা দেখা যায়, সত্য কখনো তার বেশি হতে পারে। তিনি যে শক্তিকে দেখে বিস্মিত, তা মানুষের হাতে গড়া নয়। এটি একটি ব্যাখ্যা, আয়াতে কারণ স্পষ্ট বলা নেই।\n'
        '\n'
        'আত্মসমর্পণের মুহূর্ত\n'
        'রাণী বললেন: «হে আমার রব, আমি নিজের ওপর জুলুম করেছি। আমি সুলাইমানের সঙ্গে সমগ্র জগতের রব আল্লাহর কাছে আত্মসমর্পণ করলাম» (সূরা আন-নামল, ২৭:৪৪)। লক্ষ্য করুন, তিনি সুলাইমানের কাছে নয়, আল্লাহর কাছে আত্মসমর্পণ করলেন। আর ভুল স্বীকার করলেন নিজের মুখে।\n'
        '\n'
        'আপনার জন্য প্রশ্ন: ভুল বুঝতে পেরেও কতবার আমরা অহংকারে থেমে যাই? আজ কোন বিষয়ে আপনার বলা দরকার, «আমি ভুল করেছি»?',
    previewEn:
        'Rather than deciding alone, the Queen gathered her council and asked for counsel (Surah An-Naml 27:32)—mirroring a quality the Quran praises in believers: conducting affairs through mutual consultation (Surah Ash-Shura 42:38). Her advisors boasted of military strength, yet she foresaw the human cost of war and chose to test intentions with a diplomatic gift first (27:34–35).',
    bodyEn:
        'When the gifts reached Sulaiman, he refused them firmly: “What Allah has given me is better than what He has given you; rather, you rejoice in your gift” (27:36). A prophet cannot be bought, and the message of truth is not merchandise. He sent a clear warning while leaving the door open for peace (27:37).\n'
        '\n'
        'Historical honesty matters here: the name “Bilqis” does not appear in the Quran or authentic Hadith, so we simply call her the Queen of Saba. Likewise, archaeology has not yet uncovered a direct inscription naming her meeting with Sulaiman—remaining careful where evidence is silent. Take counsel, stay calm, and never trade known truth for worldly gifts.\n'
        '\n'
        'The Throne, Glass Palace & Surrender\n'
        'Before the Queen arrived, Sulaiman asked who could bring her throne (Surah An-Naml 27:38). A powerful jinn offered to bring it before he rose from his seat, while one possessing knowledge of the Scripture offered to bring it within the blink of an eye (27:39–40). The Quran does not name this person or detail the mechanism; we simply affirm it happened by Allah’s will.\n'
        '\n'
        'Seeing the throne appear, Sulaiman felt no pride—only accountability: “This is from the favor of my Lord to test me whether I will be grateful or ungrateful” (27:40). Place that portrait of a grateful servant beside an ungrateful nation.\n'
        '\n'
        'When the Queen entered the palace, she mistook its smooth glass courtyard for water. Told it was glass, she realized truth can run deeper than appearances—and surrendered not to Sulaiman, but directly to Allah: “My Lord, indeed I have wronged myself, and I submit with Solomon to Allah, Lord of the worlds” (27:44). How often does pride stop us from saying “I was wrong”?',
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
    id: 'qs_saba_ch3',
    number: 3,
    titleKey: 'qs_doc_saba_ch3_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_saba_ch3_gratitude.jpg',
    previewBn:
        'সুগন্ধির পথ\n'
        'প্রাচীন আরবের দক্ষিণাঞ্চলে জন্মাত লোবান ও গন্ধরস, যা মন্দির, চিকিৎসা ও আভিজাত্যের জন্য দূর দূর দেশে চাহিদা পেত। এই পণ্য বহন করে যেত কাফেলা, আর সেই পথ ধরেই গড়ে উঠেছিল সাবার সম্পদ। ইতিহাসবিদেরা একে «ধূপের পথ» নামে ডাকেন। কুরআন সেই নিরাপদ যাত্রার কথা বলে: «আমি তাদের ও যে জনপদগুলোকে বরকত দিয়েছিলাম, তাদের মাঝে দৃশ্যমান বহু জনপদ স্থাপন করেছিলাম এবং সেগুলোর মধ্যে ভ্রমণ নির্ধারণ করেছিলাম। বলেছিলাম, তোমরা এগুলোর মধ্যে নিরাপদে ভ্রমণ করো, রাত ও দিনে» (সূরা সাবা, ৩৪:১৮, ভাবানুবাদ)।',
    bodyBn:
        'মারিবের বাঁধ\n'
        'মারিবের বাঁধ নির্মাণ ও মেরামতের ইতিহাস কয়েক শতাব্দীজুড়ে বিস্তৃত। গবেষকদের একটি অংশের মতে এর সূচনা খ্রিস্টপূর্ব প্রথম সহস্রাব্দে। এই বাঁধ দিয়ে ঢলের পানি নিয়ন্ত্রণ করে বিশাল এলাকায় সেচ দেওয়া হতো। সময়কাল নিয়ে গবেষকদের মধ্যে মতভেদ রয়েছে। ষষ্ঠ শতাব্দীর একটি সাবায়ী শিলালিপি আছে, যা সাধারণত আবরাহার নামে পরিচিত। এতে বাঁধ ভাঙা ও মেরামতের কথা লেখা। আধুনিক গবেষকেরা এটিকে বাঁধ ভাঙনের লিখিত প্রমাণের মধ্যে অন্যতম মনে করেন। তাই বলা যায়, কুরআন যে ভাঙনের কথা বলে, তার ঐতিহাসিক পটভূমি ইয়েমেনের এই বাঁধের সঙ্গে মিলিয়ে দেখা হয়। তবে শিলালিপির কোন ভাঙনটি কুরআনের বর্ণিত ঘটনা, তা আমরা নিশ্চিত করে বলতে পারি না। এই বিষয়ে ভিন্নমত রয়েছে।\n'
        '\n'
        'ভাঙনের পর\n'
        'বাঁধ ভাঙার পর সেচ ব্যবস্থা ভেঙে পড়ল। কৃষি ধ্বংস হলো। মানুষ ছড়িয়ে পড়ল নানা দিকে। আরবি ভাষায় এ থেকেই একটি প্রবাদের জন্ম বলা হয়, «সাবার মানুষের মতো ছিন্নভিন্ন হওয়া»। কুরআনও বলছে: «অতঃপর আমি তাদের কাহিনিতে পরিণত করলাম এবং তাদের সম্পূর্ণরূপে ছিন্নভিন্ন করে দিলাম» (সূরা সাবা, ৩৪:১৯)। «আহাদিস» মানে গল্প। একদিন যারা ইতিহাস গড়ছিল, তারা হয়ে গেল ইতিহাসের গল্প।\n'
        '\n'
        'বিজ্ঞান কী বলে\n'
        'আধুনিক প্রকৌশল বলে, যে অবকাঠামো নিয়মিত রক্ষণাবেক্ষণ হয় না, তা এক সময় ধসে পড়তে পারে। অনেক গবেষক মনে করেন, মারিবের পতনের পেছনে বাঁধের পলি জমা, রক্ষণাবেক্ষণের ঘাটতি, বাণিজ্যপথের পরিবর্তন ও রাজনৈতিক অস্থিরতার মিশ্র ভূমিকা থাকতে পারে। এতে কুরআনের বর্ণনা অসত্য হয়ে যায় না। বিশ্বাসীর দৃষ্টিতে প্রাকৃতিক কারণ আল্লাহর নির্ধারিত ব্যবস্থারই অংশ। আর কুরআন এখানে মূল কারণ হিসেবে দেখিয়েছে অকৃতজ্ঞতা।\n'
        '\n'
        'শিক্ষা: প্রযুক্তি, সম্পদ, বুদ্ধি সবই নিয়ামত। কিন্তু এগুলো যখন আল্লাহকে ভুলিয়ে দেয়, তখন নিয়ামতই হয়ে ওঠে পরীক্ষা।\n'
        '\n'
        'কৃতজ্ঞ বান্দা কারা ও শেষ দোয়া\n'
        'ছয় পর্বের গল্প এক নজরে\n'
        'আমরা দেখলাম দুই বাগানের জনপদ, যারা শোকর ভুলে গিয়েছিল। দেখলাম হুদহুদের খবর, চিঠি, রাণীর প্রজ্ঞা আর কাচের প্রাসাদের মুহূর্ত। আর শেষে দেখলাম মারিবের পাথর, যা আজও নীরবে সাক্ষ্য দেয়। এই গল্পে এক দিকে আছে অকৃতজ্ঞ জাতি, অন্য দিকে আছে কৃতজ্ঞ নবী ও আত্মসমর্পিত এক রাণী।\n'
        '\n'
        'কুরআনের সতর্কবাণী\n'
        '«আমার বান্দাদের মধ্যে কৃতজ্ঞ অল্পই» (সূরা সাবা, ৩৪:১৩)। এই কথাটি এসেছে দাউদ আলাইহিস সালামের পরিবারকে উদ্দেশ্য করে বলা আয়াতে, যেখানে কৃতজ্ঞতার সঙ্গে আমল করতে বলা হয়েছে। কৃতজ্ঞতা কেবল মুখের কথা নয়।\n'
        '\n'
        'কৃতজ্ঞতার প্রতিশ্রুতি\n'
        '«যদি তোমরা কৃতজ্ঞ হও, তবে আমি অবশ্যই তোমাদের আরও বাড়িয়ে দেব» (সূরা ইবরাহিম, ১৪:৭)। এই আয়াতের পরবর্তী অংশে অকৃতজ্ঞতার ব্যাপারে কঠোর সতর্কবাণীও আছে। আশা ও ভয়, দুটোই একসঙ্গে।\n'
        '\n'
        'নবীদের দোয়া\n'
        'সুলাইমান আলাইহিস সালামের একটি দোয়া সূরা আন-নামলে এসেছে: «হে আমার রব, আমাকে সামর্থ্য দিন, যেন আমি আপনার সেই নিয়ামতের শোকর করতে পারি, যা আপনি আমাকে ও আমার পিতামাতাকে দিয়েছেন» (সূরা আন-নামল, ২৭:১৯)। শোকরের ক্ষমতাও আল্লাহর দান, তাই নবী সেটিও চেয়েছেন।\n'
        '\n'
        'আত্মসমালোচনার পাঁচ প্রশ্ন\n'
        '১. আমার জীবনের কোন নিয়ামতটিকে আমি স্বাভাবিক ধরে নিয়েছি?\n'
        '২. কোন «বাঁধ» রক্ষণাবেক্ষণ ছাড়াই ফেলে রেখেছি—সালাত, কুরআন, পরিবারের হক?\n'
        '৩. সাফল্য পেলে আমার মুখে কী আসে—«আমার বুদ্ধি», নাকি «আমার রবের অনুগ্রহ»?\n'
        '৪. কার কাছে আমি ক্ষমা চাইতে দেরি করছি?\n'
        '৫. আজ কাকে একটি নিয়ামত ভাগ করে দিতে পারি?\n'
        '\n'
        'আজকের আমল\n'
        'তিনটি নিয়ামত লিখুন, সূরা আন-নামলের ১৯ নম্বর আয়াতের দোয়াটি অর্থসহ পড়ুন, আর একজনের জন্য কিছু দান বা সেবার নিয়ত করুন।\n'
        '\n'
        'শেষ কথা\n'
        'সাবার জনপদ ফিরে আসেনি। কিন্তু আপনার সামনে এখনো সময় আছে। আল্লাহ বলেছেন, তাঁর রহমত থেকে নিরাশ হয়ো না (সূরা আয-যুমার, ৩৯:৫৩)। হে আল্লাহ, আমাদের শোকরগুজার বান্দাদের অন্তর্ভুক্ত করুন, আমাদের নিয়ামতকে আপনার সন্তুষ্টির পথে ব্যবহারের তাওফিক দিন, আর আমাদের ভুলগুলো ক্ষমা করুন। আমিন। আল্লাহ হাফেজ।',
    previewEn:
        'Frankincense and myrrh from southern Arabia moved along the famed Incense Route, enriching Saba and connecting visible towns with safe travel by night and day (Surah Saba 34:18). Over centuries—beginning, many researchers suggest, in the first millennium BCE—the Dam of Marib controlled seasonal floods for vast irrigation.',
    bodyEn:
        'A 6th-century Sabaean inscription commonly associated with Abrahah documents breach and repair of the dam, standing among key written testimonies of its history. Yet honest scholarship avoids forcing certainty about which specific inscribed breach corresponds to the Quranic flood. After the final failure, irrigation collapsed and people dispersed—becoming a proverb in Arabic: “scattered like the people of Saba.” The Quran calls them “ahadith”—tales told after those who once made history (34:19).\n'
        '\n'
        'Modern engineering notes sediment buildup, neglected maintenance, shifting trade routes, and instability—physical causes that sit within Allah’s order rather than contradicting revelation. Revelation highlights the deeper root: ingratitude.\n'
        '\n'
        'Who Are the Grateful Servants?\n'
        'Across six episodes we witnessed a thriving land that forgot gratitude, a hoopoe’s verified report, a queen’s wise council, a glass courtyard of surrender, and stones in Marib still speaking across centuries. On one side stands an ungrateful nation; on the other, grateful prophets and a humble queen.\n'
        '\n'
        'Surah Saba (34:13) reminds us gratitude is action, not only speech. Surah Ibrahim (14:7) pairs promise with warning: “If you are grateful, I will surely increase you.” And Prophet Sulaiman himself asked Allah for the very ability to be grateful (Surah An-Naml 27:19).\n'
        '\n'
        'Five questions for reflection: Which blessing have I taken for granted? Which dam—prayer, Quran, family duty—have I left unmaintained? When success arrives, do I credit myself or my Lord? Whom have I delayed asking forgiveness? With whom can I share a blessing today?\n'
        '\n'
        'Saba did not return—yet you still have time. Never despair of Allah’s mercy (Surah Az-Zumar 39:53). O Allah, count us among the grateful, help us use our blessings in Your obedience, and forgive our shortcomings. Ameen.',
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

const List<QsDocumentaryChapter> _kKahfChapters = [
  QsDocumentaryChapter(
    id: 'qs_kahf_ch1',
    number: 1,
    titleKey: 'qs_doc_kahf_ch1_title',
    readMinutes: 9,
    coverAssetPath: 'assets/images/doc_kahf_ch1_cave.jpg',
    previewBn:
        'কল্পনা করুন, আপনার চারপাশের সবাই এমন এক পথে হাঁটছে, যে পথকে আপনি ভুল জানেন। প্রতিবাদ করলে বিপদ, চুপ থাকলে বিবেক কাঁদে। আপনি কী করবেন? এমন সময়ে একদল তরুণ বেছে নিল এক অদ্ভুত আশ্রয়: একটি পাহাড়ি গুহা। আর সেখান থেকেই শুরু হলো কুরআনের অন্যতম বিস্ময়কর কাহিনি।',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা শুরু করছি আসহাবুল কাহফের গল্প, যেখানে মিলবে কুরআন, হাদিস, ইতিহাস আর আধুনিক বিজ্ঞানের ভাবনা।\n'
        '\n'
        'গল্পের সূচনা\n'
        'সূরা আল-কাহফ শুরু হয়েছে আল্লাহর প্রশংসা দিয়ে। এরপর কুরআন বলছে, গুহা ও রাকিমের অধিবাসীরা কি আমার নিদর্শনের মধ্যে কেবলই বিস্ময়কর কিছু ছিল? (সূরা আল-কাহফ, ১৮:৯)। «রাকিম» শব্দের ব্যাখ্যায় মুফাসসিরদের একাধিক মত আছে। কেউ বলেছেন, এটি পাহাড় বা উপত্যকার নাম। কেউ বলেছেন, এটি একটি লিখিত ফলক, যাতে তাদের কথা লেখা ছিল। কোনো একটি মতকে আমরা চূড়ান্ত বলছি না।\n'
        '\n'
        'তরুণদের দোয়া\n'
        'কুরআন তাদের আশ্রয় নেওয়ার মুহূর্ত বর্ণনা করেছে: «যখন সেই যুবকেরা গুহায় আশ্রয় নিল, তখন বলল, হে আমাদের রব, আপনার পক্ষ থেকে আমাদের রহমত দান করুন এবং আমাদের কাজে সঠিক পথ সহজ করে দিন» (সূরা আল-কাহফ, ১৮:১০)। লক্ষ্য করুন, তারা ঢাল-তলোয়ার চায়নি, শক্তি বা নিরাপত্তার গ্যারান্টিও চায়নি। তারা চেয়েছে রহমত আর সঠিক পথ। আপনার মন যখন অস্থির, এই দোয়াটি নিজের ভাষায়ও বলতে পারেন: «হে আল্লাহ, আমার ওপর আপনার রহমত দিন, আর আমার জন্য সঠিক পথ সহজ করে দিন»।\n'
        '\n'
        'অন্তর দৃঢ় করে দেওয়া\n'
        'পরের আয়াতগুলোতে আল্লাহ জানাচ্ছেন, এরা ছিল কয়েকজন যুবক, যারা তাদের রবের প্রতি ঈমান এনেছিল, আর আল্লাহ তাদের হিদায়াত বাড়িয়ে দিয়েছিলেন (১৮:১৩)। তারপর বলা হলো: «আর আমি তাদের অন্তরকে দৃঢ় করে দিলাম» (সূরা আল-কাহফ, ১৮:১৪)। এই «রাবত» শব্দের অর্থ বেঁধে দেওয়া, স্থির করে দেওয়া। যেন ভয়ে কাঁপতে থাকা হৃদয়ে আল্লাহ এক ধরনের স্থিরতা নামিয়ে দিলেন। এটি আমাদের শেখায়, অন্তরের দৃঢ়তা মানুষের একার চেষ্টায় আসে না। সেটিও আল্লাহর দান, আর তা চাওয়া যায়।\n'
        '\n'
        'ইতিহাস কী বলে\n'
        'এই গল্পের সঙ্গে মিলে যায় এমন একটি কাহিনি পুরোনো খ্রিস্টান সূত্রে পাওয়া যায়, যা «ইফিসাসের সাত নিদ্রিত» নামে পরিচিত। ষষ্ঠ শতাব্দীর সিরীয় লেখক ইয়াকুব সারুগি এই কাহিনি লিখেছেন বলে জানা যায়। তবে এখানে সতর্কতা দরকার:\n'
        '১. কুরআন গুহার স্থান, নগরীর নাম বা যুবকদের সংখ্যা নির্দিষ্ট করেনি। সূরা কাহফের ২২ নম্বর আয়াতে সংখ্যা নিয়ে মানুষের নানা অনুমানের কথা এসেছে, আর বলা হয়েছে, আমার রবই তাদের সংখ্যা ভালো জানেন।\n'
        '২. ইফিসাস, জর্ডানের আম্মানের কাছের একটি গুহা, তুরস্ক ও অন্যান্য স্থান নিয়ে বিভিন্ন দাবি আছে। কোনোটিকেই নিশ্চিতভাবে কুরআনের বর্ণিত গুহা বলার মতো চূড়ান্ত প্রমাণ নেই।\n'
        '৩. তাই আমরা বলব, কিছু গবেষক এই কাহিনির সঙ্গে ইফিসাসের ঐতিহ্যের মিল দেখেন, আবার এই বিষয়ে ভিন্নমতও রয়েছে। কুরআনের উদ্দেশ্য স্থান-কালের তথ্য দেওয়া নয়। উদ্দেশ্য শিক্ষা।\n'
        '\n'
        'সূরা কাহফের ফজিলত\n'
        'সহিহ মুসলিমের ৮০৯ নম্বর হাদিসে এসেছে, যে ব্যক্তি সূরা আল-কাহফের প্রথম দশটি আয়াত মুখস্থ করবে, তাকে দাজ্জালের ফিতনা থেকে রক্ষা করা হবে। এই গল্পটি তাই কেবল অতীতের কাহিনি নয়। এটি ফিতনার যুগে ঈমান রক্ষার প্রশিক্ষণ।\n'
        '\n'
        'আজকের ফিতনা\n'
        'আজকের তরুণ কোনো রাজার ভয়ে গুহায় যায় না। কিন্তু তাকে ঘিরে আছে আরও সূক্ষ্ম চাপ: সঙ্গীদের হাসি, অনলাইন জগতের হিংস্রতা, মানুষকে খুশি করার প্রতিযোগিতা, ভবিষ্যতের অনিশ্চয়তা। এমন সময় কিছু বাস্তব পথ আছে:\n'
        '১. ভালো সঙ্গী খুঁজুন। গুহার তরুণেরা একা ছিল না, তারা একসঙ্গে আশ্রয় নিয়েছিল।\n'
        '২. সবার সামনে সবকিছু প্রমাণ করার চাপ থেকে নিজেকে মুক্ত করুন।\n'
        '৩. নিয়মিত দোয়া করুন, বিশেষ করে সিদ্ধান্ত নেওয়ার আগে।\n'
        '\n'
        'আপনার জন্য প্রশ্ন: এই বছর কোন বিষয়টি আপনার মনে সবচেয়ে বেশি ভয় ঢুকিয়েছে? সেই ভয় কি আপনি আল্লাহর কাছে সুনির্দিষ্টভাবে বলেছেন? কখনো কখনো ভয়কে নাম দিয়ে দোয়ার ভাষায় বলতে পারলেই ভার কিছুটা হালকা হয়।\n'
        '\n'
        'আজকের আমল\n'
        'আজ রাতে দুই রাকাত নফল নামাজ পড়ুন। তারপর ১৮:১০ আয়াতের দোয়াটি অর্থসহ তিনবার পড়ুন। আর কাছের একজন বিশ্বস্ত মানুষকে ফোন করে বলুন, আমার মনটা ভালো নেই।\n'
        '\n'
        'তিনশো নয় বছরের ঘুম\n'
        'গুহায় ঘুম\n'
        'কুরআন বলছে, আমি গুহায় বহু বছর ধরে তাদের কানের ওপর ঘুমের পর্দা ফেলে দিলাম (সূরা আল-কাহফ, ১৮:১১)। তারপর আমি তাদের জাগিয়ে তুললাম, দেখার জন্য, দুই দলের মধ্যে কারা তাদের অবস্থানকাল ভালো হিসাব রাখে (১৮:১২)।\n'
        '\n'
        'কত বছর\n'
        'কুরআনের ভাষায়: «তারা তাদের গুহায় তিনশো বছর অবস্থান করেছিল, আর তার সঙ্গে আরও নয় বছর যোগ করেছে» (সূরা আল-কাহফ, ১৮:২৫)। কিছু মুফাসসির বলেছেন, তিনশো সৌর বছর চান্দ্র বছরের হিসাবে প্রায় তিনশো নয় বছরের কাছাকাছি হয়। এটি একটি ব্যাখ্যা। অন্যরা আয়াতের বক্তব্যকে সরাসরি আল্লাহর জানানো সংখ্যা হিসেবে নিয়েছেন। আমরা কোনো ব্যাখ্যাকে একমাত্র সঠিক বলছি না। আর পরের আয়াতে বলা হয়েছে, আল্লাহই ভালো জানেন তারা কত সময় ছিল (১৮:২৬)।\n'
        '\n'
        'ঘুমের মধ্যে যত্ন\n'
        'আয়াতে আরও বলা হয়েছে, আমি তাদের ডান ও বাম দিকে পাশ ফিরিয়ে দিতাম (১৮:১৮)। আর তাদের কুকুরটি গুহার মুখে সামনের দুই পা প্রসারিত করে ছিল। কিছু আধুনিক লেখক বলেন, দীর্ঘ সময় একই ভঙ্গিতে শুয়ে থাকলে শরীরে চাপজনিত ক্ষত তৈরি হতে পারে, তাই পাশ ফেরানোর উল্লেখ চিকিৎসার দিক থেকেও চিন্তার খোরাক। এটি একটি পর্যবেক্ষণ। আয়াতের নিশ্চিত বৈজ্ঞানিক প্রমাণ হিসেবে এটি দাবি করা ঠিক নয়।\n'
        '\n'
        'ঘুমের বিজ্ঞান\n'
        'আধুনিক গবেষণায় দেখা গেছে, ঘুমের সময় মস্তিষ্ক স্মৃতি গুছিয়ে রাখে ও অপ্রয়োজনীয় তথ্য সাফ করে। শীতঘুমে যাওয়া কিছু প্রাণী মাসের পর মাস কম শক্তিতে বেঁচে থাকে। কিন্তু এসবের কোনোটিই মানুষের শত শত বছরের ঘুম ব্যাখ্যা করতে পারে না। এই ঘটনা আল্লাহর কুদরতের নিদর্শন, বিজ্ঞানের নিয়মের হিসাবের বাইরে। তাই আমরা বিজ্ঞানকে ব্যাখ্যার জন্য ডাকছি না, কেবল ঘুম ও জীবনের রহস্য বুঝতে ব্যবহার করছি।\n'
        '\n'
        'জেগে ওঠা\n'
        'যখন তারা জাগল, একজন জিজ্ঞেস করল, তোমরা কতক্ষণ ছিলে? কেউ বলল, একদিন বা দিনের কিছু অংশ। আরেকজন বলল, তোমাদের রবই ভালো জানেন (১৮:১৯)। এই উত্তরটি শিখে রাখুন: «আল্লাহই ভালো জানেন»। যেটুকু জানি না, সেটুকু স্বীকার করাই জ্ঞানের শুরু।\n'
        '\n'
        'আপনার জন্য প্রশ্ন: আজ কোন বিষয়ে আপনি সবকিছু জেনে ফেলেছেন ভেবে অহংকার করছেন, আর কোন বিষয়ে «আমি জানি না» বলা দরকার?',
    previewEn:
        'Imagine everyone around you walking down a path you know is wrong. Speaking out feels dangerous; staying silent breaks your conscience. What would you do? Facing that moment, a small group of youths sought shelter in a mountain cave—beginning one of the Quran’s most extraordinary stories.',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we begin the story of Ashabul Kahf—the Companions of the Cave—where Quranic guidance meets Hadith, history, and modern reflection.\n'
        '\n'
        'Surah Al-Kahf opens with praise of Allah and asks whether the Companions of the Cave and Ar-Raqim were merely a wonder among His signs (18:9). Classical scholars differ on “Ar-Raqim”—some say a mountain or valley, others an inscribed tablet—so we leave that open honestly.\n'
        '\n'
        'When the youths stepped into the cave, they asked neither for weapons nor guarantees of safety. They prayed: “Our Lord, grant us from Yourself mercy and prepare for us from our affair right guidance” (18:10). Allah increased them in guidance and strengthened—literally bound steady—their trembling hearts (18:13–14). Steadfastness too is a gift from Allah.\n'
        '\n'
        'Historical note: A parallel tradition known as the Seven Sleepers of Ephesus appears in early Christian sources, including Jacob of Serugh in the 6th century. Yet the Quran intentionally omits the cave’s exact location, city, and exact count of youths (18:22). Sites near Ephesus, Amman, and Turkey are proposed without decisive proof—because the Quran’s aim is moral wisdom, not geography.\n'
        '\n'
        'Sahih Muslim (809) teaches that memorizing the first ten verses of Surah Al-Kahf protects against the trial of Dajjal. Today’s pressures are quieter—social comparison, harsh online spaces, fear of the future—so keep righteous company, release the need to prove yourself to everyone, and turn fear into specific prayer.\n'
        '\n'
        'Three Hundred and Nine Years of Sleep\n'
        'Surah Al-Kahf (18:11–12) recounts that Allah sealed their hearing in sleep inside the cave for years before raising them up. Verse 25 states they remained in their cave three hundred years and added nine. Some commentators note that 300 solar years closely match 309 lunar years, while others take the phrasing simply as Allah’s direct decree—and the very next verse reminds us Allah knows best how long they stayed (18:26).\n'
        '\n'
        'Verse 18 adds a tender detail: Allah turned them to the right and to the left while their dog stretched its forelegs at the entrance. Modern writers sometimes note that turning prevents pressure sores during prolonged rest—an interesting reflection, though not a scientific “proof” of the miracle.\n'
        '\n'
        'Modern sleep research and hibernation help us marvel at biology, yet nothing in nature explains a human sleep spanning centuries. This was a direct sign of Allah’s power. When they awoke guessing “a day or part of a day,” the wisest answer remained: “Your Lord knows best” (18:19). Recognizing what we do not know is the beginning of real wisdom.',
    verses: [
      QsQuranVerse(
        arabic:
            'إِذْ أَوَى الْفِتْيَةُ إِلَى الْكَهْفِ فَقَالُوا رَبَّنَا آتِنَا مِن لَّدُنكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
        transliterationBn:
            'ইয আওয়াল ফিতইয়াতু ইলাল কাহফি ফাকালূ, রাব্বানা আতিনা মিল্লাদুনকা রাহমাতাও ওয়া হাইয়ি‘ লানা মিন আমরিনা রাশাদা।',
        meaningBn:
            'যখন সেই যুবকেরা গুহায় আশ্রয় নিল, তখন বলল, হে আমাদের রব, আপনার পক্ষ থেকে আমাদের রহমত দান করুন এবং আমাদের কাজে সঠিক পথ সহজ করে দিন।',
        meaningEn:
            'When the youths retreated to the cave and said, “Our Lord, grant us from Yourself mercy and prepare for us from our affair right guidance.”',
        reference: 'সূরা আল-কাহফ ১৮:১০',
        referenceEn: 'Surah Al-Kahf 18:10',
      ),
      QsQuranVerse(
        arabic: 'وَرَبَطْنَا عَلَىٰ قُلُوبِهِمْ',
        transliterationBn: 'ওয়া রাবাতনা আলা কুলুবিহিম।',
        meaningBn: 'আর আমি তাদের অন্তরকে দৃঢ় করে দিলাম।',
        meaningEn: 'And We made firm their hearts.',
        reference: 'সূরা আল-কাহফ ১৮:১৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-Kahf 18:14 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'وَلَبِثُوا فِي كَهْفِهِمْ ثَلَاثَ مِائَةٍ سِنِينَ وَازْدَادُوا تِسْعًا',
        transliterationBn:
            'ওয়া লাবিসু ফি কাহফিহিম সালাসা মিআতিন সিনিনা ওয়াজদাদু তিসআ।',
        meaningBn:
            'তারা তাদের গুহায় তিনশো বছর অবস্থান করেছিল, আর তার সঙ্গে আরও নয় বছর যোগ করেছে।',
        meaningEn:
            'And they remained in their cave for three hundred years and exceeded by nine.',
        reference: 'সূরা আল-কাহফ ১৮:২৫',
        referenceEn: 'Surah Al-Kahf 18:25',
      ),
      QsQuranVerse(
        arabic: 'قُلِ اللَّهُ أَعْلَمُ بِمَا لَبِثُوا',
        transliterationBn: 'কুলিল্লাহু আ‘লামু বিমা লাবিসূ।',
        meaningBn: 'বলো, তারা কতকাল অবস্থান করেছিল তা আল্লাহই ভালো জানেন।',
        meaningEn: 'Say, “Allah is most knowing of how long they remained.”',
        reference: 'সূরা আল-কাহফ ১৮:২৬ (প্রথমাংশ)',
        referenceEn: 'Surah Al-Kahf 18:26 (opening)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_kahf_ch2',
    number: 2,
    titleKey: 'qs_doc_kahf_ch2_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_kahf_ch3_coin.jpg',
    previewBn:
        'শহরে একজন\n'
        'জেগে ওঠার পর তারা বলল, তোমাদের একজন এই রৌপ্যমুদ্রা নিয়ে শহরে যাক। সে দেখুক কোন খাবার সবচেয়ে পবিত্র ও ভালো। সে যেন সতর্ক থাকে, আর কাউকে তোমাদের খবর না জানায় (সূরা আল-কাহফ, ১৮:১৯)। তাদের ভয় ছিল, ধরা পড়লে আগের অত্যাচারী শাসকের লোকেরা তাদের পাথর মেরে হত্যা করবে বা জোর করে ধর্ম থেকে ফিরিয়ে নেবে (১৮:২০)। তারা জানত না, শহর এখন বদলে গেছে। শাসনব্যবস্থা বদলেছে, মানুষ বদলেছে।',
    bodyBn:
        'প্রমাণ হয়ে যাওয়া\n'
        'আল্লাহ বলছেন, এভাবেই আমি তাদের সন্ধান জানিয়ে দিলাম, যাতে মানুষ জানতে পারে: «যেন তারা জানতে পারে, আল্লাহর ওয়াদা সত্য, আর কিয়ামতে কোনো সন্দেহ নেই» (সূরা আল-কাহফ, ১৮:২১)। মৃত্যুর মতো ঘুম থেকে জেগে ওঠা মানুষ ছিল পুনরুত্থানের একটি ছোট নিদর্শন। যিনি তাদের জাগাতে পারেন, তিনি সবাইকে জাগাতে সক্ষম।\n'
        '\n'
        'তর্ক ও সংখ্যা\n'
        'এরপর লোকেরা তাদের নিয়ে মতভেদ করল। কেউ বলল, তাদের ওপর স্মৃতিস্তম্ভ গড়ো। যারা প্রভাবশালী ছিল, তারা বলল, আমরা তাদের ওপর মসজিদ বানাব (১৮:২১)। সংখ্যা নিয়েও আলোচনা হলো। কেউ বলল তিন, কেউ পাঁচ, কেউ সাত (১৮:২২)। কুরআন কোনোটিকে নির্দিষ্ট করেনি। বরং বলেছে, এ নিয়ে স্পষ্ট প্রমাণ ছাড়া তর্ক করো না, আর এদের ব্যাপারে অজ্ঞদের কাছে জিজ্ঞাসাও করো না। কিছু বিষয় জানার দরকার নেই। এই শিক্ষাটি আজকের সোশ্যাল মিডিয়ার তর্কের যুগে বিশেষ কাজের।\n'
        '\n'
        'ইনশাআল্লাহর শিক্ষা\n'
        'এই গল্পের মাঝখানেই আল্লাহ একটি নির্দেশ দিয়েছেন: «কোনো কিছু সম্পর্কে কখনো বলো না, আমি আগামীকাল তা করব, আল্লাহ ইচ্ছা করলে ছাড়া» (সূরা আল-কাহফ, ১৮:২৩–২৪)। এটি পরিকল্পনা বন্ধ করার নির্দেশ নয়। বরং পরিকল্পনা করে ফলাফল আল্লাহর ওপর ছেড়ে দেওয়ার প্রশিক্ষণ। নতুন বছরের শুরুতে এর চেয়ে প্রাসঙ্গিক শিক্ষা কম আছে।\n'
        '\n'
        'আপনার জন্য প্রশ্ন: নতুন বছরে আপনার তিনটি লক্ষ্য কী কী? সেগুলো লিখুন, আর প্রতিটির শেষে লিখুন, «ইনশাআল্লাহ»। তারপর আজই প্রথম ছোট পদক্ষেপটি নিন।\n'
        '\n'
        'চার গল্প, চার পরীক্ষা\n'
        'একটি সতর্কতা\n'
        'অনেক আলেম সূরা কাহফের চারটি কাহিনিকে চারটি ফিতনার আলোকে ব্যাখ্যা করেছেন: ঈমানের ফিতনা, সম্পদের ফিতনা, জ্ঞানের ফিতনা ও ক্ষমতার ফিতনা। এটি একটি জনপ্রিয় ও গ্রহণযোগ্য উপলব্ধি। তবে আয়াতে সরাসরি এভাবে বিভাজন করা হয়নি।\n'
        '\n'
        '১. ঈমানের পরীক্ষা: গুহার যুবকেরা\n'
        'এ সম্পর্কে আমরা আগের পর্বগুলোতে পড়েছি। ঈমান বাঁচাতে তারা সবকিছু ছেড়ে গুহায় গেল।\n'
        '\n'
        '২. সম্পদের পরীক্ষা: দুই বাগানের মালিক\n'
        'কুরআন (১৮:৩২–৪৪) এক ব্যক্তির কথা বলে, যাকে দুটি আঙুর বাগান দেওয়া হয়েছিল। সে তার সঙ্গীকে বলল, আমি সম্পদে ও জনবলে তোমার চেয়ে বেশি। সে ভাবল, এই সমৃদ্ধি কখনো শেষ হবে না। তার সঙ্গী তাকে মনে করিয়ে দিল: «তুমি যখন তোমার বাগানে প্রবেশ করেছিলে, তখন কেন বলোনি, আল্লাহ যা চেয়েছেন তা-ই হয়েছে, আল্লাহর সাহায্য ছাড়া কোনো শক্তি নেই?» (সূরা আল-কাহফ, ১৮:৩৯)। পরে সেই বাগান ধ্বংস হয়ে গেল, আর সে আফসোসে হাত কচলাতে লাগল। সাবার গল্পের কথা মনে পড়ছে না? সেখানেও দুই বাগান, আর অকৃতজ্ঞতার পরিণতি।\n'
        '\n'
        '৩. জ্ঞানের পরীক্ষা: মূসা ও খিযির\n'
        'মূসা আলাইহিস সালাম একজন বিশেষ জ্ঞানী ব্যক্তির সঙ্গে যাত্রা করলেন (১৮:৬০–৮২)। যা তিনি বুঝতে পারেননি, তা-ই তাঁকে ধৈর্য ধরতে শেখাল। শিক্ষা: জ্ঞান যত বড়ই হোক, আল্লাহর জ্ঞান তার ঊর্ধ্বে। আর কিছু ঘটনার প্রজ্ঞা আমরা পরে বুঝি। পরীক্ষার ফল হাতে না আসা পর্যন্ত অনেক সময় আমরা বুঝি না, আল্লাহ কেন কোনো দরজা বন্ধ করেছিলেন।\n'
        '\n'
        '৪. ক্ষমতার পরীক্ষা: যুলকারনাইন\n'
        'তিনি পূর্ব ও পশ্চিমে ক্ষমতা পেলেন, কিন্তু অহংকার করেননি। প্রাচীর গড়ার পর বললেন, এটি আমার রবের অনুগ্রহ (১৮:৯৮)। তাঁর পরিচয় নিয়ে ইতিহাসবিদ ও মুফাসসিরদের মধ্যে ভিন্নমত রয়েছে, আর কোনো নির্দিষ্ট ব্যক্তির নাম নিশ্চিত করার মতো চূড়ান্ত প্রমাণ নেই।\n'
        '\n'
        'জীবনে চারটি পরীক্ষা\n'
        'বিশ্বাস, সম্পদ, জ্ঞান ও ক্ষমতা। আপনার জীবনে এখন কোনটি সবচেয়ে বড়? একজন ছাত্রের জন্য জ্ঞানের পরীক্ষা সবচেয়ে কাছের: ফলাফলের জন্য অস্থির হয়েও সততা ও ধৈর্য ধরে রাখা।\n'
        '\n'
        'আপনার জন্য প্রশ্ন: কোন নিয়ামত পেলে আমি নিজেকে অন্যের চেয়ে বড় ভাবি? আজ থেকে প্রতিটি অর্জনের পর বলুন, «মা শা আল্লাহ, লা কুওয়াতা ইল্লা বিল্লাহ»।',
    previewEn:
        'When they awoke, they sent one companion into the city with a silver coin to bring pure food while staying cautious (18:19–20). They did not realize generations had passed. In revealing them, Allah made them a living reminder: “that they might know the promise of Allah is true and that there is no doubt about the Hour” (18:21).',
    bodyEn:
        'Soon people argued over what monument to build and debated whether the youths were three, five, or seven (18:21–22). The Quran steers hearts away from endless speculation without evidence—a vital lesson in an age of nonstop online debate.\n'
        '\n'
        'Right beside this narrative comes Allah’s direct instruction: “Never say of anything, ‘Indeed, I will do that tomorrow,’ except adding: ‘If Allah wills’” (18:23–24). Saying “InshaAllah” does not discourage planning; it anchors every plan in humility before Allah. Write down three goals for the new year, place “InshaAllah” beside each, and take one small step today.\n'
        '\n'
        'Four Stories, Four Trials\n'
        'First, the test of faith: the youths of the cave left everything behind to protect belief. Second, the test of wealth: the owner of two lush gardens grew proud and was reminded to say “MashaAllah, la quwwata illa billah”—what Allah willed has happened; there is no power except through Allah (18:39). Just like Saba, forgetting gratitude brought loss.\n'
        '\n'
        'Third, the test of knowledge: Prophet Musa (peace be upon him) traveled with Al-Khidr (18:60–82), learning patience when wisdom unfolds slowly—often we only understand why a door closed much later. Fourth, the test of power: Dhul-Qarnayn ruled east and west yet stayed humble, crediting his Lord after building the barrier (18:98); his exact historical identity remains debated among scholars.\n'
        '\n'
        'Which of these four tests stands closest to your life right now? After every blessing or achievement, whisper “MashaAllah, la quwwata illa billah.”',
    verses: [
      QsQuranVerse(
        arabic:
            'لِيَعْلَمُوا أَنَّ وَعْدَ اللَّهِ حَقٌّ وَأَنَّ السَّاعَةَ لَا رَيْبَ فِيهَا',
        transliterationBn:
            'লিইয়ালামূ আন্না ওয়াদাল্লাহি হাক্কুওঁ ওয়া আন্নাস সা‘আতা লা রাইবা ফিহা।',
        meaningBn:
            'যেন তারা জানতে পারে, আল্লাহর ওয়াদা সত্য, আর কিয়ামতে কোনো সন্দেহ নেই।',
        meaningEn:
            'That they might know the promise of Allah is true and that of the Hour there is no doubt.',
        reference: 'সূরা আল-কাহফ ১৮:২১ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-Kahf 18:21 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'وَلَا تَقُولَنَّ لِشَيْءٍ إِنِّي فَاعِلٌ ذَٰلِكَ غَدًا ۝ إِلَّا أَن يَشَاءَ اللَّهُ',
        transliterationBn:
            'ওয়া লা তাকূলান্না লিশাইইন ইন্নি ফাঈলুন যালিকা গাদা, ইল্লা আই ইয়াশাআল্লাহ।',
        meaningBn:
            'কোনো কিছু সম্পর্কে কখনো বলো না, আমি আগামীকাল তা করব, আল্লাহ ইচ্ছা করলে ছাড়া।',
        meaningEn:
            'And never say of anything, “Indeed, I will do that tomorrow,” except [when adding], “If Allah wills.”',
        reference: 'সূরা আল-কাহফ ১৮:২৩–২৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-Kahf 18:23–24 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'وَلَوْلَا إِذْ دَخَلْتَ جَنَّتَكَ قُلْتَ مَا شَاءَ اللَّهُ لَا قُوَّةَ إِلَّا بِاللَّهِ',
        transliterationBn:
            'ওয়া লাওলা ইয দাখালতা জান্নাতাকা কুলতা মা শাআল্লাহু লা কুওয়াতা ইল্লা বিল্লাহ।',
        meaningBn:
            'তুমি যখন তোমার বাগানে প্রবেশ করেছিলে, তখন কেন বলোনি, আল্লাহ যা চেয়েছেন তা-ই হয়েছে, আল্লাহর সাহায্য ছাড়া কোনো শক্তি নেই?',
        meaningEn:
            'And why did you not, when you entered your garden, say, “What Allah willed [has occurred]; there is no power except in Allah”?',
        reference: 'সূরা আল-কাহফ ১৮:৩৯ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-Kahf 18:39 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'قَالَ هَٰذَا رَحْمَةٌ مِّن رَّبِّي',
        transliterationBn: 'ক্বালা হাযা রাহমাতুম মির রাব্বী।',
        meaningBn: 'সে বলল, এটি আমার রবের অনুগ্রহ।',
        meaningEn: 'He said, “This is a mercy from my Lord.”',
        reference: 'সূরা আল-কাহফ ১৮:৯৮ (প্রথমাংশ)',
        referenceEn: 'Surah Al-Kahf 18:98 (opening)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_kahf_ch3',
    number: 3,
    titleKey: 'qs_doc_kahf_ch3_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_kahf_ch6_return.jpg',
    previewBn:
        'সাকিনার ঘটনা\n'
        'বারা ইবনে আযিব রাদিয়াল্লাহু আনহু বর্ণনা করেছেন, এক ব্যক্তি সূরা আল-কাহফ পড়ছিলেন। তাঁর পাশে একটি ঘোড়া দুটি রশিতে বাঁধা ছিল। হঠাৎ একটি মেঘ তাঁকে ঢেকে ফেলল এবং কাছে আসতে লাগল, আর ঘোড়াটি লাফিয়ে উঠতে লাগল। সকালে তিনি নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লামের কাছে এসে ঘটনা বললেন। নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম বললেন, এটি ছিল «সাকিনা» বা প্রশান্তি, যা কুরআন পাঠের কারণে নেমে এসেছিল। (সহিহ বুখারি: ৫০১১, সহিহ মুসলিম: ৭৯৫)। বর্ণনায় এই সাকিনা কেমন ছিল, তার আকার বা স্বরূপ আমরা কল্পনা করব না। শুধু জানি, কুরআন পাঠ হৃদয়ে প্রশান্তি নামিয়ে আনে।',
    bodyBn:
        'প্রথম দশ আয়াত\n'
        'সহিহ মুসলিমের ৮০৯ নম্বর হাদিসে আছে, যে ব্যক্তি সূরা কাহফের প্রথম দশটি আয়াত মুখস্থ করবে, তাকে দাজ্জালের ফিতনা থেকে রক্ষা করা হবে। আরেকটি বর্ণনায় শেষ দশ আয়াতের কথা এসেছে। মুহাদ্দিসদের মধ্যে বর্ণনাগুলোর শব্দ নিয়ে সামান্য ভিন্নতা আছে, তাই মুখস্থ করার সময় আলেমের কাছ থেকে যাচাই করে নিন।\n'
        '\n'
        'জুমার দিনে সূরা কাহফ\n'
        'জুমার দিনে সূরা কাহফ পাঠের ফজিলত নিয়ে একাধিক বর্ণনা আছে। কিছু মুহাদ্দিস এগুলোকে সহিহ বা হাসান বলেছেন, আবার কেউ কেউ কিছু বর্ণনার সনদ নিয়ে আপত্তি করেছেন। তাই কোনো নির্দিষ্ট প্রতিদানের পরিমাণ আমরা এখানে নিশ্চিত করে উল্লেখ করছি না। আমলটি বহু আলেমের কাছে মুস্তাহাব, আপনি আপনার বিশ্বস্ত আলেমের কাছ থেকে সূত্র যাচাই করে নিন।\n'
        '\n'
        'সূরার শেষ আয়াত\n'
        'সূরাটির শেষ আয়াত যেন পুরো সূরার সারাংশ: «যে তার রবের সাক্ষাৎ কামনা করে, সে যেন সৎকর্ম করে এবং তার রবের ইবাদতে কাউকে শরিক না করে» (সূরা আল-কাহফ, ১৮:১১০)। দুটি শর্ত: সৎকর্ম আর ইখলাস।\n'
        '\n'
        'আপনার জন্য প্রশ্ন: আমার সৎকর্মগুলো কি কেবল আল্লাহর জন্য, নাকি মানুষের প্রশংসার জন্য? পড়ার টেবিলে যে কষ্ট করছেন, তাও যদি আল্লাহকে খুশি করার নিয়তে হয়, সেটিও ইবাদত।\n'
        '\n'
        'আজকের আমল\n'
        'আজ সূরা কাহফের প্রথম কয়েকটি আয়াত অর্থসহ পড়ুন। ভয় লাগলে পড়ার আগে বলুন, «আউযুবিল্লাহ», আর পড়ার পর কয়েক মিনিট চুপ করে বসে থাকুন।\n'
        '\n'
        'গুহা থেকে ফিরে আসা মন ও শেষ দোয়া\n'
        'ছয় পর্বের সারকথা\n'
        'আমরা দেখলাম, তরুণেরা ঈমান বাঁচাতে গুহায় গেল, রহমত ও সঠিক পথ চাইল, আল্লাহ তাদের অন্তর দৃঢ় করে দিলেন। দীর্ঘ ঘুম থেকে জাগিয়ে তিনি পুনরুত্থানের নিদর্শন রাখলেন। তারপর চার গল্পে চার পরীক্ষার কথা শুনলাম, আর শিখলাম প্রতিটি পরিকল্পনার সঙ্গে «ইনশাআল্লাহ» বলা।\n'
        '\n'
        'যে দোয়ায় আস্থা\n'
        'যে দোয়াটি এই সিরিজের কেন্দ্র: «হে আমাদের রব, আপনার পক্ষ থেকে আমাদের রহমত দিন, আর আমাদের কাজে সঠিক পথ সহজ করে দিন» (সূরা আল-কাহফ, ১৮:১০)।\n'
        '\n'
        'পড়া ও পরীক্ষার দোয়া\n'
        'মূসা আলাইহিস সালাম যখন বড় দায়িত্বের সামনে দাঁড়িয়েছিলেন, তিনি এই দোয়া করেছিলেন: «হে আমার রব, আমার বক্ষ প্রশস্ত করে দিন, আমার কাজ সহজ করে দিন, আমার জিহ্বার জড়তা খুলে দিন, যেন তারা আমার কথা বোঝে» (সূরা ত্বহা, ২০:২৫–২৮)। আর শেখার জন্য এই দোয়া: «হে আমার রব, আমার জ্ঞান বাড়িয়ে দিন» (সূরা ত্বহা, ২০:১১৪)।\n'
        '\n'
        'আত্মসমালোচনার প্রশ্ন\n'
        '১. আমি কি চিন্তা করতে করতে আজকের কাজটি ফেলে রাখছি?\n'
        '২. ফলাফলের ভয়ে কি আমি দোয়া ও চেষ্টা, দুটোই কমিয়ে দিচ্ছি?\n'
        '৩. আমার মনে কার কাছে ক্ষমা চাওয়া বা কাকে ক্ষমা করা বাকি?\n'
        '\n'
        'শেষ কথা\n'
        'গুহার যুবকদের ক্ষমতা ছিল না, সংখ্যা ছিল না, নিরাপত্তা ছিল না। ছিল একটি দোয়া আর আল্লাহর ওপর ভরসা। আর আল্লাহ বললেন, আমি তাদের অন্তর দৃঢ় করে দিয়েছিলাম। আল্লাহ বলেছেন, তাঁর রহমত থেকে নিরাশ হয়ো না (সূরা আয-যুমার, ৩৯:৫৩)। হে আল্লাহ, আমাদের অন্তরকে দৃঢ় করুন, ভয়কে প্রশান্তিতে বদলে দিন, আমাদের কাজ সহজ করুন, আর সঠিক পথে অবিচল রাখুন। আমিন। আল্লাহ হাফেজ।',
    previewEn:
        'Al-Bara ibn Azib (may Allah be pleased with him) reported that a man was reciting Surah Al-Kahf when a cloud descended near him and his horse began leaping. In the morning, the Prophet (peace be upon him) explained: that was Sakinah—tranquility—that descended because of the Quran (Sahih al-Bukhari 5011, Sahih Muslim 795).',
    bodyEn:
        'Sahih Muslim (809) also teaches that memorizing the first ten verses protects from the trial of Dajjal (with slight wording variations mentioning the last ten in another narration). Regarding reciting Surah Al-Kahf on Fridays, scholars differ on grading certain narrations, though many consider the practice recommended—so we state it with balanced honesty.\n'
        '\n'
        'The Surah closes with its entire essence: “Whoever hopes for the meeting with his Lord—let him do righteous work and associate none in the worship of his Lord” (18:110). Two conditions: sincere deeds and pure devotion.\n'
        '\n'
        'A Heart Returning & Closing Prayer\n'
        'Across six episodes we saw young believers ask for mercy and guidance, watched Allah make their hearts firm, learned humility through saying “Allah knows best” and “InshaAllah,” and mapped the four great tests of faith, wealth, knowledge, and power.\n'
        '\n'
        'Hold close the central prayer of the cave (18:10), alongside Prophet Musa’s prayer for ease and clarity (20:25–28) and the brief prayer for knowledge (20:114). Ask yourself honestly: Is worry making me delay today’s work? Is fear weakening both my prayer and effort? Whom do I need to forgive or seek forgiveness from?\n'
        '\n'
        'The youths had no army or guarantee—only a sincere prayer and trust in Allah. Never despair of His mercy (39:53). O Allah, make our hearts firm, turn our fear into peace, ease our affairs, and keep us steadfast on the straight path. Ameen.',
    verses: [
      QsQuranVerse(
        arabic:
            'فَمَن كَانَ يَرْجُو لِقَاءَ رَبِّهِ فَلْيَعْمَلْ عَمَلًا صَالِحًا وَلَا يُشْرِكْ بِعِبَادَةِ رَبِّهِ أَحَدًا',
        transliterationBn:
            'ফামান কানা ইয়ারজু লিকাআ রাব্বিহি ফালইয়ামাল আমালান সালিহাও ওয়া লা ইউশরিক বিইবাদাতি রাব্বিহি আহাদা।',
        meaningBn:
            'যে তার রবের সাক্ষাৎ কামনা করে, সে যেন সৎকর্ম করে এবং তার রবের ইবাদতে কাউকে শরিক না করে।',
        meaningEn:
            'So whoever would hope for the meeting with his Lord—let him do righteous work and not associate in the worship of his Lord anyone.',
        reference: 'সূরা আল-কাহফ ১৮:১১০',
        referenceEn: 'Surah Al-Kahf 18:110',
      ),
      QsQuranVerse(
        arabic:
            'رَبَّنَا آتِنَا مِن لَّدُنكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
        transliterationBn:
            'রাব্বানা আতিনা মিল্লাদুনকা রাহমাতাও ওয়া হাইয়ি‘ লানা মিন আমরিনা রাশাদা।',
        meaningBn:
            'হে আমাদের রব, আপনার পক্ষ থেকে আমাদের রহমত দিন, আর আমাদের কাজে সঠিক পথ সহজ করে দিন।',
        meaningEn:
            'Our Lord, grant us from Yourself mercy and prepare for us from our affair right guidance.',
        reference: 'সূরা আল-কাহফ ১৮:১০',
        referenceEn: 'Surah Al-Kahf 18:10',
      ),
      QsQuranVerse(
        arabic:
            'رَبِّ اشْرَحْ لِي صَدْرِي ۝ وَيَسِّرْ لِي أَمْرِي ۝ وَاحْلُلْ عُقْدَةً مِّن لِّسَانِي ۝ يَفْقَهُوا قَوْلِي',
        transliterationBn:
            'রাব্বিশরাহ লী সাদরী, ওয়া ইয়াসসির লী আমরী, ওয়াহলুল উকদাতাম মিল্লিসানী, ইয়াফকাহু কাওলী।',
        meaningBn:
            'হে আমার রব, আমার বক্ষ প্রশস্ত করে দিন, আমার কাজ সহজ করে দিন, আমার জিহ্বার জড়তা খুলে দিন, যেন তারা আমার কথা বোঝে।',
        meaningEn:
            'My Lord, expand for me my breast, and ease for me my task, and untie the knot from my tongue that they may understand my speech.',
        reference: 'সূরা ত্বহা ২০:২৫–২৮',
        referenceEn: 'Surah Ta-Ha 20:25–28',
      ),
      QsQuranVerse(
        arabic: 'رَّبِّ زِدْنِي عِلْمًا',
        transliterationBn: 'রাব্বি যিদনী ইলমা।',
        meaningBn: 'হে আমার রব, আমার জ্ঞান বাড়িয়ে দিন।',
        meaningEn: 'My Lord, increase me in knowledge.',
        reference: 'সূরা ত্বহা ২০:১১৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Ta-Ha 20:114 (excerpt)',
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

const List<QsDocumentaryChapter> _kAyyubChapters = [
  QsDocumentaryChapter(
    id: 'qs_ayyub_ch1',
    number: 1,
    titleKey: 'qs_doc_ayyub_ch1_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_ayyub_ch1_patience.jpg',
    previewBn:
        'কল্পনা করুন, আপনার সুস্থতা, সম্পদ, সবকিছু ধীরে ধীরে সরে যাচ্ছে। যাদের ওপর ভরসা করতেন, তারা দূরে সরে যাচ্ছে। আর আপনি তখনও আল্লাহর দিকে মুখ ফিরিয়ে আছেন, অভিযোগ নয়, দোয়া নিয়ে। এমন একজন মানুষের কথা কুরআন আমাদের শুনিয়েছে, যাঁর নাম ধৈর্যের প্রতীক হয়ে আছে।',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা শুরু করছি নবী আইয়ুব আলাইহিস সালামের গল্প, যেখানে মিলবে কুরআন, সহিহ হাদিস, ইতিহাস আর আধুনিক মনোবিজ্ঞানের ভাবনা।\n\n'
        'কুরআনে আইয়ুব আলাইহিস সালাম\n'
        'কুরআনে তাঁর নাম এসেছে চারটি স্থানে: সূরা আন-নিসা ৪:১৬৩, আল-আনআম ৬:৮৪, আল-আম্বিয়া ২১:৮৩–৮৪ এবং সাদ ৩৮:৪১–৪৪। প্রথম দুটিতে তাঁকে অন্য নবীদের সঙ্গে ওহিপ্রাপ্ত নবী হিসেবে উল্লেখ করা হয়েছে। শেষ দুটিতে আছে তাঁর পরীক্ষা ও দোয়ার কথা। সবচেয়ে গুরুত্বপূর্ণ কথা হলো, কুরআন তাঁর পরীক্ষার বিস্তারিত বিবরণ দেয়নি। কী রোগ, কতদিন, কোথায়—এসব কুরআনে নেই। আমরা তাই কোনো অনুমানকে নিশ্চিত তথ্য বলব না।\n\n'
        'ধৈর্যের সনদ\n'
        'যে বিষয়টি কুরআন স্পষ্ট করেছে, তা হলো আল্লাহর সাক্ষ্য: «আমি তাঁকে ধৈর্যশীল পেয়েছি। তিনি কতই না উত্তম বান্দা, নিশ্চয়ই তিনি আল্লাহর অভিমুখী» (সূরা সাদ, ৩৮:৪৪)। লক্ষ্য করুন, আল্লাহ বলেছেন «ওয়াজাদনাহু»—আমি পেয়েছি। পরীক্ষায় তিনি যেমন ছিলেন, আল্লাহ তা-ই সাক্ষ্য দিলেন।\n\n'
        'পরীক্ষার আগে সম্মান\n'
        'আইয়ুব আলাইহিস সালামের জীবনে এই পরীক্ষা কোনো লাঞ্ছনা ছিল না। কুরআন তাঁকে «নি‘মাল আবদ» বলে সম্মানিত করেছে। অর্থাৎ কষ্টে থাকা মানেই আল্লাহর অসন্তুষ্টি নয়। যদি আপনার মনে হয়ে থাকে, «আমি কেন এতটা চাপে», এই গল্প সেই প্রশ্নের এক সুন্দর উত্তর দেয়।\n\n'
        'আপনার জন্য প্রশ্ন: গত এক বছরে কোন কষ্টটি আপনাকে সবচেয়ে বেশি ভেঙে দিয়েছিল? সেই সময় আপনার মুখে প্রথমে কী এসেছিল: অভিযোগ, নাকি দোয়া? আজ উত্তরটি কাউকে বলতে হবে না, শুধু নিজের কাছে সৎ থাকুন।\n\n'
        'নবীদের পরীক্ষা\n'
        'সুনান তিরমিজি ও সুনান ইবনে মাজাহর বর্ণনায় এসেছে, নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লামকে জিজ্ঞেস করা হলো, কোন মানুষ সবচেয়ে কঠিন পরীক্ষায় পড়ে? তিনি বললেন, নবীগণ, তারপর তাদের পরের মর্যাদার মানুষেরা। মানুষকে তার দ্বীনদারির অনুপাতে পরীক্ষা করা হয় (তিরমিজি: ২৩৯৮, ইবনে মাজাহ: ৪০২৩)। ইমাম তিরমিজি হাদিসটিকে হাসান সহিহ বলেছেন। এর অর্থ এই নয় যে, যে কষ্টে আছে সে নিশ্চয় আল্লাহর প্রিয়, বা সুখে থাকা মানুষ আল্লাহর অপ্রিয়। এর অর্থ, কষ্ট আল্লাহর অপছন্দের নিশ্চিত প্রমাণ নয়।\n\n'
        'কুরআন আইয়ুবের কষ্ট সম্পর্কে কী বলেছে\n'
        'সূরা সাদে তাঁর কথা এসেছে এভাবে: «শয়তান আমাকে কষ্ট ও যন্ত্রণা পৌঁছিয়েছে» (সূরা সাদ, ৩৮:৪১)। এই আয়াতের ব্যাখ্যায় মুফাসসিরদের একাধিক মত আছে। কেউ বলেছেন, রোগের সময় শয়তান তাঁর মনে হতাশার কুমন্ত্রণা দিত, আর সেই কষ্টের কথাই তিনি বলেছেন। অন্যরা অন্যভাবে বুঝিয়েছেন। কোনো একটি মতকে আমরা চূড়ান্ত বলছি না।\n\n'
        'ইসরাঈলি বর্ণনা নিয়ে সতর্কতা\n'
        'আপনি হয়তো শুনেছেন, তাঁর শরীরে কৃমি পড়েছিল, বহু বছর অসুস্থ ছিলেন, স্ত্রীর অমুক নাম ছিল ইত্যাদি। এসব বিবরণের অধিকাংশই এসেছে ইসরাঈলি সূত্র থেকে, যার নির্ভরযোগ্য ভিত্তি নেই। ইবনে কাসিরসহ অনেক আলেম এ ব্যাপারে সতর্ক করেছেন, আর নবীর শানে অশোভন বর্ণনা গ্রহণ করতে নিষেধ করেছেন। আমরা কেবল ততটুকু বলব, যতটুকু কুরআন ও সহিহ বর্ণনায় আছে।\n\n'
        'কষ্টের তিনটি অর্থ\n'
        '১. পাপ মোচন: সহিহ বুখারি ও মুসলিমের হাদিসে আছে, মুমিনের ওপর যে কষ্ট, ক্লান্তি বা দুশ্চিন্তা আসে, এমনকি একটি কাঁটা ফুটলেও, আল্লাহ তার বিনিময়ে গুনাহ মাফ করেন (বুখারি: ৫৬৪১, মুসলিম: ২৫৭৩)।\n'
        '২. মর্যাদা বৃদ্ধি: কিছু কষ্ট আল্লাহর কাছে মর্যাদা বাড়ানোর উপলক্ষ হয়।\n'
        '৩. নিজেকে চেনা: কষ্টে বোঝা যায় আমরা কার ওপর ভরসা করি।\n\n'
        'এই তিনটি ব্যাখ্যা পরীক্ষার অর্থ বুঝতে সাহায্য করে, কিন্তু প্রতিটি নির্দিষ্ট কষ্টের পেছনের প্রজ্ঞা আমরা জানি না। সেটি আল্লাহই জানেন। আজ আপনি কোন কষ্টকে «শাস্তি» ভেবে নিজেকে দোষ দিচ্ছেন? সেটি কি সত্যিই শাস্তি, নাকি পরীক্ষা?',
    previewEn:
        'Imagine losing health, wealth, and comfort step by step—yet turning toward Allah not with bitter complaint, but with quiet prayer. The Quran preserves such a soul as a timeless symbol of patience: Prophet Ayyub (peace be upon him).',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we begin the complete story of Prophet Ayyub (peace be upon him), uniting Quranic truth, authentic Hadith, history, and modern psychological reflection.\n\n'
        'Ayyub appears four times in the Quran (4:163, 6:84, 21:83–84, and 38:41–44). Notably, the Quran does not specify his illness, its exact duration, or location—so we refuse to turn speculation into fact. What Allah makes crystal clear is His testimony: “Indeed, We found him patient, an excellent servant. Indeed, he was one repeatedly turning back [to Allah]” (38:44). Hardship never automatically signals Allah’s displeasure.\n\n'
        'Authentic Hadith reports that the Prophets are tested most severely, then those closest in faith (Jami’ at-Tirmidhi 2398, Ibn Majah 4023—Hasan Sahih). In Surah Sad (38:41), Ayyub says Satan touched him with hardship and pain; commentators offer differing readings, and we state that honestly. We also avoid unverified Israelite narrations (Isra’iliyyat) regarding worms or graphic bodily details, following scholars like Ibn Kathir.\n\n'
        'Authentic Hadith reminds us hardship can expiate sins (Sahih al-Bukhari 5641, Sahih Muslim 2573), elevate spiritual rank, and reveal whom our heart relies upon. Ask yourself gently: which struggle have you been blaming yourself for as a punishment, when it may actually be a test?',
    verses: [
      QsQuranVerse(
        arabic: 'إِنَّا وَجَدْنَاهُ صَابِرًا ۚ نِّعْمَ الْعَبْدُ ۖ إِنَّهُ أَوَّابٌ',
        transliterationBn: 'ইন্না ওয়াজাদনাহু সাবিরা, নি‘মাল আবদ, ইন্নাহূ আওওয়াব।',
        meaningBn:
            'আমি তাঁকে ধৈর্যশীল পেয়েছি। তিনি কতই না উত্তম বান্দা, নিশ্চয়ই তিনি আল্লাহর অভিমুখী।',
        meaningEn:
            'Indeed, We found him patient, an excellent servant. Indeed, he was one repeatedly turning back [to Allah].',
        reference: 'সূরা সাদ ৩৮:৪৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Sad 38:44 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'أَنِّي مَسَّنِيَ الشَّيْطَانُ بِنُصْبٍ وَعَذَابٍ',
        transliterationBn: 'আন্নি মাস্সানিয়াশ শাইতানু বিনুসবিওঁ ওয়া আযাব।',
        meaningBn: 'শয়তান আমাকে কষ্ট ও যন্ত্রণা পৌঁছিয়েছে।',
        meaningEn: 'Indeed, Satan has touched me with hardship and torment.',
        reference: 'সূরা সাদ ৩৮:৪১ (আয়াতের অংশ)',
        referenceEn: 'Surah Sad 38:41 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_ayyub_ch2',
    number: 2,
    titleKey: 'qs_doc_ayyub_ch2_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_ayyub_ch2_spring.jpg',
    previewBn:
        'সূরা আল-আম্বিয়ায় আইয়ুব আলাইহিস সালামের সেই দোয়াটি আমাদের শেখায়—নিজের দুর্বলতা আর কষ্ট সরল ভাষায় আল্লাহর সামনে তুলে ধরাই কখনো সবচেয়ে বড় চাওয়া।',
    bodyBn:
        'দোয়ার আদব\n'
        'কুরআনের ভাষায়: «আর আইয়ুব, যখন সে তার রবকে ডেকে বলল, আমাকে কষ্ট স্পর্শ করেছে, আর আপনি দয়ালুদের মধ্যে সর্বশ্রেষ্ঠ দয়ালু» (সূরা আল-আম্বিয়া, ২১:৮৩)। এই দোয়ার সৌন্দর্য লক্ষ্য করুন:\n'
        '১. তিনি আল্লাহকে ডেকেছেন «নাদা» শব্দে, অর্থাৎ আন্তরিকভাবে।\n'
        '২. নিজের অবস্থা সরল ভাষায় জানিয়েছেন: আমাকে কষ্ট স্পর্শ করেছে।\n'
        '৩. দাবি করেননি, বলেননি «আমাকে এখনই সারিয়ে দিন»।\n'
        '৪. আল্লাহর নামের উসিলা দিয়েছেন: আপনি আরহামুর রাহিমিন।\n\n'
        'তিনি সুস্থতার প্রার্থনা সরাসরি উচ্চারণও করেননি। কেবল অবস্থা জানিয়েছেন আর আল্লাহর রহমতের ওপর ভরসা রেখেছেন। অনেক আলেম এখান থেকে শেখেন, দোয়ায় কখনো নিজের দুর্বলতা প্রকাশই সবচেয়ে বড় চাওয়া।\n\n'
        'অভিযোগ ও ফরিয়াদ\n'
        'আল্লাহর কাছে নিজের কষ্টের কথা বলা ধৈর্যের বিরোধী নয়। ইয়াকুব আলাইহিস সালামও বলেছিলেন, আমি আমার দুঃখ ও বেদনা কেবল আল্লাহর কাছেই নিবেদন করছি (সূরা ইউসুফ, ১২:৮৬)। ধৈর্যের বিরোধী হলো আল্লাহর সিদ্ধান্ত নিয়ে অসন্তোষ প্রকাশ করা, আর মানুষের কাছে বারবার আফসোস করে আল্লাহর রহমত থেকে মুখ ফেরানো।\n\n'
        'অন্তরের কাছাকাছি একটি সরল দোয়া\n'
        'আজ আপনি নিজের ভাষায় বলতে পারেন: «হে আল্লাহ, আমার মন অস্থির, আমার ভয় বেশি, আর আপনি আরহামুর রাহিমিন। আমাকে সাহায্য করুন»। এটি আপনার মুখের দোয়া হলেও আইয়ুব আলাইহিস সালামের ভঙ্গিতে। আজ রাতে সিজদায় নিজের ভাষায় আল্লাহকে আপনার আসল কষ্টটি খুলে বলুন।\n\n'
        'দোয়ার জবাব\n'
        'কুরআন বলছে, আমি তার ডাকে সাড়া দিলাম, তার কষ্ট দূর করলাম, আর তাকে তার পরিবার দিলাম এবং তাদের সঙ্গে তাদের মতো আরও, আমার পক্ষ থেকে রহমত ও ইবাদতকারীদের জন্য উপদেশ হিসেবে (সূরা আল-আম্বিয়া, ২১:৮৪)। সূরা সাদে আরও বিস্তারিত এসেছে: «তোমার পা দিয়ে আঘাত করো। এটি শীতল গোসলের পানি ও পানীয়» (সূরা সাদ, ৩৮:৪২)। কুরআন বলছে, আল্লাহর নির্দেশ এল এবং একটি উপায় দেওয়া হলো। কীভাবে তা কাজ করল, তার বিস্তারিত বর্ণনা কুরআনে নেই। এখানে আমরা কল্পনা করব না।\n\n'
        'সোনালি পঙ্গপালের হাদিস\n'
        'সহিহ বুখারির ২৭৯ নম্বর হাদিসে আছে, নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম বলেছেন, আইয়ুব আলাইহিস সালাম একবার গোসল করছিলেন, তখন তাঁর ওপর সোনালি রঙের পঙ্গপাল পড়তে লাগল। তিনি সেগুলো কাপড়ে জড়ো করতে লাগলেন। তাঁর রব তাঁকে ডেকে বললেন, হে আইয়ুব, তুমি যা দেখছ, তা থেকে কি আমি তোমাকে অমুখাপেক্ষী করিনি? তিনি বললেন, অবশ্যই, হে আমার রব, কিন্তু আমি আপনার বরকত থেকে অমুখাপেক্ষী নই। এই বর্ণনায় শিক্ষা, নিয়ামত পাওয়ার পরও আল্লাহর অনুগ্রহ চাওয়ার বিনয়।\n\n'
        'পরিবার ফিরে পাওয়া\n'
        'আল্লাহ তাঁকে পরিবার দিলেন এবং তাদের সঙ্গে তাদের মতো আরও (৩৮:৪৩)। মুফাসসিরদের মধ্যে এই বাক্যের ব্যাখ্যা নিয়ে মতভেদ আছে, যেমন, আগের সন্তানদের ফেরত দেওয়া হয়েছে কি না, নাকি তাদের মতো নতুন সন্তান দেওয়া হয়েছে। আমরা কোনোটিকে নিশ্চিত বলব না।\n\n'
        'শপথ ও দয়া\n'
        'পরের আয়াতে আল্লাহ বললেন: «তুমি হাতে এক মুঠো ঘাস নাও, তা দিয়ে আঘাত করো, আর শপথ ভঙ্গ করো না» (সূরা সাদ, ৩৮:৪৪)। অনেক মুফাসসির বলেন, কষ্টের সময় তিনি কারও ওপর রাগ করে কসম খেয়েছিলেন যে আঘাত করবেন। আল্লাহ তাঁর জন্য একটি সহজ পথ খুলে দিলেন, যেন কসমও পূর্ণ হয়, আবার কারও ক্ষতিও না হয়। এই ব্যাখ্যার বিস্তারিত বর্ণনা নিয়ে আলেমদের মধ্যে ভিন্নমত আছে, তাই আমরা শুধু মূল শিক্ষাটি নিচ্ছি: আল্লাহ বান্দাকে কঠিন অবস্থা থেকে বের হওয়ার পথ দেন।\n\n'
        'আপনার কোন দোয়ার জবাব আপনি পেয়েছেন, কিন্তু খেয়াল করেননি? আজ তিনটি ছোট নিয়ামত লিখুন।',
    previewEn:
        'In Surah Al-Anbiya, Prophet Ayyub’s prayer teaches a breathtaking etiquette of dua: placing your weakness plainly before Allah and trusting His mercy.',
    bodyEn:
        '“Indeed, adversity has touched me, and You are the Most Merciful of the merciful” (21:83). Notice four graces in this prayer: calling Allah sincerely, stating his pain simply, making no impatient demand, and leaning upon Allah’s mercy. Sharing grief with Allah never contradicts patience—even Prophet Yaqub said he complained of his sorrow only to Allah (12:86).\n\n'
        'Allah answered by removing his affliction, restoring his family and doubling them in mercy (21:84), and commanding him: “Strike with your foot; this is a cool spring for bathing and drink” (38:42). In Sahih al-Bukhari (279), the Prophet (peace be upon him) shared the moving moment when golden locusts rained down upon Ayyub as he bathed; asked if he had not been made independent of them, he humbly answered: “Indeed, my Lord, yet I am never independent of Your blessing.”\n\n'
        'Surah Sad (38:44) also shows Allah opening a merciful exit regarding an oath—reminding every anxious heart that Allah always creates a gentle way out of hardship. Pause and list three quiet blessings today that may already be answered prayers.',
    verses: [
      QsQuranVerse(
        arabic:
            'وَأَيُّوبَ إِذْ نَادَىٰ رَبَّهُ أَنِّي مَسَّنِيَ الضُّرُّ وَأَنتَ أَرْحَمُ الرَّاحِمِينَ',
        transliterationBn:
            'ওয়া আইয়ুবা ইয নাদা রাব্বাহূ আন্নি মাস্সানিয়াদ দুররু ওয়া আনতা আরহামুর রাহিমিন।',
        meaningBn:
            'আর আইয়ুব, যখন সে তার রবকে ডেকে বলল, আমাকে কষ্ট স্পর্শ করেছে, আর আপনি দয়ালুদের মধ্যে সর্বশ্রেষ্ঠ দয়ালু।',
        meaningEn:
            'And [mention] Job, when he called to his Lord, “Indeed, adversity has touched me, and You are the Most Merciful of the merciful.”',
        reference: 'সূরা আল-আম্বিয়া ২১:৮৩',
        referenceEn: 'Surah Al-Anbiya 21:83',
      ),
      QsQuranVerse(
        arabic: 'ارْكُضْ بِرِجْلِكَ ۖ هَٰذَا مُغْتَسَلٌ بَارِدٌ وَشَرَابٌ',
        transliterationBn:
            'উরকুদ বিরিজলিকা, হাযা মুগতাসালুন বারিদুওঁ ওয়া শারাব।',
        meaningBn: 'তোমার পা দিয়ে আঘাত করো। এটি শীতল গোসলের পানি ও পানীয়।',
        meaningEn:
            '[It was said], “Strike [the ground] with your foot; this is a [spring for] a cool bath and drink.”',
        reference: 'সূরা সাদ ৩৮:৪২',
        referenceEn: 'Surah Sad 38:42',
      ),
      QsQuranVerse(
        arabic: 'وَخُذْ بِيَدِكَ ضِغْثًا فَاضْرِب بِّهِ وَلَا تَحْنَثْ',
        transliterationBn:
            'ওয়া খুয বিইয়াদিকা দিগসান ফাদরিব বিহী ওয়া লা তাহনাস।',
        meaningBn:
            'তুমি হাতে এক মুঠো ঘাস নাও, তা দিয়ে আঘাত করো, আর শপথ ভঙ্গ করো না।',
        meaningEn:
            'And take in your hand a bunch [of grass] and strike with it and do not break your oath.',
        reference: 'সূরা সাদ ৩৮:৪৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Sad 38:44 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_ayyub_ch3',
    number: 3,
    titleKey: 'qs_doc_ayyub_ch3_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_ayyub_ch3_ease.jpg',
    previewBn:
        'ইতিহাস, আধুনিক মনোবিজ্ঞান ও চিকিৎসার আলোকে আইয়ুব আলাইহিস সালামের ধৈর্যের গল্প আমাদের জন্য রেখে গেছে এক জীবন্ত সান্ত্বনা: কষ্টের সঙ্গেই স্বস্তি থাকে।',
    bodyBn:
        'ইতিহাস ও প্রত্নতত্ত্ব\n'
        'আইয়ুব আলাইহিস সালাম কোথায় ছিলেন, কোন যুগে ছিলেন, তা নিয়ে ঐতিহাসিক ঐতিহ্যে একাধিক মত আছে। কিছু বর্ণনা তাঁকে সিরিয়া অঞ্চলের হাওরান বা আশপাশের এলাকার সঙ্গে যুক্ত করে। বাইবেলের «ইয়োব»-এর গ্রন্থও এক ধরনের সাদৃশ্যপূর্ণ কাহিনি বলে, তবে বাইবেলের ও কুরআনের বর্ণনার মধ্যে পার্থক্য আছে। বর্তমানে এমন কোনো প্রত্নতাত্ত্বিক প্রমাণ নেই, যা সরাসরি আইয়ুব আলাইহিস সালামের অবস্থান বা সময় নিশ্চিত করে। আর বিভিন্ন স্থানে তাঁর নামে যে কূপ বা স্মৃতিস্থান দেখানো হয়, সেগুলোর ঐতিহাসিক ভিত্তি নিয়ে মতভেদ আছে। তাই আমরা বলব: এই বিষয়ে ভিন্নমত রয়েছে, আর প্রমাণ না থাকায় সংযম দরকার।\n\n'
        'মনোবিজ্ঞান কী বলে\n'
        'আধুনিক মনোবিজ্ঞানের গবেষণায় ধৈর্য ও সহনশীলতার ওপর অনেক কাজ হয়েছে:\n'
        '১. স্থিতিস্থাপকতা (Resilience): কঠিন সময়ে মানুষ কীভাবে সামলে ওঠে, তার ওপর গবেষণা দেখায়, সামাজিক সহায়তা, অর্থবোধ খোঁজা ও ধর্মীয় বা আধ্যাত্মিক চর্চা অনেকের ক্ষেত্রে সহায়ক হয়।\n'
        '২. কষ্টের পর বৃদ্ধি (Post-traumatic growth): কিছু গবেষক দেখিয়েছেন, কঠিন অভিজ্ঞতার পর অনেক মানুষ জীবনের মূল্য, সম্পর্ক ও নিজের শক্তি নতুন করে চিনতে পারে। তবে এটি সবার ক্ষেত্রে ঘটে না, আর কষ্ট নিজে ভালো কিছু নয়।\n'
        '৩. কৃতজ্ঞতার চর্চা: কিছু গবেষণায় দেখা গেছে, নিয়মিত কৃতজ্ঞতা লিখে রাখলে মানসিক সুস্থতা কিছুটা ভালো হতে পারে।\n\n'
        'এগুলো কুরআনের আয়াতের «প্রমাণ» নয়। এগুলো শুধু দেখায়, নবীদের শেখানো ধৈর্য, দোয়া ও কৃতজ্ঞতার অনেক দিক মানুষের মনের জন্য সত্যিই উপকারী।\n\n'
        'চিকিৎসা ও তাওয়াক্কুল\n'
        'সহিহ বুখারির ৫৬৭৮ নম্বর হাদিসে আছে, আল্লাহ এমন কোনো রোগ নাজিল করেননি, যার ওষুধও নাজিল করেননি। তাই ধৈর্যের অর্থ চিকিৎসা ছেড়ে দেওয়া নয়। আপনার বা আপনার পরিচিত কারও যদি দীর্ঘ সময় ধরে মানসিক অস্থিরতা, ঘুমের সমস্যা বা হতাশা থাকে, তবে দোয়ার পাশাপাশি চিকিৎসকের সাহায্য নেওয়া আইয়ুব আলাইহিস সালামের শিক্ষারই পরিপূরক।\n\n'
        'কঠিনের সঙ্গে সহজ\n'
        'কুরআন বলেছে: «নিশ্চয়ই কষ্টের সঙ্গে স্বস্তি আছে, নিশ্চয়ই কষ্টের সঙ্গে স্বস্তি আছে» (সূরা আশ-শারহ, ৯৪:৫–৬)। লক্ষ্য করুন, «মাআ», অর্থাৎ সঙ্গে। কষ্টের পরে নয় কেবল, কষ্টের সঙ্গেই স্বস্তি রয়েছে। আপনার বর্তমান কঠিন সময়ে কোন «স্বস্তি»-টি এখনই আপনার হাতে আছে: একজন প্রিয় মানুষ, একটি সুস্থ দিন, একটি পড়ার সুযোগ?\n\n'
        'পাঁচটি শিক্ষা\n'
        '১. কষ্ট মানেই আল্লাহর অসন্তুষ্টি নয়।\n'
        '২. নিজের কষ্ট আল্লাহকে সরল ভাষায় বলুন।\n'
        '৩. কঠিন সময়ে চিকিৎসা, পরামর্শ ও সাহায্য নেওয়া ধৈর্যের বিরোধী নয়।\n'
        '৪. আল্লাহর ভাণ্ডারে প্রতিদান আছে, এমন পথে যা আমরা কল্পনাও করি না।\n'
        '৫. নিয়ামত পেলেও আল্লাহর বরকত চাইতে ভুলবেন না।\n\n'
        'আত্মসমালোচনা\n'
        '১. আমি কি কষ্টে আল্লাহর কাছ থেকে দূরে সরে যাচ্ছি, নাকি কাছে আসছি?\n'
        '২. আমি কি অন্যের কষ্ট দেখে তার পাশে দাঁড়াচ্ছি?\n'
        '৩. কোন ছোট নিয়ামতকে আমি বড় করে দেখছি না?\n\n'
        'পরীক্ষা ও পড়ার জন্য দোয়া\n'
        '«হে আমার রব, আমার বক্ষ প্রশস্ত করে দিন এবং আমার কাজ সহজ করে দিন» (সূরা ত্বহা, ২০:২৫–২৬)।\n\n'
        'আজকের আমল\n'
        'আজ রাতে দুই রাকাত নফল পড়ুন। সিজদায় আইয়ুব আলাইহিস সালামের দোয়াটি (২১:৮৩) অর্থ বুঝে পড়ুন। তারপর একজন প্রিয় মানুষকে একটি দয়ার বার্তা পাঠান।\n\n'
        'শেষ দোয়া\n'
        'আল্লাহ বলেছেন, তাঁর রহমত থেকে নিরাশ হয়ো না (সূরা আয-যুমার, ৩৯:৫৩)। হে আল্লাহ, আপনি আরহামুর রাহিমিন। আমাদের কষ্টগুলো আপনি জানেন, আমাদের ভয়, দুশ্চিন্তা ও অস্থিরতা আপনি দেখছেন। আমাদের অন্তরে ধৈর্য দিন, আমাদের কাজ সহজ করুন, আমাদের পরীক্ষায় সফলতা দিন, আমাদের পরিবারকে সুস্থ ও নিরাপদ রাখুন। আমাদের শোকরগুজার বান্দা বানান এবং আপনার সন্তুষ্টির পথে অবিচল রাখুন। আমাদের ভুলগুলো ক্ষমা করুন, আর আমাদের শেষ পরিণতি উত্তম করুন। আমিন, ইয়া রাব্বাল আলামিন।',
    previewEn:
        'Seen through history, psychology, and Prophetic mercy, Prophet Ayyub’s story leaves a living comfort for anxious hearts: ease walks right alongside hardship.',
    bodyEn:
        'Historical traditions link Ayyub to regions like Hawran in Syria, yet no confirmed archaeological artifact pins his exact date or resting place—reminding us to speak carefully where evidence is silent.\n\n'
        'Modern psychology studies resilience, post-traumatic growth, and gratitude journaling—not as “proofs” of revelation, simply showing how Prophetic habits of patience, community support, prayer, and gratitude genuinely nourish the human mind. Authentic Hadith (Sahih al-Bukhari 5678) also affirms Allah sent a cure for every illness, meaning seeking medical or mental-health care complements patience and tawakkul.\n\n'
        'And remember the Quran’s promise: “Indeed, with hardship comes ease” (94:5–6)—not merely after hardship, but right alongside it. Five enduring lessons: hardship does not mean divine anger; speak your pain honestly to Allah; accept care and counsel; trust Allah’s unseen recompense; and keep asking for His blessing even in abundance.\n\n'
        'Closing prayer: O Allah, Most Merciful of the merciful, You know our pain, fear, and restlessness. Grant us patience, expand our chests and ease our tasks (20:25–26), grant us success in our exams, keep our families safe, forgive our errors, and keep us steadfast on what pleases You. Ameen, Ya Rabbal ‘Alameen.',
    verses: [
      QsQuranVerse(
        arabic: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
        transliterationBn: 'ফাইন্না মাআল উসরি ইউসরা, ইন্না মাআল উসরি ইউসরা।',
        meaningBn:
            'নিশ্চয়ই কষ্টের সঙ্গে স্বস্তি আছে, নিশ্চয়ই কষ্টের সঙ্গে স্বস্তি আছে।',
        meaningEn: 'For indeed, with hardship [will be] ease. Indeed, with hardship [will be] ease.',
        reference: 'সূরা আশ-শারহ ৯৪:৫–৬',
        referenceEn: 'Surah Ash-Sharh 94:5–6',
      ),
      QsQuranVerse(
        arabic: 'رَبِّ اشْرَحْ لِي صَدْرِي ۝ وَيَسِّرْ لِي أَمْرِي',
        transliterationBn: 'রাব্বিশরাহ লী সাদরী, ওয়া ইয়াসসির লী আমরী।',
        meaningBn:
            'হে আমার রব, আমার বক্ষ প্রশস্ত করে দিন এবং আমার কাজ সহজ করে দিন।',
        meaningEn: 'My Lord, expand for me my breast and ease for me my task.',
        reference: 'সূরা ত্বহা ২০:২৫–২৬',
        referenceEn: 'Surah Ta-Ha 20:25–26',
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

const List<QsDocumentaryChapter> _kHijrChapters = [
  QsDocumentaryChapter(
    id: 'qs_hijr_ch1',
    number: 1,
    titleKey: 'qs_doc_hijr_ch1_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_hijr_ch1_sandstone.jpg',
    previewBn:
        'মরুভূমির বুকে দাঁড়িয়ে আছে বিশাল সব পাথরের কাঠামো। নিখুঁত খোদাইয়ে কাটা দরজা, সুউচ্চ সম্মুখভাগ। দেখলে মনে হয়, যাঁরা এগুলো গড়েছেন, তাঁরা নিজেদের কতই না নিরাপদ ভেবেছিলেন। কুরআন এমন এক জাতির কথা বলে, যারা পাহাড় কেটে ঘর বানাত, অথচ সেই ঘরও তাদের রক্ষা করতে পারল না। কারা ছিল তারা?',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ আমরা শুরু করছি আসহাবুল হিজর ও সামুদ জাতির গল্প, যেখানে মিলবে কুরআন, সহিহ হাদিস, প্রত্নতত্ত্ব আর ভূবিজ্ঞানের আলোচনা।\n\n'
        'কুরআনের ডাক\n'
        'সূরা আল-হিজরে আল্লাহ বলছেন: «আর অবশ্যই হিজরবাসীরা রাসূলদের মিথ্যা বলেছিল» (সূরা আল-হিজর, ১৫:৮০)। এর পরের আয়াতগুলোতে বলা হয়েছে, আমি তাদের নিদর্শন দিয়েছিলাম, তবু তারা মুখ ফিরিয়ে নিয়েছিল (১৫:৮১)। আর তারা পাহাড় খোদাই করে নিরাপদ ঘর বানাত (১৫:৮২)। এই সামান্য কয়েক আয়াতেই আমরা তিনটি বিষয় দেখি: অহংকার, অস্বীকার ও অতিরিক্ত নিরাপত্তাবোধ।\n\n'
        'সামুদ কারা\n'
        'কুরআনের অনেক সূরায় সামুদ জাতির উল্লেখ আছে, যেমন আল-আরাফ (৭:৭৩–৭৯), হুদ (১১:৬১–৬৮), আশ-শুআরা (২৬:১৪১–১৫৯), আন-নামল (২৭:৪৫–৫৩), আল-কামার (৫৪:২৩–৩১) ও আশ-শামস (৯১:১১–১৫)। তাদের নবী ছিলেন সালিহ আলাইহিস সালাম। আল্লাহ বলেছেন, তিনি তাদেরই ভাই ছিলেন (৭:৭৩), তারা তাঁকে ভালোভাবে চিনত। সামুদ জাতিকে আদ জাতির পরে স্থান দেওয়া হয়েছে (৭:৭৪)। আদ ও সামুদের সময়কাল নিয়ে ইতিহাসবিদদের মধ্যে মতভেদ রয়েছে। কুরআন সুনির্দিষ্ট তারিখ দেয়নি।\n\n'
        'পাহাড়ে ঘর\n'
        'সূরা আল-আরাফে সালিহ আলাইহিস সালামের ভাষায় আল্লাহর অনুগ্রহ স্মরণ করানো হয়েছে: «তোমরা সমভূমিতে প্রাসাদ বানাও, আর পাহাড় কেটে ঘর নির্মাণ করো» (সূরা আল-আরাফ, ৭:৭৪)। লক্ষ্য করুন, আল্লাহ তাদের দক্ষতাকে অস্বীকার করেননি। এগুলোকে নিয়ামত বলে স্মরণ করিয়েছেন। সমস্যাটি ছিল শিল্পে নয়, শোকরের অভাবে।\n\n'
        'আপনার জন্য প্রশ্ন: আপনার কোন দক্ষতা বা সাফল্য নিয়ে আপনি একটু বেশি নিরাপদ অনুভব করেন, যেন এটিই সবকিছু রক্ষা করবে?\n\n'
        'সালিহ আলাইহিস সালামের দাওয়াত\n'
        'কুরআন বলে, তিনি তাঁর জাতিকে বললেন, হে আমার জাতি, আল্লাহর ইবাদত করো, তোমাদের জন্য তিনি ছাড়া আর কোনো ইলাহ নেই (সূরা আল-আরাফ, ৭:৭৩)। এর সঙ্গে ছিল সরল একটি আবেদন: আল্লাহকে ভয় করো এবং আমার আনুগত্য করো। আমি এর জন্য তোমাদের কাছে কোনো প্রতিদান চাই না (সূরা আশ-শুআরা, ২৬:১৪২–১৪৫)। তিনি সম্পদ বা ক্ষমতা চাননি, কেবল সত্যের দাওয়াত দিয়েছিলেন।\n\n'
        'নিদর্শন: উটনী\n'
        'জাতি নিদর্শন চাইলে তিনি বললেন, এটি আল্লাহর উটনী, তোমাদের জন্য নিদর্শন (সূরা আল-আরাফ, ৭:৭৩)। কুরআনে এটি বারবার «নাকাতুল্লাহ» বা আল্লাহর উটনী হিসেবে উল্লেখ আছে। এটি কীভাবে এলো, তার বিস্তারিত বর্ণনা কুরআনে নেই। অনেক তাফসিরে পাহাড় থেকে উটনী বের হওয়ার গল্প আছে, যার সূত্র নিয়ে মুহাদ্দিসদের মধ্যে আলোচনা আছে। আমরা এখানে শুধু কুরআনের উল্লেখটুকু বলব: এটি ছিল একটি সুস্পষ্ট নিদর্শন।\n\n'
        'পানির ভাগ\n'
        'সূরা আশ-শুআরায় আছে: «সে বলল, এটি একটি উটনী। এর জন্য নির্দিষ্ট দিনে পানি পানের অধিকার, আর তোমাদের জন্য নির্দিষ্ট দিনে পানি পানের অধিকার» (সূরা আশ-শুআরা, ২৬:১৫৫)। এটি একটি বিস্ময়কর নীতি: সীমিত পানির উৎস, আর সবার জন্য ন্যায্য বণ্টন। আজকের পরিভাষায় এটি জল-অধিকারের আলোচনা।\n\n'
        'কিছুই নিষিদ্ধ ছিল না, শুধু ভাগ\n'
        'তাদের বলা হয়েছিল, একে কষ্ট দিয়ো না, নইলে কঠিন শাস্তি তোমাদের গ্রাস করবে (৭:৭৩)। আল্লাহর জমিতে খেতে দাও, আর একে মন্দভাবে স্পর্শ করো না। পরীক্ষাটি ছিল সহজ: ন্যায্য ভাগাভাগি মেনে নেওয়া। কিন্তু অহংকার সহজ জিনিসকেও কঠিন করে ফেলে। আপনি কি আজ কারও ন্যায্য অধিকার, সময়, সম্মান বা ক্ষমা দিতে দেরি করছেন?',
    previewEn:
        'Towering stone facades stand carved into the desert cliffs. Whoever sculpted them must have felt untouchable—yet the Quran tells of a people who carved homes in mountains that could not protect them. Who were they?',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we explore the story of Ashabul Hijr and the people of Thamud—bringing together the Quran, authentic Hadith, archaeology, and geology.\n\n'
        'Surah Al-Hijr (15:80–82) recalls that the companions of Al-Hijr rejected the messengers, turned away from clear signs, and carved dwellings out of mountains thinking themselves secure. Thamud appears across multiple Surahs (7:73–79, 11:61–68, 26:141–159, 27:45–53, 54:23–31, 91:11–15). Their prophet, Salih (peace be upon him), was one of their own—asking no reward, only worship of Allah and gratitude. Notice Allah did not fault their craftsmanship in building palaces and rock homes (7:74); the flaw lay in arrogance and ingratitude.\n\n'
        'When they asked for a sign, Allah sent the she-camel (“Naqatullah”). We stick faithfully to what the Quran confirms without asserting disputed extra details. The test was remarkably fair: shared turns at limited desert water (26:155)—an early moral principle of equitable water rights. Pride turns even simple fairness into resentment.',
    verses: [
      QsQuranVerse(
        arabic: 'وَلَقَدْ كَذَّبَ أَصْحَابُ الْحِجْرِ الْمُرْسَلِينَ',
        transliterationBn: 'ওয়া লাকাদ কাযযাবা আসহাবুল হিজরিল মুরসালিন।',
        meaningBn: 'আর অবশ্যই হিজরবাসীরা রাসূলদের মিথ্যা বলেছিল।',
        meaningEn: 'And certainly did the companions of Al-Hijr deny the messengers.',
        reference: 'সূরা আল-হিজর ১৫:৮০',
        referenceEn: 'Surah Al-Hijr 15:80',
      ),
      QsQuranVerse(
        arabic: 'وَتَتَّخِذُونَ مِن سُهُولِهَا قُصُورًا وَتَنْحِتُونَ الْجِبَالَ بُيُوتًا',
        transliterationBn:
            'ওয়া তাত্তাখিযূনা মিন সুহূলিহা কুসূরাওঁ ওয়া তানহিতূনাল জিবালা বুইউতা।',
        meaningBn: 'তোমরা সমভূমিতে প্রাসাদ বানাও, আর পাহাড় কেটে ঘর নির্মাণ করো।',
        meaningEn:
            'And you take for yourselves palaces from its plains and carve from the mountains, homes.',
        reference: 'সূরা আল-আরাফ ৭:৭৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-A’raf 7:74 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'قَالَ هَٰذِهِ نَاقَةٌ لَّهَا شِرْبٌ وَلَكُمْ شِرْبُ يَوْمٍ مَّعْلُومٍ',
        transliterationBn:
            'কালা হাযিহী নাকাতুল লাহা শিরবুওঁ ওয়া লাকুম শিরবু ইয়াওমিম মা‘লূম।',
        meaningBn:
            'সে বলল, এটি একটি উটনী। এর জন্য নির্দিষ্ট দিনে পানি পানের অধিকার, আর তোমাদের জন্য নির্দিষ্ট দিনে পানি পানের অধিকার।',
        meaningEn:
            'He said, “This is a she-camel. For her is a [time of] drink, and for you is a [time of] drink on a known day.”',
        reference: 'সূরা আশ-শুআরা ২৬:১৫৫',
        referenceEn: 'Surah Ash-Shu’ara 26:155',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_hijr_ch2',
    number: 2,
    titleKey: 'qs_doc_hijr_ch2_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_hijr_ch2_oasis.jpg',
    previewBn:
        'শহরের নয়জন দলপতি গোপনে শপথ করেছিল সালিহ আলাইহিস সালাম ও তাঁর পরিবারের বিরুদ্ধে। আর অন্যদিকে প্রত্নতত্ত্ব ও সহিহ হাদিস আজ আল-হিজর সম্পর্কে কী সাক্ষ্য দেয়?',
    bodyBn:
        'শহরের নয়জন\n'
        'সূরা আন-নামলে বলা হয়েছে: «আর সেই শহরে নয়জন দলপতি ছিল, যারা পৃথিবীতে বিপর্যয় সৃষ্টি করত এবং সংস্কার করত না» (সূরা আন-নামল, ২৭:৪৮)। তারা পরস্পর শপথ করল, আমরা রাতের বেলা সালিহ ও তাঁর পরিবারের ওপর আক্রমণ করব (২৭:৪৯)। এরপর তারা তাঁর অভিভাবককে বলবে, আমরা তাঁর পরিবারের হত্যার সময় উপস্থিত ছিলাম না। কুরআন বলছে, তারা চক্রান্ত করল, আমিও চক্রান্ত করলাম, অথচ তারা টের পেল না (২৭:৫০)।\n\n'
        'উটনী হত্যা ও তিন দিনের অবকাশ\n'
        'সূরা আশ-শামসে সংক্ষেপে বলা হয়েছে, তাদের সবচেয়ে হতভাগ্য লোকটি উঠে দাঁড়াল (৯১:১২)। তারা উটনীকে কেটে ফেলল। আর সালিহ আলাইহিস সালাম তাদের বললেন, তোমরা নিজেদের ঘরে আর তিন দিন ভোগ করে নাও। এটি এমন এক প্রতিশ্রুতি, যা মিথ্যা হবে না (সূরা হুদ, ১১:৬৫)। লক্ষ্য করুন, আল্লাহ তিন দিনের সুযোগ দিয়েছেন। তাওবার দরজা শেষ মুহূর্ত পর্যন্ত খোলা ছিল।\n\n'
        'শাস্তি ও শেষ কথা\n'
        'শাস্তি সম্পর্কে কুরআনে কয়েকটি শব্দ এসেছে: «রাজফাহ» বা কম্পন (৭:৭৮), «সাইহা» বা বিকট আওয়াজ (১১:৬৭, ১৫:৮৩), আর «তাগিয়া» বা সীমালঙ্ঘনকারী আঘাত (৬৯:৫)। ফলে তারা নিজ নিজ ঘরে নিষ্প্রাণ হয়ে পড়ে রইল। এসব শব্দ একই ঘটনার বিভিন্ন দিক বর্ণনা করে কি না, তা নিয়ে মুফাসসিরদের ব্যাখ্যা আছে। আমরা কোনো বৈজ্ঞানিক নাম বসিয়ে দেব না, যা কুরআন নিজে বলেনি। সালিহ আলাইহিস সালাম চলে যাওয়ার আগে বললেন: «আমি তো তোমাদের কাছে আমার রবের বার্তা পৌঁছে দিয়েছি এবং তোমাদের কল্যাণ কামনা করেছি, কিন্তু তোমরা কল্যাণকামীদের পছন্দ করো না» (সূরা আল-আরাফ, ৭:৭৯)।\n\n'
        'আপনার জন্য প্রশ্ন: যে মানুষটি আপনাকে সত্য কথা বলে, আপনি কি তাকে বিরক্তির চোখে দেখেন? আজ একজন উপদেশদাতার কথা ভাবুন, যাঁকে আপনি এড়িয়ে চলছেন।\n\n'
        'আল-হিজর বা হেগরা: প্রত্নতত্ত্বের সাক্ষ্য\n'
        'সৌদি আরবের আল-উলার কাছে অবস্থিত আল-হিজর, যা পশ্চিমা সূত্রে হেগরা নামে পরিচিত, ২০০৮ সালে ইউনেস্কোর বিশ্ব ঐতিহ্য তালিকায় স্থান পায়। এটি সৌদি আরবের প্রথম বিশ্ব ঐতিহ্যস্থল। সেখানে পাথর কেটে বানানো বহু সমাধি আছে, যার সংখ্যা প্রায় ১০০-র বেশি বলে গণনা করা হয়। এগুলো সাধারণত নাবাতীয় সভ্যতার সঙ্গে সম্পর্কিত। সমাধির কিছু শিলালিপিতে তারিখ পাওয়া যায়, যা খ্রিস্টপূর্ব প্রথম শতাব্দী থেকে খ্রিস্টীয় প্রথম শতাব্দীর মধ্যে পড়ে।\n\n'
        'এসব সমাধি কি সামুদ জাতির ঘর? সৎভাবে বলতে গেলে, এ বিষয়ে ভিন্নমত রয়েছে:\n'
        '১. প্রত্নতাত্ত্বিকদের মূলধারার মত হলো, এই দৃশ্যমান সমাধিগুলো নাবাতীয় যুগের, অর্থাৎ অনেক পরের।\n'
        '২. কিছু গবেষক বলেন, হিজর অঞ্চলে সামুদের বসতি ছিল, কিন্তু এখন দৃশ্যমান স্থাপনা তাদের নিজের নির্মাণ নয়।\n'
        '৩. কিছু লেখক নাবাতীয় স্থাপত্যকে কুরআনের বর্ণনার সঙ্গে মেলাতে চান। এর সপক্ষে চূড়ান্ত প্রমাণ নেই।\n'
        '৪. সামুদ নামের উল্লেখ আরও পুরোনো সূত্রেও আছে। আসিরীয় সম্রাট দ্বিতীয় সারগনের লিপিতে (খ্রিস্টপূর্ব ৮ম শতাব্দী) «তামুদ» নামের একটি আরব গোষ্ঠীর উল্লেখ পাওয়া যায় বলে গবেষকেরা বলেন। গ্রিক ও রোমান লেখকেরাও «তামুদাই»-এর কথা লিখেছেন। এগুলো কুরআনের সামুদের সঙ্গে হুবহু এক কি না, তা নিয়ে আলোচনা আছে।\n'
        '৫. «সামুদি» লিপি বলে যে শিলালিপিগুলো পরিচিত, তা আধুনিক গবেষকদের দেওয়া একটি শ্রেণিগত নাম। সব লিপি কুরআনে বর্ণিত সামুদ জাতির লেখা, এমন কথা বলার সুযোগ নেই।\n\n'
        'তাই সতর্ক ভাষায় বলা যায়: প্রত্নতত্ত্ব সামুদ নামের একটি আরব জনগোষ্ঠীর অস্তিত্ব সমর্থন করে, কিন্তু কুরআনে বর্ণিত শাস্তির ঘটনাকে নির্দিষ্ট কোনো স্থাপনার সঙ্গে নিশ্চিতভাবে যুক্ত করতে পারে না।\n\n'
        'সহিহ হাদিসে হিজরের কথা\n'
        'সহিহ বুখারি ও সহিহ মুসলিমে বর্ণিত হয়েছে, নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম তাবুক অভিযানের পথে হিজরে পৌঁছালে সাহাবিদের বললেন, যারা নিজেদের ওপর জুলুম করেছে, তাদের বসতিতে কান্নারত অবস্থা ছাড়া প্রবেশ করো না, নইলে তাদের ওপর যা এসেছিল, তা তোমাদের ওপরও আসতে পারে। তিনি মাথা ঢেকে দ্রুত গতিতে সেখান থেকে চলে গিয়েছিলেন (বুখারি: ৪৪১৯, মুসলিম: ২৯৮০)। সাহাবিদের সেখানে পানি পান করা বা সেই পানিতে আটা মাখানো নিয়েও তিনি নির্দেশনা দিয়েছিলেন। বিস্তারিত বর্ণনার শব্দ বিভিন্ন গ্রন্থে একটু ভিন্ন, তাই আলেমের কাছ থেকে যাচাই করে নিন। এখানে শিক্ষা হলো, কৌতূহলের চেয়েও বড় বিষয় হলো ভীতি ও শিক্ষা।',
    previewEn:
        'Nine conspirators swore a secret oath against Prophet Salih and his family—while centuries later, UNESCO-listed Hegra and authentic Hadith offer quiet, sobering testimony.',
    bodyEn:
        'Surah An-Naml (27:48–50) tells of nine corrupt leaders plotting secretly against Prophet Salih—yet Allah’s plan prevailed. When the most wretched among them killed the she-camel, they were still given three days (11:65)—showing the door of repentance remained open till the final hour.\n\n'
        'The Quran describes the punishment using terms such as Rajfah (tremor, 7:78), Sayhah (mighty blast, 11:67 & 15:83), and Taghiyah (overwhelming strike, 69:5). Before departing, Salih spoke with deep sadness: “I had conveyed to you the message of my Lord and advised you, but you do not like advisors” (7:79).\n\n'
        'Archaeological honesty: Al-Hijr (Hegra) near Al-Ula became Saudi Arabia’s first UNESCO World Heritage Site in 2008. Mainstream archaeologists date its 100+ monumental rock-cut tombs to the Nabataean era (1st century BCE–1st century CE), far later than Thamud—though older Assyrian, Greek, and Roman sources do mention a “Tamud” / “Thamudaei” people. Meanwhile, authentic Hadith (Sahih al-Bukhari 4419, Sahih Muslim 2980) reminds us the Prophet (peace be upon him) hurried past Al-Hijr covering his head, teaching reflection and humility over idle sightseeing.',
    verses: [
      QsQuranVerse(
        arabic:
            'وَكَانَ فِي الْمَدِينَةِ تِسْعَةُ رَهْطٍ يُفْسِدُونَ فِي الْأَرْضِ وَلَا يُصْلِحُونَ',
        transliterationBn:
            'ওয়া কানা ফিল মাদিনাতি তিসআতু রাহতিই ইউফসিদূনা ফিল আরদি ওয়া লা ইউসলিহূন।',
        meaningBn:
            'আর সেই শহরে নয়জন দলপতি ছিল, যারা পৃথিবীতে বিপর্যয় সৃষ্টি করত এবং সংস্কার করত না।',
        meaningEn:
            'And there were in the city nine family heads causing corruption in the land and not amending.',
        reference: 'সূরা আন-নামল ২৭:৪৮',
        referenceEn: 'Surah An-Naml 27:48',
      ),
      QsQuranVerse(
        arabic:
            'لَقَدْ أَبْلَغْتُكُمْ رِسَالَةَ رَبِّي وَنَصَحْتُ لَكُمْ وَلَٰكِن لَّا تُحِبُّونَ النَّاصِحِينَ',
        transliterationBn:
            'লাকাদ আবলাগতুকুম রিসালাতা রাব্বি ওয়া নাসাহতু লাকুম, ওয়া লাকিল্লা তুহিব্বূনান নাসিহিন।',
        meaningBn:
            'আমি তো তোমাদের কাছে আমার রবের বার্তা পৌঁছে দিয়েছি এবং তোমাদের কল্যাণ কামনা করেছি, কিন্তু তোমরা কল্যাণকামীদের পছন্দ করো না।',
        meaningEn:
            'I had already conveyed to you the message of my Lord and advised you, but you do not like advisors.',
        reference: 'সূরা আল-আরাফ ৭:৭৯ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-A’raf 7:79 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_hijr_ch3',
    number: 3,
    titleKey: 'qs_doc_hijr_ch3_title',
    readMinutes: 7,
    coverAssetPath: 'assets/images/doc_hijr_ch3_erosion.jpg',
    previewBn:
        'আল-হিজরের বেলেপাথর আমাদের এক গভীর রূপক শেখায়: মানুষ যে শক্ত পাথরে নিজের নিরাপত্তা খোঁজে, বাতাস ও সময় একদিন তাকেও ক্ষইয়ে দেয়। আসল আশ্রয় কোথায়?',
    bodyBn:
        'পাথর ও ক্ষয়\n'
        'আল-হিজরের পাথর মূলত বেলেপাথর। বেলেপাথর নরম, খোদাই করা সহজ, কিন্তু বাতাস, বালু ও তাপের কারণে তা ধীরে ধীরে ক্ষয়ে যায়। সংরক্ষণকারী বিশেষজ্ঞদের মতে, এই এলাকার বহু স্থাপনা ক্ষয় ও ভাঙনের ঝুঁকিতে আছে। এখানে একটি গভীর রূপক লুকিয়ে আছে: মানুষ যে শক্ত পাথরে নিজের নিরাপত্তা খোঁজে, সময় তাকেও ক্ষইয়ে দেয়।\n\n'
        'কম্পন ও বিকট আওয়াজ: বিজ্ঞানের ভাষায়\n'
        'কুরআনের শাস্তির বর্ণনায় «রাজফাহ» ও «সাইহা»-র উল্লেখ আছে। কোনো কোনো আধুনিক লেখক এগুলোকে ভূমিকম্প বা শব্দতরঙ্গের সঙ্গে মেলান। এটি একটি অনুমান। এ ধরনের ব্যাখ্যার নিশ্চিত প্রমাণ নেই, আর কুরআনের বর্ণিত ঘটনাকে কেবল প্রাকৃতিক দুর্যোগে সীমাবদ্ধ করার দরকারও নেই। বিশ্বাসীর দৃষ্টিতে প্রাকৃতিক মাধ্যমও আল্লাহর নির্ধারিত ব্যবস্থার অংশ।\n\n'
        'পানি ও সম্পদের বণ্টন\n'
        'আমরা উটনীর পানির ভাগের কথা পড়েছি। আজকের পৃথিবীতে পানির সংকট, নদীর পানি নিয়ে বিরোধ, ভূগর্ভস্থ পানির অতিব্যবহার—এসবই একই প্রশ্নের নতুন রূপ: সীমিত সম্পদ কীভাবে ন্যায্যভাবে ভাগ হবে? কুরআনের এই গল্প আমাদের শেখায়, সম্পদ বণ্টনে ন্যায্যতা ও সংযম না থাকলে সমাজে বিশৃঙ্খলা আসে।\n\n'
        'দক্ষতা, বিনয় ও ছাত্র-জীবন\n'
        'সামুদ জাতি দক্ষ শিল্পী ও প্রকৌশলী ছিল। আজকের মানুষও প্রযুক্তিতে অগ্রসর। কিন্তু কুরআনের মূল প্রশ্ন আজও বদলায়নি: দক্ষতা কি আমাদের কৃতজ্ঞ করছে, নাকি অহংকারী? আল্লাহ বলেছেন: «তারা যা অর্জন করত, তা তাদের কোনো কাজে আসেনি» (সূরা আল-হিজর, ১৫:৮৪)। একজন ছাত্রের জন্য অর্জন মানে ভালো ফলাফল। এতে কোনো দোষ নেই। তবে ফলাফল যতই ভালো হোক, তা আপনার মূল্য বা ভবিষ্যতের একমাত্র নিশ্চয়তা নয়। আপনি চেষ্টা করুন, দোয়া করুন, আর ফল আল্লাহর ওপর ছেড়ে দিন।\n\n'
        'পাঁচটি শিক্ষা\n'
        '১. দক্ষতা নিয়ামত, কিন্তু অহংকার সেই নিয়ামত নষ্ট করে।\n'
        '২. সীমিত সম্পদ ন্যায়ভাবে ভাগ করতে হবে।\n'
        '৩. উপদেশদাতাকে অবহেলা করলে ক্ষতি নিজেরই।\n'
        '৪. আল্লাহ শেষ মুহূর্ত পর্যন্ত তাওবার সুযোগ দেন।\n'
        '৫. নিরাপত্তা পাথরে নয়, আল্লাহর আশ্রয়ে।\n\n'
        'আত্মসমালোচনা\n'
        '১. আমি কি কোনো উপদেশ শুনে বিরক্ত হয়েছি, যা আসলে সত্য ছিল?\n'
        '২. আমি কি কারও ন্যায্য অধিকার দিতে গড়িমসি করছি?\n'
        '৩. আমার জীবনের «পাহাড়ের ঘর» কোনটি, যাকে আমি সবচেয়ে নিরাপদ ভাবি?\n\n'
        'আজকের আমল\n'
        'আজ কারও একটি ছোট হক আদায় করুন: ঋণ ফেরত, কৃতজ্ঞতা জানানো বা ক্ষমা চাওয়া। আর রাতে আল-হিজরের ১৫:৮৪ আয়াতটি অর্থসহ পড়ে ভাবুন, কোন অর্জন আপনাকে আল্লাহর কাছ থেকে দূরে সরাচ্ছে কি না।\n\n'
        'পরীক্ষার জন্য দোয়া\n'
        '«হে আমার রব, আমার জ্ঞান বাড়িয়ে দিন» (সূরা ত্বহা, ২০:১১৪)।\n\n'
        'শেষ দোয়া\n'
        'হে আল্লাহ, আপনি আমাদের নিয়ামত দিয়েছেন, আমাদের কৃতজ্ঞ করুন। আমাদের অন্তর থেকে অহংকার দূর করুন। আমাদের উপদেশ শোনার ও তা মানার তাওফিক দিন। যারা আমাদের ভুলগুলো দেখিয়ে দেয়, তাদের প্রতি আমাদের হৃদয় নরম করুন। আমাদের পরীক্ষা সহজ করুন, আমাদের পড়া মনে রাখার শক্তি দিন, আমাদের পরিবারকে নিরাপদ রাখুন। আমাদের গুনাহ ক্ষমা করুন, আর আপনার আশ্রয়ে আমাদের শেষ পরিণতি উত্তম করুন। আমিন, ইয়া রাব্বাল আলামিন।',
    previewEn:
        'Sandstone yields gently to wind, sand, and heat—reminding us that the very stone where people seek permanence erodes with time. True refuge lies only with Allah.',
    bodyEn:
        'Al-Hijr’s facades are carved from sandstone—easy to shape, yet vulnerable to centuries of wind, heat, and erosion. Even stone fortifications wear away. While some writers link Quranic terms like Rajfah and Sayhah to earthquakes or shockwaves, honest faith avoids reducing revelation to conjecture.\n\n'
        'The story returns directly to our lives: fair sharing of limited water and resources, humility in our skills and exam results, and valuing sincere advisors. As Surah Al-Hijr (15:84) reminds us: “And what they used to earn did not avail them.” Five lasting lessons: skill needs gratitude; resources need justice; listen to honest advice; repentance stays open till the end; and real safety lives with Allah, not stone.\n\n'
        'Closing prayer: O Allah, make us grateful, remove arrogance from our hearts, soften us toward sincere counsel, ease our exams and strengthen our memory, protect our families, forgive our sins, and grant us a blessed ending in Your refuge. Ameen, Ya Rabbal ‘Alameen.',
    verses: [
      QsQuranVerse(
        arabic: 'فَمَا أَغْنَىٰ عَنْهُم مَّا كَانُوا يَكْسِبُونَ',
        transliterationBn: 'ফামা আগনা আনহুম মা কানূ ইয়াকসিবূন।',
        meaningBn: 'তারা যা অর্জন করত, তা তাদের কোনো কাজে আসেনি।',
        meaningEn: 'And what they used to earn did not avail them.',
        reference: 'সূরা আল-হিজর ১৫:৮৪',
        referenceEn: 'Surah Al-Hijr 15:84',
      ),
      QsQuranVerse(
        arabic: 'رَّبِّ زِدْنِي عِلْمًا',
        transliterationBn: 'রাব্বি যিদনী ইলমা।',
        meaningBn: 'হে আমার রব, আমার জ্ঞান বাড়িয়ে দিন।',
        meaningEn: 'My Lord, increase me in knowledge.',
        reference: 'সূরা ত্বহা ২০:১১৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Ta-Ha 20:114 (excerpt)',
      ),
    ],
  ),
];

const List<QsDocumentaryChapter> _kSulaimanChapters = [
  QsDocumentaryChapter(
    id: 'qs_sulaiman_ch1',
    number: 1,
    titleKey: 'qs_doc_sulaiman_ch1_title',
    readMinutes: 10,
    coverAssetPath: 'assets/images/doc_sulaiman_ch1_wisdom.jpg',
    previewBn:
        'যে শিশু নবীর ঘরে জন্ম নিয়েছিল, সে একদিন এমন রাজ্যের অধিকারী হলো, যেখানে বাতাস, জিন, পাখি এমনকি পিঁপড়ার ভাষাও তার সামনে উন্মুক্ত। কিন্তু সবকিছু পেয়েও তাঁর মুখে কোন কথাটি সবচেয়ে বেশি শোনা যেত? সেই উত্তরই আজকের গল্পের শুরু।',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ শুরু করছি নবী সুলাইমান আলাইহিস সালামের পূর্ণাঙ্গ জীবনকথা: শৈশব থেকে মৃত্যু পর্যন্ত, কুরআন, সহিহ হাদিস ও ইতিহাসের আলোকে।\n\n'
        'কীভাবে পড়বেন এই সিরিজ\n'
        'প্রতিটি তথ্যের উৎসের মান আমরা আলাদা করে বলব:\n'
        '১. কুরআনে সুস্পষ্ট: নিশ্চিত।\n'
        '২. সহিহ হাদিসে: নিশ্চিত, সূত্রসহ।\n'
        '৩. ঐতিহাসিক বা ইসরাঈলি বর্ণনা: ভিন্নমত আছে, আমরা সতর্কতার সঙ্গে উল্লেখ করব। যেসব বর্ণনা নবীর মর্যাদার পরিপন্থী, সেগুলো আমরা গ্রহণ করব না।\n\n'
        'তিনি কে ছিলেন\n'
        'সুলাইমান আলাইহিস সালাম ছিলেন নবী দাউদ আলাইহিস সালামের পুত্র। কুরআন বলছে: «আর আমি দাউদকে সুলাইমান দান করলাম। কতই না উত্তম বান্দা, নিশ্চয়ই সে আল্লাহর অভিমুখী» (সূরা সাদ, ৩৮:৩০)। «আওওয়াব» মানে বারবার আল্লাহর দিকে ফিরে আসা। এই একটি শব্দে তাঁর চরিত্রের সারকথা।\n\n'
        'জ্ঞানের প্রথম স্বীকৃতি\n'
        'কুরআন আরও বলছে: «আমি দাউদ ও সুলাইমানকে জ্ঞান দিয়েছিলাম। তাঁরা বলেছিলেন, সমস্ত প্রশংসা আল্লাহর, যিনি আমাদের তাঁর অনেক মুমিন বান্দার ওপর শ্রেষ্ঠত্ব দিয়েছেন» (সূরা আন-নামল, ২৭:১৫)। লক্ষ্য করুন, জ্ঞান পাওয়ার পর প্রথম প্রতিক্রিয়া ছিল «আলহামদুলিল্লাহ»। এই ধারাই পুরো জীবনে দেখা যায়।\n\n'
        'জন্ম সম্পর্কে কী জানা যায়\n'
        'কুরআন বা সহিহ হাদিসে সুলাইমান আলাইহিস সালামের জন্মের তারিখ, স্থান বা জন্মের ঘটনার কোনো বিস্তারিত বিবরণ নেই। আমরা তাই এই অংশে কোনো কাহিনি বানাব না। ঐতিহাসিক ও বাইবেলীয় ঐতিহ্যে বলা হয়, তাঁর মায়ের নাম বাথশেবা। এটি ইসরাঈলি সূত্রের তথ্য, যা কুরআনে বা সহিহ হাদিসে নেই। ইতিহাসবিদেরা ধারণা করেন, তিনি আনুমানিক খ্রিস্টপূর্ব দশম শতাব্দীতে জেরুজালেম অঞ্চলে ছিলেন। এই সময়কাল নিয়েও গবেষকদের মধ্যে ভিন্নমত রয়েছে। এই নীরবতায়ও শিক্ষা আছে। কুরআন ব্যক্তির জন্মের ঘটনার চেয়ে তাঁর চরিত্র, দায়িত্ব ও আল্লাহর সঙ্গে সম্পর্ককে বেশি গুরুত্ব দিয়েছে। আপনি যে জ্ঞান বা সুযোগ পেয়েছেন, তা পেয়ে সর্বপ্রথম আপনার মুখে কী এসেছিল: গর্ব, নাকি «আলহামদুলিল্লাহ»?\n\n'
        'শস্যক্ষেতের মামলা\n'
        'সূরা আল-আম্বিয়ায় একটি বিচারের ঘটনা এসেছে। দাউদ ও সুলাইমান আলাইহিমাস সালাম একটি শস্যক্ষেত নিয়ে বিচার করছিলেন, যেখানে একদল লোকের মেষ রাতের বেলা ঢুকে ফসল নষ্ট করেছিল (২১:৭৮)। কুরআন বলছে: «আমি সুলাইমানকে এর সঠিক সমাধান বুঝিয়ে দিয়েছিলাম। আর আমি প্রত্যেককেই প্রজ্ঞা ও জ্ঞান দিয়েছিলাম» (সূরা আল-আম্বিয়া, ২১:৭৯)।\n\n'
        'বিচারটি কী ছিল, তা আয়াতে বিস্তারিত নেই। মুফাসসিরগণ বর্ণনা করেছেন, দাউদ আলাইহিস সালাম ক্ষতির পরিমাণ অনুযায়ী ক্ষেতের মালিককে মেষগুলো দিয়ে দেওয়ার রায় দিলেন। সুলাইমান আলাইহিস সালাম পরামর্শ দিলেন, মেষের মালিক ক্ষেতের যত্ন নেবে এবং তা আগের অবস্থায় ফিরিয়ে দেবে, আর ক্ষেতের মালিক ততদিন মেষের দুধ-পশম ব্যবহার করবে। তারপর যার যার জিনিস ফিরে পাবে। এটি ইবনে কাসির প্রমুখের তাফসিরে উল্লেখিত বর্ণনা, যার বিস্তারিত সূত্র নিয়ে আলোচনা আছে। লক্ষ্য করুন, আল্লাহ দাউদ আলাইহিস সালামকেও ভুল বলেননি। «কুল্লান আতাইনা হুকমাওঁ ওয়া ইলমা»—প্রত্যেককে আমি প্রজ্ঞা ও জ্ঞান দিয়েছিলাম। এখানে ভিন্ন ইজতিহাদের প্রতি সম্মান আছে। সুলাইমান ওই বিচারের সময় কত বছর বয়সী ছিলেন, তা কুরআন বা সহিহ হাদিসে নেই। অনেক বর্ণনায় তাঁকে কিশোর বলা হয়েছে, কিন্তু এটি নিশ্চিত নয়।\n\n'
        'উত্তরাধিকার\n'
        'কুরআন বলছে: «আর সুলাইমান দাউদের উত্তরাধিকারী হলো» (সূরা আন-নামল, ২৭:১৬)। এই উত্তরাধিকার কীসের? অধিকাংশ মুফাসসির বলেছেন, এটি নবুয়ত, জ্ঞান ও রাজত্বের উত্তরাধিকার। কারণ সহিহ বুখারি (৩০৯৩) ও সহিহ মুসলিমে (১৭৫৭) নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লামের হাদিস আছে, আমরা নবীগণ কাউকে সম্পদের উত্তরাধিকারী করি না, আমরা যা রেখে যাই, তা সদকা। এই ব্যাখ্যা নিয়ে কোনো কোনো মতভেদ আছে, তবে উপরের মতটিই প্রধান মত হিসেবে প্রচলিত।\n\n'
        'পাখির ভাষা\n'
        'সুলাইমান আলাইহিস সালাম বললেন: «হে মানুষ, আমাদের পাখির ভাষা শেখানো হয়েছে এবং আমাদের সবকিছু থেকে দেওয়া হয়েছে। নিশ্চয়ই এটি সুস্পষ্ট অনুগ্রহ» (সূরা আন-নামল, ২৭:১৬)। লক্ষ্য করুন, তিনি বললেন «আমাদের শেখানো হয়েছে»। নিজের কৃতিত্ব দাবি করেননি। সবকিছুকে বললেন «ফাদলুম মুবিন», সুস্পষ্ট অনুগ্রহ। আপনি যখন কোনো ভালো ফল পান, তখন কি বলেন «আমি করেছি», নাকি «আল্লাহ শিখিয়েছেন»?\n\n'
        'বাতাস ও জিন\n'
        'কুরআন বলছে, আল্লাহ সুলাইমানের জন্য বাতাসকে অধীন করে দিয়েছিলেন। সকালে তার গতি ছিল এক মাসের পথ, সন্ধ্যায়ও এক মাসের পথ (সূরা সাবা, ৩৪:১২)। আর জিনদের কিছু অংশ তাঁর সামনে কাজ করত, আল্লাহর নির্দেশে। যে তাঁর নির্দেশ অমান্য করত, তাকে জ্বলন্ত আগুনের শাস্তি আস্বাদন করানো হতো (৩৪:১২)। এই ক্ষমতার বিস্তারিত পদ্ধতি কুরআন বলেনি। আমরা কোনো কল্পনার চিত্র আঁকব না, যেমন কোনো উড়ন্ত সিংহাসনের নির্দিষ্ট আকার। এগুলো তখনকার ইসরাঈলি বর্ণনা, যার নির্ভরযোগ্য সূত্র নেই।\n\n'
        'তামার ঝরনা ও নির্মাণকাজ\n'
        'আল্লাহ বলছেন: «আর আমি তাঁর জন্য গলিত তামার এক ঝরনা প্রবাহিত করলাম। আর জিনদের মধ্য থেকে কেউ কেউ তাঁর রবের অনুমতিতে তাঁর সামনে কাজ করত» (সূরা সাবা, ৩৪:১২)। পরের আয়াতে তাদের কাজের কথা আছে: সুউচ্চ প্রাসাদ বা উপাসনার স্থান, ভাস্কর্য বা প্রতিকৃতি, হাউজের মতো বড় পাত্র, আর স্থির রাখা বিশাল ডেগ (৩৪:১৩)। «কিতর» শব্দের ব্যাখ্যায় কেউ বলেছেন গলিত তামা, আর «আইন» মানে ঝরনা। এর ব্যাখ্যা নিয়ে একাধিক মত আছে।\n\n'
        'এখানে প্রত্নতত্ত্বের একটি সম্ভাব্য ক্ষেত্র আছে। জর্ডানের খিরবাত আন-নাহাসে প্রাচীন তামা গলানোর বৃহৎ শিল্পকেন্দ্রের প্রমাণ পাওয়া গেছে, যার কাল নিয়ে গবেষকেরা খ্রিস্টপূর্ব দশম-নবম শতাব্দীর আলোচনা করেন। এটি সুলাইমান আলাইহিস সালামের সঙ্গে সম্পর্কিত কি না, সে বিষয়ে আমরা কোনো দাবি করছি না। এই বিষয়ে গবেষকদের মধ্যে ভিন্নমত রয়েছে।\n\n'
        'পিঁপড়ার উপত্যকা\n'
        'একদিন তিনি সৈন্যদলসহ এক উপত্যকায় পৌঁছালেন। একটি পিঁপড়া বলল, হে পিঁপড়ারা, তোমরা নিজেদের বাসায় ঢুকে পড়ো, যেন সুলাইমান ও তার বাহিনী অজান্তে তোমাদের পিষে না ফেলে (সূরা আন-নামল, ২৭:১৮)। তিনি তার কথা শুনে মুচকি হাসলেন এবং বললেন: «হে আমার রব, আমাকে সামর্থ্য দিন, যেন আমি আপনার সেই নিয়ামতের শোকর আদায় করতে পারি, যা আপনি আমাকে ও আমার পিতামাতাকে দিয়েছেন, এবং এমন সৎকাজ করতে পারি, যাতে আপনি সন্তুষ্ট হন» (সূরা আন-নামল, ২৭:১৯)। বিশাল সৈন্যদলের অধিপতি একটি ক্ষুদ্র প্রাণীর সতর্কবার্তায় কান দিলেন। ক্ষমতার সঙ্গে দয়ার এই মিলনই তাঁর শাসনের সৌন্দর্য। আপনার হাতে যতটুকু ক্ষমতা আছে, সেটি কি আপনি দুর্বলদের প্রতি দয়ার সঙ্গে ব্যবহার করছেন?',
    previewEn:
        'Born into a house of prophethood, a child grew to inherit a kingdom where wind, jinn, birds, and even the speech of ants opened before him. Yet what words remained most upon his lips? That answer begins our story.',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we begin the complete story of Prophet Sulaiman (peace be upon him)—distinguishing clearly between Quranic certainty, authentic Hadith, and cautious historical reports while rejecting any narration unbecoming of prophethood.\n\n'
        'Son of Prophet Dawud (peace be upon him), the Quran describes Sulaiman as an excellent servant who turned continually to Allah (“awwab”, Surah Sad 38:30). Given knowledge alongside his father, their very first response was gratitude: “All praise is due to Allah” (Surah An-Naml 27:15). Neither the Quran nor authentic Hadith records details of his birth, focusing instead on character, responsibility, and devotion.\n\n'
        'In Surah Al-Anbiya (21:78–79), Dawud and Sulaiman judged a damaged crop field; Allah gave Sulaiman insight into an equitable solution while honoring both with wisdom and judgment. In Surah An-Naml (27:16), Sulaiman inherited Dawud—understood by most commentators as prophethood, knowledge, and rule, in harmony with Sahih al-Bukhari (3093) and Sahih Muslim (1757). Taught the speech of birds, he credited every gift purely as Allah’s manifest favor.\n\n'
        'Surah Saba (34:12–13) recounts Allah subjecting the wind, flowing a spring of molten copper (“qitr”), and assigning jinn to build sanctuaries, basins, and vast cauldrons—while avoiding unverified myths of flying thrones. Passing through the valley of the ants (27:18–19), Sulaiman smiled at a tiny creature’s care and prayed for the strength to stay grateful and righteous. True greatness marries power with gentle mercy.',
    verses: [
      QsQuranVerse(
        arabic: 'وَوَهَبْنَا لِدَاوُودَ سُلَيْمَانَ ۚ نِعْمَ الْعَبْدُ ۖ إِنَّهُ أَوَّابٌ',
        transliterationBn: 'ওয়া ওয়াহাবনা লিদাউদা সুলাইমান, নি\'মাল আবদ, ইন্নাহূ আওওয়াব।',
        meaningBn:
            'আর আমি দাউদকে সুলাইমান দান করলাম। কতই না উত্তম বান্দা, নিশ্চয়ই সে আল্লাহর অভিমুখী।',
        meaningEn:
            'And to David We gave Solomon. An excellent servant; indeed, he was one repeatedly turning back [to Allah].',
        reference: 'সূরা সাদ ৩৮:৩০',
        referenceEn: 'Surah Sad 38:30',
      ),
      QsQuranVerse(
        arabic: 'وَلَقَدْ آتَيْنَا دَاوُودَ وَسُلَيْمَانَ عِلْمًا ۖ وَقَالَا الْحَمْدُ لِلَّهِ الَّذِي فَضَّلَنَا عَلَىٰ كَثِيرٍ مِّنْ عِبَادِهِ الْمُؤْمِنِينَ',
        transliterationBn: 'ওয়া লাকাদ আতাইনা দাউদা ওয়া সুলাইমানা ইলমা, ওয়া কালাল হামদু লিল্লাহিল্লাযি ফাদ্দালানা আলা কাসিরিম মিন ইবাদিহিল মুমিনিন।',
        meaningBn:
            'আমি দাউদ ও সুলাইমানকে জ্ঞান দিয়েছিলাম। তাঁরা বলেছিলেন, সমস্ত প্রশংসা আল্লাহর, যিনি আমাদের তাঁর অনেক মুমিন বান্দার ওপর শ্রেষ্ঠত্ব দিয়েছেন।',
        meaningEn:
            'And We had certainly given to David and Solomon knowledge, and they said: Praise be to Allah, who has favored us over many of His believing servants.',
        reference: 'সূরা আন-নামল ২৭:১৫',
        referenceEn: 'Surah An-Naml 27:15',
      ),
      QsQuranVerse(
        arabic: 'فَفَهَّمْنَاهَا سُلَيْمَانَ ۚ وَكُلًّا آتَيْنَا حُكْمًا وَعِلْمًا',
        transliterationBn: 'ফাফাহহামনাহা সুলাইমান, ওয়া কুল্লান আতাইনা হুকমাওঁ ওয়া ইলমা।',
        meaningBn:
            'আমি সুলাইমানকে এর সঠিক সমাধান বুঝিয়ে দিয়েছিলাম। আর আমি প্রত্যেককেই প্রজ্ঞা ও জ্ঞান দিয়েছিলাম।',
        meaningEn:
            'And We gave understanding of it to Solomon, and to each We gave judgment and knowledge.',
        reference: 'সূরা আল-আম্বিয়া ২১:৭৯ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-Anbiya 21:79 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'يَا أَيُّهَا النَّاسُ عُلِّمْنَا مَنطِقَ الطَّيْرِ وَأُوتِينَا مِن كُلِّ شَيْءٍ ۖ إِنَّ هَٰذَا لَهُوَ الْفَضْلُ الْمُبِينُ',
        transliterationBn:
            'ইয়া আইয়্যুহান নাসু উল্লিমনা মানতিকাত তাইরি ওয়া উতিনা মিন কুল্লি শাইয়ি, ইন্না হাযা লাহুয়াল ফাদলুল মুবিন।',
        meaningBn:
            'হে মানুষ, আমাদের পাখির ভাষা শেখানো হয়েছে এবং আমাদের সবকিছু থেকে দেওয়া হয়েছে। নিশ্চয়ই এটি সুস্পষ্ট অনুগ্রহ।',
        meaningEn:
            'O people, we have been taught the language of birds, and we have been given from all things. Indeed, this is evident bounty.',
        reference: 'সূরা আন-নামল ২৭:১৬ (আয়াতের অংশ)',
        referenceEn: 'Surah An-Naml 27:16 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'وَأَسَلْنَا لَهُ عَيْنَ الْقِطْرِ ۖ وَمِنَ الْجِنِّ مَن يَعْمَلُ بَيْنَ يَدَيْهِ بِإِذْنِ رَبِّهِ',
        transliterationBn:
            'ওয়া আসালনা লাহূ আইনাল কিতর, ওয়া মিনাল জিন্নি মান ইয়ামালু বাইনা ইয়াদাইহি বিইযনি রাব্বিহ।',
        meaningBn:
            'আর আমি তাঁর জন্য গলিত তামার এক ঝরনা প্রবাহিত করলাম। আর জিনদের মধ্য থেকে কেউ কেউ তাঁর রবের অনুমতিতে তাঁর সামনে কাজ করত।',
        meaningEn:
            'And We made flow for him a spring of [liquid] copper. And among the jinn were those who worked for him by the permission of his Lord.',
        reference: 'সূরা সাবা ৩৪:১২ (আয়াতের অংশ)',
        referenceEn: 'Surah Saba 34:12 (excerpt)',
      ),
      QsQuranVerse(
        arabic:
            'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَىٰ وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ',
        transliterationBn:
            'রাব্বি আউযি‘নি আন আশকুরা নি‘মাতাকাল্লাতি আন‘আমতা আলাইয়া ওয়া আলা ওয়ালিদাইয়া ওয়া আন আ‘মালা সালিহান তারদাহু।',
        meaningBn:
            'হে আমার রব, আমাকে সামর্থ্য দিন, যেন আমি আপনার সেই নিয়ামতের শোকর আদায় করতে পারি, যা আপনি আমাকে ও আমার পিতামাতাকে দিয়েছেন, এবং এমন সৎকাজ করতে পারি, যাতে আপনি সন্তুষ্ট হন।',
        meaningEn:
            'My Lord, enable me to be grateful for Your favor which You have bestowed upon me and upon my parents and to do righteousness of which You approve.',
        reference: 'সূরা আন-নামল ২৭:১৯ (আয়াতের অংশ)',
        referenceEn: 'Surah An-Naml 27:19 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_sulaiman_ch2',
    number: 2,
    titleKey: 'qs_doc_sulaiman_ch2_title',
    readMinutes: 8,
    coverAssetPath: 'assets/images/doc_sulaiman_ch2_courtyard.jpg',
    previewBn:
        'সূরা সাদে দ্রুতগামী ঘোড়ার ঘটনা, সহিহ বুখারির «ইনশাআল্লাহ» হাদিস এবং ভুলের পরপরই সুলাইমান আলাইহিস সালামের তাওবার দোয়া—সঙ্গে বাইতুল মাকদিস, সাবার রাণী ও দুই মহিলার বিখ্যাত বিচার।',
    bodyBn:
        'ঘোড়ার ঘটনা\n'
        'সূরা সাদে একটি ঘটনার উল্লেখ আছে: বিকেলে তাঁর সামনে দ্রুতগামী উৎকৃষ্ট ঘোড়া পেশ করা হলো। তিনি বললেন, আমি সম্পদের ভালোবাসায় আমার রবের স্মরণ থেকে গাফেল হয়ে পড়লাম, যতক্ষণ না সূর্য পর্দার আড়ালে চলে গেল (৩৮:৩১–৩২)। আয়াতের শেষ অংশের ব্যাখ্যা নিয়ে মুফাসসিরদের দুটি প্রধান মত আছে। একটি হলো, তিনি ঘোড়াগুলো দেখে আসরের নামাজ বা যিকির ভুলে গিয়েছিলেন। আরেকটি হলো, তিনি ঘোড়াগুলোর প্রতি মনোযোগ দিয়ে আল্লাহর জন্য তা পরিদর্শন করছিলেন। আমরা কোনো একটিকে চূড়ান্ত বলছি না। যে বিষয়টি স্পষ্ট তা হলো, তাঁর প্রতিক্রিয়া ছিল অনুশোচনা, ঔদ্ধত্য নয়।\n\n'
        'ইনশাআল্লাহর হাদিস\n'
        'সহিহ বুখারির ৩৪২৪ নম্বর হাদিসে (এবং সহিহ মুসলিম ১৬৫৪-তে) এসেছে, নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম বলেছেন, সুলাইমান আলাইহিস সালাম বলেছিলেন, আজ রাতে আমি আমার সব স্ত্রীর কাছে যাব, প্রত্যেকে একজন করে অশ্বারোহী যোদ্ধা জন্ম দেবে, যারা আল্লাহর পথে জিহাদ করবে। তাঁর সঙ্গী বলল, ইনশাআল্লাহ বলুন। তিনি বললেন না। ফলে একজন ছাড়া কেউ গর্ভধারণ করল না, আর সে একটি অর্ধেক মানুষ জন্ম দিল। নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম বললেন, যদি তিনি ইনশাআল্লাহ বলতেন, তবে তাঁর আশা পূর্ণ হতো এবং তা তাঁর প্রয়োজন পূরণ করত। বিভিন্ন বর্ণনায় স্ত্রীর সংখ্যা ষাট, সত্তর, নব্বই বা একশো বলা হয়েছে। তাই আমরা সুনির্দিষ্ট কোনো সংখ্যা নিশ্চিত করে বলছি না। এই ঘটনা আমাদের শেখায়, শ্রেষ্ঠ নবীও পরিকল্পনার সঙ্গে «ইনশাআল্লাহ» বলতে ভুলে গেলে তার ফল পান। আপনার পরীক্ষার পরিকল্পনাতেও এটি প্রযোজ্য: পরিকল্পনা করুন, আর ফল আল্লাহর ওপর ছাড়ুন।\n\n'
        'সিংহাসনের ওপর দেহ ও সতর্কতা\n'
        'কুরআন বলছে: «আর আমি সুলাইমানকে পরীক্ষা করলাম এবং তাঁর সিংহাসনে একটি দেহ রেখে দিলাম, তারপর তিনি আল্লাহর অভিমুখী হলেন» (সূরা সাদ, ৩৮:৩৪)। এই «জাসাদ» বা দেহ কী, তা নিয়ে মুফাসসিরদের মধ্যে একাধিক মত আছে। অনেক আলেম সহিহ বুখারির উপরের হাদিসের অর্ধেক সন্তানের সঙ্গে এর সম্পর্ক বলেন। আবার কেউ অন্য ব্যাখ্যা করেছেন।\n\n'
        'এখানে একটি গুরুত্বপূর্ণ সতর্কবাণী: প্রচলিত একটি গল্প আছে যে, একটি শয়তান তাঁর আংটি চুরি করে তাঁর রাজত্ব দখল করেছিল। এই কাহিনির কোনো সহিহ সূত্র নেই, এবং নবীর মর্যাদার বিরোধী। ইবনে কাসিরসহ বহু আলেম একে ইসরাঈলি বর্ণনা বলে প্রত্যাখ্যান করেছেন। আমরা এটি গ্রহণ করছি না। কুরআন আরও বলেছে, সুলাইমান কুফরি করেননি। বরং শয়তানেরাই কুফরি করেছিল, মানুষকে জাদু শেখাত (সূরা আল-বাকারা, ২:১০২)।\n\n'
        'তাওবার দোয়া\n'
        'পরীক্ষার পর তিনি বললেন: «হে আমার রব, আমাকে ক্ষমা করুন এবং আমাকে এমন রাজত্ব দান করুন, যা আমার পরে আর কারও জন্য শোভন হবে না। নিশ্চয়ই আপনি মহাদাতা» (সূরা সাদ, ৩৮:৩৫)। লক্ষ্য করুন, চাওয়ার আগে তিনি ক্ষমা চেয়েছেন। ভুলের পর প্রথম কাজ তাওবা। তারপর আল্লাহ বাতাস ও শয়তানদের তাঁর অধীন করলেন (৩৮:৩৬–৩৮)।\n\n'
        'আপনার জন্য প্রশ্ন: কোন ভুল আপনাকে কুরে কুরে খাচ্ছে, যার জন্য আপনি এখনো ক্ষমা চাননি? আজ রাতে সেটি আল্লাহকে বলুন।\n\n'
        'বাইতুল মাকদিস ও তিনটি দোয়া\n'
        'সুনান নাসায়ি (৬৯৩) ও সুনান ইবনে মাজাহতে (১৪০৮) একটি বর্ণনা আছে, নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম বলেছেন, সুলাইমান ইবনে দাউদ আলাইহিমাস সালাম বাইতুল মাকদিস নির্মাণ শেষ করে আল্লাহর কাছে তিনটি বিষয় চেয়েছিলেন: আল্লাহর হুকুমের সঙ্গে মিল রেখে বিচার করার ক্ষমতা, তাঁর পরে কারও জন্য শোভন নয় এমন রাজত্ব, আর যে ব্যক্তি শুধু নামাজের উদ্দেশ্যে এই মসজিদে আসবে, সে যেন গুনাহমুক্ত হয়ে ফিরে যায়। নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম বললেন, প্রথম দুটি দেওয়া হয়েছে, আর আমি আশা করি তৃতীয়টিও। মুহাদ্দিসদের মধ্যে এর সনদ নিয়ে আলোচনা আছে; কেউ কেউ বর্ণনাটিকে সহিহ বলেছেন।\n\n'
        'কে নির্মাণ করেছিলেন, তা নিয়ে কথা\n'
        'কুরআন সরাসরি বলেনি, সুলাইমান আলাইহিস সালাম কোথায় এবং কী নির্মাণ করেছিলেন। ৩৪:১৩ আয়াতে জিনদের «মাহারিব» নির্মাণের উল্লেখ আছে, যার অর্থ উপাসনার স্থান বা সুউচ্চ প্রাসাদ। হাদিসে বাইতুল মাকদিস নির্মাণের উল্লেখ আছে। বাইবেলীয় ঐতিহ্যে একে «সলোমনের মন্দির» বলা হয়। জেরুজালেমে সেই প্রথম মন্দিরের সরাসরি প্রত্নতাত্ত্বিক প্রমাণ নিয়ে গবেষকদের মধ্যে ভিন্নমত রয়েছে। সেই স্থান আজ সংবেদনশীল ধর্মীয় অঞ্চল হওয়ায় খননের সুযোগ সীমিত। তাই আমরা নিশ্চিত করে কোনো প্রত্নতাত্ত্বিক দাবি করছি না।\n\n'
        'সাবার রাণী ও দুই মহিলার বিচার\n'
        'সুলাইমান আলাইহিস সালামের সঙ্গে সাবার রাণীর সাক্ষাতের পূর্ণ ঘটনা আমরা «সাবা» সিরিজে বিস্তারিত পড়েছি (সূরা আন-নামল, ২৭:২০–৪৪)—হুদহুদের খবর, যাচাই, চিঠি, রাণীর পরামর্শসভা, উপহার ফিরিয়ে দেওয়া, সিংহাসন, কাচের প্রাসাদ এবং রাণীর আত্মসমর্পণ। এটি সুলাইমানের জীবনে দাওয়াতি কূটনীতির দিকটি দেখায়।\n\n'
        'আর দুই মহিলা ও এক শিশুর বিখ্যাত বিচারের ঘটনাটি সহিহ বুখারি (৩৪২৭) ও সহিহ মুসলিমে (১৭২০) এসেছে। দুই নারী একটি শিশুকে নিজের সন্তান দাবি করছিল। দাউদ আলাইহিস সালাম বড়জনের পক্ষে রায় দিলেন। বের হওয়ার পর সুলাইমান আলাইহিস সালাম বললেন, আমাকে ছুরি দাও, আমি শিশুটিকে দুই টুকরো করে ভাগ করে দেব। তখন ছোট নারী বলল, আল্লাহ আপনার ওপর রহম করুন, এমন করবেন না, সে তারই সন্তান। তখন তিনি ছোট নারীর পক্ষে রায় দিলেন। শিক্ষা: সত্য বের করতে কখনো কখনো কৌশল লাগে, আর মাতৃত্বের দয়া মিথ্যা দাবির চেয়ে বেশি কথা বলে।\n\n'
        'ইসরাঈলি বর্ণনা থেকে সতর্কতা: সুলাইমান আলাইহিস সালামকে নিয়ে বহু গল্প ছড়িয়েছে, যেমন আংটির জাদুকথা কিংবা নবীর মর্যাদার বিরোধী অভিযোগ। এগুলোর সহিহ সূত্র নেই। তাই আমরা কেবল কুরআন, সহিহ হাদিস ও গ্রহণযোগ্য ঐতিহাসিক মতগুলোই রাখছি।',
    previewEn:
        'From the fine horses in Surah Sad and the Hadith on saying “InshaAllah” to his prayer for forgiveness, Bayt al-Maqdis, the Queen of Saba, and the famous judgment between two mothers.',
    bodyEn:
        'Surah Sad (38:31–32) describes swift horses passing before Sulaiman, followed by sincere remorse and repentance—not arrogance. Sahih al-Bukhari (3424) and Sahih Muslim (1654) record the reminder about saying “InshaAllah” when making plans, teaching believers to plan earnestly yet entrust results to Allah.\n\n'
        'Regarding the “body placed on his throne” (38:34), scholars offer differing interpretations, while firmly rejecting unverified myths about a stolen ring or sorcery (2:102 explicitly clears Sulaiman of disbelief). Before asking for a unique kingdom, Sulaiman asked first for forgiveness (38:35).\n\n'
        'Sunan an-Nasa’i (693) and Ibn Majah (1408) also preserve his three prayers upon completing Bayt al-Maqdis (scholars note discussion on its grading, with several grading it authentic). Finally, Sahih al-Bukhari (3427) and Muslim (1720) record his famed judgment protecting a child by recognizing a true mother’s mercy.',
    verses: [
      QsQuranVerse(
        arabic:
            'وَلَقَدْ فَتَنَّا سُلَيْمَانَ وَأَلْقَيْنَا عَلَىٰ كُرْسِيِّهِ جَسَدًا ثُمَّ أَنَابَ',
        transliterationBn:
            'ওয়া লাকাদ ফাতান্না সুলাইমানা ওয়া আলকাইনা আলা কুরসিয়িহী জাসাদান সুম্মা আনাব।',
        meaningBn:
            'আর আমি সুলাইমানকে পরীক্ষা করলাম এবং তাঁর সিংহাসনে একটি দেহ রেখে দিলাম, তারপর তিনি আল্লাহর অভিমুখী হলেন।',
        meaningEn:
            'And We certainly tried Solomon and placed on his throne a body; then he returned [in repentance].',
        reference: 'সূরা সাদ ৩৮:৩৪',
        referenceEn: 'Surah Sad 38:34',
      ),
      QsQuranVerse(
        arabic:
            'رَبِّ اغْفِرْ لِي وَهَبْ لِي مُلْكًا لَّا يَنبَغِي لِأَحَدٍ مِّن بَعْدِي ۖ إِنَّكَ أَنتَ الْوَهَّابُ',
        transliterationBn:
            'রাব্বিগফির লী ওয়া হাবলী মুলকাল লা ইয়ানবাগী লিআহাদিম মিম বা‘দী, ইন্নাকা আনতাল ওয়াহহাব।',
        meaningBn:
            'হে আমার রব, আমাকে ক্ষমা করুন এবং আমাকে এমন রাজত্ব দান করুন, যা আমার পরে আর কারও জন্য শোভন হবে না। নিশ্চয়ই আপনি মহাদাতা।',
        meaningEn:
            'My Lord, forgive me and grant me a kingdom such as will not belong to anyone after me. Indeed, You are the Bestower.',
        reference: 'সূরা সাদ ৩৮:৩৫',
        referenceEn: 'Surah Sad 38:35',
      ),
      QsQuranVerse(
        arabic:
            'وَمَا كَفَرَ سُلَيْمَانُ وَلَٰكِنَّ الشَّيَاطِينَ كَفَرُوا يُعَلِّمُونَ النَّاسَ السِّحْرَ',
        transliterationBn:
            'ওয়া মা কাফারা সুলাইমানু ওয়া লাকিন্নাশ শায়াতীনা কাফারূ ইউ‘আল্লিমূনান নাসাস সিহর।',
        meaningBn:
            'আর সুলাইমান কুফরি করেননি; বরং শয়তানেরাই কুফরি করেছিল, তারা মানুষকে জাদু শেখাত।',
        meaningEn:
            'And Solomon did not disbelieve, but the devils disbelieved, teaching people magic.',
        reference: 'সূরা আল-বাকারা ২:১০২ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-Baqarah 2:102 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_sulaiman_ch3',
    number: 3,
    titleKey: 'qs_doc_sulaiman_ch3_title',
    readMinutes: 6,
    coverAssetPath: 'assets/images/doc_sulaiman_ch3_staff.jpg',
    previewBn:
        'সুলাইমান আলাইহিস সালামের মৃত্যুর বিবরণ কুরআনে এক গভীর শিক্ষা নিয়ে এসেছে: তাঁর লাঠিটি ঘুণপোকায় খেয়ে না ফেলা পর্যন্ত জিনরাও জানত না তিনি আর জীবিত নেই। গায়েবের জ্ঞান একমাত্র আল্লাহর।',
    bodyBn:
        'লাঠিতে ভর দেওয়া মৃত্যু\n'
        'কুরআনের ভাষায়: «অতঃপর যখন আমি তাঁর মৃত্যু ঘটালাম, তখন তাঁর লাঠি খেয়ে ফেলা এক পোকা ছাড়া আর কিছুই জিনদের তাঁর মৃত্যুর খবর জানায়নি। যখন তিনি পড়ে গেলেন, তখন জিনরা বুঝল, যদি তারা গায়েব জানত, তবে তারা লাঞ্ছনাদায়ক শাস্তিতে পড়ে থাকত না» (সূরা সাবা, ৩৪:১৪)। এই ঘটনার ব্যাখ্যায় তাফসিরগ্রন্থে এসেছে, তিনি লাঠিতে ভর দিয়ে দাঁড়িয়ে ছিলেন। জিনরা তাঁকে জীবিত ভেবে কাজ করে যাচ্ছিল। «দাব্বাতুল আরদ» বলতে অনেক মুফাসসির ঘুণপোকা বা উইপোকা বুঝিয়েছেন। কত সময় পার হয়েছিল, তা কুরআনে নেই। এ নিয়ে বর্ণনা বিভিন্ন, তাই আমরা নির্দিষ্ট সময় নিশ্চিত করে বলছি না।\n\n'
        'গায়েব সম্পর্কে শিক্ষা\n'
        'এই ঘটনার মূল শিক্ষা কুরআন নিজেই বলে দিয়েছে: জিনরা গায়েব জানে না। যারা জিনের মাধ্যমে ভবিষ্যৎ জানার দাবি করে, এই আয়াত তাদের দাবি ভেঙে দেয়। নবীর মৃত্যুর খবরও যারা টের পায়নি, তারা আগামীকালের খবর কীভাবে জানবে?\n\n'
        'তাঁর রাজত্বের কাল ও জীবনের সময়\n'
        'তাঁর রাজত্ব কত বছর ছিল, বা কত বছর বয়সে মারা গেলেন, তা কুরআন বা সহিহ হাদিসে নেই। কিছু ঐতিহাসিক বর্ণনায় চল্লিশ বছর রাজত্বের কথা আছে। এটি ইসরাঈলি ও ঐতিহাসিক সূত্র, নিশ্চিত নয়। আমরা একে কেবল একটি প্রচলিত মত বলছি। কোথায় তাঁকে দাফন করা হয়েছিল, তারও নির্ভরযোগ্য সূত্র নেই।\n\n'
        'তাঁর রেখে যাওয়া উত্তরাধিকার\n'
        '১. ক্ষমতার সঙ্গে শোকর: সবকিছুকে তিনি বলেছেন «ফাদলি রাব্বি», আমার রবের অনুগ্রহ।\n'
        '২. ভুলের পর তাওবা: ঘোড়া ও ইনশাআল্লাহর ঘটনা থেকে তিনি সঙ্গে সঙ্গে ফিরে এসেছেন।\n'
        '৩. জ্ঞান ও দয়ার সমন্বয়: বিচারে প্রজ্ঞা, পিঁপড়ার প্রতি দয়া।\n'
        '৪. যাচাই ও সৌজন্য: হুদহুদের খবর যাচাই, রাণীর প্রতি কূটনীতি।\n'
        '৫. গায়েবের জ্ঞান একমাত্র আল্লাহর।\n\n'
        'আত্মসমালোচনা\n'
        '১. আমার সাফল্যের পর কি আমি বলি «আমি পেরেছি», নাকি «আলহামদুলিল্লাহ»?\n'
        '২. ভুলের পর আমি কি তাওবায় ফিরি, নাকি অজুহাত খুঁজি?\n'
        '৩. আমার হাতের সামান্য ক্ষমতা কি আমি কারও প্রতি দয়া দেখাতে ব্যবহার করছি?\n'
        '৪. আমি কি ভবিষ্যৎ নিয়ে এত চিন্তিত, যে ভুলে যাই সবকিছু আল্লাহর হাতে?\n\n'
        'আজকের আমল\n'
        'আজ সূরা আন-নামলের ১৯ নম্বর আয়াতের দোয়াটি অর্থসহ পড়ুন। পরিকল্পনার শেষে «ইনশাআল্লাহ» বলার অভ্যাস করুন। আর কাউকে একটি ছোট সাহায্য করুন।\n\n'
        'শেষ দোয়া\n'
        'হে আল্লাহ, আমাদের আপনার নিয়ামতের শোকর আদায়ের সামর্থ্য দিন। আমাদের ভুলগুলো ক্ষমা করুন। আমাদের পরিকল্পনায় বরকত দিন এবং আমাদের অন্তরকে সব সময় আপনার অভিমুখী রাখুন, যেমন আপনি সুলাইমান আলাইহিস সালামকে বলেছিলেন «আওওয়াব»। আমাদের পরীক্ষা সহজ করুন, আমাদের পরিবারকে নিরাপদ রাখুন, আর আমাদের শেষ পরিণতি উত্তম করুন। আমিন, ইয়া রাব্বাল আলামিন।',
    previewEn:
        'Prophet Sulaiman’s passing brings an unforgettable lesson straight from Surah Saba: even the jinn did not realize he had passed until a tiny creature of the earth ate away at his staff.',
    bodyEn:
        '“And when We decreed for Solomon death, nothing indicated to the jinn his death except a creature of the earth eating his staff” (34:14). That single scene shatters any claim that jinn know the unseen—if they could not perceive the passing of the prophet standing before them, they certainly cannot know tomorrow. The Quran does not specify how long passed, his exact reign length, or burial site, so we remain careful with unverified accounts.\n\n'
        'Five enduring legacies: gratitude amid power, swift repentance after error, wisdom joined with gentleness, verifying reports with diplomacy, and recognizing that knowledge of the unseen belongs to Allah alone.\n\n'
        'Closing prayer: O Allah, enable us to thank You for Your blessings, forgive our shortcomings, bless our plans, keep our hearts turning back to You, ease our exams, protect our families, and grant us a blessed ending. Ameen, Ya Rabbal ‘Alameen.',
    verses: [
      QsQuranVerse(
        arabic:
            'فَلَمَّا قَضَيْنَا عَلَيْهِ الْمَوْتَ مَا دَلَّهُمْ عَلَىٰ مَوْتِهِ إِلَّا دَابَّةُ الْأَرْضِ تَأْكُلُ مِنسَأَتَهُ ۖ فَلَمَّا خَرَّ تَبَيَّنَتِ الْجِنُّ أَن لَّوْ كَانُوا يَعْلَمُونَ الْغَيْبَ مَا لَبِثُوا فِي الْعَذَابِ الْمُهِينِ',
        transliterationBn:
            'ফালাম্মা কাদাইনা আলাইহিল মাওতা মা দাল্লাহুম আলা মাওতিহী ইল্লা দাব্বাতুল আরদি তা‘কুলু মিনসাআতাহ, ফালাম্মা খাররা তাবাইয়্যানাতিল জিন্নু আল লাও কানূ ইয়ালামূনাল গাইবা মা লাবিসূ ফিল আযাবিল মুহিন।',
        meaningBn:
            'অতঃপর যখন আমি তাঁর মৃত্যু ঘটালাম, তখন তাঁর লাঠি খেয়ে ফেলা এক পোকা ছাড়া আর কিছুই জিনদের তাঁর মৃত্যুর খবর জানায়নি। যখন তিনি পড়ে গেলেন, তখন জিনরা বুঝল, যদি তারা গায়েব জানত, তবে তারা লাঞ্ছনাদায়ক শাস্তিতে পড়ে থাকত না।',
        meaningEn:
            'And when We decreed for Solomon death, nothing indicated to the jinn his death except a creature of the earth eating his staff. When he fell, it became clear to the jinn that if they had known the unseen, they would not have remained in humiliating punishment.',
        reference: 'সূরা সাবা ৩৪:১৪',
        referenceEn: 'Surah Saba 34:14',
      ),
    ],
  ),
];

const List<QsDocumentaryChapter> _kYusufChapters = [
  QsDocumentaryChapter(
    id: 'qs_yusuf_ch1',
    number: 1,
    titleKey: 'qs_doc_yusuf_ch1_title',
    readMinutes: 11,
    coverAssetPath: 'assets/images/doc_yusuf_ch1_well.jpg',
    previewBn:
        'একটি শিশু স্বপ্নে দেখল, সূর্য, চাঁদ আর এগারোটি তারা তাকে সিজদা করছে। সেই স্বপ্নের কথা সে বলল বাবাকে। আর সেই একটি স্বপ্ন থেকেই শুরু হলো কূপ, দাসত্ব, কারাগার, অপবাদ, আর শেষে এক সিংহাসন। কুরআন এই কাহিনিকে কী বলেছে জানেন? «সর্বোত্তম কাহিনি»।',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ শুরু করছি নবী ইউসুফ আলাইহিস সালামের পূর্ণ জীবনকথা, শৈশব থেকে সিংহাসন পর্যন্ত, সূরা ইউসুফের ক্রম ধরে।\n\n'
        'উৎসের মান যেভাবে বলা হবে\n'
        '১. কুরআনে সুস্পষ্ট: নিশ্চিত।\n'
        '২. সহিহ হাদিসে: সূত্রসহ নিশ্চিত।\n'
        '৩. তাফসির, ইতিহাস বা ইসরাঈলি বর্ণনা: ভিন্নমত আছে। আমরা সতর্কতার সঙ্গে উল্লেখ করব। নবীর মর্যাদার পরিপন্থী কাহিনি গ্রহণ করব না।\n\n'
        'সর্বোত্তম কাহিনি\n'
        'কুরআন বলছে: «আমি আপনার কাছে সর্বোত্তম কাহিনি বর্ণনা করছি» (সূরা ইউসুফ, ১২:৩)। এই সূরাটি একটি পূর্ণ, একটানা গল্প। বেশিরভাগ নবীর কাহিনি কুরআনে বিভিন্ন সূরায় টুকরো টুকরো এসেছে, কিন্তু ইউসুফের কাহিনি এক জায়গায়।\n\n'
        'বংশপরিচয়\n'
        'সহিহ বুখারির ৩৩৯০ নম্বর হাদিসে নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম বলেছেন, সম্মানিত ব্যক্তি, সম্মানিত ব্যক্তির পুত্র, সম্মানিত ব্যক্তির পুত্র, সম্মানিত ব্যক্তির পুত্র, ইউসুফ ইবনে ইয়াকুব ইবনে ইসহাক ইবনে ইবরাহিম। অর্থাৎ তিনি চারজন নবীর বংশধর। পরিবারে ছিল তাঁর বাবা ইয়াকুব আলাইহিস সালাম এবং এগারো ভাই। কুরআনে «ইউসুফ ও তাঁর ভাই» বলে একজন সহোদর ভাইয়ের ইঙ্গিত আছে। তাঁর মায়ের নাম কুরআনে নেই। ইসরাঈলি সূত্রে রাহিলা বলা হয়। এটি আমরা নিশ্চিত বলছি না।\n\n'
        'স্বপ্ন ও পিতার সতর্কতা\n'
        'কুরআন বলছে: «যখন ইউসুফ তাঁর পিতাকে বললেন, হে আমার পিতা, আমি স্বপ্নে দেখেছি এগারোটি তারা, সূর্য ও চাঁদ, আমি দেখেছি তারা আমাকে সিজদা করছে» (সূরা ইউসুফ, ১২:৪)। ইয়াকুব আলাইহিস সালাম তাৎক্ষণিক বুঝলেন, এটি শুভ সংকেত, কিন্তু বিপদও আছে। তাই বললেন, হে আমার পুত্র, তোমার স্বপ্ন তোমার ভাইদের বলো না, নইলে তারা তোমার বিরুদ্ধে চক্রান্ত করবে। নিশ্চয়ই শয়তান মানুষের প্রকাশ্য শত্রু (১২:৫)। এখান থেকে শেখার বিষয়: সব সুখবর সবাইকে বলা নিরাপদ নয়।\n\n'
        'হিংসার শুরু ও ষড়যন্ত্র\n'
        'সেই সতর্কতার কারণ দ্রুতই প্রকাশ পেল। ভাইয়েরা বলল: «ইউসুফ ও তার ভাই আমাদের বাবার কাছে আমাদের চেয়ে বেশি প্রিয়, অথচ আমরা একটি শক্তিশালী দল» (সূরা ইউসুফ, ১২:৮)। কারণ ছিল পিতার ভালোবাসা নিয়ে তুলনা। লক্ষ্য করুন, ভাইয়েরা ইউসুফের ক্ষতি করার কারণ খুঁজল তাঁর কোনো দোষে নয়, বরং নিজেদের হীনমন্যতায়।\n\n'
        'তারা পরামর্শ করল, ইউসুফকে হত্যা করো, অথবা কোনো দূর দেশে ফেলে দাও, তাহলে বাবার মনোযোগ আমাদের দিকে আসবে। তারপর তোমরা সৎ লোক হয়ে যেতে পারবে (১২:৯)। এখানে একটি মানসিক ফাঁদ দেখুন। তারা পাপের পরিকল্পনা করছে, আর ভাবছে পরে তাওবা করবে। তাদের একজন বলল, ইউসুফকে হত্যা করো না, বরং কূপের গভীরে ফেলে দাও, কোনো যাত্রীদল তাকে তুলে নেবে (১২:১০)। এই ব্যক্তি কে, তা কুরআনে নেই। তাফসিরে রুবেন বা ইয়াহুদার নাম বলা হয়েছে, কিন্তু এটি নিশ্চিত নয়।\n\n'
        'বাবাকে রাজি করানো ও কূপে নিক্ষেপ\n'
        'তারা পিতাকে বলল, আপনি ইউসুফের ব্যাপারে আমাদের বিশ্বাস করেন না কেন, অথচ আমরা তার কল্যাণকামী (১২:১১)। আগামীকাল তাকে আমাদের সঙ্গে পাঠান, সে খেলবে, আমরা তার হেফাজত করব (১২:১২)। ইয়াকুব আলাইহিস সালাম বললেন, আমার আশঙ্কা হয়, তোমরা উদাসীন থাকলে তাকে নেকড়ে খেয়ে ফেলবে (১২:১৩)। পরে ভাইয়েরা ঠিক এই কথাটিই মিথ্যা অজুহাত হিসেবে ব্যবহার করল। একটি সতর্কবার্তা মিথ্যার হাতিয়ারও হতে পারে।\n\n'
        'তারা ইউসুফকে নিয়ে গিয়ে কূপের গভীরে ফেলার সিদ্ধান্তে একমত হলো। তখন আল্লাহ ইউসুফকে ওহি পাঠালেন: «তুমি অবশ্যই তাদের এই কাজের কথা তাদের জানিয়ে দেবে, আর তারা তখন টের পাবে না» (সূরা ইউসুফ, ১২:১৫)। কূপের অন্ধকারে একটি শিশুর সান্ত্বনা ছিল এই প্রতিশ্রুতি: একদিন তুমি তাদের মুখোমুখি হবে।\n\n'
        'মিথ্যা রক্ত ও সবরুন জামিল\n'
        'ভাইয়েরা সন্ধ্যায় কাঁদতে কাঁদতে ফিরে এল। তারা ইউসুফের জামায় মিথ্যা রক্ত মাখিয়ে এনেছিল (১২:১৬–১৮)। ইয়াকুব আলাইহিস সালাম জামাটি দেখে বুঝলেন, এটি সাজানো। তিনি বললেন: «অতএব উত্তম ধৈর্যই শ্রেয়। তোমরা যা বলছ, সে ব্যাপারে আল্লাহই সাহায্যস্থল» (সূরা ইউসুফ, ১২:১৮)। «সবরুন জামিল» মানে এমন ধৈর্য, যাতে অভিযোগ নেই। এই বাক্যটি এই পুরো গল্পের সুর ঠিক করে দেয়। আপনি কি কারও সাফল্য দেখে ভেতরে জ্বলেছেন? ইউসুফের ভাইদের পতন শুরু হয়েছিল ঠিক সেই জায়গা থেকে।\n\n'
        'কূপের যাত্রীদল ও মিশরের আযীয\n'
        'একটি কাফেলা এল। তারা তাদের পানি সংগ্রহকারীকে পাঠাল। সে বালতি নামিয়ে বলে উঠল, কী সুসংবাদ, এ তো এক কিশোর (১২:১৯)। তারা তাঁকে পণ্য হিসেবে লুকিয়ে রাখল এবং বিক্রি করল অল্প দামে, গোনা কয়েকটি দিরহামে, আর তারা ছিল তাঁর ব্যাপারে অনাগ্রহী (১২:২০)। মনে রাখুন, এ আল্লাহর নবী, অথচ তাঁর দাম ঠিক হলো নগণ্য। মানুষের মূল্যায়ন আর আল্লাহর মূল্যায়ন এক নয়।\n\n'
        'যে মিশরীয় তাঁকে কিনল, সে তাঁর স্ত্রীকে বলল: «তার থাকার ব্যবস্থা সম্মানজনক করো। হয়তো সে আমাদের উপকারে আসবে, অথবা আমরা তাকে পুত্র বানিয়ে নেব» (সূরা ইউসুফ, ১২:২১)। আল্লাহ বলছেন, এভাবেই আমি ইউসুফকে সেই ভূমিতে প্রতিষ্ঠিত করলাম, আর তাঁকে স্বপ্নের ব্যাখ্যা শিক্ষা দিলাম (১২:২১)। আল্লাহ তাঁর সিদ্ধান্তে বিজয়ী, কিন্তু অধিকাংশ মানুষ জানে না।\n\n'
        'ক্রেতা কে ছিলেন ও সময়কালের ইঙ্গিত\n'
        'কুরআন এই ব্যক্তিকে «আযীয» (১২:৩০) বলেছে, যার অর্থ উচ্চপদস্থ সম্মানিত ব্যক্তি। বাইবেলীয় ঐতিহ্যে একজন ফেরাউনের কর্মকর্তা পোটিফারের নাম আছে। কুরআন বা সহিহ হাদিসে তাঁর নাম নেই। আমরা তাই শুধু «আযীয» বলব।\n\n'
        'কুরআনে ইউসুফের সময়ের শাসককে «মালিক» বা রাজা বলা হয়েছে (১২:৪৩), অথচ মূসা আলাইহিস সালামের সময়ের শাসককে «ফেরাউন» বলা হয়েছে। কিছু গবেষক এই পার্থক্য থেকে ধারণা করেন, ইউসুফের সময় মিশর হয়তো হিকসোস নামের বিদেশি শাসকদের অধীন ছিল (আনুমানিক খ্রিস্টপূর্ব ১৭শ–১৬শ শতাব্দী)। এটি একটি মত, নিশ্চিত প্রমাণ নয়। এই বিষয়ে ভিন্নমত রয়েছে, আর কুরআন সময়কাল নির্দিষ্ট করেনি।\n\n'
        'যৌবন ও প্রজ্ঞা\n'
        'যখন তিনি পূর্ণ যৌবনে পৌঁছালেন, আল্লাহ তাঁকে প্রজ্ঞা ও জ্ঞান দিলেন। আল্লাহ বলেন, এভাবেই আমি সৎকর্মশীলদের প্রতিদান দিই (১২:২২)। «মুহসিন» শব্দটি লক্ষ্য করুন। ইউসুফ দাস ছিলেন, কিন্তু নিজের কাজে ছিলেন উৎকর্ষের পথে। অবস্থা খারাপ হলেও চরিত্র ঠিক রাখা যায়, এটিই তাঁর প্রথম শিক্ষা। আপনার বর্তমান অবস্থা যদি আপনার পছন্দের না হয়, তবু কি আপনি নিজের কাজকে সৎ ও উত্তম রাখছেন?',
    previewEn:
        'A child dreamt that the sun, moon, and eleven stars prostrated to him—setting in motion a journey from a dark well to slavery, prison, and finally a throne. The Quran calls it “the best of stories.”',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we begin the complete story of Prophet Yusuf (peace be upon him), following Surah Yusuf closely while clearly separating Quranic facts, authentic Hadith, and cautious historical reports.\n\n'
        'Named “the best of stories” (12:3), Surah Yusuf unfolds as one seamless narrative. Sahih al-Bukhari (3390) honors Yusuf as the noble son of three consecutive prophets: Yaqub, Ishaq, and Ibrahim. When young Yusuf shared his dream of eleven stars, the sun, and the moon (12:4), Prophet Yaqub wisely warned him not to tell his brothers (12:5).\n\n'
        'Overcome by jealousy over their father’s affection (12:8–10), the brothers cast Yusuf into a dark well—where Allah comforted him with revelation (12:15)—and returned with a blood-stained shirt. Yaqub responded with the motto of the entire surah: “So patience is most fitting (sabrun jamil), and Allah is the one sought for help” (12:18).\n\n'
        'Sold by a passing caravan for a trivial sum (12:20), Yusuf was bought by the “Aziz” of Egypt, who told his wife to honor his stay (12:21). Upon reaching maturity, Allah granted him judgment and knowledge, rewarding those who act with excellence even in hardship (12:22).',
    verses: [
      QsQuranVerse(
        arabic: 'نَحْنُ نَقُصُّ عَلَيْكَ أَحْسَنَ الْقَصَصِ',
        transliterationBn: 'নাহনু নাকুস্সু আলাইকা আহসানাল কাসাস।',
        meaningBn:
            'আমি আপনার কাছে সর্বোত্তম কাহিনি বর্ণনা করছি।',
        meaningEn:
            'We relate to you the best of stories.',
        reference: 'সূরা ইউসুফ ১২:৩ (আয়াতের অংশ)',
        referenceEn: 'Surah Yusuf 12:3 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'إِذْ قَالَ يُوسُفُ لِأَبِيهِ يَا أَبَتِ إِنِّي رَأَيْتُ أَحَدَ عَشَرَ كَوْكَبًا وَالشَّمْسَ وَالْقَمَرَ رَأَيْتُهُمْ لِي سَاجِدِينَ',
        transliterationBn: 'ইয কালা ইউসুফু লিআবীহি ইয়া আবাতি ইন্নী রাআইতু আহাদা আশারা কাওকাবাওঁ ওয়াশ শামসা ওয়াল কামারা রাআইতুহুম লী সাজিদীন।',
        meaningBn:
            'যখন ইউসুফ তাঁর পিতাকে বললেন, হে আমার পিতা, আমি স্বপ্নে দেখেছি এগারোটি তারা, সূর্য ও চাঁদ, আমি দেখেছি তারা আমাকে সিজদা করছে।',
        meaningEn:
            'When Joseph said to his father: O my father, indeed I saw eleven stars and the sun and the moon; I saw them prostrating to me.',
        reference: 'সূরা ইউসুফ ১২:৪',
        referenceEn: 'Surah Yusuf 12:4',
      ),
      QsQuranVerse(
        arabic: 'لَتُنَبِّئَنَّهُم بِأَمْرِهِمْ هَٰذَا وَهُمْ لَا يَشْعُرُونَ',
        transliterationBn: 'লাতুনাব্বিআন্নাহুম বিআমরিহিম হাযা ওয়া হুম লা ইয়াশউরূন।',
        meaningBn:
            'তুমি অবশ্যই তাদের এই কাজের কথা তাদের জানিয়ে দেবে, আর তারা তখন টের পাবে না।',
        meaningEn:
            'You will surely inform them about this affair of theirs while they do not perceive.',
        reference: 'সূরা ইউসুফ ১২:১৫ (আয়াতের অংশ)',
        referenceEn: 'Surah Yusuf 12:15 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'فَصَبْرٌ جَمِيلٌ ۖ وَاللَّهُ الْمُسْتَعَانُ عَلَىٰ مَا تَصِفُونَ',
        transliterationBn: 'ফাসাবরুন জামীল, ওয়াল্লাহুল মুসতাআনু আলা মা তাসিফূন।',
        meaningBn:
            'অতএব উত্তম ধৈর্যই শ্রেয়। তোমরা যা বলছ, সে ব্যাপারে আল্লাহই সাহায্যস্থল।',
        meaningEn:
            'So patience is most fitting. And Allah is the one sought for help against that which you describe.',
        reference: 'সূরা ইউসুফ ১২:১৮ (আয়াতের অংশ)',
        referenceEn: 'Surah Yusuf 12:18 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'أَكْرِمِي مَثْوَاهُ عَسَىٰ أَن يَنفَعَنَا أَوْ نَتَّخِذَهُ وَلَدًا',
        transliterationBn: 'আকরিমী মাসওয়াহু আসা আই ইয়ানফাআনা আও নাত্তাখিযাহূ ওয়ালাদা।',
        meaningBn:
            'তার থাকার ব্যবস্থা সম্মানজনক করো। হয়তো সে আমাদের উপকারে আসবে, অথবা আমরা তাকে পুত্র বানিয়ে নেব।',
        meaningEn:
            'Make his residence comfortable; perhaps he will benefit us, or we will adopt him as a son.',
        reference: 'সূরা ইউসুফ ১২:২১ (আয়াতের অংশ)',
        referenceEn: 'Surah Yusuf 12:21 (excerpt)',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_yusuf_ch2',
    number: 2,
    titleKey: 'qs_doc_yusuf_ch2_title',
    readMinutes: 12,
    coverAssetPath: 'assets/images/doc_yusuf_ch2_courtyard.jpg',
    previewBn:
        'আযীযের ঘরেই এল ইউসুফ আলাইহিস সালামের সবচেয়ে কঠিন গোপন পরীক্ষা। নির্দোষ প্রমাণিত হয়েও তাঁকে যেতে হলো কারাগারে—আর সেই কারাগার থেকেই শুরু হলো দাওয়াত, স্বপ্নের ব্যাখ্যা ও মিশরের ভাণ্ডারের দায়িত্বের পথ।',
    bodyBn:
        'ঘরের ভেতরের ডাক ও পবিত্রতা\n'
        'মিশরের আযীযের ঘরে প্রজ্ঞা ও জ্ঞান নিয়ে বড় হচ্ছিলেন ইউসুফ আলাইহিস সালাম। সেই ঘরেই এল তাঁর সবচেয়ে কঠিন পরীক্ষা। যে নারীর ঘরে তিনি ছিলেন, সে তাঁকে প্রলুব্ধ করতে চাইল। সে দরজাগুলো বন্ধ করে দিল এবং বলল, এসো (১২:২৩)। কুরআন তাঁকে «আযীযের স্ত্রী» বলেছে। তাঁর নাম কুরআনে নেই। প্রচলিত «যুলেখা» নামটি পরবর্তী বর্ণনা থেকে এসেছে, যার সূত্র দুর্বল।\n\n'
        'ইউসুফের জবাব ছিল: «আল্লাহর আশ্রয় চাই। নিশ্চয়ই তিনি আমার রব, তিনি আমার থাকার ব্যবস্থা উত্তম করেছেন। নিশ্চয়ই জালিমরা সফল হয় না» (সূরা ইউসুফ, ১২:২৩)। লক্ষ্য করুন তাঁর যুক্তির ধারা: প্রথমে আল্লাহর আশ্রয়, তারপর অনুগ্রহদাতার আমানত রক্ষা, তারপর পরিণতির বিচার।\n\n'
        '«বুরহান» নিয়ে কথা\n'
        'আয়াত ২৪-এ আছে, সেই নারী তাঁর প্রতি ইচ্ছা করল, আর তিনিও ইচ্ছা করতেন, যদি না তাঁর রবের প্রমাণ দেখতেন। এই আয়াতের ব্যাখ্যায় মুফাসসিরদের একাধিক মত আছে। অনেক আলেমের মতে ইউসুফ আলাইহিস সালাম কোনো পাপের দিকে অগ্রসর হননি, কারণ আল্লাহ তাঁকে পবিত্র রেখেছেন। «বুরহান» কী ছিল, তা কুরআন নির্দিষ্ট করেনি। আমরা কোনো কাল্পনিক দৃশ্য বানাব না, যেমন কোনো প্রতিকৃতি বা আওয়াজ। নবীর পবিত্রতা সম্পর্কে কোনো অশোভন বর্ণনা আমরা গ্রহণ করব না।\n\n'
        'পালানো ও সাক্ষ্য\n'
        'তারা দুজনই দরজার দিকে দৌড় দিল। সে পেছন থেকে তাঁর জামা ছিঁড়ে ফেলল, আর দরজার কাছে তারা আযীযকে পেয়ে গেল (১২:২৫)। সেই নারী বলল, যে আপনার পরিবারের সঙ্গে খারাপ ইচ্ছা করে, তার শাস্তি কারাগার বা যন্ত্রণাদায়ক শাস্তি ছাড়া আর কী (১২:২৫)। ইউসুফ বললেন, সে-ই আমাকে প্রলুব্ধ করতে চেয়েছিল (১২:২৬)। তখন তার পরিবারের একজন সাক্ষ্য দিল: যদি জামা সামনের দিকে ছেঁড়া হয়, তবে সে সত্য বলছে, আর পেছনের দিকে ছেঁড়া হলে সে মিথ্যাবাদী (১২:২৬–২৭)। জামা দেখা গেল পেছন দিক থেকে ছেঁড়া। এই সাক্ষী কে ছিলেন, কুরআনে নেই। তাঁকে শিশু বলে যে বর্ণনা প্রচলিত আছে, তা সহিহ সূত্রে নিশ্চিত নয়। আযীয বললেন, এটি তোমাদের নারীদের কৌশল। ইউসুফ, এ বিষয়টি উপেক্ষা করো। আর নারী, তুমি তোমার গুনাহের ক্ষমা চাও (১২:২৮–২৯)।\n\n'
        'সহিহ হাদিসে এই পরীক্ষার মর্যাদা\n'
        'সহিহ বুখারি (৬৬০) ও সহিহ মুসলিমে (১০৩১) বর্ণিত হয়েছে, যেদিন আল্লাহর ছায়া ছাড়া কোনো ছায়া থাকবে না, সেদিন সাত শ্রেণির মানুষ তাঁর ছায়ায় থাকবে। তাদের একজন সেই ব্যক্তি, যাকে সম্ভ্রান্ত ও সুন্দরী নারী ডাকে, আর সে বলে, আমি আল্লাহকে ভয় করি। এই হাদিস ইউসুফের নাম উল্লেখ করেনি, তবে এর শিক্ষা তাঁর ঘটনার সঙ্গে গভীরভাবে মেলে। গোপনে, যখন কেউ দেখছে না, তখন আপনার সবচেয়ে বড় পরীক্ষা কোনটি? ইউসুফের পথ: আল্লাহর আশ্রয় চাওয়া, পালিয়ে আসা।\n\n'
        'নগরের নারীরা ও কারাগারের দোয়া\n'
        'নির্দোষ প্রমাণিত হওয়ার পরও গল্পের পরের মোড় হলো কারাগার। ঘটনা ছড়িয়ে পড়ল নগরে। সেই নারী কয়েকজন নারীকে নিমন্ত্রণ করল। ইউসুফ সামনে এলে তারা এতটাই বিস্মিত হলো যে হাত কেটে ফেলল, আর বলল, এ তো মানুষ নয়, এ তো এক সম্মানিত ফেরেশতা (১২:৩১)। নারী বলল, ইনিই সে, যার ব্যাপারে তোমরা আমাকে দোষ দিচ্ছিলে (১২:৩২)। তখন ইউসুফ আলাইহিস সালাম এই দোয়া করলেন: «হে আমার রব, তারা আমাকে যেদিকে ডাকছে তার চেয়ে কারাগার আমার কাছে অধিক প্রিয়। আর আপনি যদি আমার থেকে তাদের কৌশল দূর না করেন, তবে আমি তাদের দিকে ঝুঁকে পড়ব এবং অজ্ঞদের অন্তর্ভুক্ত হব» (সূরা ইউসুফ, ১২:৩৩)। লক্ষ্য করুন, নবীও নিজের দুর্বলতার কথা স্বীকার করেছেন এবং আল্লাহর সাহায্য চেয়েছেন। নিজের শক্তির ওপর অহংকার নয়। আল্লাহ তাঁর দোয়া কবুল করলেন (১২:৩৪)। এরপর প্রমাণ দেখার পরও তারা সিদ্ধান্ত নিল, তাঁকে কিছু সময়ের জন্য কারাগারে রাখা হবে (১২:৩৫)।\n\n'
        'কারাগারে দাওয়াত ও দীর্ঘ অপেক্ষা\n'
        'তাঁর সঙ্গে দুজন যুবক কারাগারে প্রবেশ করল। একজন বলল, আমি স্বপ্নে দেখলাম আমি মদ নিংড়াচ্ছি। অপরজন বলল, আমি দেখলাম আমার মাথায় রুটি, যা পাখি খাচ্ছে। আর বলল, আমরা আপনাকে সৎকর্মশীল দেখি (১২:৩৬)। ইউসুফ আলাইহিস সালাম সঙ্গে সঙ্গে উত্তর দিলেন না। আগে দাওয়াত দিলেন। তিনি বললেন, যে আল্লাহর ওপর ঈমান আনে না এবং আখিরাতকে অস্বীকার করে, আমি তাদের মিল্লাত ত্যাগ করেছি (১২:৩৭)। আমি আমার পূর্বপুরুষ ইবরাহিম, ইসহাক ও ইয়াকুবের মিল্লাতের অনুসরণ করি (১২:৩৮)। হে আমার কারাসঙ্গী, ভিন্ন ভিন্ন বহু রব ভালো, না এক পরাক্রমশালী আল্লাহ (১২:৩৯)? এরপর তিনি স্বপ্নের ব্যাখ্যা বললেন। প্রথমজন মুক্তি পেয়ে রাজাকে মদ পান করাবে, আর দ্বিতীয়জনকে শূলে চড়ানো হবে (১২:৪১)।\n\n'
        'যে মুক্তি পাবে, তাকে তিনি বললেন, তোমার প্রভুর কাছে আমার কথা উল্লেখ করো। কিন্তু শয়তান তাকে তার প্রভুর কাছে তা উল্লেখ করা ভুলিয়ে দিল। ফলে তিনি কয়েক বছর কারাগারে থাকলেন (১২:৪২)। «বিদআ সিনিন» মানে তিন থেকে নয় বছর। নির্দিষ্ট সংখ্যা কুরআন বলেনি। এখানে একটি প্রচলিত ব্যাখ্যা আছে, ইউসুফ আলাইহিস সালাম আল্লাহর ওপর ভরসার পাশাপাশি মানুষের কাছে সাহায্য চাওয়ার কারণে দীর্ঘ সময় থেকেছেন। এ ব্যাপারে বর্ণিত হাদিসের সূত্র দুর্বল। সুতরাং আমরা একে নিশ্চিত হিসেবে বলব না। বরং এটিই বলব, সাহায্য চাওয়া দোষের নয়, কিন্তু ভরসা রাখতে হবে আল্লাহর ওপর। সহিহ সূত্রে আছে: সহিহ বুখারি (৩৩৭২) ও সহিহ মুসলিমে (১৫১) নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম ইউসুফ আলাইহিস সালামের ধৈর্যের প্রশংসায় বলেছেন, আমি যদি ইউসুফের মতো দীর্ঘ সময় কারাগারে থাকতাম এবং তারপর আহ্বানকারী আসত, আমি তাতে সাড়া দিতাম। আপনি কি এমন কোনো অপেক্ষায় আছেন, যার শেষ দেখা যাচ্ছে না, যেমন পরীক্ষার ফল? ইউসুফ দেখিয়েছেন, অপেক্ষার সময়েও আল্লাহর দিকে ডাকা যায়।\n\n'
        'রাজার স্বপ্ন ও কার্যকর পরিকল্পনা\n'
        'সেই দীর্ঘ অপেক্ষার সমাপ্তি ঘটল এক রাজার স্বপ্নে। রাজা বললেন, আমি স্বপ্নে দেখলাম সাতটি মোটা গাভী, যাদের সাতটি শীর্ণ গাভী খেয়ে ফেলছে, আর সাতটি সবুজ শীষ ও অন্যগুলো শুকনো (১২:৪৩)। সভাসদরা বলল, এ তো অস্পষ্ট স্বপ্ন (১২:৪৪)। তখন মুক্তি পাওয়া ব্যক্তির ইউসুফের কথা মনে পড়ল। সে কারাগারে এসে বলল, হে সিদ্দিক, সত্যবাদী, আমাদের এই স্বপ্নের ব্যাখ্যা বলুন (১২:৪৫–৪৬)।\n\n'
        'ইউসুফ আলাইহিস সালাম শুধু ব্যাখ্যা দিলেন না, একটি পরিকল্পনাও দিলেন। সাত বছর একটানা চাষ করবে; যা কাটবে, তার সামান্য খাওয়ার জন্য রেখে বাকি শস্য শীষসহ রেখে দেবে (১২:৪৭)। এরপর আসবে সাতটি কঠিন বছর, যা জমানো শস্য খেয়ে ফেলবে, শুধু সামান্য থাকবে, যা তোমরা সংরক্ষণ করবে (১২:৪৮)। এরপর আসবে এক বছর, যাতে মানুষ বৃষ্টি পাবে ও ফসল নিংড়ানোর সুযোগ পাবে (১২:৪৯)। এটি কেবল ভবিষ্যদ্বাণী নয়, ব্যবস্থাপনার নকশা। প্রাচীন মিশরে নীল নদের বন্যার ওপর কৃষি নির্ভর করত, আর রাষ্ট্রীয় শস্যাগারের ব্যবস্থা ছিল। মিশরের আসওয়ানের কাছে সেহেল দ্বীপে একটি পরবর্তী যুগের (টলেমীয়) শিলালিপি আছে, যাতে সাত বছরের দুর্ভিক্ষের কথা আছে। গবেষকেরা একে ইউসুফের ঘটনার সরাসরি প্রমাণ মনে করেন না, কারণ এটি অনেক পরের লেখা। আমরা তাই কেবল বলব, এ ধরনের দুর্ভিক্ষ মিশরের ইতিহাসে অপরিচিত নয়।\n\n'
        'সম্মান পুনরুদ্ধার ও ক্ষমতার দায়িত্ব\n'
        'রাজা বললেন, তাকে আমার কাছে নিয়ে এসো। ইউসুফ আলাইহিস সালাম বললেন, তুমি তোমার প্রভুর কাছে ফিরে যাও এবং জিজ্ঞেস করো, সেই নারীদের কী অবস্থা, যারা হাত কেটেছিল (১২:৫০)। তিনি মুক্তি চাননি আগে তাঁর নির্দোষ হওয়ার প্রমাণ ছাড়া। এ কারণেই নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম তাঁর ধৈর্যের প্রশংসা করেছেন (বুখারি: ৩৩৭২)। রাজা জিজ্ঞাসা করলে নারীরা বলল, আল্লাহ পবিত্র, আমরা তাঁর মধ্যে কোনো মন্দ দেখিনি। আযীযের স্ত্রী বলল, এখন সত্য প্রকাশ পেল। আমিই তাঁকে প্রলুব্ধ করতে চেয়েছিলাম, আর সে সত্যবাদীদের একজন (১২:৫১)।\n\n'
        'এর পরের আয়াতের বক্তা কে, তা নিয়ে মুফাসসিরদের দুটি মত আছে: কেউ বলেন এটি ইউসুফ আলাইহিস সালামের কথা, কেউ বলেন আযীযের স্ত্রীর: «আমি নিজেকে নির্দোষ দাবি করি না। নিশ্চয়ই নফস মন্দ কাজের প্রতি প্ররোচিত করে, তবে আমার রব যাকে দয়া করেন। নিশ্চয়ই আমার রব ক্ষমাশীল, দয়াময়» (সূরা ইউসুফ, ১২:৫৩)। বক্তা যেই হোন, শিক্ষা একই: নিজের নফসের প্রতি অতি আত্মবিশ্বাস নয়।\n\n'
        'রাজা তাঁর প্রজ্ঞা দেখে বললেন, আজ থেকে তুমি আমাদের কাছে সম্মানিত ও বিশ্বস্ত (১২:৫৪)। তখন ইউসুফ আলাইহিস সালাম বললেন: «আমাকে দেশের ভাণ্ডারসমূহের দায়িত্বে নিয়োগ করুন। আমি সংরক্ষণকারী ও জ্ঞানী» (সূরা ইউসুফ, ১২:৫৫)। হাদিসে নেতৃত্ব চাইতে নিষেধ করা হয়েছে (বুখারি: ৭১৪৬, মুসলিম: ১৬৫২)। আলেমগণ ব্যাখ্যায় বলেন, তিনি ব্যক্তিগত লাভের জন্য চাননি; বিশেষ জ্ঞান ও যোগ্যতা থাকায় মানুষকে দুর্ভিক্ষ থেকে বাঁচাতে নির্দিষ্ট দায়িত্ব চেয়েছিলেন। কাজেই নিয়ত ও যোগ্যতা দুটোই বিচার্য। তাঁর পদের নাম কুরআনে নেই—«প্রধানমন্ত্রী» বা এ ধরনের কোনো আধুনিক পদবি আমরা বসাব না। এভাবেই আল্লাহ ইউসুফকে সেই ভূমিতে প্রতিষ্ঠা দিলেন (১২:৫৬–৫৭)। আপনি কি এমন কোনো দায়িত্ব এড়িয়ে যাচ্ছেন, যা আপনি ভালোভাবে করতে পারতেন? আবার এমন কোনো পদ কি চাইছেন, যার যোগ্যতা আপনার নেই?',
    previewEn:
        'Inside the Aziz’s home came the fiercest private trial of Yusuf’s life—leading unjustly to prison, yet transforming a cell into a sanctuary of da’wah, wisdom, and a path to restoring Egypt from famine.',
    bodyEn:
        'When the Aziz’s wife tried to seduce Yusuf behind locked doors, he cried: “I seek refuge in Allah! Indeed, he is my master who has made good my residence” (12:23). His shirt torn from behind proved his innocence (12:26–27). In Sahih al-Bukhari (660) and Sahih Muslim (1031), resisting temptation out of fear of Allah earns shade on the Day of Judgment.\n\n'
        'Even after proof cleared him, Yusuf prayed that prison was dearer than sin (12:33) and was detained for several years (“bid’a sinin”). Inside prison, before interpreting the dreams of two youths, he invited them warmly to pure monotheism (12:37–41). Sahih al-Bukhari (3372) and Muslim (151) preserve the Prophet’s admiration for Yusuf’s extraordinary patience.\n\n'
        'When the king dreamt of seven fat and seven lean cows (12:43), Yusuf offered not just interpretation but a comprehensive agricultural storage strategy (12:47–49). Refusing release until his innocence was publicly cleared (12:50–53), Yusuf then accepted stewardship over the land’s storehouses—not for ego, but to save lives through integrity and competence (12:55).',
    verses: [
      QsQuranVerse(
        arabic: 'قَالَ مَعَاذَ اللَّهِ ۖ إِنَّهُ رَبِّي أَحْسَنَ مَثْوَايَ ۖ إِنَّهُ لَا يُفْلِحُ الظَّالِمُونَ',
        transliterationBn: 'কালা মাআযাল্লাহ, ইন্নাহূ রাব্বী আহসানা মাসওয়াইয়া, ইন্নাহূ লা ইউফলিহুয যালিমূন।',
        meaningBn:
            'তিনি বললেন, আল্লাহর আশ্রয় চাই। নিশ্চয়ই তিনি আমার রব, তিনি আমার থাকার ব্যবস্থা উত্তম করেছেন। নিশ্চয়ই জালিমরা সফল হয় না।',
        meaningEn:
            'He said: I seek refuge in Allah. Indeed, he is my master, who has made good my residence. Indeed, wrongdoers will not succeed.',
        reference: 'সূরা ইউসুফ ১২:২৩',
        referenceEn: 'Surah Yusuf 12:23',
      ),
      QsQuranVerse(
        arabic: 'قَالَ رَبِّ السِّجْنُ أَحَبُّ إِلَيَّ مِمَّا يَدْعُونَنِي إِلَيْهِ ۖ وَإِلَّا تَصْرِفْ عَنِّي كَيْدَهُنَّ أَصْبُ إِلَيْهِنَّ وَأَكُن مِّنَ الْجَاهِلِينَ',
        transliterationBn: 'কালা রাব্বিস সিজনু আহাব্বু ইলাইয়া মিম্মা ইয়াদউনানী ইলাইহি, ওয়া ইল্লা তাসরিফ আন্নী কাইদাহুন্না আসবু ইলাইহিন্না ওয়া আকুম মিনাল জাহিলীন।',
        meaningBn:
            'তিনি বললেন, হে আমার রব, তারা আমাকে যেদিকে ডাকছে তার চেয়ে কারাগার আমার কাছে অধিক প্রিয়। আর আপনি যদি আমার থেকে তাদের কৌশল দূর না করেন, তবে আমি তাদের দিকে ঝুঁকে পড়ব এবং অজ্ঞদের অন্তর্ভুক্ত হব।',
        meaningEn:
            'He said: My Lord, prison is more to my liking than that to which they invite me. And if You do not avert from me their plan, I might incline toward them and be among the ignorant.',
        reference: 'সূরা ইউসুফ ১২:৩৩',
        referenceEn: 'Surah Yusuf 12:33',
      ),
      QsQuranVerse(
        arabic: 'وَمَا أُبَرِّئُ نَفْسِي ۚ إِنَّ النَّفْسَ لَأَمَّارَةٌ بِالسُّوءِ إِلَّا مَا رَحِمَ رَبِّي ۚ إِنَّ رَبِّي غَفُورٌ رَّحِيمٌ',
        transliterationBn: 'ওয়া মা উবাররিউ নাফসী, ইন্নান নাফসা লাআম্মারাতুম বিস সূ, ইল্লা মা রাহিমা রাব্বী, ইন্না রাব্বী গাফূরুর রাহীম।',
        meaningBn:
            'আমি নিজেকে নির্দোষ দাবি করি না। নিশ্চয়ই নফস মন্দ কাজের প্রতি প্ররোচিত করে, তবে আমার রব যাকে দয়া করেন। নিশ্চয়ই আমার রব ক্ষমাশীল, দয়াময়।',
        meaningEn:
            'And I do not acquit myself. Indeed, the soul is a persistent enjoiner of evil, except those upon which my Lord has mercy.',
        reference: 'সূরা ইউসুফ ১২:৫৩',
        referenceEn: 'Surah Yusuf 12:53',
      ),
      QsQuranVerse(
        arabic: 'قَالَ اجْعَلْنِي عَلَىٰ خَزَائِنِ الْأَرْضِ ۖ إِنِّي حَفِيظٌ عَلِيمٌ',
        transliterationBn: 'কালাজআলনী আলা খাযাইনিল আরদি, ইন্নী হাফীযুন আলীম।',
        meaningBn:
            'তিনি বললেন, আমাকে দেশের ভাণ্ডারসমূহের দায়িত্বে নিয়োগ করুন। আমি সংরক্ষণকারী ও জ্ঞানী।',
        meaningEn:
            'He said: Appoint me over the storehouses of the land. Indeed, I will be a knowing guardian.',
        reference: 'সূরা ইউসুফ ১২:৫৫',
        referenceEn: 'Surah Yusuf 12:55',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_yusuf_ch3',
    number: 3,
    titleKey: 'qs_doc_yusuf_ch3_title',
    readMinutes: 13,
    coverAssetPath: 'assets/images/doc_yusuf_ch3_granary.jpg',
    previewBn:
        'দুর্ভিক্ষের বছরগুলোতে মিশরের দরজায় এসে দাঁড়াল সেই ভাইয়েরা, যারা ইউসুফকে কূপে ফেলেছিল। প্রতিশোধ নয়—ক্ষমা, আশা আর আল্লাহর পরিকল্পনার বিজয়ে পূর্ণ হলো শৈশবের স্বপ্ন ও তাঁর শেষ দোয়া।',
    bodyBn:
        'দুর্ভিক্ষ ও ভাইদের আগমন\n'
        'ভাণ্ডারের দায়িত্ব নেওয়ার পর এল সেই দুর্ভিক্ষের বছরগুলো। ইউসুফের ভাইয়েরা এল এবং তাঁর কাছে উপস্থিত হলো। তিনি তাদের চিনলেন, আর তারা তাঁকে চিনল না (সূরা ইউসুফ, ১২:৫৮)। কেন চিনল না, তা কুরআন বলেনি; সম্ভবত বহু বছর পার হয়ে গেছে, আর তারা তাঁকে কূপের শিশু ভেবে রেখেছিল। তিনি তাদের পূর্ণ রসদ দিলেন এবং বললেন, তোমাদের সৎ ভাইকে আমার কাছে নিয়ে এসো; নইলে আর মাপ থাকবে না (১২:৫৯–৬০)। উদ্দেশ্য ছিল ছোট ভাইকে দেখা, কিন্তু তিনি তাদের অপমান করলেন না। বরং তাদের মূলধন বস্তায় ফিরিয়ে রাখতে বললেন, যেন উদারতায় তারা আবার ফিরে আসে (১২:৬২)।\n\n'
        'ইয়াকুব আলাইহিস সালাম প্রথমে শঙ্কা প্রকাশ করলেন, কিন্তু আল্লাহর নামে অঙ্গীকার নিয়ে বিনইয়ামিনকে পাঠালেন (১২:৬৩–৬৬)। সতর্কতা ও তাওয়াক্কুলের সমন্বয়ে বললেন, এক দরজা দিয়ে নয়, ভিন্ন ভিন্ন দরজা দিয়ে প্রবেশ করো; হুকুম কেবল আল্লাহর (১২:৬৭)। অনেক মুফাসসির একে নজর লাগার আশঙ্কা বলেছেন—সহিহ মুসলিমে (২১৮৮) নজর সত্য বলা হয়েছে—তবে আয়াতে কারণ স্পষ্ট নয়।\n\n'
        'পাত্র ও তার অর্থ\n'
        'ইউসুফ তাঁর ভাইকে গোপনে নিজের পরিচয় দিলেন এবং সান্ত্বনা দিলেন (১২:৬৯)। এরপর পানপাত্র ভাইয়ের মালপত্রে রেখে দিলেন; ঘোষণাকারী ডাকল, তোমরা চোর (১২:৭০)। ভাইয়েরা নিজেরাই বলল, যার মালপত্রে তা পাওয়া যাবে, সে-ই তার শাস্তি (১২:৭৫)। কুরআন বলছে: «এভাবে আমি ইউসুফের জন্য কৌশল করলাম। আল্লাহর ইচ্ছা ছাড়া সে রাজার আইনে তার ভাইকে রাখতে পারত না» (সূরা ইউসুফ, ১২:৭৬)। ভাই বিনইয়ামিনের সম্মতি বা ঘোষণাকারীর নির্দেশনার বিস্তারিত নিয়ে তাফসিরে আলোচনা আছে, কুরআনে স্পষ্ট নয়। ভাইয়েরা ফিরে গিয়ে বাবাকে জানালে ইয়াকুব আলাইহিস সালাম আবার বললেন: «সবরুন জামিল»—আশা করি, আল্লাহ তাদের সবাইকে আমার কাছে ফিরিয়ে আনবেন (১২:৮৩)।\n\n'
        'ইয়াকুবের কান্না ও আশা না হারানো\n'
        'শোকে ইয়াকুব আলাইহিস সালামের দুই চোখ সাদা হয়ে গেল, তিনি দুঃখ চেপে রাখলেন (১২:৮৪)। ছেলেরা আপত্তি করলে তিনি বললেন: «আমি আমার অসহনীয় দুঃখ ও বেদনা কেবল আল্লাহর কাছেই নিবেদন করি, আর আল্লাহর পক্ষ থেকে আমি এমন কিছু জানি, যা তোমরা জানো না» (সূরা ইউসুফ, ১২:৮৬)। কান্না ধৈর্যের বিরোধী নয়। সহিহ বুখারির ১৩০৩ নম্বর হাদিসে আছে, নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লামের পুত্র ইবরাহিমের মৃত্যুতে তাঁর চোখ অশ্রুসিক্ত হয়েছিল এবং তিনি বলেছিলেন, চোখ অশ্রু ঝরায়, হৃদয় ব্যথিত হয়, আর আমরা তা-ই বলি যা আমাদের রবকে সন্তুষ্ট করে। চোখ সাদা হয়ে যাওয়ার কোনো চিকিৎসাগত নাম আমরা দেব না, কুরআনের বর্ণনাই রাখব। তিনি পুত্রদের বললেন: «যাও, ইউসুফ ও তার ভাইয়ের খোঁজ করো। আর আল্লাহর রহমত থেকে নিরাশ হয়ো না। নিশ্চয়ই কাফির সম্প্রদায় ছাড়া কেউ আল্লাহর রহমত থেকে নিরাশ হয় না» (সূরা ইউসুফ, ১২:৮৭)।\n\n'
        'পরিচয় প্রকাশ ও ঐতিহাসিক ক্ষমা\n'
        'তৃতীয় যাত্রায় ভাইয়েরা সামান্য পুঁজি নিয়ে দানের আবেদন জানাল (১২:৮৮)। ইউসুফ জিজ্ঞেস করলেন: «তোমরা কি জানো, ইউসুফ ও তার ভাইয়ের সঙ্গে তোমরা কী করেছিলে, যখন তোমরা অজ্ঞ ছিলে?» (১২:৮৯)। তিনি অভিযোগ নয়, «তোমরা অজ্ঞ ছিলে» বলে ক্ষমার দরজা খুলে দিলেন। তারা চমকে জিজ্ঞেস করলে তিনি বললেন: «আমিই ইউসুফ, আর এ আমার ভাই। আল্লাহ আমাদের ওপর অনুগ্রহ করেছেন। নিশ্চয়ই যে তাকওয়া অবলম্বন করে ও ধৈর্য ধরে, আল্লাহ সৎকর্মশীলদের প্রতিদান নষ্ট করেন না» (সূরা ইউসুফ, ১২:৯০)। ভাইয়েরা অপরাধ স্বীকার করলে তিনি ঘোষণা করলেন: «আজ তোমাদের বিরুদ্ধে কোনো অভিযোগ নেই। আল্লাহ তোমাদের ক্ষমা করুন। আর তিনি দয়ালুদের মধ্যে শ্রেষ্ঠ দয়ালু» (সূরা ইউসুফ, ১২:৯২)। মক্কা বিজয়ের দিনে নবী সাল্লাল্লাহু আলাইহি ওয়া সাল্লামও এই ভাষায় কুরাইশদের ক্ষমা করেছিলেন—এটি প্রসিদ্ধ ঐতিহাসিক বর্ণনা, যার সনদ নিয়ে মুহাদ্দিসদের আলোচনা আছে।\n\n'
        'এরপর তিনি নিজের জামা পিতার মুখে রাখার জন্য পাঠালেন (১২:৯৩)। কাফেলা ছাড়তেই ইয়াকুব আলাইহিস সালাম বললেন, আমি ইউসুফের ঘ্রাণ পাচ্ছি (১২:৯৪), আর জামা মুখে রাখতেই তিনি দৃষ্টিশক্তি ফিরে পেলেন (১২:৯৬)। ছেলেরা ক্ষমা চাইলে তিনি বললেন, আমি শীঘ্রই আমার রবের কাছে তোমাদের জন্য ক্ষমা চাইব (১২:৯৭–৯৮)। (সেহরির সময় বা জুমার রাতের ব্যাখ্যাগুলো নিয়ে সূত্রের আলোচনা আছে, তাই নিশ্চিত করে বলা হচ্ছে না।)\n\n'
        'মিলন, স্বপ্নের পূর্ণতা ও তাঁর শেষ দোয়া\n'
        'তাঁরা মিশরে পৌঁছালে ইউসুফ আলাইহিস সালাম পিতামাতাকে সিংহাসনে বসালেন; সবাই তাঁর সামনে সিজদায় লুটিয়ে পড়ল (১২:৯৯–১০০)। অনেক আলেমের মতে, এটি ছিল পূর্ববর্তী শরিয়তে সম্মানসূচক অভিবাদন; আমাদের শরিয়তে আল্লাহ ছাড়া কাউকে সিজদা করা জায়েজ নয়। তিনি বললেন, এটিই আমার আগের স্বপ্নের ব্যাখ্যা। লক্ষ করুন, তিনি বললেন আল্লাহ আমাকে কারাগার থেকে বের করেছেন—কূপের কথা বললেন না, এবং কলহের কারণ শয়তানের দিকে ফিরিয়ে ভাইদের লজ্জা থেকে বাঁচালেন (১২:১০০)। স্বপ্ন দেখা থেকে এই মিলন পর্যন্ত কত বছর গেছে, তা কুরআনে নেই (চল্লিশ বছরের বর্ণনাগুলো নিশ্চিত নয়)।\n\n'
        'রাজত্ব ও সম্মানের শীর্ষে দাঁড়িয়েও ইউসুফ আলাইহিস সালাম দোয়া করলেন: «হে আমার রব, আপনি আমাকে রাজত্ব দিয়েছেন এবং স্বপ্নের ব্যাখ্যা শিখিয়েছেন। হে আসমান ও জমিনের স্রষ্টা, আপনিই দুনিয়া ও আখিরাতে আমার অভিভাবক। আমাকে মুসলিম অবস্থায় মৃত্যু দিন এবং সৎকর্মশীলদের সঙ্গে মিলিত করুন» (সূরা ইউসুফ, ১২:১০১)। তাঁর মৃত্যুর সময়, বয়স (বাইবেলীয় ঐতিহ্যে ১১০ বছর) বা কবরের স্থান কুরআন বা সহিহ হাদিসে নেই, তাই আমরা কোনো দাবি করছি না।\n\n'
        'পুরো ঘটনার যুক্তি-ধারা ও শিক্ষা\n'
        'স্বপ্ন → হিংসা → কূপ → দাসত্ব → আযীযের ঘর → পরীক্ষা → কারাগার → দাওয়াত → রাজার স্বপ্ন → ক্ষমতা → দুর্ভিক্ষ → পরিচয় প্রকাশ → ক্ষমা → মিলন। যা ক্ষতি মনে হয়েছিল, তা-ই ছিল সাফল্যের ভিত্তি। কুরআন নিজেই উপসংহার দিয়েছে: «তাদের কাহিনিতে বুদ্ধিমানদের জন্য অবশ্যই শিক্ষা আছে» (সূরা ইউসুফ, ১২:১১১)।\n\n'
        'আটটি শিক্ষা\n'
        '১. হিংসা নিজের ক্ষতি করে, আর যার বিরুদ্ধে হিংসা, আল্লাহ তাকে বাড়িয়ে দিতে পারেন।\n'
        '২. গোপন পরীক্ষায় আল্লাহর আশ্রয় সবচেয়ে বড় ঢাল।\n'
        '৩. কারাগারেও দাওয়াত ও চরিত্র ঠিক রাখা যায়।\n'
        '৪. যোগ্যতা থাকলে জনকল্যাণের দায়িত্ব নেওয়া দোষের নয়।\n'
        '৫. ক্ষমতা পেলে প্রতিশোধ নয়, ক্ষমা।\n'
        '৬. কান্না ও ধৈর্য একসঙ্গে থাকতে পারে।\n'
        '৭. আশা কখনো হারাতে নেই।\n'
        '৮. আল্লাহর পরিকল্পনা আমাদের ধারণার চেয়ে উত্তম।\n\n'
        'আত্মসমালোচনা ও আজকের আমল\n'
        'নিজেকে জিজ্ঞাসা করুন: আমি কি কারও সাফল্যে কষ্ট পাই? সাফল্যের পর কি কাউকে ছোট করি? অপমানিত হলে কি প্রতিশোধ ভাবি? দীর্ঘ অপেক্ষায় কি আল্লাহর প্রতি আস্থা হারাই? আজ সূরা ইউসুফের শেষ রুকু অর্থসহ পড়ুন। যাকে ক্ষমা করা বাকি, তার জন্য আল্লাহর কাছে কল্যাণ চান। আর ১২:১০১-এর দোয়াটি একবার হৃদয় থেকে পড়ুন।\n\n'
        'শেষ দোয়া\n'
        'হে আল্লাহ, আপনি আমাদের ধৈর্য দিন, যেমন ইয়াকুব আলাইহিস সালামকে দিয়েছিলেন। আমাদের পবিত্রতা দিন, যেমন ইউসুফ আলাইহিস সালামকে দিয়েছিলেন। আমাদের অন্তর থেকে হিংসা দূর করুন। আমাদের ক্ষমা করার শক্তি দিন। আমাদের পরীক্ষার ফল সুন্দর করুন, পরিবারকে নিরাপদ রাখুন, আর আমাদের ঈমানের ওপর মৃত্যু দিন এবং সৎকর্মশীলদের সঙ্গে মিলিত করুন। আমিন, ইয়া রাব্বাল আলামিন।',
    previewEn:
        'When famine brought the very brothers who betrayed him to Egypt’s doors, Yusuf answered past cruelty not with revenge, but with dignity, forgiveness, and a prayer to die in faith.',
    bodyEn:
        'During the famine, Yusuf’s brothers came seeking grain, unaware that the noble steward before them was the brother they abandoned (12:58). Showing generosity while asking for his youngest brother (12:59–62), Yusuf reunited with his family after testing their hearts—never to avenge, only to witness genuine change.\n\n'
        'Through years of grief that turned his eyes white, Prophet Yaqub taught believers to complain only to Allah (12:86) and never despair of His mercy (12:87)—reminding us, alongside Sahih al-Bukhari (1303), that tears and patience walk hand in hand. When Yusuf revealed himself (12:90), he silenced every fear: “No blame will there be upon you today. May Allah forgive you” (12:92).\n\n'
        'As his childhood dream came true upon the throne (12:100), Yusuf spared his brothers shame by speaking of prison rather than the well, and offered his ultimate prayer—not for power, but to die as a Muslim joined with the righteous (12:101). Truly, in their stories is a lesson for those of understanding (12:111). Ameen.',
    verses: [
      QsQuranVerse(
        arabic: 'إِنَّمَا أَشْكُو بَثِّي وَحُزْنِي إِلَى اللَّهِ وَأَعْلَمُ مِنَ اللَّهِ مَا لَا تَعْلَمُونَ',
        transliterationBn: 'ইন্নামা আশকূ বাসসী ওয়া হুযনী ইলাল্লাহি ওয়া আলামু মিনাল্লাহি মা লা তালামূন।',
        meaningBn:
            'আমি আমার অসহনীয় দুঃখ ও বেদনা কেবল আল্লাহর কাছেই নিবেদন করি, আর আল্লাহর পক্ষ থেকে আমি এমন কিছু জানি, যা তোমরা জানো না।',
        meaningEn:
            'I only complain of my suffering and my grief to Allah, and I know from Allah that which you do not know.',
        reference: 'সূরা ইউসুফ ১২:৮৬',
        referenceEn: 'Surah Yusuf 12:86',
      ),
      QsQuranVerse(
        arabic: 'قَالَ أَنَا يُوسُفُ وَهَٰذَا أَخِي ۖ قَدْ مَنَّ اللَّهُ عَلَيْنَا ۖ إِنَّهُ مَن يَتَّقِ وَيَصْبِرْ فَإِنَّ اللَّهَ لَا يُضِيعُ أَجْرَ الْمُحْسِنِينَ',
        transliterationBn: 'কালা আনা ইউসুফু ওয়া হাযা আখী, কাদ মান্নাল্লাহু আলাইনা, ইন্নাহূ মাই ইয়াত্তাকি ওয়া ইয়াসবির ফাইন্নাল্লাহা লা ইউদীউ আজরাল মুহসিনীন।',
        meaningBn:
            'তিনি বললেন, আমিই ইউসুফ, আর এ আমার ভাই। আল্লাহ আমাদের ওপর অনুগ্রহ করেছেন। নিশ্চয়ই যে তাকওয়া অবলম্বন করে ও ধৈর্য ধরে, আল্লাহ সৎকর্মশীলদের প্রতিদান নষ্ট করেন না।',
        meaningEn:
            'He said: I am Joseph, and this is my brother. Allah has certainly favored us. Indeed, he who fears Allah and is patient—then indeed, Allah does not allow to be lost the reward of those who do good.',
        reference: 'সূরা ইউসুফ ১২:৯০',
        referenceEn: 'Surah Yusuf 12:90',
      ),
      QsQuranVerse(
        arabic: 'قَالَ لَا تَثْرِيبَ عَلَيْكُمُ الْيَوْمَ ۖ يَغْفِرُ اللَّهُ لَكُمْ ۖ وَهُوَ أَرْحَمُ الرَّاحِمِينَ',
        transliterationBn: 'কালা লা তাসরীবা আলাইকুমুল ইয়াওমা, ইয়াগফিরুল্লাহু লাকুম, ওয়া হুয়া আরহামুর রাহিমীন।',
        meaningBn:
            'তিনি বললেন, আজ তোমাদের বিরুদ্ধে কোনো অভিযোগ নেই। আল্লাহ তোমাদের ক্ষমা করুন। আর তিনি দয়ালুদের মধ্যে শ্রেষ্ঠ দয়ালু।',
        meaningEn:
            'He said: No blame will there be upon you today. May Allah forgive you; and He is the most merciful of the merciful.',
        reference: 'সূরা ইউসুফ ১২:৯২',
        referenceEn: 'Surah Yusuf 12:92',
      ),
      QsQuranVerse(
        arabic: 'رَبِّ قَدْ آتَيْتَنِي مِنَ الْمُلْكِ وَعَلَّمْتَنِي مِن تَأْوِيلِ الْأَحَادِيثِ ۚ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ أَنتَ وَلِيِّي فِي الدُّنْيَا وَالْآخِرَةِ ۖ تَوَفَّنِي مُسْلِمًا وَأَلْحِقْنِي بِالصَّالِحِينَ',
        transliterationBn: 'রাব্বি কাদ আতাইতানী মিনাল মুলকি ওয়া আল্লামতানী মিন তাবীলিল আহাদীস, ফাতিরাস সামাওয়াতি ওয়াল আরদি, আনতা ওয়ালিয়্যী ফিদ দুনইয়া ওয়াল আখিরাহ, তাওয়াফফানী মুসলিমাওঁ ওয়া আলহিকনী বিস সালিহীন।',
        meaningBn:
            'হে আমার রব, আপনি আমাকে রাজত্ব দিয়েছেন এবং স্বপ্নের ব্যাখ্যা শিখিয়েছেন। হে আসমান ও জমিনের স্রষ্টা, আপনিই দুনিয়া ও আখিরাতে আমার অভিভাবক। আমাকে মুসলিম অবস্থায় মৃত্যু দিন এবং সৎকর্মশীলদের সঙ্গে মিলিত করুন।',
        meaningEn:
            'My Lord, You have given me something of sovereignty and taught me of the interpretation of dreams. Creator of the heavens and earth, You are my protector in this world and in the Hereafter. Cause me to die a Muslim and join me with the righteous.',
        reference: 'সূরা ইউসুফ ১২:১০১',
        referenceEn: 'Surah Yusuf 12:101',
      ),
      QsQuranVerse(
        arabic: 'لَقَدْ كَانَ فِي قَصَصِهِمْ عِبْرَةٌ لِّأُولِي الْأَلْبَابِ',
        transliterationBn: 'লাকাদ কানা ফী কাসাসিহিম ইবরাতুল লিউলিল আলবাব।',
        meaningBn:
            'তাদের কাহিনিতে বুদ্ধিমানদের জন্য অবশ্যই শিক্ষা আছে।',
        meaningEn:
            'There was certainly in their stories a lesson for those of understanding.',
        reference: 'সূরা ইউসুফ ১২:১১১ (আয়াতের অংশ)',
        referenceEn: 'Surah Yusuf 12:111 (excerpt)',
      ),
    ],
  ),
];

const List<QsDocumentaryChapter> _kNuhChapters = [
  QsDocumentaryChapter(
    id: 'qs_nuh_ch1',
    number: 1,
    titleKey: 'qs_doc_nuh_ch1_title',
    readMinutes: 10,
    coverAssetPath: 'assets/images/doc_nuh_ch1_dawn.jpg',
    previewBn:
        'একদিন পৃথিবীতে কেউ মূর্তিপূজা করত না। তারপর কী ঘটল, যে একটি পুরো জাতি পাথর ও কাঠের সামনে মাথা নোয়াল? আর কে এসেছিলেন তাদের ফেরাতে, সাড়ে নয়শো বছর ধরে? আজ সেই প্রথম রাসূল নূহ আলাইহিস সালামের গল্প।',
    bodyBn:
        'আসসালামু আলাইকুম। আজ Qalbe Salim-এ শুরু করছি নবী নূহ আলাইহিস সালামের পূর্ণ কাহিনি, কুরআন, সহিহ হাদিস, ইতিহাস ও বিজ্ঞানের আলোকে।\n\n'
        'উৎসের মান যেভাবে বলা হবে\n'
        '১. কুরআনে সুস্পষ্ট: নিশ্চিত।\n'
        '২. সহিহ হাদিসে: সূত্রসহ নিশ্চিত।\n'
        '৩. তাফসির, ইতিহাস বা ইসরাঈলি বর্ণনা: ভিন্নমত আছে, সতর্কতার সঙ্গে উল্লেখ করা হবে।\n\n'
        'প্রথম রাসূল\n'
        'কিয়ামতের দিনের শাফাআতের দীর্ঘ হাদিসে মানুষ নূহ আলাইহিস সালামের কাছে গিয়ে বলবে, হে নূহ, আপনি পৃথিবীবাসীর কাছে প্রথম রাসূল (সহিহ বুখারি: ৩৩৪০, সহিহ মুসলিম: ১৯৪)। «প্রথম নবী» নয়, প্রথম রাসূল, যাঁকে শিরকের যুগে পাঠানো হয়েছিল। কুরআন বলছে: «আমি নূহকে তাঁর জাতির কাছে পাঠিয়েছিলাম। তিনি বললেন, হে আমার জাতি, আল্লাহর ইবাদত করো, তিনি ছাড়া তোমাদের কোনো ইলাহ নেই» (সূরা আল-আরাফ, ৭:৫৯)।\n\n'
        'মূর্তির জন্মকথা\n'
        'সূরা নূহে আল্লাহ পাঁচটি দেবতার নাম উল্লেখ করেছেন: ওয়াদ, সুওয়া, ইয়াগুস, ইয়াউক ও নাসর (৭১:২৩)। সহিহ বুখারির ৪৯২০ নম্বর হাদিসে ইবনে আব্বাস রাদিয়াল্লাহু আনহু ব্যাখ্যা করেছেন, এরা ছিল নূহের জাতির কিছু নেককার মানুষের নাম। তাঁদের মৃত্যুর পর শয়তান তাঁদের স্মরণে মূর্তি বানানোর পরামর্শ দিল। সেই প্রজন্ম তাদের পূজা করেনি, কিন্তু জ্ঞান হারানোর পর পরবর্তীরা করল। এই বর্ণনা আমাদের একটি গভীর সতর্কতা দেয়: অতিরিক্ত ভক্তি ও ভুল স্মরণ কীভাবে শিরকের দরজা খুলতে পারে। আমরা কি কাউকে এতটা উঁচুতে তুলছি, যার স্থান কেবল আল্লাহর প্রাপ্য?\n\n'
        'সাড়ে নয়শো বছরের দাওয়াত\n'
        'পৃথিবীর প্রথম রাসূল হিসেবে শিরকের যুগে এসে নূহ আলাইহিস সালাম দীর্ঘ দাওয়াতের পথ শুরু করলেন। কুরআন বলছে: «তিনি তাদের মধ্যে পঞ্চাশ বছর কম এক হাজার বছর অবস্থান করলেন» (সূরা আল-আনকাবুত, ২৯:১৪)। লক্ষ্য করুন, আয়াতে তাঁর দাওয়াতের সময়কাল বলা হয়েছে, ৯৫০ বছর। কিছু আলেম এটিকে তাঁর মোট বয়স না বলে দাওয়াতের সময় বলেছেন, কারণ আয়াতের ভাষা সেটিই বোঝায়। তাঁর বয়স কত ছিল, তা কুরআন বা সহিহ হাদিসে নেই।\n\n'
        'দিনে ও রাতে\n'
        'সূরা নূহ পুরোটাই তাঁর দাওয়াতের বিবরণ: «তিনি বললেন, হে আমার রব, আমি আমার জাতিকে রাতে ও দিনে ডেকেছি» (সূরা নূহ, ৭১:৫)। তারা আরও দূরে সরে গেল (৭১:৬)। যতবার তিনি ডাকলেন ক্ষমা পাওয়ার জন্য, তারা কানে আঙুল দিল, কাপড়ে নিজেদের ঢেকে নিল, জেদ ধরল ও অহংকার করল (৭১:৭)। তিনি নানা পদ্ধতি চেষ্টা করলেন: প্রকাশ্যে ডাকলেন, গোপনেও ডাকলেন (৭১:৮–৯)।\n\n'
        'ক্ষমা ও সমৃদ্ধি\n'
        'তিনি তাদের বললেন: «তোমাদের রবের কাছে ক্ষমা চাও। নিশ্চয়ই তিনি অত্যন্ত ক্ষমাশীল। তিনি তোমাদের ওপর প্রচুর বৃষ্টি পাঠাবেন» (সূরা নূহ, ৭১:১০–১১)। পরের আয়াতে আছে সম্পদ ও সন্তান বৃদ্ধি, বাগান ও নদী (৭১:১২)। এখানে ইস্তিগফার, অর্থাৎ ক্ষমা চাওয়া ও সমাজের কল্যাণ একসঙ্গে বাঁধা। এটি বিজ্ঞানের প্রমাণ নয়, একটি নৈতিক ও আধ্যাত্মিক নীতি।\n\n'
        'প্রকৃতির দিকে ইঙ্গিত\n'
        'তিনি তাদের আকাশ, চাঁদ, সূর্য ও উদ্ভিদের সৃষ্টির কথা স্মরণ করালেন (৭১:১৫–১৮)—তোমরা কেন আল্লাহর মহত্ত্ব সম্পর্কে ভাবো না? আপনি কি কাউকে উপদেশ দিয়ে বছরের পর বছর অপেক্ষা করতে পারেন? নূহের ধৈর্য আমাদের শেখায়, দাওয়াতের দায়িত্ব আমাদের, ফলাফল আল্লাহর।',
    previewEn:
        'Once, no one on earth worshiped idols. What changed—and who stepped forward for 950 years to call humanity back to one God? Today begins the story of Prophet Nuh, the first Messenger to mankind.',
    bodyEn:
        'Assalamu Alaikum. Today in Qalbe Salim, we begin the story of Prophet Nuh (peace be upon him) through the Quran, authentic Hadith, history, and science.\n\n'
        'In the authentic hadith of intercession (Sahih al-Bukhari 3340, Muslim 194), humanity addresses Nuh as the first Messenger sent to the people of earth, calling his nation to worship Allah alone (Surah Al-A’raf 7:59). Sahih al-Bukhari (4920) explains how the five idols named in Surah Nuh (71:23) began as statues honoring righteous forebears—warning us how excess veneration can open the door to shirk once knowledge fades.\n\n'
        'For 950 years (“a thousand years less fifty”, Surah Al-Ankabut 29:14), Nuh called his people night and day, publicly and privately (71:5–9), even as they covered their ears in arrogance. He linked seeking forgiveness (istighfar) with rain, renewal, and blessing (71:10–12) and directed their gaze to the skies, moon, sun, and earth (71:15–18). Our duty is sincere calling; the outcome belongs solely to Allah.',
    verses: [
      QsQuranVerse(
        arabic: 'لَقَدْ أَرْسَلْنَا نُوحًا إِلَىٰ قَوْمِهِ فَقَالَ يَا قَوْمِ اعْبُدُوا اللَّهَ مَا لَكُم مِّنْ إِلَٰهٍ غَيْرُهُ',
        transliterationBn: 'লাকাদ আরসালনা নূহান ইলা কাওমিহী ফাকালা ইয়া কাওমিবুদুল্লাহা মা লাকুম মিন ইলাহিন গাইরুহ।',
        meaningBn:
            'আমি নূহকে তাঁর জাতির কাছে পাঠিয়েছিলাম। তিনি বললেন, হে আমার জাতি, আল্লাহর ইবাদত করো, তিনি ছাড়া তোমাদের কোনো ইলাহ নেই।',
        meaningEn:
            'We had certainly sent Noah to his people, and he said: O my people, worship Allah; you have no deity other than Him.',
        reference: 'সূরা আল-আরাফ ৭:৫৯ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-A’raf 7:59 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'فَلَبِثَ فِيهِمْ أَلْفَ سَنَةٍ إِلَّا خَمْسِينَ عَامًا',
        transliterationBn: 'ফালাবিসা ফীহিম আলফা সানাতিন ইল্লা খামসীনা আমা।',
        meaningBn:
            'তিনি তাদের মধ্যে পঞ্চাশ বছর কম এক হাজার বছর অবস্থান করলেন।',
        meaningEn:
            'And he remained among them a thousand years minus fifty years.',
        reference: 'সূরা আল-আনকাবুত ২৯:১৪ (আয়াতের অংশ)',
        referenceEn: 'Surah Al-Ankabut 29:14 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'قَالَ رَبِّ إِنِّي دَعَوْتُ قَوْمِي لَيْلًا وَنَهَارًا',
        transliterationBn: 'কালা রাব্বি ইন্নী দাআওতু কাওমী লাইলাঁও ওয়া নাহারা।',
        meaningBn:
            'তিনি বললেন, হে আমার রব, আমি আমার জাতিকে রাতে ও দিনে ডেকেছি।',
        meaningEn:
            'He said: My Lord, indeed I invited my people night and day.',
        reference: 'সূরা নূহ ৭১:৫',
        referenceEn: 'Surah Nuh 71:5',
      ),
      QsQuranVerse(
        arabic: 'فَقُلْتُ اسْتَغْفِرُوا رَبَّكُمْ إِنَّهُ كَانَ غَفَّارًا يُرْسِلِ السَّمَاءَ عَلَيْكُم مِّدْرَارًا',
        transliterationBn: 'ফাকুলতুস তাগফিরূ রাব্বাকুম, ইন্নাহূ কানা গাফফারা, ইউরসিলিস সামাআ আলাইকুম মিদরারা।',
        meaningBn:
            'আমি বলেছিলাম, তোমাদের রবের কাছে ক্ষমা চাও। নিশ্চয়ই তিনি অত্যন্ত ক্ষমাশীল। তিনি তোমাদের ওপর প্রচুর বৃষ্টি পাঠাবেন।',
        meaningEn:
            'And said: Ask forgiveness of your Lord. Indeed, He is ever a Perpetual Forgiver. He will send [rain from] the sky upon you in showers.',
        reference: 'সূরা নূহ ৭১:১০–১১',
        referenceEn: 'Surah Nuh 71:10–11',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_nuh_ch2',
    number: 2,
    titleKey: 'qs_doc_nuh_ch2_title',
    readMinutes: 10,
    coverAssetPath: 'assets/images/doc_nuh_ch2_ark.jpg',
    previewBn:
        'নেতাদের অহংকারপূর্ণ তিনটি আপত্তি, নূহের শান্ত জবাব—এবং উপহাসের মাঝেই আল্লাহর ওহি অনুযায়ী তক্তা ও পেরেক দিয়ে নৌকা নির্মাণের ঐতিহাসিক নির্দেশ।',
    bodyBn:
        'নেতাদের তিনটি আপত্তি ও নূহের জবাব\n'
        'রাত-দিন দাওয়াতের মুখে জাতির নেতারা তিনটি অভিযোগ তুলল। সূরা হুদে তারা বলল, আমরা তো তোমাকে আমাদের মতোই মানুষ দেখছি। আর আমাদের মধ্যে যারা নীচু মানের, তারাই তোমার অনুসরণ করছে। আমাদের ওপর তোমাদের কোনো শ্রেষ্ঠত্ব দেখি না, বরং তোমাদের মিথ্যাবাদী মনে করি (১১:২৭)—অর্থাৎ: মানুষ রাসূল কেন? দরিদ্ররা কেন অনুসারী? তোমাদের বাড়তি মর্যাদা কোথায়?\n\n'
        'নূহ আলাইহিস সালাম শান্তভাবে জবাব দিলেন: আমি যদি আমার রবের পক্ষ থেকে সুস্পষ্ট প্রমাণের ওপর থাকি, আর তিনি আমাকে নিজের কাছ থেকে রহমত দিয়ে থাকেন, আর তা যদি তোমাদের কাছে অস্পষ্ট থাকে, তাহলে কি আমরা জোর করে তা তোমাদের ওপর চাপিয়ে দেব? (১১:২৮)। তিনি আরও বললেন: «হে আমার জাতি, আমি এর জন্য তোমাদের কাছে কোনো সম্পদ চাই না। আমার প্রতিদান আল্লাহর কাছে। আর আমি ঈমানদারদের তাড়িয়ে দেওয়ার লোক নই» (সূরা হুদ, ১১:২৯)। এখানে দুটি শিক্ষা: দাওয়াত পণ্য নয়, আর যারা ঈমান এনেছে, তাদের সামাজিক অবস্থান দেখে দূরে ঠেলে দেওয়া যাবে না। নবী মুহাম্মদ সাল্লাল্লাহু আলাইহি ওয়া সাল্লামকেও কুরআন বলেছে, যারা সকাল-সন্ধ্যা তাদের রবকে ডাকে, তাদের তাড়িয়ে দেবেন না (সূরা আল-আনআম, ৬:৫২)।\n\n'
        'চ্যালেঞ্জ ও শেষ ঘোষণা\n'
        'তারা বলল, হে নূহ, তুমি আমাদের সঙ্গে তর্ক করেছ, খুব তর্ক করেছ। এবার তুমি যে শাস্তির ভয় দেখাচ্ছ, তা নিয়ে এসো, যদি তুমি সত্যবাদী হও (১১:৩২)। তিনি বললেন, আল্লাহই তা আনবেন, যদি চান, আর তোমরা তাঁকে অক্ষম করতে পারবে না (১১:৩৩)। দীর্ঘ সময় পর আল্লাহ তাঁকে জানালেন, তোমার জাতির যারা আগে ঈমান এনেছে, তারা ছাড়া আর কেউ ঈমান আনবে না। তাই তারা যা করছে, তাতে দুঃখ করো না (১১:৩৬)। এই আয়াত আমাদের শেখায়, দাওয়াতের একটি সীমা আছে, আর সেই সীমা আল্লাহ জানেন। আপনি কি মানুষকে তার পোশাক, পদ বা সম্পদ দেখে মূল্য দেন?\n\n'
        'নৌকা নির্মাণের নির্দেশ ও উপকরণ\n'
        'এরপরই এল নৌকা নির্মাণের নির্দেশ: «তুমি আমার চোখের সামনে ও আমার ওহি অনুযায়ী নৌকা বানাও। আর জালিমদের ব্যাপারে আমাকে কিছু বলো না। নিশ্চয়ই তারা ডুবে যাবে» (সূরা হুদ, ১১:৩৭)। নৌকার উপকরণ সম্পর্কে কুরআনে একটি ইঙ্গিত আছে: «যাতিল আলওয়াহি ওয়া দুসুর», অর্থাৎ তক্তা ও পেরেক দিয়ে তৈরি (সূরা আল-কামার, ৫৪:১৩)। নৌকার দৈর্ঘ্য, প্রস্থ, নির্মাণকাল ও ধরন কুরআন বা সহিহ হাদিসে নেই। বাইবেলীয় বর্ণনায় নির্দিষ্ট মাপ আছে। আমরা কোনো মাপ নিশ্চিত করে বলছি না।\n\n'
        'উপহাস, প্লাবনের শুরু ও যাত্রার দোয়া\n'
        'তিনি নৌকা বানাতে থাকলেন, আর যখনই তাঁর জাতির নেতারা পাশ দিয়ে যেত, তারা তাঁকে উপহাস করত। তিনি বললেন, যদি তোমরা আমাদের নিয়ে হাসো, তবে আমরাও একদিন তোমাদের নিয়ে হাসব, যেমন তোমরা হাসছ (১১:৩৮)। এখানে একটি শান্ত আত্মবিশ্বাস আছে। তিনি রাগ করেননি, কেবল পরিণতির কথা জানিয়েছেন।\n\n'
        'যখন আমার নির্দেশ এল এবং «তান্নূর» উথলে উঠল, আমি বললাম, প্রত্যেক প্রাণীর এক জোড়া করে এবং তোমার পরিবারকে, যাদের বিরুদ্ধে আগে সিদ্ধান্ত হয়েছে তারা ছাড়া, আর ঈমানদারদের তাতে তুলে নাও (১১:৪০)। «তান্নূর» শব্দের ব্যাখ্যায় একাধিক মত আছে: চুলা, ভূমির ঝরনা বা কোনো নির্দিষ্ট স্থান। কুরআন সুনির্দিষ্টভাবে বলেনি। আর «প্রত্যেক প্রাণীর জোড়া» বলতে তাঁর অঞ্চলের প্রাণী, নাকি পৃথিবীর সব প্রাণী, তা নিয়েও আলেমদের মধ্যে আলোচনা আছে। আমরা তা নিশ্চিত করে বলছি না। সঙ্গে ছিল অল্প কিছু মানুষ (১১:৪০)।\n\n'
        'যাত্রার শুরুতে নূহ আলাইহিস সালাম বললেন: «এতে আরোহণ করো। আল্লাহর নামেই এর চলা ও থামা। নিশ্চয়ই আমার রব ক্ষমাশীল, দয়ালু» (সূরা হুদ, ১১:৪১)। যাত্রার শুরুতে সবচেয়ে বড় ভরসা: «বিসমিল্লাহ»। আপনি কি কোনো বড় কাজ শুরু করার সময়, যেমন পরীক্ষার আগে, «বিসমিল্লাহ» বলে শুরু করেন এবং ফলাফল আল্লাহর ওপর ছাড়েন?',
    previewEn:
        'Chieftains scorned Nuh’s poor followers and demanded miracles. After Allah revealed that none more would believe, came the command to build an ark of planks and nails under mockery.',
    bodyEn:
        'The elite objected that Nuh was only a human followed by the humble (Surah Hud 11:27). Calmly, he replied that guidance cannot be forced, asked no worldly reward, and refused to cast aside sincere believers for social status (11:28–29)—echoing Surah Al-An’am 6:52. When Allah revealed that no more of his nation would accept faith (11:36), He commanded Nuh to construct the ark under His watch and revelation (11:37), described in Surah Al-Qamar (54:13) as crafted of planks and nails—without specifying exact dimensions.\n\n'
        'Passing leaders mocked him, yet Nuh answered without anger (11:38). As the “tannur” gushed forth, Allah bade him board pairs of creatures, faithful believers, and his righteous family (11:40). Setting sail, Nuh uttered the timeless anchor of trust: “Embark therein; in the name of Allah is its course and its anchorage” (11:41).',
    verses: [
      QsQuranVerse(
        arabic: 'وَيَا قَوْمِ لَا أَسْأَلُكُمْ عَلَيْهِ مَالًا ۖ إِنْ أَجْرِيَ إِلَّا عَلَى اللَّهِ ۚ وَمَا أَنَا بِطَارِدِ الَّذِينَ آمَنُوا',
        transliterationBn: 'ওয়া ইয়া কাওমি লা আসআলুকুম আলাইহি মালা, ইন আজরিয়া ইল্লা আলাল্লাহ, ওয়া মা আনা বিতারিদিল্লাযীনা আমানূ।',
        meaningBn:
            'হে আমার জাতি, আমি এর জন্য তোমাদের কাছে কোনো সম্পদ চাই না। আমার প্রতিদান আল্লাহর কাছে। আর আমি ঈমানদারদের তাড়িয়ে দেওয়ার লোক নই।',
        meaningEn:
            'And O my people, I ask not of you for it any wealth. My reward is not but from Allah. And I am not one to drive away those who have believed.',
        reference: 'সূরা হুদ ১১:২৯ (আয়াতের অংশ)',
        referenceEn: 'Surah Hud 11:29 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'وَاصْنَعِ الْفُلْكَ بِأَعْيُنِنَا وَوَحْيِنَا وَلَا تُخَاطِبْنِي فِي الَّذِينَ ظَلَمُوا ۚ إِنَّهُم مُّغْرَقُونَ',
        transliterationBn: 'ওয়াসনাইল ফুলকা বিআইয়ুনিনা ওয়া ওয়াহয়িনা ওয়া লা তুখাতিবনী ফিল্লাযীনা যালামূ, ইন্নাহুম মুগরাকূন।',
        meaningBn:
            'তুমি আমার চোখের সামনে ও আমার ওহি অনুযায়ী নৌকা বানাও। আর জালিমদের ব্যাপারে আমাকে কিছু বলো না। নিশ্চয়ই তারা ডুবে যাবে।',
        meaningEn:
            'And construct the ship under Our observation and Our inspiration and do not address Me concerning those who have wronged; indeed, they are to be drowned.',
        reference: 'সূরা হুদ ১১:৩৭',
        referenceEn: 'Surah Hud 11:37',
      ),
      QsQuranVerse(
        arabic: 'وَقَالَ ارْكَبُوا فِيهَا بِسْمِ اللَّهِ مَجْرَاهَا وَمُرْسَاهَا ۚ إِنَّ رَبِّي لَغَفُورٌ رَّحِيمٌ',
        transliterationBn: 'ওয়া কালারকাবূ ফীহা বিসমিল্লাহি মাজরেহা ওয়া মুরসাহা, ইন্না রাব্বী লাগাফূরুর রাহীম।',
        meaningBn:
            'তিনি বললেন, এতে আরোহণ করো। আল্লাহর নামেই এর চলা ও থামা। নিশ্চয়ই আমার রব ক্ষমাশীল, দয়ালু।',
        meaningEn:
            'And [Noah] said: Embark therein; in the name of Allah is its course and its anchorage. Indeed, my Lord is Forgiving and Merciful.',
        reference: 'সূরা হুদ ১১:৪১',
        referenceEn: 'Surah Hud 11:41',
      ),
    ],
  ),
  QsDocumentaryChapter(
    id: 'qs_nuh_ch3',
    number: 3,
    titleKey: 'qs_doc_nuh_ch3_title',
    readMinutes: 11,
    coverAssetPath: 'assets/images/doc_nuh_ch3_judi.jpg',
    previewBn:
        'পর্বতপ্রমাণ তরঙ্গের মাঝে পুত্রের সঙ্গে শেষ ডাক, নূহের তাওবা, আল-জুদি পর্বতে অবতরণ—এবং ইতিহাস, ভূতত্ত্ব ও আলেমদের আলোচনাসহ শেষ শিক্ষা ও দোয়া।',
    bodyBn:
        'পর্বতপ্রমাণ তরঙ্গ ও পুত্রের সঙ্গে শেষ ডাক\n'
        'নৌকা ঈমানদারদের নিয়ে পর্বতসম তরঙ্গের মধ্য দিয়ে চলতে লাগল (সূরা হুদ, ১১:৪২)। নূহ আলাইহিস সালাম তাঁর পুত্রকে ডাকলেন, যে আলাদা ছিল। বললেন, হে আমার পুত্র, আমাদের সঙ্গে আরোহণ করো, কাফিরদের সঙ্গে থেকো না (১১:৪২)। পুত্র বলল, আমি এক পাহাড়ে আশ্রয় নেব, যা আমাকে পানি থেকে বাঁচাবে। নূহ বললেন: «আজ আল্লাহর নির্দেশ থেকে রক্ষাকারী কেউ নেই, তিনি যাকে দয়া করেন সে ছাড়া» (সূরা হুদ, ১১:৪৩)। তারপর তরঙ্গ তাদের মাঝখানে বাধা হয়ে দাঁড়াল, আর সে ডুবে গেল।\n\n'
        'পিতার দোয়া ও নূহের তাওবা\n'
        'নূহ আলাইহিস সালাম তাঁর রবকে ডেকে বললেন, হে আমার রব, আমার পুত্র আমার পরিবারের অংশ, আর আপনার ওয়াদা সত্য (১১:৪৫)। আল্লাহ বললেন: «সে তোমার পরিবারের অন্তর্ভুক্ত নয়। তার কাজ সৎ ছিল না। অতএব যে বিষয়ে তোমার জ্ঞান নেই, তা আমার কাছে চেয়ো না» (সূরা হুদ, ১১:৪৬)। এখানে পরিবারের অর্থ রক্তের সম্পর্কের চেয়ে ঈমানের সম্পর্ক। আল্লাহ তাঁকে উপদেশ দিলেন, যেন তিনি অজ্ঞদের মতো না হন।\n\n'
        'একজন নবীও তখন দ্রুত তাওবা করলেন: «হে আমার রব, আমার যে বিষয়ে জ্ঞান নেই, তা আপনার কাছে চাওয়া থেকে আমি আশ্রয় চাই। আর আপনি যদি আমাকে ক্ষমা না করেন ও দয়া না করেন, আমি ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হব» (সূরা হুদ, ১১:৪৭)। আমাদের জন্য এতে বড় শিক্ষা আছে। আপনি কি এমন কোনো দোয়া করছেন, যার পরিণতি আপনার জ্ঞানের বাইরে? নূহ আলাইহিস সালামের মতো আমরাও সহজেই বলতে পারি: হে আল্লাহ, আমি জানি না, আপনিই ভালো জানেন।\n\n'
        'আল-জুদিতে স্থিতি ও অবতরণের দোয়া\n'
        'বলা হলো, হে জমিন, তোমার পানি গিলে ফেলো। হে আকাশ, থামো। পানি কমে গেল, কাজ শেষ হলো, আর নৌকা «আল-জুদি»তে স্থির হলো (১১:৪৪)। আল-জুদি কোথায়, তা কুরআন নির্দিষ্ট করেনি। কিছু ঐতিহ্যে উত্তর ইরাক ও দক্ষিণ-পূর্ব তুরস্ক সীমান্তের কাছাকাছি একটি পর্বতের কথা বলা হয়, আবার বাইবেলীয় ঐতিহ্যে আরারাত। এ নিয়ে নিশ্চিত প্রমাণ নেই।\n\n'
        'আল্লাহ বললেন, হে নূহ, আমার পক্ষ থেকে শান্তি ও বরকত নিয়ে নামো (১১:৪৮)। আর কুরআন তাঁকে শিখিয়েছে: «হে আমার রব, আমাকে বরকতময় স্থানে অবতরণ করান। আপনিই উত্তম অবতরণকারী» (সূরা আল-মুমিনুন, ২৩:২৯)। কুরআন আরও জানায়, নূহ ও লূতের স্ত্রী তাদের স্বামীদের সঙ্গে বিশ্বাসঘাতকতা করেছিল, ফলে আল্লাহর কাছে তাদের কোনো কাজে আসেনি (সূরা আত-তাহরিম, ৬৬:১০)। এটি নবীর ঘর হলেও ঈমান ব্যক্তিগত, এ কথার প্রমাণ।\n\n'
        'প্লাবনের স্মৃতি, ভূতত্ত্ব ও আলেমদের আলোচনা\n'
        'ইতিহাস ও বিজ্ঞান এই ঘটনা সম্পর্কে কী বলে? প্রাচীন মেসোপটেমিয়ার «গিলগামেশ মহাকাব্য» ও «আত্রাহাসিস» কাহিনিতে মহাপ্লাবনের বিবরণ আছে, যাতে একজন ব্যক্তি নৌকা বানিয়ে প্রাণ বাঁচান। বাইবেলেও নূহের প্লাবনের বর্ণনা আছে। ইতিহাসবিদেরা এসব মিল দেখে বিভিন্ন ব্যাখ্যা দিয়েছেন—কেউ বলেন, এগুলো একটি বাস্তব স্মৃতির প্রতিধ্বনি; কেউ বলেন, একে অপরের ওপর প্রভাব ফেলেছে।\n\n'
        'মূলধারার ভূতাত্ত্বিকদের মতে, সমগ্র পৃথিবীজুড়ে একসঙ্গে প্লাবনের কোনো ভূতাত্ত্বিক প্রমাণ নেই। তবে কিছু গবেষক বিশেষ অঞ্চলে বিশাল স্থানীয় বন্যার চিহ্ন দেখিয়েছেন, যেমন মেসোপটেমিয়ার কিছু প্রাচীন শহরে বন্যার পলিস্তর; কেউ কেউ কৃষ্ণসাগর অঞ্চলে প্রাচীন বন্যার তত্ত্ব দেন। এসব তত্ত্ব নিয়ে গবেষকদের মধ্যে ভিন্নমত রয়েছে, আর কোনোটিকেই কুরআনের বর্ণিত ঘটনার সুনির্দিষ্ট প্রমাণ বলা যায় না।\n\n'
        'আলেমদের মধ্যে দুটি প্রধান মত আছে:\n'
        '১. প্লাবন ছিল সারা পৃথিবীজুড়ে—অনেক প্রাচীন মুফাসসির সূরা নূহের ২৬ নম্বর আয়াতের (পৃথিবীতে কোনো কাফির বাসিন্দা রেখো না) ভাষাকে দলিল করেন।\n'
        '২. প্লাবন ছিল নূহের জাতির এলাকায় সীমাবদ্ধ, কারণ তিনি নির্দিষ্ট জাতির কাছে প্রেরিত ছিলেন (৭:৫৯)।\n'
        'দুটি মতই আলেমদের মধ্যে আছে; আমরা একটিকে চূড়ান্ত বলছি না। বিশ্বাসীর জন্য মূল কথা হলো, কুরআন বলেছে ঘটনাটি ঘটেছে এবং এর উদ্দেশ্য শিক্ষা: «আমি তো একে নিদর্শন হিসেবে রেখে দিয়েছি। অতএব আছে কি কেউ উপদেশ গ্রহণকারী?» (সূরা আল-কামার, ৫৪:১৫)।\n\n'
        'আটটি শিক্ষা\n'
        '১. দাওয়াতে ধৈর্য: ৯৫০ বছর।\n'
        '২. ফলাফল আল্লাহর হাতে।\n'
        '৩. মানুষের মর্যাদা তার পদ বা সম্পদে নয়, ঈমানে।\n'
        '৪. ঠাট্টার মুখে শান্ত থাকা।\n'
        '৫. প্রতিটি কাজের শুরুতে «বিসমিল্লাহ»।\n'
        '৬. জ্ঞানহীন দোয়া থেকে বিরত থাকা এবং ভুল হলে দ্রুত তাওবা।\n'
        '৭. ঈমান ব্যক্তিগত, বংশ বা সম্পর্কে নয়।\n'
        '৮. আল্লাহ নূহকে «আবদান শাকূর», কৃতজ্ঞ বান্দা বলেছেন (সূরা আল-ইসরা, ১৭:৩)।\n\n'
        'আত্মসমালোচনা ও আজকের আমল\n'
        'নিজেকে জিজ্ঞাসা করুন: আমি কি পরীক্ষার ফলাফলের চিন্তায় চেষ্টা কমিয়ে দিচ্ছি? কাউকে তার অবস্থান দেখে তুচ্ছ ভাবি? কোন ভুল স্বীকার করতে দেরি করছি? আজ সূরা হুদের ৪৭ নম্বর আয়াতের দোয়াটি অর্থসহ পড়ুন। আর কাউকে উপদেশ দিলে নম্রভাবে দিন।\n\n'
        'শেষ দোয়া\n'
        'হে আল্লাহ, আমাদের নূহ আলাইহিস সালামের মতো ধৈর্য ও কৃতজ্ঞতা দিন। যে বিষয়ে আমাদের জ্ঞান নেই, তা চাওয়া থেকে আমাদের রক্ষা করুন। আমাদের ভুলগুলো ক্ষমা করুন এবং আমাদের পরিবারকে ঈমানের ওপর রাখুন। আমাদের পরীক্ষা সহজ করুন, আমাদের অন্তরকে প্রশান্ত করুন। আমাদের বরকতময় স্থানে অবতরণ করান এবং আপনার সন্তুষ্টির পথে অবিচল রাখুন। আমিন, ইয়া রাব্বাল আলামিন।',
    previewEn:
        'Amid towering waves came a father’s hardest farewell, instant repentance, peaceful anchorage upon Al-Judi, and a balanced look at history, geology, scholarly views, and closing prayers.',
    bodyEn:
        'As mountain-like waves surged, Nuh pleaded with his estranged son to board, reminding him that none can save from Allah’s decree except through His mercy (Surah Hud 11:42–43). When reminded that true family is grounded in faith rather than lineage alone (11:45–46), Nuh repented immediately: “My Lord, I seek refuge in You from asking that of which I have no knowledge” (11:47).\n\n'
        'The earth swallowed its water, the sky held back, and the ark rested upon “Al-Judi” (11:44) as Nuh descended in peace and blessing (11:48, 23:29). Surah At-Tahrim (66:10) underscores that even inside a prophet’s household, faith remains personal.\n\n'
        'While ancient Mesopotamian epics echo flood memories and geology finds evidence of severe regional floods rather than a single proven global layer, classical and modern scholars hold two views—global versus regional flood—without altering the Quran’s enduring lesson: “We left it as a sign, so is there any who will remember?” (54:15). Remembered as “a grateful servant” (17:3), Nuh teaches us patience, humility, repentance, and trust. Ameen.',
    verses: [
      QsQuranVerse(
        arabic: 'لَا عَاصِمَ الْيَوْمَ مِنْ أَمْرِ اللَّهِ إِلَّا مَن رَّحِمَ',
        transliterationBn: 'লা আসিমাল ইয়াওমা মিন আমরিল্লাহি ইল্লা মান রাহিমা।',
        meaningBn:
            'আজ আল্লাহর নির্দেশ থেকে রক্ষাকারী কেউ নেই, তিনি যাকে দয়া করেন সে ছাড়া।',
        meaningEn:
            'There is no protector today from the decree of Allah, except for whom He gives mercy.',
        reference: 'সূরা হুদ ১১:৪৩ (আয়াতের অংশ)',
        referenceEn: 'Surah Hud 11:43 (excerpt)',
      ),
      QsQuranVerse(
        arabic: 'قَالَ رَبِّ إِنِّي أَعُوذُ بِكَ أَنْ أَسْأَلَكَ مَا لَيْسَ لِي بِهِ عِلْمٌ ۖ وَإِلَّا تَغْفِرْ لِي وَتَرْحَمْنِي أَكُن مِّنَ الْخَاسِرِينَ',
        transliterationBn: 'কালা রাব্বি ইন্নী আঊযু বিকা আন আসআলাকা মা লাইসা লী বিহী ইলম, ওয়া ইল্লা তাগফির লী ওয়া তারহামনী আকুম মিনাল খাসিরীন।',
        meaningBn:
            'তিনি বললেন, হে আমার রব, আমার যে বিষয়ে জ্ঞান নেই, তা আপনার কাছে চাওয়া থেকে আমি আশ্রয় চাই। আর আপনি যদি আমাকে ক্ষমা না করেন ও দয়া না করেন, আমি ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হব।',
        meaningEn:
            'He said: My Lord, I seek refuge in You from asking that of which I have no knowledge. And unless You forgive me and have mercy upon me, I will be among the losers.',
        reference: 'সূরা হুদ ১১:৪৭',
        referenceEn: 'Surah Hud 11:47',
      ),
      QsQuranVerse(
        arabic: 'وَقُل رَّبِّ أَنزِلْنِي مُنزَلًا مُّبَارَكًا وَأَنتَ خَيْرُ الْمُنزِلِينَ',
        transliterationBn: 'ওয়া কুর রাব্বি আনযিলনী মুনযালাম মুবারাকাওঁ ওয়া আনতা খাইরুল মুনযিলীন।',
        meaningBn:
            'আর বলো, হে আমার রব, আমাকে বরকতময় স্থানে অবতরণ করান। আপনিই উত্তম অবতরণকারী।',
        meaningEn:
            'And say: My Lord, let me land at a blessed landing place, and You are the best to accommodate [us].',
        reference: 'সূরা আল-মুমিনুন ২৩:২৯',
        referenceEn: 'Surah Al-Mu’minun 23:29',
      ),
      QsQuranVerse(
        arabic: 'وَلَقَد تَّرَكْنَاهَا آيَةً فَهَلْ مِن مُّدَّكِرٍ',
        transliterationBn: 'ওয়া লাকাদ তারাকনাহা আয়াতান ফাহাল মিম মুদ্দাকির।',
        meaningBn:
            'আমি তো একে নিদর্শন হিসেবে রেখে দিয়েছি। অতএব আছে কি কেউ উপদেশ গ্রহণকারী?',
        meaningEn:
            'And We left it as a sign, so is there any who will remember?',
        reference: 'সূরা আল-কামার ৫৪:১৫',
        referenceEn: 'Surah Al-Qamar 54:15',
      ),
    ],
  ),
];

final List<QsDocumentarySeries> kQsDocumentaries = [
  QsDocumentarySeries(
    id: 'qs_doc_nuh',
    titleKey: 'qs_doc_nuh_title',
    subtitleKey: 'qs_doc_nuh_subtitle',
    tagKey: 'qs_doc_nuh_tag',
    gradientStartHex: 0xFF0F172A,
    gradientEndHex: 0xFF0D9488,
    coverAssetPath: 'assets/images/doc_nuh_ch1_dawn.jpg',
    chapters: _kNuhChapters,
  ),
  QsDocumentarySeries(
    id: 'qs_doc_yusuf',
    titleKey: 'qs_doc_yusuf_title',
    subtitleKey: 'qs_doc_yusuf_subtitle',
    tagKey: 'qs_doc_yusuf_tag',
    gradientStartHex: 0xFF1E3A8A,
    gradientEndHex: 0xFFB45309,
    coverAssetPath: 'assets/images/doc_yusuf_ch1_well.jpg',
    chapters: _kYusufChapters,
  ),
  QsDocumentarySeries(
    id: 'qs_doc_sulaiman',
    titleKey: 'qs_doc_sulaiman_title',
    subtitleKey: 'qs_doc_sulaiman_subtitle',
    tagKey: 'qs_doc_sulaiman_tag',
    gradientStartHex: 0xFF1E3A8A,
    gradientEndHex: 0xFF0F766E,
    coverAssetPath: 'assets/images/doc_sulaiman_ch1_wisdom.jpg',
    chapters: _kSulaimanChapters,
  ),
  QsDocumentarySeries(
    id: 'qs_doc_hijr',
    titleKey: 'qs_doc_hijr_title',
    subtitleKey: 'qs_doc_hijr_subtitle',
    tagKey: 'qs_doc_hijr_tag',
    gradientStartHex: 0xFF9A3412,
    gradientEndHex: 0xFFB45309,
    coverAssetPath: 'assets/images/doc_hijr_ch1_sandstone.jpg',
    chapters: _kHijrChapters,
  ),
  QsDocumentarySeries(
    id: 'qs_doc_ayyub',
    titleKey: 'qs_doc_ayyub_title',
    subtitleKey: 'qs_doc_ayyub_subtitle',
    tagKey: 'qs_doc_ayyub_tag',
    gradientStartHex: 0xFF0F766E,
    gradientEndHex: 0xFF0369A1,
    coverAssetPath: 'assets/images/doc_ayyub_ch1_patience.jpg',
    chapters: _kAyyubChapters,
  ),
  QsDocumentarySeries(
    id: 'qs_doc_kahf',
    titleKey: 'qs_doc_kahf_title',
    subtitleKey: 'qs_doc_kahf_subtitle',
    tagKey: 'qs_doc_kahf_tag',
    gradientStartHex: 0xFF1E3A5F,
    gradientEndHex: 0xFF0E7490,
    coverAssetPath: 'assets/images/doc_kahf_ch1_cave.jpg',
    chapters: _kKahfChapters,
  ),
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
