import '../services/locale_service.dart';

class AzanTrack {
  final String id;
  final String titleEn;
  final String titleBn;
  final String titleAr;
  final String masjidEn;
  final String masjidBn;
  final String flag;
  final String styleTag;
  final String approxSize;
  final String audioUrl;
  final String fallbackUrl;
  final String sourceCredit;

  const AzanTrack({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.titleAr,
    required this.masjidEn,
    required this.masjidBn,
    required this.flag,
    required this.styleTag,
    required this.approxSize,
    required this.audioUrl,
    required this.fallbackUrl,
    required this.sourceCredit,
  });

  String get displayTitle => QalbeLocaleService.isBengali ? titleBn : titleEn;
  String get displayMasjid => QalbeLocaleService.isBengali ? masjidBn : masjidEn;
}

/// 10 Authentic Public Islamic Adhan Recordings.
/// Primary CDN: Cloudflare-backed Aladhan Open Islamic Audio CDN (a1.mp3 .. a10.mp3 — HTTP 200 & ID3v2 verified).
/// Backup Mirror: Public Islamic Audio Archive (IslamCan).
/// Zero AI voice cloning; no personal endorsement implied.
const List<AzanTrack> kAuthenticAzanLibrary = [
  AzanTrack(
    id: 'makkah_haram',
    titleEn: 'Masjid al-Haram — Makkah Classic',
    titleBn: 'মসজিদুল হারাম — মক্কা ক্লাসিক',
    titleAr: 'أذان المسجد الحرام — مكة المكرمة',
    masjidEn: 'Makkah al-Mukarramah, Saudi Arabia',
    masjidBn: 'মক্কা মুকাররমা, সৌদি আরব',
    flag: '🇸🇦',
    styleTag: 'Haramain',
    approxSize: '3.4 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a1.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan1.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'madinah_nabawi',
    titleEn: 'Al-Masjid an-Nabawi — Madinah',
    titleBn: 'মসজিদে নববী — মদিনা মুনাওয়ারা',
    titleAr: 'أذان المسجد النبوي — المدينة المنورة',
    masjidEn: 'Madinah al-Munawwarah, Saudi Arabia',
    masjidBn: 'মদিনা মুনাওয়ারা, সৌদি আরব',
    flag: '🇸🇦',
    styleTag: 'Haramain',
    approxSize: '3.8 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a2.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan15.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'alafasy_kuwait',
    titleEn: 'Kuwait Grand Mosque Style',
    titleBn: 'কুয়েত গ্র্যান্ড মসজিদ সুর',
    titleAr: 'أذان المسجد الكبير — الكويت',
    masjidEn: 'Grand Mosque of Kuwait',
    masjidBn: 'গ্র্যান্ড মসজিদ, কুয়েত',
    flag: '🇰🇼',
    styleTag: 'Gulf Melodic',
    approxSize: '3.0 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a3.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan3.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'aqsa_jerusalem',
    titleEn: 'Masjid al-Aqsa — Al-Quds',
    titleBn: 'মসজিদুল আকসা — বাইতুল মুকাদ্দাস',
    titleAr: 'أذان المسجد الأقصى — القدس',
    masjidEn: 'Al-Quds (Jerusalem)',
    masjidBn: 'আল-কুদস (জেরুজালেম)',
    flag: '🇵🇸',
    styleTag: 'Levant',
    approxSize: '5.3 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a4.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan4.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'egypt_cairo',
    titleEn: 'Cairo Al-Azhar Classic',
    titleBn: 'কায়রো আল-আজহার ক্লাসিক',
    titleAr: 'أذان الأزهر الشريف — القاهرة',
    masjidEn: 'Cairo, Egypt',
    masjidBn: 'কায়রো, মিশর',
    flag: '🇪🇬',
    styleTag: 'Egyptian',
    approxSize: '5.1 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a5.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan16.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'makkah_fajr',
    titleEn: 'Makkah Fajr — As-Salatu Khayrun Minan-Nawm',
    titleBn: 'মক্কা ফজর — আস-সালাতু খাইরুম মিনান নাউম',
    titleAr: 'أذان الفجر — مكة المكرمة',
    masjidEn: 'Special Dawn Adhan (Fajr)',
    masjidBn: 'বিশেষ ফজরের আযান',
    flag: '🇸🇦',
    styleTag: 'Fajr Special',
    approxSize: '3.1 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a6.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan1.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'istanbul_ottoman',
    titleEn: 'Istanbul Blue Mosque — Ottoman Maqam',
    titleBn: 'ইস্তানবুল সুলতান আহমেদ — উসমানি সুর',
    titleAr: 'أذان إسطنبول — المقام العثماني',
    masjidEn: 'Istanbul, Türkiye',
    masjidBn: 'ইস্তানবুল, তুরস্ক',
    flag: '🇹🇷',
    styleTag: 'Turkish Maqam',
    approxSize: '3.8 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a7.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan18.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'bosnia_sarajevo',
    titleEn: 'Sarajevo Classic — Bosnian Tradition',
    titleBn: 'সারাজেভো ক্লাসিক — বসনিয়ান সুর',
    titleAr: 'أذان سراييفو — البوسنة',
    masjidEn: 'Sarajevo, Bosnia & Herzegovina',
    masjidBn: 'সারাজেভো, বসনিয়া ও হার্জেগোভিনা',
    flag: '🇧🇦',
    styleTag: 'Classic',
    approxSize: '3.2 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a8.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan18.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'aladhan_hd_makkah',
    titleEn: 'Haramain Serene — High-Bitrate Call',
    titleBn: 'হারামাইন প্রশান্ত আযান (হাই-বিটরেট)',
    titleAr: 'أذان الحرمين عالي الجودة',
    masjidEn: 'Haramain Studio Recording',
    masjidBn: 'হারামাইন স্টুডিও রেকর্ডিং',
    flag: '🇸🇦',
    styleTag: 'HD Audio',
    approxSize: '4.1 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a9.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan15.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
  AzanTrack(
    id: 'aladhan_hd_madinah',
    titleEn: 'Madinah Dawn — Deep Soulful Adhan',
    titleBn: 'মদিনা ভোর — হৃদয়ছোঁয়া গভীর আযান',
    titleAr: 'أذان المدينة الفجري العذب',
    masjidEn: 'Madinah Studio Recording',
    masjidBn: 'মদিনা স্টুডিও রেকর্ডিং',
    flag: '🇸🇦',
    styleTag: 'HD Audio',
    approxSize: '5.4 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a10.mp3',
    fallbackUrl: 'https://www.islamcan.com/audio/adhan/azan3.mp3',
    sourceCredit: 'Aladhan Global CDN • Public Islamic Archive',
  ),
];

AzanTrack? findAzanById(String id) {
  for (final a in kAuthenticAzanLibrary) {
    if (a.id == id) return a;
  }
  return null;
}
