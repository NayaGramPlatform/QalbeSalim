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
  final List<QsDocumentaryChapter> chapters;

  const QsDocumentarySeries({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.tagKey,
    required this.gradientStartHex,
    required this.gradientEndHex,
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
final List<QsDocumentarySeries> kQsDocumentaries = [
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
