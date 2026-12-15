import '../services/locale_service.dart';

class AqeedahTopic {
  final String id;
  final String category; // 'tawheed' | 'shirk' | 'bidah' | 'tawbah'
  final String badgeBn;
  final String badgeEn;
  final String titleBn;
  final String titleEn;
  final String arabicProof;
  final String reference;
  final String explanationBn;
  final String explanationEn;
  final String logicPointBn;
  final String logicPointEn;
  final String sunnahActionBn;
  final String sunnahActionEn;

  const AqeedahTopic({
    required this.id,
    required this.category,
    required this.badgeBn,
    required this.badgeEn,
    required this.titleBn,
    required this.titleEn,
    required this.arabicProof,
    required this.reference,
    required this.explanationBn,
    required this.explanationEn,
    required this.logicPointBn,
    required this.logicPointEn,
    required this.sunnahActionBn,
    required this.sunnahActionEn,
  });

  String get displayBadge => QalbeLocaleService.isBengali ? badgeBn : badgeEn;
  String get displayTitle => QalbeLocaleService.isBengali ? titleBn : titleEn;
  String get displayExplanation => QalbeLocaleService.isBengali ? explanationBn : explanationEn;
  String get displayLogic => QalbeLocaleService.isBengali ? logicPointBn : logicPointEn;
  String get displayAction => QalbeLocaleService.isBengali ? sunnahActionBn : sunnahActionEn;
}

const List<AqeedahTopic> kShirkBidahTopics = [
  // ==================== TAWHEED ====================
  AqeedahTopic(
    id: 'aq_tawheed_1',
    category: 'tawheed',
    badgeBn: 'তাওহীদের মূল ভিত্তি',
    badgeEn: 'Foundation of Tawheed',
    titleBn: 'তাওহীদের তিনটি স্তম্ভ: রুবুবিয়্যাত, উলুহিয্যাত ও আসমা-সিফাত',
    titleEn: 'The Three Pillars of Pure Tawheed',
    arabicProof: 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
    reference: 'সূরা আল-ইখলাস ১১২:১-৪',
    explanationBn: 'ইসলামের সকল আমল কবুলের পূর্বশর্ত হলো খাঁটি তাওহীদ। (১) তাওহীদুর রুবুবিয়্যাত: সৃষ্টি, রিজিক, জীবন-মৃত্যু ও মহাবিশ্ব পরিচালনায় একমাত্র আল্লাহই মালিক। (২) তাওহীদুল উলুহিয্যাত: নামাজ, দোয়া, মানত, কুরবানি, ভয় ও ভরসা কেবল এক আল্লাহর জন্যই নিবেদিত। (৩) তাওহীদুল আসমা ওয়াস-সিফাত: কুরআন-হাদিসে বর্ণিত আল্লাহর সুন্দর নাম ও গুণাবলি কোনো বিকৃতি বা সৃষ্টির সাথে তুলনা ছাড়া বিশ্বাস করা।',
    explanationEn: 'Pure Tawheed is the prerequisite for every deed to be accepted: (1) Lordship (Rububiyyah) — Allah alone creates, sustains, and governs all existence; (2) Worship (Uluhiyyah) — prayer, supplication, vows, sacrifice, and reliance belong solely to Allah; (3) Names & Attributes — affirming Allah’s perfect attributes as revealed without distortion or likeness to creation.',
    logicPointBn: 'যুক্তি: মহাবিশ্বের আইন, মাধ্যাকর্ষণ ও প্রাণব্যবস্থার নিখুঁত একতা প্রমাণ করে স্রষ্টা একজনই; একাধিক মালিক থাকলে সৃষ্টিজগতে বিশৃঙ্খলা দেখা দিত (সূরা আম্বিয়া ২১:২২)।',
    logicPointEn: 'Reason: The unified physical laws of the cosmos reflect one Sovereign Creator; competing deities would produce chaos (Surah Al-Anbiya 21:22).',
    sunnahActionBn: 'প্রতিটি ইবাদত ও দোয়া সরাসরি মহান আল্লাহর কাছেই পেশ করুন—কোনো মাধ্যম বা সৃষ্টির মুখাপেক্ষী হবেন না।',
    sunnahActionEn: 'Direct every prayer, hope, and heartfelt supplication straight to Allah alone.',
  ),
  AqeedahTopic(
    id: 'aq_tawheed_2',
    category: 'tawheed',
    badgeBn: 'আমল কবুলের ২ শর্ত',
    badgeEn: '2 Conditions of Acceptance',
    titleBn: 'ইবাদত কবুল হওয়ার দুটি অপরিহার্য মানদণ্ড: ইখলাস ও সুন্নাহর অনুসরণ',
    titleEn: 'Two Mandatory Criteria for Every Accepted Deed',
    arabicProof: 'فَمَنْ كَانَ يَرْجُو لِقَاءَ رَبِّهِ فَلْيَعْمَلْ عَمَلًا صَالِحًا وَلَا يُشْرِكْ بِعِبَادَةِ رَبِّهِ أَحَدًا',
    reference: 'সূরা আল-কাহাফ ১৮:১১০',
    explanationBn: 'ইমাম ফুযাইল ইবনে ইয়ায (রহ.) বলেন, আল্লাহর কাছে কোনো আমল তখনই কবুল হয় যখন তাতে দুটি গুণ একসাথে থাকে: (১) ইখলাস—তা কেবল আল্লাহর সন্তুষ্টির জন্য হতে হবে (শিরক ও রিয়ামুক্ত), এবং (২) সাওয়াব/সঠিক পদ্ধতি—তা রাসূলুল্লাহ ﷺ-এর সহীহ সুন্নাহ অনুযায়ী হতে হবে (বিদআতমুক্ত)।',
    explanationEn: 'Scholars summarize Surah Al-Kahf 18:110 into two universal pillars: (1) Ikhlas — sincere devotion exclusively for Allah (free of shirk and showing off), and (2) Mutaba‘ah — following the authentic Sunnah of Prophet Muhammad ﷺ (free of religious innovation).',
    logicPointBn: 'যুক্তি: নিয়ত ভালো হলেও পদ্ধতি ভুল হলে (বিদআত) যেমন আমল কবুল হয় না, তেমনি পদ্ধতি সঠিক হলেও নিয়ত খারাপ হলে (শিরক/রিয়া) আমল নষ্ট হয়ে যায়।',
    logicPointEn: 'Reason: Sincere intention alone does not validate an invented ritual, and a correct outward form is void without pure intention for Allah.',
    sunnahActionBn: 'যেকোনো নতুন আমল করার আগে দুটি প্রশ্ন করুন: (১) আমি কি শুধু আল্লাহর জন্য করছি? (২) রাসূল ﷺ ও সাহাবিরা কি এভাবে করেছেন?',
    sunnahActionEn: 'Before any act of worship ask: (1) Is this purely for Allah? (2) Is it grounded in authentic Quran and Sunnah?',
  ),

  // ==================== SHIRK ====================
  AqeedahTopic(
    id: 'aq_shirk_1',
    category: 'shirk',
    badgeBn: 'বড় শিরক (শিরকে আকবর)',
    badgeEn: 'Major Shirk (Shirk Akbar)',
    titleBn: 'বড় শিরক কী ও কেন এটি সবচেয়ে মারাত্মক জুলুম?',
    titleEn: 'What Is Major Shirk & Why It Nullifies Deeds?',
    arabicProof: 'إِنَّ اللَّهَ لَا يَغْفِرُ أَنْ يُشْرَكَ بِهِ وَيَغْفِرُ مَا دُونَ ذَٰلِكَ لِمَنْ يَشَاءُ',
    reference: 'সূরা আন-নিসা ৪:৪৮ · সূরা লুকমান ৩১:১৩',
    explanationBn: 'আল্লাহর একক অধিকার (যেমন: দোয়া, সিজদা, মানত, কুরবানি, অদৃশ্যের জ্ঞান বা বিপদ থেকে মুক্তির অলৌকিক ক্ষমতা) অন্য কোনো সৃষ্টি—পীর, মাজার, কবর, ফেরেশতা, নবী বা মূর্তির সাথে শরীক করাই বড় শিরক। তওবা না করে এ অবস্থায় মৃত্যুবরণ করলে সমস্ত নেক আমল বিনষ্ট হয়ে যায়।',
    explanationEn: 'Directing any act of worship or exclusive divine right—such as supplicating to the deceased, prostrating at graves, making vows/sacrifices to shrines, or believing anyone besides Allah controls unseen harm/benefit—constitutes Major Shirk. Dying upon it without repentance invalidates all deeds.',
    logicPointBn: 'যুক্তি: যিনি আপনাকে অস্তিত্ব, শ্বাস-প্রশ্বাস, চোখ ও জীবন দিয়েছেন—তাঁকে ছেড়ে অসহায় সৃষ্টির কাছে মাথা নত করা সবচেয়ে বড় অকৃতজ্ঞতা ও মহা জুলুম।',
    logicPointEn: 'Reason: Turning away from the Creator who grants every breath to beg helpless creation is the greatest injustice against truth.',
    sunnahActionBn: 'বিপদ, অসুস্থতা, সন্তান বা রিজিকের জন্য একমাত্র আল্লাহর কাছেই হাত তুলুন; কোনো মাজারে সিজদা, মানত বা সাহায্য প্রার্থনা সম্পূর্ণ বর্জন করুন।',
    sunnahActionEn: 'Call upon Allah directly in hardship, health, and sustenance; avoid shrines, grave-vows, or seeking unseen help from creation.',
  ),
  AqeedahTopic(
    id: 'aq_shirk_2',
    category: 'shirk',
    badgeBn: 'ছোট শিরক (শিরকে আসগর)',
    badgeEn: 'Minor & Hidden Shirk',
    titleBn: 'রিয়া (লোকদেখানো ইবাদত), তাবিজ-তাগা ও গাইরুল্লাহর কসম',
    titleEn: 'Showing Off (Riya), Amulets, Talismans & Swearing by Other Than Allah',
    arabicProof: 'إِنَّ أَخْوَفَ مَا أَخَافُ عَلَيْكُمُ الشِّرْكُ الْأَصْغَرُ... الرِّيَاءُ',
    reference: 'মুসনাদে আহমাদ · ২৩৬৩০ · তিরমিযী · ১৫৩৫ · আবু দাউদ · ৩৮৮৩',
    explanationBn: 'ছোট শিরক ইসলাম থেকে বের না করলেও এটি কবিরা গুনাহের চেয়েও ভয়াবহ এবং বড় শিরকের দরজা খুলে দেয়। যেমন: (১) মানুষের প্রশংসা পাওয়ার জন্য নামাজ-দান-আমল করা (রিয়া), (২) তাবিজ, কালো সুতা, তাগা, আংটি বা বালা বিপদ দূর করবে বিশ্বাস করা, (৩) আল্লাহ ছাড়া মা-বাবা, নবী বা বিদ্যার নামে কসম খাওয়া, (৪) ‘আল্লাহ ও আপনি না থাকলে’ বলা (সঠিক: ‘প্রথমে আল্লাহ, অতঃপর আপনি’)।',
    explanationEn: 'Minor Shirk is graver than major sins and opens the gate to Major Shirk: (1) Riya — praying or giving charity for human praise; (2) Wearing amulets, black threads, or lucky charms believing they ward off harm; (3) Swearing oaths by parents, honor, or creation instead of Allah; (4) Equating creation with Allah in speech.',
    logicPointBn: 'যুক্তি: একটি নির্জীব সুতা বা তাবিজ নিজেরই কোনো উপকার বা ক্ষতি করার ক্ষমতা রাখে না; সুরক্ষা কেবল আল্লাহর ইচ্ছায় এবং বৈধ চিকিৎসা ও মাসনুন রুকইয়ার মাধ্যমেই আসে।',
    logicPointEn: 'Reason: A lifeless thread or charm cannot protect itself—real protection comes from Allah via lawful medicine and Prophetic Ruqyah (Quranic verses).',
    sunnahActionBn: 'তাবিজ-তাগা ছেড়ে আয়াতুল কুরসি, তিন কুল ও সকাল-সন্ধ্যার মাসনুন দোয়া পাঠ করুন এবং কসম কেবল আল্লাহর নামেই খান।',
    sunnahActionEn: 'Replace charms/amulets with Ayatul Kursi, the 3 Quls, authentic Ruqyah, and lawful medical care.',
  ),
  AqeedahTopic(
    id: 'aq_shirk_3',
    category: 'shirk',
    badgeBn: 'জাদু, গণক ও কুসংস্কার',
    badgeEn: 'Magic, Horoscopes & Superstitions',
    titleBn: 'রাশিফল, হাত দেখা, জাদু-টোনা ও অশুভ লক্ষণ (তিয়ারাহ) বিশ্বাস',
    titleEn: 'Astrology, Fortune-Telling, Black Magic & Bad Omens',
    arabicProof: 'مَنْ أَتَى عَرَّافًا فَسَأَلَهُ عَنْ شَيْءٍ لَمْ تُقْبَلْ لَهُ صَلَاةٌ أَرْبَعِينَ لَيْلَةً',
    reference: 'সহীহ মুসলিম · ২২৩০ · আবু দাউদ · ৩৯০৪ · বুখারী · ৫৭৫৭',
    explanationBn: 'অদৃশ্যের জ্ঞান (গায়েব) একমাত্র মহান আল্লাহর কাছেই। কোনো জ্যোতিষী, গণক বা রাশিফল ভবিষ্যৎ বলে দিতে পারে না। গণকের কাছে শুধু প্রশ্ন করলেই ৪০ দিনের নামাজ কবুল হয় না, আর তার কথা বিশ্বাস করলে কুরআনের সাথে কুফরি হয়। তেমনি কালো বিড়াল রাস্তা কাটা, চোখ লাফানো, খালি কলসি দেখা বা সফর মাসকে অশুভ মনে করা (তিয়ারাহ) শিরকি কুসংস্কার।',
    explanationEn: 'Knowledge of the unseen belongs exclusively to Allah. Consulting fortune-tellers, reading horoscopes, or believing in palm-reading invalidates 40 days of prayer—and believing their claims rejects revelation. Superstitions like black cats, twitching eyes, or “unlucky” days/months (Tiyarah) are strictly forbidden.',
    logicPointBn: 'যুক্তি: বিজ্ঞান ও বিবেক উভয়ই সাক্ষ্য দেয় যে গ্রহ-নক্ষত্রের অবস্থান বা বিড়ালের হাঁটাচলার সাথে মানুষের ভাগ্যের কোনো কার্যকারণ সম্পর্ক নেই।',
    logicPointEn: 'Reason: Both sound intellect and science confirm that stars, omens, or passing animals hold zero causal power over human destiny.',
    sunnahActionBn: 'রাশিফল, গণক ও সব সামাজিক কুসংস্কার বর্জন করে আল্লাহর ওপর তাওয়াক্কুল ও ইস্তিখারার নামাজ আদায় করুন।',
    sunnahActionEn: 'Reject horoscopes and omens completely; practice Salat al-Istikharah and trust Allah’s decree.',
  ),
  AqeedahTopic(
    id: 'aq_shirk_4',
    category: 'shirk',
    badgeBn: 'শিরক থেকে বাঁচার দোয়া',
    badgeEn: 'Prophetic Shield Against Shirk',
    titleBn: 'জানা-অজানা সূক্ষ্ম শিরক থেকে বাঁচার মাসনুন দোয়া',
    titleEn: 'Daily Prophetic Supplication Against All Shirk',
    arabicProof: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أُشْرِكَ بِكَ وَأَنَا أَعْلَمُ، وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُ',
    reference: 'আল-আদাবুল মুফরাদ · ৭১৬ · মুসনাদে আহমাদ · ১৯৬০৬ (সহীহ)',
    explanationBn: 'রাসূলুল্লাহ ﷺ সাহাবিদের সতর্ক করে বলেছিলেন: তোমাদের মধ্যে শিরক কালো পাথরের ওপর কালো পিঁপড়ার নিঃশব্দ পদচারণার চেয়েও সূক্ষ্মভাবে প্রবেশ করে। অতঃপর তিনি প্রতিদিন সকাল-সন্ধ্যায় ৩ বার এই দোয়াটি পড়ার শিক্ষা দেন।',
    explanationEn: 'The Prophet ﷺ warned that subtle shirk creeps in more quietly than an ant on a dark stone, and taught believers to recite this short, powerful dua three times daily for complete protection.',
    logicPointBn: 'উচ্চারণ: আল্লা-হুম্মা ইন্নী আ‘ঊযু বিকা আন উশরিকা বিকা ওয়া আনা আ‘লামু, ওয়া আসতাগফিরুকা লিমা- লা- আ‘লামু।',
    logicPointEn: 'Transliteration: Allahumma inni a‘udhu bika an ushrika bika wa ana a‘lamu, wa astaghfiruka lima la a‘lamu.',
    sunnahActionBn: 'প্রতিদিন ফজর ও মাগরিবের পর ৩ বার করে এই দোয়াটি পাঠের অভ্যাস গড়ে তুলুন।',
    sunnahActionEn: 'Recite this dua 3 times after Fajr and Maghrib every day.',
  ),

  // ==================== BID'AH ====================
  AqeedahTopic(
    id: 'aq_bidah_1',
    category: 'bidah',
    badgeBn: 'বিদআতের শরয়ী মানদণ্ড',
    badgeEn: 'Definition of Bid‘ah',
    titleBn: 'দ্বীনের মধ্যে বিদআত কী এবং কেন তা প্রত্যাখ্যাত?',
    titleEn: 'What Is Religious Innovation (Bid‘ah) & Why Is It Rejected?',
    arabicProof: 'مَنْ أَحْدَثَ فِي أَمْرِنَا هَٰذَا مَا لَيْسَ مِنْهُ فَهُوَ رَدٌّ',
    reference: 'সহীহ বুখারী · ২৬৯৭ · সহীহ মুসলিম · ১৭১৮ · সূরা মায়েদা ৫:৩',
    explanationBn: 'আল্লাহ তাআলা সূরা মায়েদার ৩ নম্বর আয়াতে ঘোষণা করেছেন: “আজ আমি তোমাদের জন্য তোমাদের দ্বীনকে পরিপূর্ণ করে দিলাম।” সুতরাং কুরআন ও সহীহ সুন্নাহয় যে ইবাদত, পদ্ধতি, নির্দিষ্ট সময় বা সওয়াবের নিয়ম নেই—তা নতুন করে সওয়াবের আশায় দ্বীনের অংশ হিসেবে উদ্ভাবন করাই শরয়ী বিদআত। রাসূল ﷺ বলেছেন, দ্বীনের মধ্যে নতুন আবিষ্কৃত প্রতিটি আমলই প্রত্যাখ্যাত।',
    explanationEn: 'Allah declared in Surah Al-Ma’idah (5:3): “Today I have perfected for you your religion.” Inventing a new act of worship, fixing an unproven time/number/ritual for religious reward without proof from Quran or Sunnah is Bid‘ah—and the Prophet ﷺ declared it rejected.',
    logicPointBn: 'যুক্তি: দ্বীনের মধ্যে নতুন ইবাদত আবিষ্কার করার অর্থ দাঁড়ায়—নাউযুবিল্লাহ—আল্লাহর দ্বীন অপূর্ণ ছিল বা রাসূল ﷺ কিছু জানাতে ভুলে গেছেন!',
    logicPointEn: 'Reason: Inventing new worship rituals implicitly suggests the revealed religion was incomplete—whereas Allah Himself testified it is complete.',
    sunnahActionBn: 'সওয়াবের উদ্দেশ্যে কোনো ইবাদত করার আগে তার কুরআন বা সহীহ হাদিসের দলিল জেনে নিন।',
    sunnahActionEn: 'Anchor every act of worship in clear, verified Quranic verses and authentic Prophetic Sunnah.',
  ),
  AqeedahTopic(
    id: 'aq_bidah_2',
    category: 'bidah',
    badgeBn: 'গুরুত্বপূর্ণ যুক্তিপূর্ণ পার্থক্য',
    badgeEn: 'Crucial Logical Distinction',
    titleBn: 'দুনিয়াবি আধুনিক প্রযুক্তি (মাইক, অ্যাপ, গাড়ি) কি বিদআত? — স্পষ্ট ব্যাখ্যা',
    titleEn: 'Are Modern Tech, Microphones, Cars & Islamic Apps Bid‘ah? — Clear Answer',
    arabicProof: 'أَنْتُمْ أَعْلَمُ بِأَمْرِ دُنْيَاكُمْ',
    reference: 'সহীহ মুসলিম · ২৩৬৩ · উসূলে ফিকহ-এর সর্বসম্মত মূলনীতি',
    explanationBn: 'অনেকেই বিভ্রান্ত হয়ে ভাবেন মাইক, গাড়ি, বিমান, প্রিন্টেড কুরআন বা মোবাইল ইসলামিক অ্যাপ বুঝি বিদআত! এটি সম্পূর্ণ ভুল ধারণা। ইসলামি শরীয়তের মূলনীতি হলো: (১) দুনিয়াবি বিষয় ও উপকরণে মূল বিধান হলো ‘বৈধতা’—যতক্ষণ না হারামের দলিল থাকে; (২) ইবাদতের ক্ষেত্রে মূল বিধান হলো ‘দলিলনির্ভরতা’—কুরআন-সুন্নাহর প্রমাণ ছাড়া নতুন ইবাদত বানানো যাবে না। মাইক নিজে ইবাদত নয়, বরং আজান ও খুতবা পৌঁছানোর বৈধ মাধ্যম মাত্র।',
    explanationEn: 'A common misconception confuses modern tools (microphones, cars, printed Qurans, Islamic apps) with Bid‘ah. Islamic jurisprudence establishes two clear principles: (1) Worldly affairs & technology are permissible by default unless explicitly harmful/forbidden; (2) Acts of worship require revealed proof. A microphone or Quran app is a lawful means to serve worship—not an invented act of worship itself.',
    logicPointBn: 'যুক্তি: ‘ইবাদত’ (উদ্দেশ্য) এবং ‘বৈধ মাধ্যম’ (উপকরণ)-এর পার্থক্য বুঝলে মানুষ কখনোই বিজ্ঞান-প্রযুক্তিকে বিদআত বলে ভুল করবে না।',
    logicPointEn: 'Reason: Distinguishing between “acts of worship” and “beneficial worldly tools” unites authentic Sunnah with modern progress.',
    sunnahActionBn: 'জ্ঞান অর্জন, কুরআন শেখা ও কল্যাণকর কাজে আধুনিক প্রযুক্তির সর্বোত্তম ব্যবহার করুন, আর ইবাদতে খাঁটি সুন্নাহ অনুসরণ করুন।',
    sunnahActionEn: 'Embrace beneficial modern tools for learning and service while keeping worship purely upon the Sunnah.',
  ),
  AqeedahTopic(
    id: 'aq_bidah_3',
    category: 'bidah',
    badgeBn: 'সমাজে প্রচলিত বিদআত বনাম সুন্নাহ',
    badgeEn: 'Common Customs vs Authentic Sunnah',
    titleBn: 'সমাজে প্রচলিত কিছু ভুল প্রথা ও তার সঠিক সুন্নাহ বিকল্প',
    titleEn: 'Common Cultural Misconceptions & Their Authentic Sunnah Alternatives',
    arabicProof: 'فَعَلَيْكُمْ بِسُنَّتِي وَسُنَّةِ الْخُلَفَاءِ الْمَهْدِيِّينَ الرَّاشِدِينَ',
    reference: 'সুনানে আবু দাউদ · ৪৬০৭ · তিরমিযী · ২৬৭৬ (সহীহ)',
    explanationBn: 'সমাজে প্রচলিত কিছু ভিত্তিহীন প্রথা যা সুন্নাহর সাথে মেলে না: (১) মৃত ব্যক্তির বাড়িতে নির্দিষ্ট ৩য়, ৭ম বা ৪০তম দিনে (কুলখানি/চল্লিশা) বাধ্যতামূলক ভোজের আয়োজন—অথচ সুন্নাহ হলো প্রতিবেশীরা শোকাহত পরিবারের জন্য খাবার রান্না করে পাঠাবে (তিরমিযী ৯৯৮) এবং মৃতের জন্য যেকোনো সময় নীরবে দোয়া ও সদকায়ে জারিয়া করা। (২) কবর পাকা করা, কবরের ওপর গম্বুজ-আলোকসজ্জা বা ওরস করা—যা সহীহ মুসলিমে (৯৭০) নিষিদ্ধ। (৩) নামাজে মুখে আরবি নিয়ত পড়াকে ফরজ মনে করা—অথচ নিয়ত অন্তরের সংকল্পের নাম।',
    explanationEn: 'Gentle Sunnah corrections to widespread customs: (1) Rather than burdening a grieving family with fixed 3rd/40th-day feasts, the authentic Sunnah is for neighbors to bring food to the bereaved family (Tirmidhi 998) and offer ongoing charity (Sadaqah Jariyah) and dua anytime. (2) Building domes, plastering, or lighting shrines over graves was forbidden by the Prophet ﷺ (Sahih Muslim 970). (3) Intention (Niyyah) is a sincere resolve in the heart—not an obligatory spoken formula.',
    logicPointBn: 'দাওয়াতের আদব: বিদআত ও ভুল প্রথা থেকে মানুষকে বিরত রাখতে হবে গালিগালাজ বা তর্ক করে নয়—বরং কোমল ভাষা, প্রজ্ঞা ও ভালোবাসার সাথে দলিল উপস্থাপন করে (সূরা নাহল ১৬:১২৫)।',
    logicPointEn: 'Adab of Advice: Correct misconceptions with wisdom, gentleness, and compassion—never harshness or arrogance (Surah An-Nahl 16:125).',
    sunnahActionBn: 'মৃত আত্মীয়ের জন্য খাঁটি সুন্নাহ অনুযায়ী কুরআন-হাদিসের দোয়া করুন, মসজিদ-নলকূপ-শিক্ষায় সদকায়ে জারিয়া করুন এবং কবর জিয়ারতে আখিরাত স্মরণ করুন।',
    sunnahActionEn: 'Benefit deceased loved ones through authentic dua, Sadaqah Jariyah, and humble reflection when visiting graves.',
  ),

  // ==================== TAWBAH & PROTECTION ====================
  AqeedahTopic(
    id: 'aq_tawbah_1',
    category: 'tawbah',
    badgeBn: 'আশা ও ক্ষমার সুসংবাদ',
    badgeEn: 'Hope & Infinite Mercy',
    titleBn: 'অতীতে না বুঝে শিরক বা বিদআত হয়ে থাকলে করণীয়: খাঁটি তওবার ৪ শর্ত',
    titleEn: 'What If You Fell Into Shirk or Bid‘ah Unknowingly? — 4 Steps of Tawbah',
    arabicProof: 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنْفُسِهِمْ لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا',
    reference: 'সূরা আয-যুমার ৩৯:৫৩',
    explanationBn: 'মৃত্যুর আগে যেকোনো সময় খাঁটি মনে তওবা করলে আল্লাহ বড় শিরক, ছোট শিরক ও বিদআতসহ জীবনের সমস্ত গুনাহ ক্ষমা করে দেন! খাঁটি তওবার ৪টি শর্ত: (১) তৎক্ষণাৎ সেই শিরক বা বিদআত সম্পূর্ণ বর্জন করা, (২) অতীতের ভুলের জন্য অন্তর থেকে লজ্জিত ও অনুতপ্ত হওয়া, (৩) ভবিষ্যতে আর কখনো তাতে ফিরে না যাওয়ার দৃঢ় প্রতিজ্ঞা করা, (৪) কারো হক নষ্ট হলে তা ফিরিয়ে দেওয়া বা ক্ষমা চেয়ে নেওয়া।',
    explanationEn: 'Before death, sincere repentance erases every sin—even past shirk or bid‘ah! The 4 conditions of pure Tawbah: (1) Stop the wrong immediately; (2) Feel genuine remorse in the heart; (3) Resolve firmly never to return to it; (4) Restore any violated human rights or seek their pardon.',
    logicPointBn: 'আশ্বাস: শিরক ক্ষমা না হওয়ার আয়াত (৪:৪৮) হলো তওবা না করে মারা যাওয়া ব্যক্তির ক্ষেত্রে; আর জীবিত অবস্থায় তওবাকারীর জন্য আল্লাহর রহমতের দরজা চব্বিশ ঘণ্টা খোলা!',
    logicPointEn: 'Reassurance: The warning in Surah 4:48 applies to dying unrepentant—while alive, Allah’s door of mercy remains wide open to every sincere heart.',
    sunnahActionBn: 'আজই দুই রাকাত সালাতুত-তওবা পড়ে আল্লাহর কাছে খাঁটি তওবা করুন এবং ‘লা ইলাহা ইল্লাল্লাহ’ নবায়ন করুন।',
    sunnahActionEn: 'Pray two rak‘ahs of Salat at-Tawbah today, renew your Shahadah sincerely, and walk forward in peace.',
  ),
  AqeedahTopic(
    id: 'aq_tawbah_2',
    category: 'tawbah',
    badgeBn: 'ঈমান সুরক্ষার দৈনিক নীতি',
    badgeEn: 'Daily Creed Safeguard',
    titleBn: 'শিরক ও বিদআত থেকে আজীবন নিরাপদ থাকার ৫টি স্বর্ণসূত্র',
    titleEn: '5 Golden Habits to Keep Your Creed Pure for Life',
    arabicProof: 'تَرَكْتُ فِيكُمْ أَمْرَيْنِ لَنْ تَضِلُّوا مَا تَمَسَّكْتُمْ بِهِمَا: كِتَابَ اللَّهِ وَسُنَّةَ نَبِيِّهِ',
    reference: 'মুয়াত্তা ইমাম মালিক · ১৫৯৪ · সহীহ মুসলিম · ১২১৮',
    explanationBn: '(১) প্রতিদিন অর্থসহ অল্প হলেও পবিত্র কুরআন অধ্যয়ন করুন। (২) শোনা কথায় নয়—সহীহ হাদিস ও নির্ভরযোগ্য আলেমদের থেকে দ্বীনি মাসআলা যাচাই করুন। (৩) সকাল-সন্ধ্যার মাসনুন জিকির ও শিরক থেকে বাঁচার দোয়া নিয়মিত পাঠ করুন। (৪) সৎ, সুন্নাহপন্থী ও প্রজ্ঞাবান মানুষের সান্নিধ্য রাখুন। (৫) মতভেদপূর্ণ বিষয়ে উগ্রতা পরিহার করে দলিল, শালীনতা ও উম্মাহর ঐক্যকে গুরুত্ব দিন।',
    explanationEn: '(1) Read the Holy Quran daily with reflection on its meaning. (2) Verify religious claims against authentic Hadith and trustworthy scholarship rather than viral hearsay. (3) Guard your morning & evening Adhkar and the shirk-protection dua. (4) Keep wise, righteous company. (5) Avoid harshness—combine firm truth with noble prophetic character.',
    logicPointBn: 'সারকথা: সত্যের আলো (কুরআন ও সুন্নাহ) হৃদয়ে জ্বললে অজ্ঞতা, কুসংস্কার ও বিভ্রান্তির অন্ধকার নিজে থেকেই দূর হয়ে যায়।',
    logicPointEn: 'Summary: When the light of Quran and authentic Sunnah fills the heart, confusion and superstition naturally fade away.',
    sunnahActionBn: 'পরিবারের সদস্য ও সন্তানদেরকেও গল্প ও ভালোবাসার মাধ্যমে সহজ ভাষায় তাওহীদ ও সুন্নাহ শেখান।',
    sunnahActionEn: 'Teach pure Tawheed and Prophetic Sunnah gently to your family and children through warmth and wisdom.',
  ),
];
