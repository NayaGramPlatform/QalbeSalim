/// Complete Salah Knowledge Center Data (Course, Balanced Masala Library, Salah Science).
///
/// Editorial & Scholarly Rules:
/// - Verified Quran & Hadith references only (collection + grade stated plainly).
/// - Recognized madhhab differences are presented neutrally and respectfully;
///   no single opinion is imposed as the only valid truth.
/// - Health/science reflections explicitly distinguish modern research from
///   Quranic Tafsir and jurisprudential rulings.

class SalahCourseLesson {
  final String id;
  final int number;
  final String titleBn;
  final String titleEn;
  final String summaryBn;
  final String summaryEn;
  final List<String> keyPointsBn;
  final String evidenceRef;
  final String? madhhabNoteBn;

  const SalahCourseLesson({
    required this.id,
    required this.number,
    required this.titleBn,
    required this.titleEn,
    required this.summaryBn,
    required this.summaryEn,
    required this.keyPointsBn,
    required this.evidenceRef,
    this.madhhabNoteBn,
  });
}

class SalahMasalaItem {
  final String id;
  final String categoryBn;
  final String categoryEn;
  final String questionBn;
  final String questionEn;
  final String shortAnswerBn;
  final String shortAnswerEn;
  final String detailedBn;
  final String evidenceRef;
  final String evidenceGradeBn;
  final String madhhabBalanceBn;

  const SalahMasalaItem({
    required this.id,
    required this.categoryBn,
    required this.categoryEn,
    required this.questionBn,
    required this.questionEn,
    required this.shortAnswerBn,
    required this.shortAnswerEn,
    required this.detailedBn,
    required this.evidenceRef,
    required this.evidenceGradeBn,
    required this.madhhabBalanceBn,
  });
}

class SalahScienceItem {
  final String id;
  final String titleBn;
  final String titleEn;
  final String aspectBn;
  final String summaryBn;
  final String summaryEn;
  final String sourceNote;

  const SalahScienceItem({
    required this.id,
    required this.titleBn,
    required this.titleEn,
    required this.aspectBn,
    required this.summaryBn,
    required this.summaryEn,
    required this.sourceNote,
  });
}

const String kSalahScienceDisclaimerBn =
    'গবেষণা ও তাফসীর পার্থক্য নোট: নিচের শারীরিক, মানসিক ও সামাজিক পর্যবেক্ষণগুলো আধুনিক গবেষণা ও সাধারণ অভিজ্ঞতাভিত্তিক সহায়ক তথ্য মাত্র — এগুলো কুরআনের তাফসীর বা ফিকহী বিধান নয়। নামাজের আসল উদ্দেশ্য হলো একমাত্র আল্লাহর ইবাদত, স্মরণ (যিকির) ও আনুগত্য।';

const String kSalahScienceDisclaimerEn =
    'Research vs. Tafsir Note: The observations below reflect general health and behavioral research perspectives — they are NOT Quranic Tafsir or Sharia rulings. The primary purpose of Salah is worshipping Allah alone, remembrance, and obedience.';

const List<SalahCourseLesson> kSalahCourseLessons = [
  SalahCourseLesson(
    id: 'salah_l01',
    number: 1,
    titleBn: 'সালাতের গুরুত্ব ও মর্যাদা',
    titleEn: 'Importance & Status of Salah',
    summaryBn: 'ইসলামের দ্বিতীয় রুকন এবং ঈমানের পর সবচেয়ে গুরুত্বপূর্ণ ইবাদত হলো পাঁচ ওয়াক্ত সালাত।',
    summaryEn: 'Salah is the second pillar of Islam and the foremost act of worship after faith.',
    keyPointsBn: [
      'আল্লাহ তাআলা মেরাজের রাতে সরাসরি রাসূলুল্লাহ ﷺ-এর ওপর পাঁচ ওয়াক্ত সালাত ফরজ করেন।',
      'কুরআনের বহু স্থানে সালাত কায়েমের নির্দেশ এসেছে; সালাত অশ্লীল ও মন্দ কাজ থেকে বিরত রাখে।',
      'কিয়ামতের দিন বান্দার সর্বপ্রথম হিসাব নেওয়া হবে সালাতের ব্যাপারে।',
    ],
    evidenceRef: 'সূরা আল-আনকাবুত ২৯:৪৫; জামে আত-তিরমিযী ৪১৩ (সহীহ)',
  ),
  SalahCourseLesson(
    id: 'salah_l02',
    number: 2,
    titleBn: 'সালাতের পূর্বশর্তসমূহ (শুরূত)',
    titleEn: 'Conditions Before Salah (Shurut)',
    summaryBn: 'সালাত শুরু করার আগেই যেসব শর্ত পূরণ থাকা আবশ্যক।',
    summaryEn: 'Essential prerequisites that must be fulfilled before entering Salah.',
    keyPointsBn: [
      'শরীর, পোশাক ও নামাজের স্থান নাপাকি থেকে পবিত্র থাকা।',
      'সতর ঢাকা (পুরুষের নাভি থেকে হাঁটু; নারীর মুখমণ্ডল ও কবজি পর্যন্ত হাত ছাড়া সম্পূর্ণ শরীর)।',
      'সঠিক ওয়াক্ত প্রবেশ করা, কিবলামুখী হওয়া এবং অন্তরে নিয়ত থাকা।',
    ],
    evidenceRef: 'সূরা আল-বাকারা ২:১৪৪; সূরা আন-নিসা ৪:১০৩',
    madhhabNoteBn: 'নারীদের পায়ের পাতা ঢাকার বিষয়ে মাযহাবসমূহের মধ্যে সামান্য মতভেদ আছে; সতর্কতামূলকভাবে ঢেকে রাখা উত্তম।',
  ),
  SalahCourseLesson(
    id: 'salah_l03',
    number: 3,
    titleBn: 'ওযুর সঠিক নিয়ম ও ভঙ্গের কারণ',
    titleEn: 'Wudu Steps & Nullifiers',
    summaryBn: 'পবিত্রতা অর্জনের মৌলিক পদ্ধতি এবং যেসব কারণে ওযু নষ্ট হয়।',
    summaryEn: 'Proper ablution steps and actions that invalidate Wudu.',
    keyPointsBn: [
      'মুখমণ্ডল ধোয়া, কনুইসহ উভয় হাত ধোয়া, মাথা মাসেহ এবং টাকনুসহ উভয় পা ধোয়া ওযুর মূল ফরজ।',
      'কবজি পর্যন্ত ৩ বার ধোয়া, কুলি, নাকে পানি দেওয়া ও মিসওয়াক করা সুন্নাহ।',
      'প্রস্রাব-পায়খানা বা বায়ু নির্গমনে ওযু ভঙ্গ হয়; রক্ত, বমি ও ঘুম বিষয়ে মাযহাবভেদে বিশদ নিয়ম রয়েছে।',
    ],
    evidenceRef: 'সূরা আল-মায়িদাহ ৫:৬; সহীহ আল-বুখারী ১৫৯',
    madhhabNoteBn: 'শরীর থেকে রক্ত বের হওয়া বা স্পর্শের কারণে ওযু ভঙ্গের বিষয়ে হানাফি, শাফেঈ ও অন্যান্য মাযহাবে ভিন্ন মত রয়েছে।',
  ),
  SalahCourseLesson(
    id: 'salah_l04',
    number: 4,
    titleBn: 'গোসল, তায়াম্মুম ও পবিত্রতা',
    titleEn: 'Ghusl, Tayammum & Taharah',
    summaryBn: 'বড় নাপাকি (জানাবাত/হায়েয/নিফাস) থেকে পবিত্র হওয়া এবং পানির অভাবে তায়াম্মুমের নিয়ম।',
    summaryEn: 'Purification from major impurity and dry ablution when water is unavailable or harmful.',
    keyPointsBn: [
      'গোসলের মূল শর্ত হলো নিয়তসহ সারা শরীরে (চুলের গোড়াসহ) পানি পৌঁছানো, কুলি ও নাকে পানি দেওয়া।',
      'পানি না পাওয়া গেলে বা ব্যবহারে মারাত্মক ক্ষতির আশঙ্কা থাকলে পবিত্র মাটিতে তায়াম্মুম করা যায়।',
      'তায়াম্মুমে দুই হাতে মাটি স্পর্শ করে মুখমণ্ডল ও উভয় হাত মাসেহ করতে হয়।',
    ],
    evidenceRef: 'সূরা আন-নিসা ৪:৪৩; সহীহ আল-বুখারী ২৪৮, ৩৩৮',
  ),
  SalahCourseLesson(
    id: 'salah_l05',
    number: 5,
    titleBn: 'ফরজ, ওয়াজিব, সুন্নত ও মুস্তাহাব',
    titleEn: 'Fard, Wajib, Sunnah & Mustahabb',
    summaryBn: 'সালাতের ভেতরের কাজগুলোর মর্যাদাগত পার্থক্য বোঝা ভুল সংশোধনের জন্য অত্যন্ত জরুরি।',
    summaryEn: 'Understanding the legal weight of each action helps handle mistakes calmly.',
    keyPointsBn: [
      'ফরজ/রুকন বাদ পড়লে সালাত বাতিল হয়ে যায় (যেমন: কিয়াম, সূরা ফাতিহা/কেরাত, রুকু, সিজদা, শেষ বৈঠক)।',
      'হানাফি মাযহাবে ওয়াজিব ভুলে বাদ পড়লে সিজদায়ে সাহু দিতে হয়।',
      'সুন্নত ও মুস্তাহাব আদায়ে সালাত সুন্দর ও পরিপূর্ণ হয়, তবে ভুলে বাদ পড়লে সালাত নষ্ট হয় না।',
    ],
    evidenceRef: 'সহীহ আল-বুখারী ৭৫৭ (হাদীসে মুসীউস সালাত)',
    madhhabNoteBn: 'হানাফি ফিকহে ফরজ ও ওয়াজিব আলাদা; অধিকাংশ অন্য মাযহাবে (জুমহুর) রুকন/ফরজ ও সুন্নত হিসেবে ভাগ করা হয়।',
  ),
  SalahCourseLesson(
    id: 'salah_l06',
    number: 6,
    titleBn: 'তাকবীরে তাহরীমা থেকে সালাম',
    titleEn: 'Complete Prayer Flow: Takbir to Salam',
    summaryBn: 'ধাপে ধাপে এক ওয়াক্ত নামাজ পূর্ণাঙ্গভাবে আদায়ের সংক্ষিপ্ত রূপরেখা।',
    summaryEn: 'Step-by-step sequence from the opening Takbir to the concluding Salam.',
    keyPointsBn: [
      'কিবলামুখী হয়ে নিয়ত ও “আল্লাহু আকবার” বলে হাত বাঁধা, তারপর সানা, আউযুবিল্লাহ, বিসমিল্লাহ।',
      'সূরা ফাতিহা ও অন্য সূরা/আয়াত পড়ে রুকুতে যাওয়া, সোজা হয়ে দাঁড়ানো, তারপর দুই সিজদা।',
      'দ্বিতীয় রাকাতে বসে তাশাহহুদ; শেষ বৈঠকে দরূদ শরীফ ও দোয়া মাসূরা পড়ে ডানে-বামে সালাম।',
    ],
    evidenceRef: 'সহীহ আল-বুখারী ৭৩৫, ৮২৮; সহীহ মুসলিম ৩৯৭',
  ),
  SalahCourseLesson(
    id: 'salah_l07',
    number: 7,
    titleBn: 'রুকু, সিজদা, তাশাহহুদ ও দরূদ',
    titleEn: 'Ruku, Sujood, Tashahhud & Durood',
    summaryBn: 'সালাতের প্রতিটি অবস্থানে প্রশান্তি (তুমআনীনাহ) এবং অর্থ বুঝে তাসবীহ পাঠ।',
    summaryEn: 'Calmness (tuma’ninah) and mindful recitations in every posture.',
    keyPointsBn: [
      'রুকুতে পিঠ ও মাথা সমান রেখে ৩ বার “সুবহানা রাব্বিয়াল আযীম” বলা।',
      'সিজদায় কপাল, নাক, দুই হাত, দুই হাঁটু ও পায়ের আঙুল মাটিতে রেখে ৩ বার “সুবহানা রাব্বিয়াল আ‘লা” বলা।',
      'দুই সিজদার মাঝখানে স্থির হয়ে বসে “রাব্বিগফিরলী” বলা এবং শেষ বৈঠকে তাশাহহুদ ও দরূদ পড়া।',
    ],
    evidenceRef: 'সুনান আবু দাউদ ৮৭০ (সহীহ); সহীহ আল-বুখারী ৮১২, ৩৩৭০',
  ),
  SalahCourseLesson(
    id: 'salah_l08',
    number: 8,
    titleBn: 'পাঁচ ওয়াক্ত সালাতের সময় ও রাকাত',
    titleEn: 'Five Daily Prayers: Times & Rakats',
    summaryBn: 'প্রতিদিন ফজর থেকে এশা পর্যন্ত নির্ধারিত সময় ও মোট ১৭ রাকাত ফরজ সালাত।',
    summaryEn: 'Daily prayer schedule and the 17 obligatory rakats.',
    keyPointsBn: [
      'ফজর: ২ সুন্নত + ২ ফরজ। যোহর: ৪ সুন্নত + ৪ ফরজ + ২ সুন্নত (জুমুআ ২ ফরজ)।',
      'আসর: ৪ ফরজ (পূর্বে ৪ সুন্নত গাইরে মুয়াক্কাদাহ)। মাগরিব: ৩ ফরজ + ২ সুন্নত।',
      'এশা: ৪ ফরজ + ২ সুন্নত + বিতর (৩ বা ১/৩/৫ রাকাত, মাযহাবভেদে)।',
    ],
    evidenceRef: 'সহীহ মুসলিম ৬১২, ৭২৮',
  ),
  SalahCourseLesson(
    id: 'salah_l09',
    number: 9,
    titleBn: 'সুন্নতে মুয়াক্কাদাহ, নফল, বিতর ও তাহাজ্জুদ',
    titleEn: 'Sunnah, Nafl, Witr & Tahajjud',
    summaryBn: 'ফরজ সালাতের ত্রুটি পূরণ ও আল্লাহর নৈকট্য লাভের জন্য অতিরিক্ত ইবাদত।',
    summaryEn: 'Voluntary prayers that compensate shortcomings and draw the heart closer to Allah.',
    keyPointsBn: [
      'প্রতিদিন নিয়মিত ১২ রাকাত সুন্নতে মুয়াক্কাদাহ (ফজরে ২, যোহরে ৪+২, মাগরিবে ২, এশায় ২) আদায়ের বিশেষ ফযীলত।',
      'বিতরের সালাত রাতের শেষ সালাত হিসেবে অত্যন্ত গুরুত্বপূর্ণ।',
      'রাতের শেষ তৃতীয়াংশে তাহাজ্জুদ ও ইশরাক/চাশত (দুহা) নফল সালাত হৃদয়ে প্রশান্তি আনে।',
    ],
    evidenceRef: 'সহীহ মুসলিম ৭২৮, ১১৬৩; সহীহ আল-বুখারী ১১৪৫',
  ),
  SalahCourseLesson(
    id: 'salah_l10',
    number: 10,
    titleBn: 'জামাআতে সালাত ও ইমামতির আদব',
    titleEn: 'Congregational Prayer & Imam Etiquette',
    summaryBn: 'মসজিদে কাতার সোজা করা, ইমামের অনুসরণ ও জামাআতের ২৭ গুণ সওয়াব।',
    summaryEn: 'Unity in straight rows, following the Imam, and congregational rewards.',
    keyPointsBn: [
      'জামাআতে সালাত একাকী সালাতের চেয়ে ২৫–২৭ গুণ বেশি সওয়াব রাখে।',
      'কাতার সোজা রাখা এবং কাঁধে কাঁধ ও পায়ে পা মিলিয়ে দাঁড়ানো সুন্নাহ।',
      'ইমামের আগে কোনো রুকন আদায় করা যাবে না; সর্বদা ইমামের তাকবীরের পরে নড়াচড়া করতে হবে।',
    ],
    evidenceRef: 'সহীহ আল-বুখারী ৬৪৫, ৭২৩; সহীহ মুসলিম ৬৫০',
  ),
  SalahCourseLesson(
    id: 'salah_l11',
    number: 11,
    titleBn: 'জুমুআ, ঈদ ও জানাজার সালাত',
    titleEn: 'Jumu‘ah, Eid & Janazah Prayers',
    summaryBn: 'সাপ্তাহিক, বাৎসরিক ও বিদায়কালীন বিশেষ জামাআতী সালাতের নিয়মাবলি।',
    summaryEn: 'Overview of Friday congregational, Eid festival, and funeral prayers.',
    keyPointsBn: [
      'জুমুআর দিনে খুতবা মনোযোগ দিয়ে শোনা ও ২ রাকাত ফরজ আদায় করা প্রাপ্তবয়স্ক সুস্থ পুরুষের ওপর ফরজ।',
      'ঈদুল ফিতর ও ঈদুল আযহার সালাত ২ রাকাত অতিরিক্ত তাকবীরসহ আদায় করা হয়।',
      'জানাজার সালাত ফরযে কিফায়া — ৪ তাকবীরে সানা, দরূদ ও মৃতের জন্য দোয়া; এতে রুকু-সিজদা নেই।',
    ],
    evidenceRef: 'সূরা আল-জুমুআ ৬২:৯; সহীহ আল-বুখারী ৯৫৬, ১৩২৮',
  ),
  SalahCourseLesson(
    id: 'salah_l12',
    number: 12,
    titleBn: 'মুসাফিরের সালাত (কসর ও জমা)',
    titleEn: 'Traveler’s Prayer (Qasr & Jam‘)',
    summaryBn: 'দীর্ঘ সফরে আল্লাহর পক্ষ থেকে দেওয়া সহজতা — ৪ রাকাত ফরজ সংক্ষিপ্ত করে ২ রাকাত পড়া।',
    summaryEn: 'Allah’s mercy for travelers: shortening four-rakat obligatory prayers to two.',
    keyPointsBn: [
      'সফরে যোহর, আসর ও এশার ৪ রাকাত ফরজ ২ রাকাত করে (কসর) পড়তে হয়; ফজর ও মাগরিব অপরিবর্তিত থাকে।',
      'সফরের দূরত্ব ও অবস্থানকাল সম্পর্কে ফিকহী মাযহাবসমূহের মধ্যে প্রচলিত মতভেদ রয়েছে (যেমন: প্রায় ৭৮–৮৯ কিমি)।',
      'প্রয়োজনে যোহর-আসর বা মাগরিব-এশা একত্রে (জমা) আদায়ের বিষয়ে মাযহাবভেদে ভিন্ন মত রয়েছে।',
    ],
    evidenceRef: 'সূরা আন-নিসা ৪:১০১; সহীহ মুসলিম ৬৮৬',
    madhhabNoteBn: 'হানাফি মাযহাবে সফরে কসর ওয়াজিব এবং কেবল আরাফা ও মুযদালিফায় জমা হয়; শাফেঈ, মালেকী ও হাম্বলী মাযহাবে সফরে জমা করা জায়েজ।',
  ),
  SalahCourseLesson(
    id: 'salah_l13',
    number: 13,
    titleBn: 'কাযা সালাতের বিধান ও করণীয়',
    titleEn: 'Missed Prayers (Qada)',
    summaryBn: 'ঘুম বা ভুলে যাওয়ার কারণে সালাত ছুটে গেলে তা দ্রুত আদায় করার নিয়ম।',
    summaryEn: 'Making up missed obligatory prayers sincerely upon waking or remembering.',
    keyPointsBn: [
      'ঘুমিয়ে পড়া বা ভুলে যাওয়ার ফলে সালাত ছুটে গেলে স্মরণ হওয়ামাত্রই আদায় করতে হবে।',
      'ইচ্ছাকৃতভাবে সালাত ত্যাগ করা বড় গুনাহ; এজন্য খাঁটি তাওবা ও নিয়মিত পাঁচ ওয়াক্ত আদায়ে অটল থাকা আবশ্যক।',
      'নিষিদ্ধ তিনটি সময়ের বাইরে (সূর্যোদয়, দ্বিপ্রহর, সূর্যাস্ত) কাযা আদায় করা উত্তম।',
    ],
    evidenceRef: 'সহীহ আল-বুখারী ৫৯৭; সহীহ মুসলিম ৬৮৪',
  ),
  SalahCourseLesson(
    id: 'salah_l14',
    number: 14,
    titleBn: 'সিজদায়ে সাহু (ভুল সংশোধনের সিজদা)',
    titleEn: 'Prostration of Forgetfulness (Sajdah Sahw)',
    summaryBn: 'সালাতে অনিচ্ছাকৃত ভুল হলে সালাত না ভেঙে সহজে সংশোধনের পদ্ধতি।',
    summaryEn: 'How to correct unintentional mistakes during Salah with two extra prostrations.',
    keyPointsBn: [
      'হানাফি পদ্ধতি: শেষ বৈঠকে তাশাহহুদের পর ডান দিকে ১ সালাম দিয়ে ২টি সিজদা, তারপর পুনরায় তাশাহহুদ, দরূদ, দোয়া ও দুই সালাম।',
      'অন্যান্য মাযহাবের পদ্ধতি: কমতি হলে সালামের আগে এবং বাড়তি হলে সালামের পরে ২টি সিজদা দিয়ে সালাম।',
      'রাকাত সংখ্যায় সন্দেহ হলে কম সংখ্যাকে নিশ্চিত ধরে বাকি রাকাত পূর্ণ করে সিজদায়ে সাহু দিন।',
    ],
    evidenceRef: 'সহীহ আল-বুখারী ৪০১, ১২২৪; সহীহ মুসলিম ৫৭১',
    madhhabNoteBn: 'সালামের আগে না পরে সিজদায়ে সাহু হবে — উভয় পদ্ধতিই সহীহ হাদিসে বর্ণিত ও স্বীকৃত।',
  ),
  SalahCourseLesson(
    id: 'salah_l15',
    number: 15,
    titleBn: 'সালাত ভঙ্গের কারণ ও মাকরূহ বিষয়',
    titleEn: 'Nullifiers & Disliked Acts',
    summaryBn: 'যেসব কাজে সালাত নষ্ট হয়ে যায় এবং যেসব কাজ সালাতের খুশু কমিয়ে দেয়।',
    summaryEn: 'Actions that break Salah and habits that diminish its focus.',
    keyPointsBn: [
      'কথা বলা, পানাহার করা, অট্টহাসি, ওযু নষ্ট হওয়া, কিবলা থেকে ঘুরে যাওয়া ও সতর খুলে গেলে সালাত ভেঙে যায়।',
      'এদিক-ওদিক তাকানো, পোশাক বা আঙুল নিয়ে খেলা করা, চোখ বন্ধ করে রাখা ও তাড়াহুড়ো করা মাকরূহ।',
      'অবিরাম অপ্রয়োজনীয় নড়াচড়া (আমলে কাসীর) সালাতের গাম্ভীর্য ও বৈধতা নষ্ট করে।',
    ],
    evidenceRef: 'সহীহ মুসলিম ৫৩৭; সহীহ আল-বুখারী ৭৫১',
  ),
  SalahCourseLesson(
    id: 'salah_l16',
    number: 16,
    titleBn: 'নারীদের সালাত ও শিশুদের সালাত শিক্ষা',
    titleEn: 'Women’s Salah & Teaching Children',
    summaryBn: 'নারীদের সালাতের ভারসাম্যপূর্ণ ফিকহী আলোচনা এবং ছোটবেলা থেকেই সন্তানকে নামাজে উৎসাহিত করা।',
    summaryEn: 'Balanced guidance on women’s prayer and nurturing Salah habits in children.',
    keyPointsBn: [
      'মৌলিক সব রুকন, সূরা, তাসবীহ ও দোয়া নারী-পুরুষ সবার জন্য অভিন্ন। কিছু ভঙ্গিমায় (যেমন হাত বাঁধা বা সিজদার সংযম) মাযহাবসমূহে ভিন্নমত রয়েছে।',
      'হানাফি ফিকহে নারীদের জন্য জড়সড় হয়ে সিজদা ও বুকের ওপর হাত বাঁধা উত্তম বলা হয়েছে; অন্যান্য অনেক আলেমের মতে মূল হাদিস অনুযায়ী নারী-পুরুষের পদ্ধতি এক।',
      '৭ বছর বয়স থেকে ভালোবাসা ও উদাহরণের মাধ্যমে শিশুদের সালাত শেখানো এবং ১০ বছর বয়সে নিয়মানুবর্তিতার তাগিদ দেওয়া সুন্নাহ।',
    ],
    evidenceRef: 'সুনান আবু দাউদ ৪৯৫ (হাসান-সহীহ); সহীহ আল-বুখারী ৭২৪',
    madhhabNoteBn: 'উভয় দৃষ্টিভঙ্গিই সম্মানজনক ফিকহী ইজতিহাদ; নিজের পরিবার বা স্থানীয় বিশ্বস্ত আলেমের পরামর্শ অনুসরণ করুন।',
  ),
];

const List<SalahMasalaItem> kSalahMasalaLibrary = [
  SalahMasalaItem(
    id: 'msl_rafa_yadain',
    categoryBn: 'ভঙ্গি ও সুন্নাহ',
    categoryEn: 'Posture & Sunnah',
    questionBn: 'নামাজে রুকুতে যাওয়া ও ওঠার সময় রফউল ইয়াদাইন (হাত তোলা) করার বিধান কী?',
    questionEn: 'What is the ruling on raising hands (Raf‘ al-Yadayn) during Salah?',
    shortAnswerBn: 'এটি সুন্নাহ পর্যায়ের বিষয়; করলে বা না করলে কোনোটিতেই সালাত নষ্ট হয় না।',
    shortAnswerEn: 'It is a Sunnah difference; Salah is fully valid either way.',
    detailedBn:
        'তাকবীরে তাহরীমার সময় দুই হাত তোলা নিয়ে সব মাযহাব একমত। তবে রুকুতে যাওয়া, রুকু থেকে ওঠা ও তৃতীয় রাকাতের শুরুতে হাত তোলা নিয়ে প্রাচীন ইমামদের মধ্যে প্রমাণনির্ভর মতভেদ রয়েছে। তাই এটি নিয়ে তর্ক বা বিভেদ না করে পরস্পর সম্মান রাখা উচিত।',
    evidenceRef: 'সহীহ আল-বুখারী ৭৩৫; সুনান আবু দাউদ ৭৪৮',
    evidenceGradeBn: 'উভয় পক্ষেই বর্ণনা রয়েছে (মুহাদ্দিসদের মূল্যায়ন ভিন্ন)',
    madhhabBalanceBn:
        'শাফেঈ ও হাম্বলী মাযহাব: রফউল ইয়াদাইন করা সুন্নাহ। হানাফি ও অধিকাংশ মালেকী আলেম: কেবল তাকবীরে তাহরীমায় হাত তোলা উত্তম (ইবনে মাসউদ রা.-এর বর্ণনা অনুযায়ী)।',
  ),
  SalahMasalaItem(
    id: 'msl_amin_aloud',
    categoryBn: 'কেরাত ও যিকির',
    categoryEn: 'Recitation & Dhikr',
    questionBn: 'জামাআতে সূরা ফাতিহার পর “আমীন” জোরে বলা উচিত নাকি চুপে?',
    questionEn: 'Should “Ameen” be said aloud or softly after Surah Al-Fatihah?',
    shortAnswerBn: 'উভয় পদ্ধতিই স্বীকৃত সুন্নাহ; মসজিদের প্রচলিত শৃঙ্খলা বজায় রাখা উত্তম।',
    shortAnswerEn: 'Both are recognized opinions; follow local mosque harmony respectfully.',
    detailedBn:
        'ইমাম সূরা ফাতিহা শেষ করলে মুক্তাদি ও ইমাম “আমীন” বলবেন — এতে সবার ঐকমত্য আছে। আওয়াজের মাত্রা (জোরে বনাম আস্তে) নিয়ে মাযহাবসমূহে মতভেদ রয়েছে।',
    evidenceRef: 'সহীহ আল-বুখারী ৭৮০; সুনান আত-তিরমিযী ২৪৮',
    evidenceGradeBn: 'মূল আমীন বলা সহীহ ও মুত্তাফাকুন আলাইহি',
    madhhabBalanceBn:
        'শাফেঈ ও হাম্বলী: জোরে পড়ার নামাজে শব্দ করে “আমীন”। হানাফি ও মালেকী: নিঃশব্দে “আমীন” বলা উত্তম।',
  ),
  SalahMasalaItem(
    id: 'msl_fatiha_behind_imam',
    categoryBn: 'জামাআত',
    categoryEn: 'Congregation',
    questionBn: 'ইমামের পেছনে মুক্তাদি কি সূরা ফাতিহা পড়বে?',
    questionEn: 'Should the follower recite Surah Al-Fatihah behind the Imam?',
    shortAnswerBn: 'এটি একটি প্রসিদ্ধ ফিকহী মতভেদ; সব স্বীকৃত মাযহাবের দলিল রয়েছে।',
    shortAnswerEn: 'A well-known scholarly difference among the four madhhabs.',
    detailedBn:
        'একাকী সালাতে এবং ইমাম হিসেবে সূরা ফাতিহা পড়া ফরজ/রুকন। তবে মুক্তাদি ইমামের পেছনে পড়বে কি না — বিশেষত জোরে কেরাতের নামাজে — এ নিয়ে প্রাচীনকাল থেকেই আলেমদের ভিন্ন মত রয়েছে।',
    evidenceRef: 'সূরা আল-আ‘রাফ ৭:২০৪; সহীহ আল-বুখারী ৭৫৬; সহীহ মুসলিম ৪০৪',
    evidenceGradeBn: 'উভয় পক্ষের হাদীসই সহীহ (ব্যাখ্যাগত পার্থক্য)',
    madhhabBalanceBn:
        'হানাফি: ইমামের কেরাতই মুক্তাদির কেরাত, তাই চুপ থাকবে। শাফেঈ: প্রতি রাকাতে সূরা ফাতিহা পড়বে। মালেকী ও হাম্বলী: নীরব নামাজে পড়বে, জোরে কেরাতের নামাজে ইমামের তিলাওয়াত শুনবে।',
  ),
  SalahMasalaItem(
    id: 'msl_hand_placement',
    categoryBn: 'ভঙ্গি ও সুন্নাহ',
    categoryEn: 'Posture & Sunnah',
    questionBn: 'কিয়ামে (দাঁড়িয়ে) হাত কোথায় বাঁধা উত্তম — নাভির নিচে, নাভির ওপরে নাকি বুকে?',
    questionEn: 'Where should hands be placed while standing in Salah?',
    shortAnswerBn: 'হাত বেঁধে দাঁড়ানোই সুন্নাহ; অবস্থান নিয়ে মাযহাবভেদে বৈধ মতভেদ আছে।',
    shortAnswerEn: 'Folding hands is Sunnah; exact placement varies across recognized madhhabs.',
    detailedBn:
        'ডান হাত বাম হাতের ওপর রাখা প্রশান্ত ও আদবপূর্ণ ভঙ্গি। কোথায় রাখা হবে তা নিয়ে স্বীকৃত ইমামদের মাঝে ভিন্ন ইজতিহাদ রয়েছে; কোনোটিকেই হারাম বা বাতিল বলা ঠিক নয়।',
    evidenceRef: 'সহীহ আল-বুখারী ৭৪০; সহীহ মুসলিম ৪০১',
    evidenceGradeBn: 'ডান হাত বামের ওপর রাখা সহীহ',
    madhhabBalanceBn:
        'হানাফি: পুরুষের নাভির নিচে, নারীর বুকে। শাফেঈ: বুকের নিচে ও নাভির ওপরে। হাম্বলী: নাভির নিচে বা ওপরে। মালেকী: হাত ছেড়ে দেওয়া (সাদল) বা নাভির ওপরে বাঁধা উভয়ই প্রচলিত।',
  ),
  SalahMasalaItem(
    id: 'msl_witr_method',
    categoryBn: 'সুন্নত ও নফল',
    categoryEn: 'Sunnah & Nafl',
    questionBn: 'বিতরের সালাত কীভাবে আদায় করা যায় — ১ রাকাত নাকি ৩ রাকাত?',
    questionEn: 'How is Witr prayer offered — 1 rakat or 3 rakats?',
    shortAnswerBn: '১, ৩, ৫, ৭ বা ৯ — সব বিজোড় সংখ্যাই হাদিসে প্রমাণিত।',
    shortAnswerEn: 'Odd numbers (1, 3, 5, etc.) are reported in authentic Hadith.',
    detailedBn:
        'বিতর অর্থ বিজোড়। বাংলাদেশে ৩ রাকাত বিতর অধিক প্রচলিত। দোয়া কুনূত রুকুর আগে বা পরে পড়া নিয়েও মাযহাবভেদে ভিন্নতা রয়েছে।',
    evidenceRef: 'সহীহ আল-বুখারী ৯৯০; সহীহ মুসলিম ৭৪৯',
    evidenceGradeBn: 'সহীহ',
    madhhabBalanceBn:
        'হানাফি: মাগরিবের মতো এক সালামে ৩ রাকাত বিতর এবং ৩য় রাকাতে রুকুর আগে কুনূত (ওয়াজিব)। শাফেঈ, মালেকী ও হাম্বলী: ২ রাকাতে সালাম ফিরিয়ে আলাদা ১ রাকাত পড়া উত্তম এবং রুকুর পরে কুনূত সুন্নাহ।',
  ),
  SalahMasalaItem(
    id: 'msl_chair_prayer',
    categoryBn: 'ওযর ও অসুস্থতা',
    categoryEn: 'Illness & Ease',
    questionBn: 'অসুস্থ বা বৃদ্ধ ব্যক্তি কি চেয়ারে বসে সালাত আদায় করতে পারেন?',
    questionEn: 'Can a sick or elderly person pray sitting on a chair?',
    shortAnswerBn: 'হ্যাঁ, দাঁড়াতে বা সিজদা করতে অক্ষম হলে বসে বা চেয়ারে ইশারায় সালাত বৈধ।',
    shortAnswerEn: 'Yes, Islam grants full ease when standing or prostrating is harmful.',
    detailedBn:
        'যে ব্যক্তি দাঁড়াতে পারেন কিন্তু সিজদা করতে পারেন না, তিনি দাঁড়িয়ে কেরাত পড়ে পরে বসে ইশারায় সিজদা করবেন। আর দাঁড়াতে একেবারেই অক্ষম হলে পুরো সালাত বসে পড়তে পারবেন।',
    evidenceRef: 'সহীহ আল-বুখারী ১১১৭ (ইমরান ইবনে হুসাইন রা.-এর হাদীস)',
    evidenceGradeBn: 'সহীহ',
    madhhabBalanceBn:
        'চার মাযহাবই একমত: সাধ্যের বাইরে আল্লাহ কাউকে কষ্ট দেন না; যতটুকু সম্ভব মূল রুকন পালন করে বাকি অংশে ইশারা করবে।',
  ),
  SalahMasalaItem(
    id: 'msl_masbuq_join',
    categoryBn: 'জামাআত',
    categoryEn: 'Congregation',
    questionBn: 'জামাআতে দেরিতে এসে (মাসবূক) কীভাবে ইমামের সাথে শরীক ও বাকি রাকাত পূর্ণ করব?',
    questionEn: 'How does a latecomer (Masbuq) join and complete missed rakats?',
    shortAnswerBn: 'ইমামকে যে অবস্থায় পাবেন সেই অবস্থাতেই শরীক হবেন; ইমাম সালাম ফেরালে ছুটে যাওয়া রাকাত পূর্ণ করবেন।',
    shortAnswerEn: 'Join immediately in the Imam’s posture, then stand to complete missed rakats after Salam.',
    detailedBn:
        'যদি ইমাম রুকু অবস্থায় থাকা অবস্থায় তাকবীরে তাহরীমা বলে রুকুতে শরীক হতে পারেন, তবে সেই রাকাত গণ্য হবে। রুকুর পর পেলে সেই রাকাত ছুটে গেছে ধরে ইমামের সাথে বাকি সালাত অনুসরণ করবেন এবং সালাম না ফিরিয়ে উঠে ছুটে যাওয়া রাকাত আদায় করবেন।',
    evidenceRef: 'সহীহ আল-বুখারী ৬৩৬, ৭৮৩',
    evidenceGradeBn: 'সহীহ',
    madhhabBalanceBn:
        'সকল মাযহাবেই রুকু পেলে রাকাত পাওয়া গণ্য হয়। সূরা পড়ার ক্ষেত্রে নিজের ছুটে যাওয়া রাকাতগুলো প্রথম রাকাত হিসেবে ধরে কেরাত পড়তে হয়।',
  ),
  SalahMasalaItem(
    id: 'msl_pass_in_front',
    categoryBn: 'আদব ও শৃঙ্খলা',
    categoryEn: 'Etiquette',
    questionBn: 'নামাজির সামনে দিয়ে অতিক্রম করার বিধান কী?',
    questionEn: 'What is the ruling on passing in front of someone praying?',
    shortAnswerBn: 'সরাসরি সামনে দিয়ে যাওয়া কঠিনভাবে নিষিদ্ধ; সামনে সুতরাহ (আড়াল) রাখা সুন্নাহ।',
    shortAnswerEn: 'Walking directly in front is strictly discouraged; placing a Sutrah is Sunnah.',
    detailedBn:
        'বড় মসজিদে নামাজির দৃষ্টি সীমানার (সিজদার স্থানের) বাইরে দূর দিয়ে অতিক্রম করার অবকাশ রয়েছে। নামাজি ব্যক্তিরও উচিত কোনো স্তম্ভ, দেয়াল বা বস্তুকে সামনে রেখে (সুতরাহ) সালাত পড়া।',
    evidenceRef: 'সহীহ আল-বুখারী ৫১০, ৫০৭',
    evidenceGradeBn: 'সহীহ',
    madhhabBalanceBn:
        'হানাফি: বড় মসজিদে ২–৩ কাতার দূর দিয়ে যাওয়া বৈধ। অন্য মাযহাবেও সুতরাহর বাইরের স্থান দিয়ে চলা জায়েজ।',
  ),
  SalahMasalaItem(
    id: 'msl_combine_rain',
    categoryBn: 'ওযর ও অসুস্থতা',
    categoryEn: 'Illness & Ease',
    questionBn: 'প্রবল বৃষ্টি বা চরম সফরে দুই ওয়াক্ত সালাত একত্রে (জমা) পড়া যাবে কি?',
    questionEn: 'Can prayers be combined during heavy rain or travel?',
    shortAnswerBn: 'এ বিষয়ে মাযহাবসমূহে ভিন্নমত আছে; জরুরি সফরে সহজতার অবকাশ স্বীকৃত।',
    shortAnswerEn: 'Recognized opinions differ; travelers and extreme hardship have dispensations.',
    detailedBn:
        'জামা (যোহর+আসর বা মাগরিব+এশা একত্রে পড়া) কেবল বিশেষ ওযর ও সফরের জন্য প্রযোজ্য; সাধারণ সুস্থ অবস্থায় বিনা কারণে ওয়াক্ত পার করা বৈধ নয়।',
    evidenceRef: 'সহীহ মুসলিম ৭০৫; সূরা আন-নিসা ৪:১০৩',
    evidenceGradeBn: 'সহীহ (ব্যাখ্যাগত পার্থক্য)',
    madhhabBalanceBn:
        'হানাফি: কেবল হজের সময় আরাফা ও মুযদালিফায় জমা হয়। শাফেঈ, মালেকী ও হাম্বলী: সফর এবং বিশেষ প্রয়োজনে (যেমন প্রবল বৃষ্টিতে মসজিদে জামাআতে) জমা বৈধ।',
  ),
  SalahMasalaItem(
    id: 'msl_qunut_fajr',
    categoryBn: 'কেরাত ও যিকির',
    categoryEn: 'Recitation & Dhikr',
    questionBn: 'ফজরের সালাতে নিয়মিত দোয়া কুনূত পড়ার বিধান কী?',
    questionEn: 'What is the ruling on Qunut in Fajr prayer?',
    shortAnswerBn: 'স্বীকৃত মাযহাবভেদে ভিন্ন মত আছে; বিপদের সময় (কুনূতে নাযিলা) সব মাযহাবেই বৈধ।',
    shortAnswerEn: 'Madhhabs differ on daily Fajr Qunut; Qunut during calamity is accepted by all.',
    detailedBn:
        'উম্মাহর ওপর বড় বিপর্যয় বা মুসিবত নেমে এলে ফজরসহ ফরজ সালাতে কুনূতে নাযিলা পড়া সুন্নাহ। তবে স্বাভাবিক অবস্থায় প্রতিদিন ফজরে কুনূত পড়া নিয়ে ইমামদের ভিন্ন মত রয়েছে।',
    evidenceRef: 'সহীহ আল-বুখারী ১০০১, ১০০৩',
    evidenceGradeBn: 'সহীহ',
    madhhabBalanceBn:
        'শাফেঈ ও মালেকী: ফজরের ২য় রাকাতে নিয়মিত কুনূত পড়া সুন্নাহ। হানাফি ও হাম্বলী: স্বাভাবিক অবস্থায় কেবল বিতরে কুনূত, তবে বিপদের সময় ফজরে কুনূতে নাযিলা পড়া হয়।',
  ),
  SalahMasalaItem(
    id: 'msl_women_mosque',
    categoryBn: 'জামাআত',
    categoryEn: 'Congregation',
    questionBn: 'নারীরা কি মসজিদে গিয়ে সালাত আদায় করতে পারেন?',
    questionEn: 'May women pray in the mosque?',
    shortAnswerBn: 'ঘরে সালাত আদায় নারীদের জন্য উত্তম; তবে পর্দা ও নিরাপত্তা থাকলে মসজিদে যাওয়া নিষিদ্ধ নয়।',
    shortAnswerEn: 'Praying at home is better for women, though attending a safe mosque is permissible.',
    detailedBn:
        'হাদিসে নারীদের জন্য ঘরের সালাতকে অধিক উত্তম বলা হয়েছে, আবার তারা মসজিদে আসতে চাইলে বাধা দিতে নিষেধ করা হয়েছে — বিশেষত যদি পর্দা ও নিরাপদ আলাদা ব্যবস্থা থাকে।',
    evidenceRef: 'সহীহ আল-বুখারী ৯০০; সহীহ মুসলিম ৪৪২',
    evidenceGradeBn: 'সহীহ',
    madhhabBalanceBn:
        'সব মাযহাবই নারীদের ঘরের সালাতকে উত্তম মনে করে; নিরাপদ ও শালীন ব্যবস্থাসহ মসজিদে অংশগ্রহণ বৈধ (ফিতনার আশঙ্কা না থাকলে)।',
  ),
  SalahMasalaItem(
    id: 'msl_eyes_closed',
    categoryBn: 'ভঙ্গি ও সুন্নাহ',
    categoryEn: 'Posture & Sunnah',
    questionBn: 'মনোযোগ বাড়ানোর জন্য চোখ বন্ধ করে সালাত পড়া যাবে কি?',
    questionEn: 'Is it allowed to close one’s eyes in Salah for focus?',
    shortAnswerBn: 'সাধারণ অবস্থায় সিজদার স্থানে দৃষ্টি রাখা সুন্নাহ; সামনে বিভ্রান্তিকর কিছু থাকলে সাময়িকভাবে চোখ বন্ধ করা যায়।',
    shortAnswerEn: 'Looking at the place of prostration is Sunnah; closing briefly to avoid distraction is tolerated.',
    detailedBn:
        'অনেক আলেম চোখ বন্ধ রাখাকে মাকরূহ তানযীহী (অপছন্দনীয়) বলেছেন, তবে বিশেষ প্রয়োজনে (যেমন সামনে নকশা বা চলাচল থাকলে) খুশু রক্ষার্থে সাময়িক বন্ধ করায় গুনাহ হবে না।',
    evidenceRef: 'সুনান আল-বায়হাকী ও ইবনুল কাইয়্যিম (রহ.)-এর যাদুল মা‘আদ আলোচনা',
    evidenceGradeBn: 'ফিকহী ইজতিহাদ',
    madhhabBalanceBn:
        'হানাফি ও অধিকাংশ আলেম: সাধারণত খোলা রেখে সিজদার স্থানে তাকানো উত্তম; মনোযোগ রক্ষার প্রয়োজনে সাময়িকভাবে বন্ধ রাখা জায়েজ।',
  ),
];

const List<SalahScienceItem> kSalahScienceItems = [
  SalahScienceItem(
    id: 'sci_khushu_calm',
    titleBn: 'মনোযোগ (খুশু) ও মানসিক প্রশান্তি',
    titleEn: 'Mindfulness (Khushu) & Calmness',
    aspectBn: 'মানসিক স্বাস্থ্য পর্যবেক্ষণ',
    summaryBn:
        'প্রতিদিন নির্দিষ্ট বিরতিতে স্ক্রিন ও দুনিয়াবি ব্যস্ততা থেকে সরে দাঁড়িয়ে ধীরস্থির কেরাত ও সিজদায় সময় কাটানো মনকে অস্থিরতা ও মানসিক চাপ থেকে প্রশান্তি দিতে সহায়ক হিসেবে গবেষণায় পর্যবেক্ষিত হয়েছে।',
    summaryEn:
        'Stepping away from screens five times a day for calm recitation and stillness aligns with observed benefits of focused reflection for stress reduction.',
    sourceNote: 'সহায়ক আয়াত: সূরা আর-রা‘দ ১৩:২৮ · গবেষণা প্রসঙ্গ: mindfulness ও autonomic calmness বিষয়ক পর্যালোচনা',
  ),
  SalahScienceItem(
    id: 'sci_daily_rhythm',
    titleBn: 'দৈনিক শৃঙ্খলা ও সময়ের সচেতনতা',
    titleEn: 'Daily Rhythm & Time Discipline',
    aspectBn: 'আচরণগত বিজ্ঞান',
    summaryBn:
        'ভোর, দুপুর, বিকেল, সন্ধ্যা ও রাতে পাঁচবার সালাত আমাদের ঘুম, কাজ ও বিশ্রামের প্রাকৃতিক ছন্দের (circadian rhythm) সাথে মিল রেখে সুন্দর রুটিন গড়ে তুলতে সাহায্য করে।',
    summaryEn:
        'Five anchor points across dawn, noon, afternoon, sunset, and night cultivate steady daily routines and sleep-wake awareness.',
    sourceNote: 'সহায়ক আয়াত: সূরা আন-নিসা ৪:১০৩ (নির্ধারিত সময়ে সালাত)',
  ),
  SalahScienceItem(
    id: 'sci_mobility_posture',
    titleBn: 'মৃদু শারীরিক নড়াচড়া ও অস্থিসন্ধির নমনীয়তা',
    titleEn: 'Gentle Mobility & Joint Posture',
    aspectBn: 'শারীরিক থেরাপি পর্যবেক্ষণ',
    summaryBn:
        'দাঁড়ানো, রুকু, বসা ও সিজদার ধারাবাহিক ভঙ্গিমাগুলো ধীরে ও সঠিকভাবে আদায় করলে পিঠ, ঘাড়, হাঁটু ও গোড়ালির মৃদু নড়াচড়া বজায় রাখতে সহায়ক ভূমিকা রাখে — তবে এটি কোনো চিকিৎসার বিকল্প নয়।',
    summaryEn:
        'Slow, attentive transitions between standing, bowing, sitting, and prostration offer gentle daily mobility for joints and posture (not a substitute for medical care).',
    sourceNote: 'গবেষণা প্রসঙ্গ: biomechanics of prayer postures (বিভিন্ন রিভিউ জার্নালে প্রকাশিত পর্যবেক্ষণ)',
  ),
  SalahScienceItem(
    id: 'sci_breathing_recitation',
    titleBn: 'তিলাওয়াত ও শ্বাস-প্রশ্বাসের ধীর ছন্দ',
    titleEn: 'Recitation & Paced Breathing',
    aspectBn: 'শ্বাসযন্ত্র ও প্রশান্তি',
    summaryBn:
        'তাড়াহুড়ো না করে তারতীলসহ (ধীরে স্পষ্ট উচ্চারণে) কুরআন ও তাসবীহ পাঠ স্বাভাবিকভাবে শ্বাস-প্রশ্বাসের গতি ধীর ও ছন্দময় রাখে, যা হৃদস্পন্দন স্বাভাবিক ও মন স্থির রাখতে সহায়ক।',
    summaryEn:
        'Unrushed recitation encourages steady, deeper exhalation, naturally promoting calm heart-rate rhythm.',
    sourceNote: 'সহায়ক আয়াত: সূরা আল-মুযযাম্মিল ৭৩:৪ (তারতীলের সাথে তিলাওয়াত)',
  ),
  SalahScienceItem(
    id: 'sci_social_cohesion',
    titleBn: 'জামাআত, সাম্য ও সামাজিক বন্ধন',
    titleEn: 'Congregation, Equality & Social Connection',
    aspectBn: 'সমাজবিজ্ঞান ও মানসিক সহায়তা',
    summaryBn:
        'একই কাতারে ধনী-গরিব নির্বিশেষে কাঁধে কাঁধ মিলিয়ে দাঁড়ানো একাকীত্ব কমায়, সামাজিক সম্প্রীতি বাড়ায় এবং পরস্পরের খোঁজখবর নেওয়ার সুস্থ পরিবেশ তৈরি করে।',
    summaryEn:
        'Standing shoulder-to-shoulder regardless of status fosters belonging, humility, and mutual community care.',
    sourceNote: 'প্রেরণামূলক হাদিস: সহীহ আল-বুখারী ৬৪৫ (জামাআতে সালাত)',
  ),
  SalahScienceItem(
    id: 'sci_gratitude_perspective',
    titleBn: 'কৃতজ্ঞতা ও ইতিবাচক দৃষ্টিভঙ্গি',
    titleEn: 'Gratitude & Emotional Resilience',
    aspectBn: 'আধ্যাত্মিক ও মনোবৈজ্ঞানিক দিক',
    summaryBn:
        'প্রতিদিন বহুবার “আলহামদুলিল্লাহ” (সকল প্রশংসা আল্লাহর) বলা এবং নিজের দুর্বলতা স্বীকার করে দোয়া করা নেতিবাচক চিন্তা কমিয়ে কৃতজ্ঞতা ও ধৈর্য বাড়াতে সহায়তা করে।',
    summaryEn:
        'Repeating praise, gratitude, and humble supplication encourages resilience, patience, and perspective during hardship.',
    sourceNote: 'সহায়ক আয়াত: সূরা আল-বাকারা ২:৪৫ (ধৈর্য ও সালাতের মাধ্যমে সাহায্য প্রার্থনা)',
  ),
];

/// Searches the Salah Masala Library across Bengali, English, category, and evidence text.
List<SalahMasalaItem> searchSalahMasala(String query, {String? categoryBn}) {
  final q = query.trim().toLowerCase();
  return kSalahMasalaLibrary.where((item) {
    if (categoryBn != null && categoryBn.isNotEmpty && item.categoryBn != categoryBn) {
      return false;
    }
    if (q.isEmpty) return true;
    return item.questionBn.toLowerCase().contains(q) ||
        item.questionEn.toLowerCase().contains(q) ||
        item.shortAnswerBn.toLowerCase().contains(q) ||
        item.detailedBn.toLowerCase().contains(q) ||
        item.categoryBn.toLowerCase().contains(q) ||
        item.evidenceRef.toLowerCase().contains(q) ||
        item.madhhabBalanceBn.toLowerCase().contains(q);
  }).toList();
}

/// Unique Bengali categories in the Salah Masala Library.
List<String> get salahMasalaCategories {
  final seen = <String>{};
  final result = <String>[];
  for (final item in kSalahMasalaLibrary) {
    if (seen.add(item.categoryBn)) result.add(item.categoryBn);
  }
  return result;
}
