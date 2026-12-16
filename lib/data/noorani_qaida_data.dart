import '../services/locale_service.dart';

class QaidaLetter {
  final int index;
  final String arabic;
  final String nameBn;
  final String nameEn;
  final String makhrajZone; // 'jawf' | 'halq' | 'lisan' | 'shafatan' | 'khayshum'
  final String makhrajBn;
  final String makhrajEn;
  final String howToReadBn;
  final String howToReadEn;
  final bool isHeavy;
  final String examples; // Fatha / Kasra / Damma examples
  final String cautionBn;
  final String cautionEn;

  const QaidaLetter({
    required this.index,
    required this.arabic,
    required this.nameBn,
    required this.nameEn,
    required this.makhrajZone,
    required this.makhrajBn,
    required this.makhrajEn,
    required this.howToReadBn,
    required this.howToReadEn,
    this.isHeavy = false,
    required this.examples,
    required this.cautionBn,
    required this.cautionEn,
  });

  String get displayName => QalbeLocaleService.isBengali ? nameBn : nameEn;
  String get displayMakhraj => QalbeLocaleService.isBengali ? makhrajBn : makhrajEn;
  String get displayHowToRead => QalbeLocaleService.isBengali ? howToReadBn : howToReadEn;
  String get displayCaution => QalbeLocaleService.isBengali ? cautionBn : cautionEn;
}

class MakhrajPoint {
  final int number;
  final String zoneKey; // 'jawf' | 'halq' | 'lisan' | 'shafatan' | 'khayshum'
  final String zoneBn;
  final String zoneEn;
  final String letters;
  final String titleBn;
  final String titleEn;
  final String descBn;
  final String descEn;
  final String exampleWord;

  const MakhrajPoint({
    required this.number,
    required this.zoneKey,
    required this.zoneBn,
    required this.zoneEn,
    required this.letters,
    required this.titleBn,
    required this.titleEn,
    required this.descBn,
    required this.descEn,
    required this.exampleWord,
  });

  String get displayZone => QalbeLocaleService.isBengali ? zoneBn : zoneEn;
  String get displayTitle => QalbeLocaleService.isBengali ? titleBn : titleEn;
  String get displayDesc => QalbeLocaleService.isBengali ? descBn : descEn;
}

class QaidaLessonCard {
  final String badgeBn;
  final String badgeEn;
  final String titleBn;
  final String titleEn;
  final String arabicSample;
  final String descBn;
  final String descEn;
  final String practiceRow;

  const QaidaLessonCard({
    required this.badgeBn,
    required this.badgeEn,
    required this.titleBn,
    required this.titleEn,
    required this.arabicSample,
    required this.descBn,
    required this.descEn,
    required this.practiceRow,
  });

  String get displayBadge => QalbeLocaleService.isBengali ? badgeBn : badgeEn;
  String get displayTitle => QalbeLocaleService.isBengali ? titleBn : titleEn;
  String get displayDesc => QalbeLocaleService.isBengali ? descBn : descEn;
}

/// Complete 29 Arabic Letters (RTL Reading Order) with Detailed Articulation & Harakat Examples
const List<QaidaLetter> kQaidaLetters = [
  QaidaLetter(
    index: 1, arabic: 'ا', nameBn: 'আলিফ', nameEn: 'Alif', makhrajZone: 'jawf',
    makhrajBn: 'জাওফ (মুখের ভেতরের ফাঁকা জায়গা)', makhrajEn: 'Al-Jawf (Empty oral cavity)',
    howToReadBn: 'আলিফ খালি থাকলে টেনে (মাদ্দ হিসেবে) পড়া হয়। মুখ স্বাভাবিকভাবে খুলে বাতাস বের করে "আ-" উচ্চারণ করুন।',
    howToReadEn: 'Open the mouth naturally to lengthen the preceding Fatha vowel without constricting the throat.',
    examples: 'بَا · تَا · قَا · مَا',
    cautionBn: 'হামযাহ (ء) ও আলিফ (ا)-এর পার্থক্য বুঝুন: হরকতযুক্ত আলিফ মূলত হামযাহ।',
    cautionEn: 'Distinguish Madd Alif (lengthening) from Hamzah (glottal stop).',
  ),
  QaidaLetter(
    index: 2, arabic: 'ب', nameBn: 'বা', nameEn: 'Ba', makhrajZone: 'shafatan',
    makhrajBn: 'শাফাতান (দুই ঠোঁটের ভেজা অংশ)', makhrajEn: 'Ash-Shafatan (Inner wet lips)',
    howToReadBn: 'দুই ঠোঁটের ভেতরের নরম অংশ একসাথে মিলিয়ে স্পষ্টভাবে "বা" উচ্চারণ করুন। সাকিন অবস্থায় কলকলা (ধাক্কা) হবে।',
    howToReadEn: 'Close both inner wet lips firmly then release cleanly. Apply Qalqalah echo when silent (بْ).',
    examples: 'بَ (বা) · بِ (বি) · بُ (বু) · أَبْ',
    cautionBn: 'সাকিন হলে (أَبْ) আওয়াজ আটকে না রেখে হালকা ধাক্কা (কলকলা) দিয়ে ছাড়ুন।',
    cautionEn: 'Never swallow silent Ba — release with a clear Qalqalah bounce.',
  ),
  QaidaLetter(
    index: 3, arabic: 'ت', nameBn: 'তা', nameEn: 'Ta', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ও ওপরের সামনের দুই দাঁতের গোড়া', makhrajEn: 'Tip of tongue + upper front gumline',
    howToReadBn: 'জিহ্বার আগা ওপরের সামনের দুই দাঁতের গোড়ায় লাগিয়ে নরম ও পাতলা করে "তা" উচ্চারণ করুন।',
    howToReadEn: 'Touch the tongue tip gently to the roots of the upper incisors with a light, thin sound.',
    examples: 'تَ (তা) · تِ (তি) · تُ (তু) · بَيْتْ',
    cautionBn: 'ت (পাতলা) এবং ط (মোটা ত্বোয়া) গুলিয়ে ফেলবেন না — অর্থ বদলে যায়!',
    cautionEn: 'Keep Ta light and thin; never confuse it with heavy Ta (ط).',
  ),
  QaidaLetter(
    index: 4, arabic: 'ث', nameBn: 'ছা', nameEn: 'Tha', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ও ওপরের দুই দাঁতের প্রান্ত', makhrajEn: 'Tip of tongue + edge of upper incisors',
    howToReadBn: 'জিহ্বার আগা সামনের ওপরের দুই দাঁতের নিচের কিনারায় হালকাভাবে ছুঁয়ে নরম শিস ছাড়া "ছা" (ইংরেজি "th" in think) পড়ুন।',
    howToReadEn: 'Place the tongue tip gently at the biting edge of the upper front teeth (like "th" in "think"), no whistle.',
    examples: 'ثَ (ছা) · ثِ (ছি) · ثُ (ছু) · كَثِيرٌ',
    cautionBn: 'সীন (س)-এর মতো শিস দেবেন না — শিস দিলে উচ্চারণ ভুল হয়ে যায়।',
    cautionEn: 'Never pronounce Tha with a hissing "s" sound like Seen (س).',
  ),
  QaidaLetter(
    index: 5, arabic: 'ج', nameBn: 'জীম', nameEn: 'Jeem', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার মাঝখান ও ওপরের তালু', makhrajEn: 'Middle of tongue + hard palate',
    howToReadBn: 'জিহ্বার মাঝখান ওপরের তালুতে শক্তভাবে লাগিয়ে স্পষ্ট "জীম" উচ্চারণ করুন। সাকিন অবস্থায় কলকলা হবে।',
    howToReadEn: 'Press the middle of the tongue firmly against the roof of the mouth (like "j" in "jam"). Qalqalah when silent.',
    examples: 'جَ (জা) · جِ (জি) · جُ (জু) · أَجْرٌ',
    cautionBn: 'আওয়াজ ঢিলেঢালা বা "ঝা"-এর মতো করবেন না; তালুতে দৃঢ়ভাবে লাগান।',
    cautionEn: 'Avoid a soft French "zh" sound; seal the middle tongue firmly first.',
  ),
  QaidaLetter(
    index: 6, arabic: 'ح', nameBn: 'হা (বড় হা)', nameEn: 'Ha (Middle Throat)', makhrajZone: 'halq',
    makhrajBn: 'গলার মাঝখান (ওয়াসাতুল হালক)', makhrajEn: 'Middle of the throat (Pharynx)',
    howToReadBn: 'গলার মাঝখান সামান্য চেপে পরিষ্কার, মসৃণ ও বাতাসযুক্ত "হা" উচ্চারণ করুন (ঠান্ডা বাতাসে হাতে ফুঁ দেওয়ার মতো নয়, বরং গলা থেকে তীক্ষ্ণ মিষ্টি শ্বাস)।',
    howToReadEn: 'Constrict the middle throat cleanly to produce a sharp, airy, smooth "H" with zero raspiness.',
    examples: 'حَ (হা) · حِ (হি) · حُ (হু) · رَحْمَةٌ',
    cautionBn: 'ح (গলার মাঝখান) আর ه (গলার শেষ/বুক থেকে)-এর পার্থক্য খুব জরুরি।',
    cautionEn: 'Do not confuse sharp pharyngeal ح with soft deep-throat ه.',
  ),
  QaidaLetter(
    index: 7, arabic: 'خ', nameBn: 'খা (মোটা)', nameEn: 'Kha (Heavy)', makhrajZone: 'halq',
    makhrajBn: 'গলার ওপরের অংশ (আদনাল হালক)', makhrajEn: 'Uppermost throat near uvula',
    howToReadBn: 'গলার শুরুর অংশ (মুখের কাছাকাছি) থেকে হালকা ঘর্ষণসহ মোটা করে "খা" উচ্চারণ করুন।',
    howToReadEn: 'Articulate from the top of the throat with gentle friction and elevated back tongue for fullness.',
    isHeavy: true,
    examples: 'خَ (খোয়া) · خِ (খি) · خُ (খু) · خَيْرٌ',
    cautionBn: 'এটি ৭টি মোটা হরফের একটি — পাতলা করে পড়বেন না।',
    cautionEn: 'One of the 7 permanently heavy letters — keep the back of the tongue raised.',
  ),
  QaidaLetter(
    index: 8, arabic: 'د', nameBn: 'দাল', nameEn: 'Dal', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ও ওপরের সামনের দুই দাঁতের গোড়া', makhrajEn: 'Tip of tongue + roots of upper incisors',
    howToReadBn: 'জিহ্বার আগা ওপরের সামনের দুই দাঁতের গোড়ায় লাগিয়ে স্পষ্ট "দাল" উচ্চারণ করুন। সাকিন হলে কলকলা (ধাক্কা) হবে।',
    howToReadEn: 'Press tongue tip to the gumline behind the upper front teeth. Apply crisp Qalqalah bounce when silent (دْ).',
    examples: 'دَ (দা) · دِ (দি) · دُ (দু) · أَحَدْ',
    cautionBn: 'বাংলা "ড"-এর মতো উল্টে পড়বেন না; স্পষ্ট আরবি "দ" পড়ুন।',
    cautionEn: 'Keep it dental and crisp, never retroflex.',
  ),
  QaidaLetter(
    index: 9, arabic: 'ذ', nameBn: 'যাল', nameEn: 'Dhal', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ও ওপরের দুই দাঁতের প্রান্ত', makhrajEn: 'Tip of tongue + edge of upper incisors',
    howToReadBn: 'জিহ্বার আগা ওপরের দুই দাঁতের নিচের কিনারায় নরমভাবে ছুঁয়ে শিস ছাড়া "যাল" (ইংরেজি "th" in "this") পড়ুন।',
    howToReadEn: 'Place tongue tip softly against the edge of the upper front teeth (like "th" in "that"), voiced and gentle.',
    examples: 'ذَ (যা) · ذِ (যি) · ذُ (যু) · ذِكْرٌ',
    cautionBn: 'ز (শিসযুক্ত ঝা) বা ظ (মোটা যোয়া)-এর সাথে গুলিয়ে ফেলবেন না।',
    cautionEn: 'Never buzz like Zay (ز) and never make it heavy like Dha (ظ).',
  ),
  QaidaLetter(
    index: 10, arabic: 'ر', nameBn: 'রা', nameEn: 'Ra', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগার পিঠ ও ওপরের তালুর সামনের অংশ', makhrajEn: 'Upper edge of tongue tip + front gum ridge',
    howToReadBn: 'জিহ্বার আগা ওপরের মাড়িতে হালকা ছুঁয়ে একবার মৃদু কম্পনসহ "রা" পড়ুন। যবর/পেশে মোটা এবং যেরে পাতলা হয়।',
    howToReadEn: 'Tap the upper gum ridge lightly once. Pronounce heavy with Fatha/Damma (رَ رُ) and light with Kasra (رِ).',
    examples: 'رَ (মোটা) · رِ (পাতলা) · رُ (মোটা) · رَبِّ',
    cautionBn: 'জিহ্বা বারবার কাঁপাবেন না (তাকরীর বর্জন করুন) — মাত্র একবার আলতো ছোঁয়া দিন।',
    cautionEn: 'Avoid excessive rolling/trilling — one smooth tap is ideal.',
  ),
  QaidaLetter(
    index: 11, arabic: 'ز', nameBn: 'যা (শিসযুক্ত)', nameEn: 'Zay', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ও নিচের দুই দাঁতের ভেতরের দিক', makhrajEn: 'Tip of tongue + inner lower incisors',
    howToReadBn: 'জিহ্বার আগা নিচের সামনের দাঁতের কাছে রেখে স্পষ্ট গুঞ্জন ও তীক্ষ্ণ শিসসহ "যা" (ইংরেজি "z" in "zoo") পড়ুন।',
    howToReadEn: 'Bring teeth close together and voice a crisp buzzing "z" (like "zoo") from behind the lower front teeth.',
    examples: 'زَ (যা) · زِ (যি) · زُ (যু) · زَكَاةٌ',
    cautionBn: 'ذ-এর মতো নরম করবেন না — ز-এ স্পষ্ট শিস (সাফীর) থাকতে হবে।',
    cautionEn: 'Maintain a clear whistle/buzz (Safeer) to distinguish from ذ.',
  ),
  QaidaLetter(
    index: 12, arabic: 'س', nameBn: 'সীন', nameEn: 'Seen', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ও নিচের দুই দাঁতের ভেতরের দিক', makhrajEn: 'Tip of tongue + inner lower incisors',
    howToReadBn: 'জিহ্বার আগা নিচের সামনের দাঁতের কাছে রেখে পাতলা ও পরিষ্কার শিসসহ "সীন" পড়ুন।',
    howToReadEn: 'Produce a crisp, light, whistling "s" with the tongue flat and relaxed.',
    examples: 'سَ (সা) · سِ (সি) · سُ (সু) · سَلَامٌ',
    cautionBn: 'সীন (س) পাতলা আর সোয়াদ (ص) মোটা — দুটোর পার্থক্য বজায় রাখুন।',
    cautionEn: 'Keep Seen thin; never elevate the back tongue like Sad (ص).',
  ),
  QaidaLetter(
    index: 13, arabic: 'ش', nameBn: 'শীন', nameEn: 'Sheen', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার মাঝখান ও ওপরের তালু', makhrajEn: 'Middle of tongue + roof of mouth',
    howToReadBn: 'জিহ্বার মাঝখান ওপরের তালুর কাছাকাছি নিয়ে বাতাস ছড়িয়ে (তাফাশ্শী) নরম "শীন" উচ্চারণ করুন।',
    howToReadEn: 'Spread gentle air across the middle palate (Tafashshi), like "sh" in "shine".',
    examples: 'شَ (শা) · شِ (শি) · شُ (শু) · شُكْرٌ',
    cautionBn: 'ঠোঁট অযথা গোল করবেন না — শুধু জিহ্বার মাঝখান দিয়ে বাতাস ছড়ান।',
    cautionEn: 'Do not protrude the lips unless followed by Damma.',
  ),
  QaidaLetter(
    index: 14, arabic: 'ص', nameBn: 'সোয়াদ (মোটা)', nameEn: 'Sad (Heavy)', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা নিচের দাঁতের কাছে + জিহ্বার গোড়া উঁচু', makhrajEn: 'Lower incisors + elevated back tongue',
    howToReadBn: 'জিহ্বার গোড়া ওপরের তালুর দিকে উঁচু করে মুখ ভরে মোটা শিসসহ "সোয়াদ" উচ্চারণ করুন।',
    howToReadEn: 'Pronounce a deep, full-mouthed heavy "S" by raising the back of the tongue toward the soft palate.',
    isHeavy: true,
    examples: 'صَ (সওয়া) · صِ (সি) · صُ (সু) · صَلَاةٌ',
    cautionBn: 'মুখ গোল না করে ভেতর থেকে জিহ্বার গোড়া উঁচু করে মোটা করুন।',
    cautionEn: 'Create heaviness from the back of the tongue, not by rounding lips.',
  ),
  QaidaLetter(
    index: 15, arabic: 'ض', nameBn: 'দোয়াদ (মোটা)', nameEn: 'Dad (Heavy)', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার পাশ ও ওপরের মাড়ির দাঁত', makhrajEn: 'Side edge of tongue + upper molars',
    howToReadBn: 'জিহ্বার ডান বা বাম পাশ (অথবা উভয় পাশ) ওপরের মাড়ির দাঁতের গোড়ায় চেপে ধরে গভীর ও মোটা "দোয়াদ" উচ্চারণ করুন।',
    howToReadEn: 'Press the lateral edge of the tongue against the upper molars with a slight sustained push (Istitalah).',
    isHeavy: true,
    examples: 'ضَ (দোয়া) · ضِ (দি) · ضُ (দু) · وَلَا الضَّالِّينَ',
    cautionBn: 'দাল (د) বা যোয়া (ظ)-এর মতো পড়বেন না — এটি আরবির অনন্য হরফ।',
    cautionEn: 'Unique Arabic letter — never turn it into plain "d" or "z".',
  ),
  QaidaLetter(
    index: 16, arabic: 'ط', nameBn: 'ত্বোয়া (মোটা)', nameEn: 'Ta (Heavy)', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ওপরের দাঁতের গোড়া + জিহ্বার গোড়া উঁচু', makhrajEn: 'Upper gumline + elevated back tongue',
    howToReadBn: 'জিহ্বার আগা ওপরের দুই দাঁতের গোড়ায় দৃঢ়ভাবে লাগিয়ে এবং গোড়া উঁচু করে সবচেয়ে শক্তিশালী মোটা "ত্বোয়া" পড়ুন। সাকিনে কলকলা হবে।',
    howToReadEn: 'Press tongue tip to the upper gumline while elevating the back tongue for the strongest heavy "T". Qalqalah when silent.',
    isHeavy: true,
    examples: 'طَ (ত্বোয়া) · طِ (ত্বি) · طُ (ত্বু) · صِرَاطَ',
    cautionBn: 'পাতলা ত (ت) হয়ে গেলে অর্থ বদলে যায় (যেমন طين বনাম تين)।',
    cautionEn: 'Never lighten into ت — the meaning changes completely.',
  ),
  QaidaLetter(
    index: 17, arabic: 'ظ', nameBn: 'যোয়া (মোটা)', nameEn: 'Dha (Heavy)', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ওপরের দাঁতের প্রান্ত + জিহ্বার গোড়া উঁচু', makhrajEn: 'Edge of upper incisors + raised back tongue',
    howToReadBn: 'জিহ্বার আগা ওপরের সামনের দুই দাঁতের কিনারায় রেখে জিহ্বার গোড়া উঁচু করে মোটা "যোয়া" উচ্চারণ করুন।',
    howToReadEn: 'Same front contact as ذ (tongue tip on upper teeth edge) but with the back tongue raised for heaviness.',
    isHeavy: true,
    examples: 'ظَ (যোয়া) · ظِ (যি) · ظُ (যু) · عَظِيمٌ',
    cautionBn: 'শিস দেবেন না (ز-এর মতো নয়) এবং পাতলা করবেন না (ذ-এর মতো নয়)।',
    cautionEn: 'No buzzing whistle like ز and never thin like ذ.',
  ),
  QaidaLetter(
    index: 18, arabic: 'ع', nameBn: 'আইন', nameEn: 'Ayn', makhrajZone: 'halq',
    makhrajBn: 'গলার মাঝখান (ওয়াসাতুল হালক)', makhrajEn: 'Middle of the throat (Pharynx)',
    howToReadBn: 'গলার মাঝখান সামান্য চেপে গভীর ও গম্ভীর স্বরে "আইন" উচ্চারণ করুন।',
    howToReadEn: 'Compress the middle throat smoothly for a deep resonant voiced sound (never a plain vowel "a").',
    examples: 'عَ (আ‘) · عِ (ই‘) · عُ (উ‘) · الْعَالَمِينَ',
    cautionBn: 'হামযাহ (أ)-এর মতো সাধারণ "আ" বলবেন না — গলার মাঝখান থেকে চাপ দিন।',
    cautionEn: 'Clearly distinguish pharyngeal ع from glottal أ (e.g. أَلِيم vs عَلِيم).',
  ),
  QaidaLetter(
    index: 19, arabic: 'غ', nameBn: 'গাইন (মোটা)', nameEn: 'Ghayn (Heavy)', makhrajZone: 'halq',
    makhrajBn: 'গলার ওপরের অংশ (আদনাল হালক)', makhrajEn: 'Uppermost throat near uvula',
    howToReadBn: 'গলার ওপরের অংশে হালকা গড়গড়া ধ্বনি তুলে মোটা করে "গাইন" উচ্চারণ করুন।',
    howToReadEn: 'Produce a smooth, voiced, heavy gargling sound from the upper throat.',
    isHeavy: true,
    examples: 'غَ (গোয়া) · غِ (গি) · غُ (গু) · غَفُورٌ',
    cautionBn: 'এটি সাধারণ বাংলা "গ" নয় — গলার ওপরের দিক থেকে মোটা করে বলুন।',
    cautionEn: 'Never pronounce like a hard English "g" in "go".',
  ),
  QaidaLetter(
    index: 20, arabic: 'ف', nameBn: 'ফা', nameEn: 'Fa', makhrajZone: 'shafatan',
    makhrajBn: 'ওপরের সামনের দুই দাঁতের প্রান্ত ও নিচের ঠোঁটের পেট', makhrajEn: 'Upper front teeth edge + inner lower lip',
    howToReadBn: 'ওপরের সামনের দুই দাঁতের কিনারা নিচের ঠোঁটের ভেতরের নরম অংশে লাগিয়ে বাতাস বের করে "ফা" পড়ুন।',
    howToReadEn: 'Rest the edge of the upper incisors lightly on the inner lower lip and exhale cleanly ("f").',
    examples: 'فَ (ফা) · فِ (ফি) · فُ (ফু) · الْفَلَقِ',
    cautionBn: 'দুই ঠোঁট মিলিয়ে বাংলা "ফ"-এর মতো পড়বেন না — দাঁত নিচের ঠোঁটে লাগান।',
    cautionEn: 'Use upper teeth on lower lip — not both lips pressed together.',
  ),
  QaidaLetter(
    index: 21, arabic: 'ق', nameBn: 'ক্বফ (মোটা)', nameEn: 'Qaf (Heavy)', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার একদম গোড়া ও ওপরের নরম তালু', makhrajEn: 'Deepest back of tongue + soft palate',
    howToReadBn: 'জিহ্বার সবচেয়ে পেছনের গোড়া ওপরের নরম তালুতে (আলজিহ্বার কাছে) লাগিয়ে গভীর ও মোটা "ক্বফ" পড়ুন। সাকিনে কলকলা হবে।',
    howToReadEn: 'Strike the very back of the tongue against the uvular soft palate for a deep heavy "Q". Crisp Qalqalah when silent.',
    isHeavy: true,
    examples: 'قَ (ক্বোয়া) · قِ (ক্বি) · قُ (ক্বু) · الْحَقّ',
    cautionBn: 'ক্বফ (ق) ও কাফ (ك) গুলিয়ে ফেললে কুরআনের অর্থ বদলে যায় (যেমন قلب বনাম كلب)।',
    cautionEn: 'Never lighten Qaf into Kaf (ك) — deep throat-back articulation is essential.',
  ),
  QaidaLetter(
    index: 22, arabic: 'ك', nameBn: 'কাফ', nameEn: 'Kaf', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার গোড়ার একটু সামনে ও শক্ত-নরম তালুর সংযোগস্থল', makhrajEn: 'Back of tongue (forward of Qaf) + palate',
    howToReadBn: 'ক্বফ-এর মাকাম থেকে সামান্য সামনে জিহ্বা লাগিয়ে পাতলা ও হালকা বাতাসসহ "কাফ" উচ্চারণ করুন।',
    howToReadEn: 'Articulate slightly forward from Qaf with a light, clean "k" and gentle breath release (Hams).',
    examples: 'كَ (কা) · كِ (কি) · كُ (কু) · مَالِكِ',
    cautionBn: 'মোটা করবেন না — কাফ সবসময় পাতলা ও পরিষ্কার হবে।',
    cautionEn: 'Keep Kaf crisp and light, never heavy like Qaf.',
  ),
  QaidaLetter(
    index: 23, arabic: 'ل', nameBn: 'লাম', nameEn: 'Lam', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার সামনের কিনারা ও ওপরের মাড়ি', makhrajEn: 'Front edge of tongue + upper gum ridge',
    howToReadBn: 'জিহ্বার সামনের কিনারা ওপরের দাঁতের মাড়িতে লাগিয়ে মসৃণ "লাম" পড়ুন। শুধু "আল্লাহ" শব্দের আগে যবর/পেশ থাকলে মোটা হয়।',
    howToReadEn: 'Touch the front tongue edge smoothly to the upper gum ridge. Always light except in "Allah" preceded by Fatha/Damma.',
    examples: 'لَ (লা) · لِ (লি) · لُ (লু) · اللَّهُ',
    cautionBn: 'সাধারণ শব্দে লাম কখনো মোটা করবেন না।',
    cautionEn: 'Keep Lam light in all ordinary words.',
  ),
  QaidaLetter(
    index: 24, arabic: 'م', nameBn: 'মীম', nameEn: 'Meem', makhrajZone: 'shafatan',
    makhrajBn: 'দুই ঠোঁটের শুকনো অংশ + নাকের বাঁশি (গুন্নাহ)', makhrajEn: 'Outer dry lips + nasal resonance',
    howToReadBn: 'দুই ঠোঁটের বাইরের অংশ হালকাভাবে মিলিয়ে নাকের বাঁশিতে সামান্য সুর তুলে "মীম" পড়ুন। তাশদীদ (مّ) হলে ২ হরকত গুন্নাহ করুন।',
    howToReadEn: 'Close both outer lips softly with natural nasal resonance. Hold Ghunnah for 2 counts on مّ.',
    examples: 'مَ (মা) · مِ (মি) · مُ (মু) · ثُمَّ',
    cautionBn: 'মীম তাশদীদে (مّ) গুন্নাহ ছাড়া দ্রুত চলে যাবেন না।',
    cautionEn: 'Always hold 2-count nasal Ghunnah on Mushaddad Meem (مّ).',
  ),
  QaidaLetter(
    index: 25, arabic: 'ن', nameBn: 'নূন', nameEn: 'Noon', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার আগা ও ওপরের মাড়ি + নাকের বাঁশি (গুন্নাহ)', makhrajEn: 'Tip of tongue + upper gums + nasal cavity',
    howToReadBn: 'জিহ্বার আগা ওপরের সামনের দাঁতের মাড়িতে লাগিয়ে নাকের বাঁশির মৃদু গুঞ্জনসহ "নূন" পড়ুন। নূন তাশদীদে (نّ) ২ হরকত গুন্নাহ ওয়াজিব।',
    howToReadEn: 'Touch tongue tip to the upper gum ridge with clear nasal flow. Hold 2-count Ghunnah on نّ.',
    examples: 'نَ (না) · نِ (নি) · نُ (নু) · إِنَّ',
    cautionBn: 'নূন সাকিন (نْ)-এর পরে কোন হরফ আসছে তা দেখে ইযহার/ইদগাম/ইখফা করুন।',
    cautionEn: 'Apply Noon Sakin rules (Izhar, Idgham, Iqlab, Ikhfa) carefully.',
  ),
  QaidaLetter(
    index: 26, arabic: 'و', nameBn: 'ওয়াও', nameEn: 'Waw', makhrajZone: 'shafatan',
    makhrajBn: 'দুই ঠোঁট গোল করে (শাফাতান)', makhrajEn: 'Rounding both lips (without full closure)',
    howToReadBn: 'দুই ঠোঁট সুন্দরভাবে গোল করে সামনের দিকে বাড়িয়ে "ওয়াও" (ইংরেজি "w" in "water") উচ্চারণ করুন।',
    howToReadEn: 'Round both lips cleanly forward like "w" in "water" — never touch teeth to lower lip.',
    examples: 'وَ (ওয়া) · وِ (উই) · وُ (উ) · يَوْمِ',
    cautionBn: 'বাংলা "ভ" বা ইংরেজি "v"-এর মতো পড়বেন না — দুই ঠোঁট গোল করুন।',
    cautionEn: 'Never pronounce Waw as "v" — use rounded lips only.',
  ),
  QaidaLetter(
    index: 27, arabic: 'ه', nameBn: 'হা (ছোট হা)', nameEn: 'Ha (Deep Throat)', makhrajZone: 'halq',
    makhrajBn: 'গলার একদম শেষ প্রান্ত / বুকের দিক (আকসাল হালক)', makhrajEn: 'Deepest bottom of throat (Glottis)',
    howToReadBn: 'গলার নিচ থেকে স্বাভাবিকভাবে গভীর বাতাস ছেড়ে কোমল "হা" (ইংরেজি "h" in "home") উচ্চারণ করুন।',
    howToReadEn: 'Release a soft, effortless, deep-throat breath like "h" in "heart".',
    examples: 'هَ (হা) · هِ (হি) · هُ (হু) · هُدًى',
    cautionBn: 'ح (গলার মাঝখান)-এর মতো চেপে পড়বেন না; আবার শব্দের শেষে হারিয়েও ফেলবেন না।',
    cautionEn: 'Keep it audible at the end of words (e.g. اللَّهْ) without turning into ح.',
  ),
  QaidaLetter(
    index: 28, arabic: 'ء', nameBn: 'হামযাহ', nameEn: 'Hamzah', makhrajZone: 'halq',
    makhrajBn: 'গলার একদম নিচের প্রান্ত (আকসাল হালক)', makhrajEn: 'Deepest throat (Glottal stop)',
    howToReadBn: 'গলার নিচে বাতাস মুহূর্তের জন্য থামিয়ে স্পষ্ট ও তীক্ষ্ণভাবে "আ/ই/উ" উচ্চারণ করুন।',
    howToReadEn: 'Make a clean, crisp glottal catch at the vocal cords before releasing the vowel.',
    examples: 'أَ (আ) · إِ (ই) · أُ (উ) · يَأْمُرُ',
    cautionBn: 'ع (আইন)-এর সাথে গুলিয়ে ফেলবেন না এবং সাকিন হামযাহ স্পষ্ট পড়ুন।',
    cautionEn: 'Keep Hamzah crisp and distinct from pharyngeal Ayn (ع).',
  ),
  QaidaLetter(
    index: 29, arabic: 'ي', nameBn: 'ইয়া', nameEn: 'Ya', makhrajZone: 'lisan',
    makhrajBn: 'জিহ্বার মাঝখান ও ওপরের তালু', makhrajEn: 'Middle of tongue + middle palate',
    howToReadBn: 'জিহ্বার মাঝখান ওপরের তালুর দিকে তুলে মসৃণ "ইয়া" (ইংরেজি "y" in "yes") পড়ুন। মাদ্দ অবস্থায় যের টেনে পড়া হয়।',
    howToReadEn: 'Raise the middle tongue smoothly toward the hard palate like "y" in "yes". Lengthens Kasra when Madd.',
    examples: 'يَ (ইয়া) · يِ (ইয়ি) · يُ (ইয়ু) · إِيَّاكَ',
    cautionBn: 'তাশদীদযুক্ত ইয়া (يّ)-এ জিহ্বা একটু চাপ দিয়ে স্পষ্ট করে পড়ুন।',
    cautionEn: 'Emphasize Mushaddad Ya (إِيَّاكَ) cleanly without adding a "j" sound.',
  ),
];

/// Complete 17 Makharij grouped across the 5 Master Articulation Zones
const List<MakhrajPoint> kSeventeenMakharij = [
  MakhrajPoint(number: 1, zoneKey: 'jawf', zoneBn: '১. জাওফ (মুখের শূন্যস্থান)', zoneEn: '1. Al-Jawf (Oral Cavity)', letters: 'ا و ي (মাদ্দ)', titleBn: 'মুখ ও গলার ভেতরের ফাঁকা জায়গা', titleEn: 'Empty Space of Throat & Mouth', descBn: 'তিনটি মাদ্দের হরফ (খালি আলিফ, পেশের পর ওয়াও সাকিন, যেরের পর ইয়া সাকিন) এখান থেকে টেনে পড়া হয়।', descEn: 'All three lengthening (Madd) vowels flow freely through the open vocal tract.', exampleWord: 'نُوحِيهَا'),
  MakhrajPoint(number: 2, zoneKey: 'halq', zoneBn: '২. হালক (গলা)', zoneEn: '2. Al-Halq (Throat)', letters: 'ء ه', titleBn: 'গলার নিচের অংশ (আকসাল হালক)', titleEn: 'Deepest Part of Throat', descBn: 'হামযাহ ও ছোট হা বুকের কাছাকাছি গলার নিচ থেকে স্পষ্টভাবে উচ্চারিত হয়।', descEn: 'Hamzah & deep Ha originate from the vocal cords at the base of the throat.', exampleWord: 'أَهْلٌ'),
  MakhrajPoint(number: 3, zoneKey: 'halq', zoneBn: '২. হালক (গলা)', zoneEn: '2. Al-Halq (Throat)', letters: 'ع ح', titleBn: 'গলার মাঝখান (ওয়াসাতুল হালক)', titleEn: 'Middle of Throat', descBn: 'আইন ও বড় হা গলার মাঝখান সামান্য চেপে পরিষ্কারভাবে উচ্চারিত হয়।', descEn: 'Ayn and sharp Ha emerge cleanly from the middle pharynx.', exampleWord: 'الْحَمْدُ · نَعْبُدُ'),
  MakhrajPoint(number: 4, zoneKey: 'halq', zoneBn: '২. হালক (গলা)', zoneEn: '2. Al-Halq (Throat)', letters: 'غ خ', titleBn: 'গলার ওপরের অংশ (আদনাল হালক)', titleEn: 'Top of Throat', descBn: 'গাইন ও খা মুখের কাছাকাছি গলার শুরুর অংশ থেকে মোটা করে উচ্চারিত হয়।', descEn: 'Ghayn and Kha articulate from the uppermost throat near the soft palate.', exampleWord: 'غَيْرِ · خَلَقَ'),
  MakhrajPoint(number: 5, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ق', titleBn: 'জিহ্বার একদম গোড়া ও নরম তালু', titleEn: 'Deepest Tongue + Soft Palate', descBn: 'জিহ্বার সবচেয়ে পেছনের অংশ ওপরের নরম তালুতে লাগিয়ে মোটা ক্বফ উচ্চারণ করা হয়।', descEn: 'Deepest back tongue strikes the uvular soft palate for heavy Qaf.', exampleWord: 'قُلْ · الْفَلَقِ'),
  MakhrajPoint(number: 6, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ك', titleBn: 'জিহ্বার গোড়ার একটু সামনে ও তালু', titleEn: 'Back Tongue + Hard/Soft Palate', descBn: 'ক্বফ-এর সামান্য সামনে জিহ্বা লাগিয়ে হালকা ও পাতলা কাফ উচ্চারিত হয়।', descEn: 'Slightly forward of Qaf for a clean, light Kaf.', exampleWord: 'إِيَّاكَ · كِتَابٌ'),
  MakhrajPoint(number: 7, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ج ش ي', titleBn: 'জিহ্বার মাঝখান ও ওপরের তালু', titleEn: 'Middle Tongue + Hard Palate', descBn: 'জিহ্বার মধ্যভাগ ওপরের তালুর সাথে মিলিয়ে জীম, শীন ও ইয়া উচ্চারণ করা হয়।', descEn: 'Middle of the tongue meets or approaches the hard palate for Jeem, Sheen & Ya.', exampleWord: 'جَنَّةٌ · شَمْسٌ'),
  MakhrajPoint(number: 8, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ض', titleBn: 'জিহ্বার পাশ ও ওপরের মাড়ির দাঁত', titleEn: 'Side Edge of Tongue + Upper Molars', descBn: 'জিহ্বার ডান, বাম বা উভয় পাশ ওপরের মাড়ির দাঁতের গোড়ায় লাগিয়ে মোটা দোয়াদ পড়া হয়।', descEn: 'Lateral edge(s) of the tongue press along the upper molars for heavy Dad.', exampleWord: 'الضَّالِّينَ'),
  MakhrajPoint(number: 9, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ل', titleBn: 'জিহ্বার সামনের কিনারা ও ওপরের মাড়ি', titleEn: 'Front Edge of Tongue + Upper Gums', descBn: 'জিহ্বার সামনের কিনারা ওপরের দাঁতের মাড়িতে ছুঁয়ে লাম উচ্চারিত হয়।', descEn: 'Front lateral edges contact the upper gum ridge smoothly for Lam.', exampleWord: 'لِلَّهِ'),
  MakhrajPoint(number: 10, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ن', titleBn: 'জিহ্বার আগা ও ওপরের মাড়ি', titleEn: 'Tip of Tongue + Upper Gumline', descBn: 'লামের একটু পেছনে জিহ্বার আগা লাগিয়ে নূন পড়া হয় (সাথে নাকের গুন্নাহ যুক্ত থাকে)।', descEn: 'Tongue tip touches the upper gumline just behind Lam with nasal accompaniment.', exampleWord: 'النَّاسِ'),
  MakhrajPoint(number: 11, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ر', titleBn: 'জিহ্বার আগার পিঠ ও ওপরের তালু', titleEn: 'Upper Tongue Tip + Gum Ridge', descBn: 'নূনের একটু ভেতরে জিহ্বার আগার পিঠ আলতোভাবে লাগিয়ে রা পড়া হয়।', descEn: 'Back edge of the tongue tip taps the gum ridge smoothly for Ra.', exampleWord: 'الرَّحْمَنِ'),
  MakhrajPoint(number: 12, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ط د ت', titleBn: 'জিহ্বার আগা ও ওপরের সামনের দুই দাঁতের গোড়া', titleEn: 'Tongue Tip + Roots of Upper Incisors', descBn: 'জিহ্বার আগা ওপরের সামনের দুই দাঁতের গোড়ায় লাগিয়ে ত্বোয়া (মোটা), দাল ও তা পড়া হয়।', descEn: 'Tip of tongue contacts the roots of the upper front incisors (heavy ط, light د ت).', exampleWord: 'صِرَاطَ · الدِّينِ'),
  MakhrajPoint(number: 13, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ص ز س', titleBn: 'জিহ্বার আগা ও নিচের সামনের দুই দাঁত', titleEn: 'Tongue Tip + Inner Lower Incisors', descBn: 'জিহ্বার আগা নিচের সামনের দাঁতের ভেতরে রেখে শিসযুক্ত সোয়াদ (মোটা), যা ও সীন পড়া হয়।', descEn: 'The 3 whistling letters (Safeer): heavy ص and light ز س.', exampleWord: 'الصَّلَاةُ · السَّلَامُ'),
  MakhrajPoint(number: 14, zoneKey: 'lisan', zoneBn: '৩. লিসান (জিহ্বা)', zoneEn: '3. Al-Lisan (Tongue)', letters: 'ظ ذ ث', titleBn: 'জিহ্বার আগা ও ওপরের সামনের দাঁতের প্রান্ত', titleEn: 'Tongue Tip + Edge of Upper Front Teeth', descBn: 'জিহ্বার আগা ওপরের সামনের দুই দাঁতের কিনারায় ছুঁয়ে যোয়া (মোটা), যাল ও ছা পড়া হয়।', descEn: 'Interdental letters: tip of tongue touches upper teeth biting edge (heavy ظ, soft ذ ث).', exampleWord: 'الْعَظِيمِ · كَوْثَرَ'),
  MakhrajPoint(number: 15, zoneKey: 'shafatan', zoneBn: '৪. শাফাতান (ঠোঁট)', zoneEn: '4. Ash-Shafatan (Lips)', letters: 'ف', titleBn: 'ওপরের দাঁতের প্রান্ত ও নিচের ঠোঁটের পেট', titleEn: 'Upper Front Teeth + Inner Lower Lip', descBn: 'ওপরের সামনের দুই দাঁতের কিনারা নিচের ঠোঁটের ভেতরে লাগিয়ে ফা পড়া হয়।', descEn: 'Upper incisor edges rest lightly against the inner wet part of the lower lip.', exampleWord: 'فِيهِ · الْفَجْرِ'),
  MakhrajPoint(number: 16, zoneKey: 'shafatan', zoneBn: '৪. শাফাতান (ঠোঁট)', zoneEn: '4. Ash-Shafatan (Lips)', letters: 'ب م و', titleBn: 'দুই ঠোঁট মিলিয়ে ও গোল করে', titleEn: 'Both Lips Together & Rounded', descBn: 'দুই ঠোঁট মিলিয়ে বা ও মীম এবং দুই ঠোঁট গোল করে ওয়াও উচ্চারিত হয়।', descEn: 'Both lips close cleanly for Ba & Meem, and round forward for Waw.', exampleWord: 'بِسْمِ · يَوْمِ'),
  MakhrajPoint(number: 17, zoneKey: 'khayshum', zoneBn: '৫. খাইশূম (নাকের বাঁশি)', zoneEn: '5. Al-Khayshum (Nasal Cavity)', letters: 'نّ مّ (গুন্নাহ)', titleBn: 'নাকের বাঁশি (গুন্নাহর স্থান)', titleEn: 'Nasal Passage (Ghunnah)', descBn: 'নূন তাশদীদ, মীম তাশদীদ, ইদগাম ও ইখফার সময় নাকের ভেতর দিয়ে যে মিষ্টি সুর বের হয় তা এখান থেকে হয়।', descEn: 'All 2-count nasal Ghunnah sounds resonate cleanly through the upper nasal cavity.', exampleWord: 'إِنَّ · عَمَّ'),
];

/// Tab 3: Harakat, Tanween, Sukoon & Tashdeed
const List<QaidaLessonCard> kHarakatLessons = [
  QaidaLessonCard(
    badgeBn: 'এক যবর (ফাতহাহ)', badgeEn: 'Fatha (Short A)',
    titleBn: 'যবর ( ـَ ) — আ-কারের মতো খোলা আওয়াজ', titleEn: 'Fatha ( ـَ ) — Short Open "a" Sound',
    arabicSample: 'بَ · تَ · ثَ · جَ · حَ · خَ · دَ · رَ',
    descBn: 'হরফের ওপরে বাঁকা টানকে যবর বলে। যবর তাড়াতাড়ি পড়তে হয় — টানা যাবে না। মোটা হরফে যবর সামান্য গভীর হয়।',
    descEn: 'A diagonal stroke above a letter. Pronounce briskly for 1 beat without stretching.',
    practiceRow: 'كَتَبَ (কাতাবা) · خَلَقَ (খলাক্বা) · نَصَرَ (নাসরা)',
  ),
  QaidaLessonCard(
    badgeBn: 'এক যের (কাসরাহ)', badgeEn: 'Kasra (Short I)',
    titleBn: 'যের ( ـِ ) — ই-কারের মতো নিচের আওয়াজ', titleEn: 'Kasra ( ـِ ) — Short "i" Sound',
    arabicSample: 'بِ · تِ · ثِ · جِ · حِ · خِ · دِ · رِ',
    descBn: 'হরফের নিচে বাঁকা টানকে যের বলে। নিচের চোয়াল হালকা নামিয়ে পরিষ্কার "ই" উচ্চারণ করুন (এ-কার করবেন না)।',
    descEn: 'A diagonal stroke beneath a letter. Lower the jaw slightly for a pure "i" sound, brisk and clear.',
    practiceRow: 'عَلِمَ (আলিমা) · رَحِمَ (রহিমা) · بِسْمِ (বিসমি)',
  ),
  QaidaLessonCard(
    badgeBn: 'এক পেশ (দাম্মাহ)', badgeEn: 'Damma (Short U)',
    titleBn: 'পেশ ( ـُ ) — উ-কারের মতো গোল আওয়াজ', titleEn: 'Damma ( ـُ ) — Short "u" Sound',
    arabicSample: 'بُ · تُ · ثُ · جُ · حُ · خُ · دُ · رُ',
    descBn: 'হরফের ওপরে ছোট্ট ওয়াও-এর মতো চিহ্নকে পেশ বলে। দুই ঠোঁট সুন্দর গোল করে দ্রুত "উ" পড়ুন (ও-কার করবেন না)।',
    descEn: 'A small Waw above a letter. Round both lips clearly for a crisp "u" sound (not "o").',
    practiceRow: 'كُتِبَ (কুতিবা) · رُسُلُ (রুসুলু) · قُلْ (ক্বুল)',
  ),
  QaidaLessonCard(
    badgeBn: 'তানভীন (দুই হরকত)', badgeEn: 'Tanween (Double Vowels)',
    titleBn: 'দুই যবর (ـً), দুই যের (ـٍ), দুই পেশ (ـٌ)', titleEn: 'Fathatayn, Kasratayn & Dammatayn',
    arabicSample: 'بًا (বান) · بٍ (বিন) · بٌ (বুন)',
    descBn: 'দুই যবর, দুই যের বা দুই পেশকে তানভীন বলে। এর শেষে একটি অদৃশ্য নূন সাকিন (ন্) ধ্বনি যুক্ত হয়।',
    descEn: 'Double vowels add an "-n" sound at the end of nouns: "-an", "-in", "-un".',
    practiceRow: 'عَلِيمًا · حَكِيمٍ · غَفُورٌ رَّحِيمٌ',
  ),
  QaidaLessonCard(
    badgeBn: 'জযম / সুকূন ( ـْ )', badgeEn: 'Sukoon (Silent Stop)',
    titleBn: 'সুকূন — আগের হরফের সাথে মিলিয়ে পড়া', titleEn: 'Sukoon — Joining with the Previous Letter',
    arabicSample: 'أَبْ · أَتْ · أَخْ · مِنْ · قُلْ · رَبْ',
    descBn: 'জযম বা সুকূনযুক্ত হরফ নিজে একা উচ্চারিত হয় না; এটি তার আগের হরকতযুক্ত হরফের সাথে একবার মিলিয়ে পড়া হয়।',
    descEn: 'A silent letter carries Sukoon and joins directly to the vowelized letter before it.',
    practiceRow: 'الْحَمْدُ · يَعْلَمُ · أَنْعَمْتَ',
  ),
  QaidaLessonCard(
    badgeBn: 'তাশদীদ ( ـّ )', badgeEn: 'Shaddah / Tashdeed',
    titleBn: 'তাশদীদ — হরফকে দ্বিগুণ চাপ দিয়ে পড়া', titleEn: 'Shaddah — Doubled Letter Emphasis',
    arabicSample: 'رَبَّ · إِنَّ · ثُمَّ · إِيَّاكَ · الْحَقُّ',
    descBn: 'তাশদীদযুক্ত হরফ দুবার পড়া হয়: প্রথমবার আগের হরফের সাথে সাকিন হয়ে, দ্বিতীয়বার নিজের হরকত নিয়ে। নূন ও মীমে তাশদীদ হলে ২ আলিফ সমান গুন্নাহ ওয়াজিব।',
    descEn: 'Pronounce the doubled letter twice seamlessly (first silent, then vowelized). Hold Ghunnah on نّ and مّ.',
    practiceRow: 'رَبِّ الْعَالَمِينَ · إِنَّ اللَّهَ',
  ),
];

/// Tab 4: Murakkabat (Joined Letters) & Madd (Elongation)
const List<QaidaLessonCard> kMurakkabatMaddLessons = [
  QaidaLessonCard(
    badgeBn: 'যুক্তাক্ষর (মুরাক্কাবাত)', badgeEn: 'Joined Letter Shapes',
    titleBn: 'শুরু, মাঝ ও শেষে হরফের রূপ পরিবর্তন', titleEn: 'Initial, Medial & Final Connected Forms',
    arabicSample: 'بـ ـبـ ـب  |  عـ ـعـ ـع  |  هـ ـهـ ـه',
    descBn: 'আরবি হরফগুলো শব্দের শুরু, মাঝ ও শেষে যুক্ত হয়ে ছোট আকার ধারণ করে। নুক্তার সংখ্যা ও অবস্থান দেখে হরফ চিনুন: নিচে ১ নুক্তা (ب), ওপরে ২ নুক্তা (ت), ওপরে ৩ নুক্তা (ث), নিচে ২ নুক্তা (ي)।',
    descEn: 'Letters adapt their shape at the start, middle, and end of words. Recognize letters easily by their dots (Nuqtah).',
    practiceRow: 'بِسْمِ · كَتَبَ · يَعْلَمُونَ · مُحَمَّدٌ',
  ),
  QaidaLessonCard(
    badgeBn: '৬টি বিচ্ছিন্ন হরফ', badgeEn: '6 Non-Connecting Letters',
    titleBn: 'যে ৬টি হরফ পরের হরফের সাথে যুক্ত হয় না', titleEn: 'Letters That Never Connect Forward',
    arabicSample: 'ا · د · ذ · ر · ز · و',
    descBn: 'আলিফ, দাল, যাল, রা, যা এবং ওয়াও — এই ৬টি হরফ আগের হরফের সাথে যুক্ত হতে পারে, কিন্তু পরের হরফের সাথে কখনো যুক্ত হয় না।',
    descEn: 'Alif, Dal, Dhal, Ra, Zay, and Waw connect from the right but always leave a small break on the left.',
    practiceRow: 'دَارٌ · رَسُولٌ · وَلَدٌ · نُورٌ',
  ),
  QaidaLessonCard(
    badgeBn: 'মাদ্দে আসলি (১ আলিফ)', badgeEn: 'Natural Madd (2 Counts)',
    titleBn: 'স্বাভাবিক টান — ২ হরকত (১ আলিফ)', titleEn: 'Madd Tabee‘ee — Natural 2-Count Stretch',
    arabicSample: 'بَا · بِى · بُو  |  بٰ · بِٖ · بٗ',
    descBn: 'যবরের বামে খালি আলিফ, যেরের বামে ইয়া সাকিন, পেশের বামে ওয়াও সাকিন অথবা খাড়া যবর/খাড়া যের/উল্টা পেশ থাকলে ১ আলিফ (২ হরকত) টেনে পড়তে হয়।',
    descEn: 'Stretch cleanly for 2 beats when Fatha meets Alif, Kasra meets silent Ya, or Damma meets silent Waw.',
    practiceRow: 'قَالَ · قِيلَ · يَقُولُ · الرَّحْمٰنِ',
  ),
  QaidaLessonCard(
    badgeBn: 'মাদ্দে মুত্তাসিল ও মুনফাসিল', badgeEn: 'Connected & Separated Madd (4–5 Counts)',
    titleBn: 'বড় টান — চিকন চিহ্ন ( ~ ) ও হামযাহ', titleEn: 'Madd Muttasil & Munfasil (4–5 Counts)',
    arabicSample: 'جَاءَ · السَّمَاءُ · إِنَّا أَعْطَيْنَاكَ',
    descBn: 'মাদ্দের হরফের পর একই শব্দে হামযাহ এলে (মাদ্দে মুত্তাসিল) ৪–৫ হরকত এবং পরের শব্দে হামযাহ এলে (মাদ্দে মুনফাসিল) ৪–৫ হরকত টেনে পড়া হয়।',
    descEn: 'Stretch 4–5 beats when a Madd letter is followed by Hamzah in the same word or at the start of the next word.',
    practiceRow: 'أُولَٰئِكَ · يَا أَيُّهَا · شَاءَ',
  ),
  QaidaLessonCard(
    badgeBn: 'মাদ্দে লাযিম (৬ হরকত)', badgeEn: 'Obligatory Madd (6 Counts)',
    titleBn: 'সবচেয়ে দীর্ঘ টান — সূরার শুরু ও তাশদীদে', titleEn: 'Madd Lazim — Full 6-Count Stretch',
    arabicSample: 'وَلَا الضَّالِّينَ · الٓمٓ · الٓرٰ · حٰمٓ',
    descBn: 'মাদ্দের হরফের পর আসলি সাকিন বা তাশদীদ এলে পূর্ণ ৬ হরকত (৩–৪ আলিফ) টেনে পড়া ওয়াজিব। সূরা ফাতিহার الضَّالِّينَ এর চমৎকার উদাহরণ।',
    descEn: 'Obligatory 6-count elongation whenever a Madd letter is followed by an original Sukoon or Shaddah.',
    practiceRow: 'الْحَاقَّةُ · الطَّامَّةُ · يٰسٓ',
  ),
];

/// Tab 5: Essential Tajweed Rules & Waqf (Stop Signs)
const List<QaidaLessonCard> kTajweedPracticeLessons = [
  QaidaLessonCard(
    badgeBn: 'কলকলা (৫ হরফ)', badgeEn: 'Qalqalah (Echo Bounce)',
    titleBn: 'ق ط ب ج د — কুতবু জাদ্দিন', titleEn: '5 Echo Letters When Silent (ق ط ب ج د)',
    arabicSample: 'يَقْطَعُ · يَطْبَعُ · حَبْلٌ · أَجْرٌ · أَحَدْ',
    descBn: 'এই ৫টি হরফে জযম (সুকূন) থাকলে বা ওয়াকফ (থামা) করলে উচ্চারণের শেষে হালকা প্রতিধ্বনি (ধাক্কা) দিয়ে পড়তে হয়।',
    descEn: 'When any of ق ط ب ج د carries Sukoon or you stop on it, release with a clean crisp bounce.',
    practiceRow: 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ',
  ),
  QaidaLessonCard(
    badgeBn: 'নূন সাকিন ও তানভীন (৪ নিয়ম)', badgeEn: 'Noon Sakin & Tanween (4 Rules)',
    titleBn: 'ইযহার · ইদগাম · ইকলাব · ইখফা', titleEn: 'Izhar · Idgham · Iqlab · Ikhfa',
    arabicSample: 'مِنْ خَوْفٍ | مَنْ يَعْمَلْ | مِنْ بَعْدِ | أَنْتُمْ',
    descBn: '১) ইযহার (ء ه ع ح غ خ): গুন্নাহ ছাড়া স্পষ্ট পড়া।\n২) ইদগাম (ي ر م ل و ن): মিলিয়ে পড়া (ر ل-এ গুন্নাহ ছাড়া)।\n৩) ইকলাব (ب): নূনকে মীমে বদলে গুন্নাহ।\n৪) ইখফা (বাকি ১৫ হরফ): নাকের বাঁশিতে লুকিয়ে গুন্নাহ।',
    descEn: '1) Izhar (6 throat letters): crystal clear.\n2) Idgham (ي ر م ل و ن): merge smoothly.\n3) Iqlab (ب): convert to nasal Meem.\n4) Ikhfa (15 letters): conceal with 2-count Ghunnah.',
    practiceRow: 'مِنْ رَّبِّهِمْ · سَمِيعٌ بَصِيرٌ · كُنْتُمْ',
  ),
  QaidaLessonCard(
    badgeBn: 'আল্লাহ (اللَّه) শব্দের লাম', badgeEn: 'Lam of Majesty (اللَّه)',
    titleBn: 'কখন "আল্লাহ" মোটা ও কখন পাতলা হবে', titleEn: 'When "Allah" is Heavy vs Light',
    arabicSample: 'هُوَ اللَّهُ (মোটা)  |  بِسْمِ اللَّهِ (পাতলা)',
    descBn: '"আল্লাহ" শব্দের ঠিক আগে যবর বা পেশ থাকলে লাম মোটা করে "আল্লহ" পড়তে হয়। আর যের থাকলে পাতলা করে "আল্লাহ" পড়তে হয়।',
    descEn: 'Pronounce the Lam of "Allah" heavy after Fatha/Damma (هُوَ اللَّهُ), and light after Kasra (بِسْمِ اللَّهِ).',
    practiceRow: 'رَسُولُ اللَّهِ (মোটা) · لِلَّهِ (পাতলা)',
  ),
  QaidaLessonCard(
    badgeBn: 'ওয়াকফ (থামার চিহ্নসমূহ)', badgeEn: 'Waqf (Quranic Pause Signs)',
    titleBn: 'আয়াতের মাঝে থামার নিয়ম ও চিহ্ন', titleEn: 'Essential Quranic Stopping Symbols',
    arabicSample: 'م (অবশ্যই থামুন) · ط (থামা উত্তম) · ج (থামা/চলা উভয়) · لا (থামবেন না)',
    descBn: '• م (মীম): এখানে থামা জরুরি, নতুবা অর্থ বদলে যেতে পারে।\n• ط / قلى: এখানে থামা উত্তম।\n• ج: থামা ও মিলিয়ে পড়া উভয়ই জায়েয।\n• صلى: মিলিয়ে পড়া উত্তম।\n• لا: এখানে থামা উচিত নয়; থামলে আগের শব্দ থেকে পুনরায় মিলিয়ে পড়ুন।',
    descEn: '• م: Mandatory stop.\n• ط / قلى: Preferred stop.\n• ج: Permissible stop or continue.\n• صلى: Continuing is preferred.\n• لا: Do not stop here.',
    practiceRow: 'ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ',
  ),
];

/// Similar-sounding letters warning pairs
const List<({String pair, String noteBn, String noteEn})> kSimilarLetterPairs = [
  (pair: 'ت  ⇄  ط', noteBn: 'ت (পাতলা তা) আর ط (মোটা ত্বোয়া)', noteEn: 'Light Ta (ت) vs Heavy Ta (ط)'),
  (pair: 'س  ⇄  ص  ⇄  ث', noteBn: 'س (পাতলা শিস), ص (মোটা শিস) আর ث (দাঁতের আগায় নরম)', noteEn: 'Light Seen (س), Heavy Sad (ص), Interdental Tha (ث)'),
  (pair: 'ز  ⇄  ذ  ⇄  ظ  ⇄  ض', noteBn: 'ز (শিস), ذ (নরম দাঁতের আগা), ظ (মোটা) আর ض (জিহ্বার পাশ)', noteEn: 'Buzzing Zay (ز), Soft Dhal (ذ), Heavy Dha (ظ), Molar Dad (ض)'),
  (pair: 'ه  ⇄  ح', noteBn: 'ه (গলার শেষ/নরম) আর ح (গলার মাঝখান/তীক্ষ্ণ)', noteEn: 'Deep soft Ha (ه) vs Sharp pharyngeal Ha (ح)'),
  (pair: 'ك  ⇄  ق', noteBn: 'ك (পাতলা কাফ) আর ق (গভীর মোটা ক্বফ)', noteEn: 'Light Kaf (ك) vs Deep heavy Qaf (ق)'),
  (pair: 'أ  ⇄  ع', noteBn: 'أ (হামযাহ — গলার নিচ) আর ع (আইন — গলার মাঝখান)', noteEn: 'Glottal Hamzah (أ) vs Pharyngeal Ayn (ع)'),
];
