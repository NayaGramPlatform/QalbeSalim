/// Canonical Islamic Source Registry & Verification Governance for Qalbe Salim.
///
/// Implements the PDF Architecture Roadmap:
/// - Phase 2: Reference Registry (zero fabricated book names or editions)
/// - Phase 5: 28-language translation status & source-of-truth tracking
/// - Phase 7: Arabic harakat-insensitive search normalization
/// - Phase 8: Honest editorial verification gate (`scholarApproved` required
///   before displaying a "Verified / যাচাইকৃত" scholarly stamp)

enum ContentVerificationStatus {
  draft,
  aiGenerated,
  researcherReviewed,
  scholarApproved,
}

enum TranslationStatus {
  nativeSource,
  machine,
  reviewed,
  nativeApproved,
}

enum SourceTier {
  quran,
  sahihHadith,
  hasanHadith,
  classicalTafsir,
  classicalHistory,
  modernResearch,
}

class VerifiedSourceEntry {
  final String id;
  final String nameBn;
  final String nameEn;
  final String authorBn;
  final String editionNoteBn;
  final SourceTier tier;
  final bool canonicalDataset;

  const VerifiedSourceEntry({
    required this.id,
    required this.nameBn,
    required this.nameEn,
    required this.authorBn,
    required this.editionNoteBn,
    required this.tier,
    this.canonicalDataset = false,
  });

  String get tierLabelBn {
    switch (tier) {
      case SourceTier.quran:
        return 'স্তর ১ · আল-কুরআনুল কারীম';
      case SourceTier.sahihHadith:
        return 'স্তর ২ · সহীহ হাদীস গ্রন্থ';
      case SourceTier.hasanHadith:
        return 'স্তর ২ · প্রামাণ্য সুনান / জামে';
      case SourceTier.classicalTafsir:
        return 'স্তর ৩ · ধ্রুপদী তাফসীর ও ফিকহ';
      case SourceTier.classicalHistory:
        return 'স্তর ৪ · প্রাচীন নির্ভরযোগ্য ইতিহাস ও সীরাত';
      case SourceTier.modernResearch:
        return 'স্তর ৫ · গবেষণামূলক সংকলন (রিভিউ সাপেক্ষ)';
    }
  }
}

const List<VerifiedSourceEntry> kQalbeSourceRegistry = [
  VerifiedSourceEntry(
    id: 'src_quran',
    nameBn: 'আল-কুরআনুল কারীম',
    nameEn: 'The Noble Qur’an',
    authorBn: 'আল্লাহ তাআলার পবিত্র ওহী',
    editionNoteBn: 'উসমানী লিপি ও হাফস ‘আন আসিম কেরাত অনুসারে',
    tier: SourceTier.quran,
    canonicalDataset: true,
  ),
  VerifiedSourceEntry(
    id: 'src_bukhari',
    nameBn: 'সহীহ আল-বুখারী',
    nameEn: 'Sahih al-Bukhari',
    authorBn: 'ইমাম মুহাম্মদ ইবনে ইসমাঈল আল-বুখারী (রহ.) (মৃ. ২৫৬ হি.)',
    editionNoteBn: 'দারু তওকিন নাজাত / আন্তর্জাতিক নম্বরক্রম',
    tier: SourceTier.sahihHadith,
    canonicalDataset: true,
  ),
  VerifiedSourceEntry(
    id: 'src_muslim',
    nameBn: 'সহীহ মুসলিম',
    nameEn: 'Sahih Muslim',
    authorBn: 'ইমাম মুসলিম ইবনুল হাজ্জাজ (রহ.) (মৃ. ২৬১ হি.)',
    editionNoteBn: 'ফুয়াদ আবদুল বাকী নম্বরক্রম',
    tier: SourceTier.sahihHadith,
    canonicalDataset: true,
  ),
  VerifiedSourceEntry(
    id: 'src_tirmidhi',
    nameBn: 'জামে আত-তিরমিযী',
    nameEn: 'Jami at-Tirmidhi',
    authorBn: 'ইমাম আবু ঈসা মুহাম্মদ আত-তিরমিযী (রহ.) (মৃ. ২৭৯ হি.)',
    editionNoteBn: 'দারুস সালাম / তাহকীকসহ মান উল্লেখ',
    tier: SourceTier.hasanHadith,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_riyad',
    nameBn: 'রিয়াদুস সালেহীন',
    nameEn: 'Riyad us-Salihin',
    authorBn: 'ইমাম মুহিউদ্দীন আন-নববী (রহ.) (মৃ. ৬৭৬ হি.)',
    editionNoteBn: 'সহীহ ও হাসান হাদীস ভিত্তিক নৈতিক সংকলন',
    tier: SourceTier.classicalTafsir,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_ibn_kathir_tafsir',
    nameBn: 'তাফসীরুল কুরআনিল আযীম',
    nameEn: 'Tafsir Ibn Kathir',
    authorBn: 'হাফেজ ইবনে কাসীর (রহ.) (মৃ. ৭৭৪ হি.)',
    editionNoteBn: 'তাফসীর বিল-মা’সূর (কুরআন ও সহীহ হাদীসভিত্তিক)',
    tier: SourceTier.classicalTafsir,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_bidayah',
    nameBn: 'আল-বিদায়া ওয়ান-নিহায়া',
    nameEn: 'Al-Bidayah wan-Nihayah',
    authorBn: 'হাফেজ ইবনে কাসীর (রহ.) (মৃ. ৭৭৪ হি.)',
    editionNoteBn: 'ধ্রুপদী ইসলামী বিশ্ব-ইতিহাস ও কাসাসুল আম্বিয়া',
    tier: SourceTier.classicalHistory,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_ibn_hisham',
    nameBn: 'সীরাতে ইবনে হিশাম',
    nameEn: 'Sirat Ibn Hisham',
    authorBn: 'আবদুল মালিক ইবনে হিশাম (রহ.) (মৃ. ২১৮ হি.)',
    editionNoteBn: 'নবী করীম (সা.)-এর প্রাচীনতম প্রামাণ্য জীবনী',
    tier: SourceTier.classicalHistory,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_tabari',
    nameBn: 'তারীখুর রুসুল ওয়াল মুলূক',
    nameEn: 'Tarikh at-Tabari',
    authorBn: 'ইমাম ইবনে জারীর আত-তাবারী (রহ.) (মৃ. ৩১০ হি.)',
    editionNoteBn: 'প্রাথমিক ইসলামী ইতিহাস; সনদ যাচাই সাপেক্ষ',
    tier: SourceTier.classicalHistory,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_ibn_khaldun',
    nameBn: 'মুকাদ্দিমা ইবনে খালদুন',
    nameEn: 'Al-Muqaddimah',
    authorBn: 'ইবনে খালদুন (রহ.) (মৃ. ৮০৮ হি.)',
    editionNoteBn: 'সভ্যতা, জ্ঞান ও সমাজতত্ত্বের ধ্রুপদী বিশ্লেষণ',
    tier: SourceTier.classicalHistory,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_tadhkirah',
    nameBn: 'আত-তাযকিরাহ ফি আহওয়ালিল মাওতা',
    nameEn: 'At-Tadhkirah',
    authorBn: 'ইমাম শামসুদ্দীন আল-কুরতুবী (রহ.) (মৃ. ৬৭১ হি.)',
    editionNoteBn: 'মৃত্যু, বারযাখ ও আখিরাতের প্রামাণ্য সংকলন',
    tier: SourceTier.classicalTafsir,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_kitab_ruh',
    nameBn: 'কিতাবুর রূহ',
    nameEn: 'Kitab ar-Ruh',
    authorBn: 'ইমাম ইবনুল কাইয়্যিম আল-জাওযিয়্যাহ (রহ.) (মৃ. ৭৫১ হি.)',
    editionNoteBn: 'রূহ ও বারযাখ বিষয়ে ধ্রুপদী গ্রন্থ',
    tier: SourceTier.classicalTafsir,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_abudawud',
    nameBn: 'সুনান আবু দাউদ',
    nameEn: 'Sunan Abi Dawud',
    authorBn: 'ইমাম সুলাইমান ইবনুল আশআস আবু দাউদ (রহ.) (মৃ. ২৭৫ হি.)',
    editionNoteBn: 'আহকাম ও সুনান গ্রন্থ; তাহকীকসহ মান উল্লেখ',
    tier: SourceTier.hasanHadith,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_nasai',
    nameBn: 'সুনান আন-নাসাঈ',
    nameEn: 'Sunan an-Nasai (As-Sunan as-Sughra)',
    authorBn: 'ইমাম আহমাদ ইবনে শুআইব আন-নাসাঈ (রহ.) (মৃ. ৩০৩ হি.)',
    editionNoteBn: 'দারুস সালাম আন্তর্জাতিক নম্বরক্রম',
    tier: SourceTier.hasanHadith,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_ibnmajah',
    nameBn: 'সুনান ইবনে মাজাহ',
    nameEn: 'Sunan Ibn Majah',
    authorBn: 'ইমাম মুহাম্মদ ইবনে ইয়াযীদ ইবনে মাজাহ (রহ.) (মৃ. ২৭৩ হি.)',
    editionNoteBn: 'ফুয়াদ আবদুল বাকী নম্বরক্রম; মান যাচাইসহ',
    tier: SourceTier.hasanHadith,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_tabari_tafsir',
    nameBn: 'তাফসীর আত-তাবারী (জামি‘উল বায়ান)',
    nameEn: 'Tafsir at-Tabari',
    authorBn: 'ইমাম ইবনে জারীর আত-তাবারী (রহ.) (মৃ. ৩১০ হি.)',
    editionNoteBn: 'প্রাচীনতম সনদভিত্তিক পূর্ণাঙ্গ তাফসীর গ্রন্থ',
    tier: SourceTier.classicalTafsir,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_qurtubi_tafsir',
    nameBn: 'তাফসীর আল-কুরতুবী (আল-জামি‘ লি-আহকামিল কুরআন)',
    nameEn: 'Tafsir al-Qurtubi',
    authorBn: 'ইমাম আবু আবদুল্লাহ আল-কুরতুবী (রহ.) (মৃ. ৬৭১ হি.)',
    editionNoteBn: 'ফিকহ, ভাষা ও আকীদাহভিত্তিক ধ্রুপদী তাফসীর',
    tier: SourceTier.classicalTafsir,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_quranenc',
    nameBn: 'কুরআনএনক (QuranEnc.com)',
    nameEn: 'QuranEnc.com',
    authorBn: 'ওপেন মাল্টিলিঙ্গুয়াল কুরআন অনুবাদ প্রকল্প',
    editionNoteBn: 'উন্মুক্ত রেফারেন্স ও পাবলিক API (https://quranenc.com) — কোনো আনুষ্ঠানিক পার্টনারশিপ দাবি নয়',
    tier: SourceTier.modernResearch,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_hadeethenc',
    nameBn: 'হাদিসএনক (HadeethEnc.com)',
    nameEn: 'HadeethEnc.com',
    authorBn: 'ওপেন মাল্টিলিঙ্গুয়াল সহীহ হাদিস বিশ্বকোষ',
    editionNoteBn: 'উন্মুক্ত রেফারেন্স ও পাবলিক API (https://hadeethenc.com) — কোনো আনুষ্ঠানিক পার্টনারশিপ দাবি নয়',
    tier: SourceTier.modernResearch,
    canonicalDataset: false,
  ),
  VerifiedSourceEntry(
    id: 'src_islamhouse',
    nameBn: 'ইসলামহাউস (IslamHouse.com)',
    nameEn: 'IslamHouse.com',
    authorBn: 'উন্মুক্ত বহুভাষিক ইসলামিক জ্ঞান ভাণ্ডার',
    editionNoteBn: 'উন্মুক্ত রেফারেন্স ও ডেটা হাব (https://islamhouse.com) — কৃতজ্ঞতাস্বরূপ সংযুক্ত',
    tier: SourceTier.modernResearch,
    canonicalDataset: false,
  ),
];

VerifiedSourceEntry? getSourceById(String id) {
  for (final s in kQalbeSourceRegistry) {
    if (s.id == id) return s;
  }
  return null;
}

/// Resolves a source entry from either an explicit [sourceId] or legacy book label.
VerifiedSourceEntry? resolveQalbeSource(String? sourceId, String fallbackText) {
  if (sourceId != null && sourceId.isNotEmpty) {
    final direct = getSourceById(sourceId);
    if (direct != null) return direct;
  }
  final lower = fallbackText.toLowerCase();
  if (lower.contains('quranenc')) return getSourceById('src_quranenc');
  if (lower.contains('hadeethenc')) return getSourceById('src_hadeethenc');
  if (lower.contains('islamhouse')) return getSourceById('src_islamhouse');
  if (lower.contains('কুরআন') || lower.contains('কোরআন') || lower.contains('quran') || lower.contains('সূরা')) {
    return getSourceById('src_quran');
  }
  if (lower.contains('বুখার') || lower.contains('bukhari')) return getSourceById('src_bukhari');
  if (lower.contains('মুসলিম') || lower.contains('muslim')) return getSourceById('src_muslim');
  if (lower.contains('তিরমিয') || lower.contains('tirmidhi')) return getSourceById('src_tirmidhi');
  if (lower.contains('আবু দাউদ') || lower.contains('abudawud') || lower.contains('abi dawud')) return getSourceById('src_abudawud');
  if (lower.contains('নাসাঈ') || lower.contains('নাসাই') || lower.contains('nasai')) return getSourceById('src_nasai');
  if (lower.contains('ইবনে মাজাহ') || lower.contains('ibn majah') || lower.contains('ibnmajah')) return getSourceById('src_ibnmajah');
  if (lower.contains('রিয়াদুস') || lower.contains('রিয়াদুস') || lower.contains('riyad')) return getSourceById('src_riyad');
  if (lower.contains('তাফসীর আত-তাবার') || lower.contains('তাফসির আত-তাবার') || lower.contains('tafsir at-tabari') || lower.contains('tabari_tafsir')) {
    return getSourceById('src_tabari_tafsir');
  }
  if (lower.contains('তাফসীর আল-কুরতুব') || lower.contains('তাফসির আল-কুরতুব') || lower.contains('tafsir al-qurtubi') || lower.contains('qurtubi_tafsir')) {
    return getSourceById('src_qurtubi_tafsir');
  }
  if (lower.contains('তাফসির') || lower.contains('তাফসীর')) return getSourceById('src_ibn_kathir_tafsir');
  if (lower.contains('বিদায়া') || lower.contains('বিদায়া') || lower.contains('bidayah')) return getSourceById('src_bidayah');
  if (lower.contains('হিশাম') || lower.contains('hisham')) return getSourceById('src_ibn_hisham');
  if (lower.contains('তাবারি') || lower.contains('তাবারী') || lower.contains('tabari')) return getSourceById('src_tabari');
  if (lower.contains('খালদুন') || lower.contains('khaldun')) return getSourceById('src_ibn_khaldun');
  if (lower.contains('তাযকিরাহ') || lower.contains('কুরতুবি') || lower.contains('কুরতুবী')) return getSourceById('src_tadhkirah');
  if (lower.contains('রূহ') || lower.contains('ইবনুল কাই')) return getSourceById('src_kitab_ruh');
  return null;
}

/// Editorial verification gate (PDF Phase 8):
/// Only [ContentVerificationStatus.scholarApproved] may claim "Verified / যাচাইকৃত".
String verificationLabelBn(ContentVerificationStatus status) {
  switch (status) {
    case ContentVerificationStatus.scholarApproved:
      return 'আলেম কর্তৃক যাচাইকৃত';
    case ContentVerificationStatus.researcherReviewed:
      return 'সূত্র সংকলিত · আলেমের রিভিউ অপেক্ষমাণ';
    case ContentVerificationStatus.aiGenerated:
      return 'সহায়ক খসড়া · মানবীয় যাচাই বাকি';
    case ContentVerificationStatus.draft:
      return 'খসড়া · অপ্রকাশিত রিভিউ';
  }
}

String translationStatusLabelBn(TranslationStatus status) {
  switch (status) {
    case TranslationStatus.nativeSource:
      return 'মূল উৎস ভাষা: বাংলা';
    case TranslationStatus.nativeApproved:
      return 'নেটিভ রিভিউ সম্পন্ন';
    case TranslationStatus.reviewed:
      return 'সম্পাদকীয় পর্যালোচিত';
    case TranslationStatus.machine:
      return 'মেশিন অনুবাদ · রিভিউ অপেক্ষমাণ';
  }
}

/// Normalizes Bengali/English/Arabic text for diacritic-insensitive search (PDF Phase 7).
/// Strips Arabic tashkeel/harakat/tatweel and folds common Alef/Ya forms.
String normalizeForIslamicSearch(String raw) {
  var s = raw.toLowerCase().trim();
  s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  s = s.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
  s = s.replaceAll('ى', 'ي');
  s = s.replaceAll('ة', 'ه');
  s = s.replaceAll('ড়', 'ড়').replaceAll('ঢ়', 'ঢ়').replaceAll('য়', 'য়');
  return s;
}
