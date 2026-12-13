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
    required this.sourceCredit,
  });

  String get displayTitle => QalbeLocaleService.isBengali ? titleBn : titleEn;
  String get displayMasjid => QalbeLocaleService.isBengali ? masjidBn : masjidEn;
}

/// 10 Authentic Public Islamic Azan Recordings (HTTP-200 verified audio/mpeg sources).
/// No AI voice cloning and no personal endorsement implied.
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
    approxSize: '0.67 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan1.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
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
    approxSize: '0.56 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan2.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
  ),
  AzanTrack(
    id: 'alafasy_kuwait',
    titleEn: 'Sheikh Mishary Rashid Alafasy',
    titleBn: 'শায়খ মিশারী রশিদ আল-আফাসী',
    titleAr: 'الشيخ مشاري راشد العفاسي',
    masjidEn: 'Kuwait Grand Mosque Style',
    masjidBn: 'কুয়েত গ্র্যান্ড মসজিদ স্টাইল',
    flag: '🇰🇼',
    styleTag: 'Melodic',
    approxSize: '0.75 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan15.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
  ),
  AzanTrack(
    id: 'alaqsa_jerusalem',
    titleEn: 'Masjid al-Aqsa — Al-Quds',
    titleBn: 'মসজিদুল আকসা — বায়তুল মুকাদ্দাস',
    titleAr: 'أذان المسجد الأقصى — القدس',
    masjidEn: 'Al-Quds (Jerusalem) Tradition',
    masjidBn: 'আল-কুদস (জেরুজালেম) ঐতিহ্য',
    flag: '🇵🇸',
    styleTag: 'Historic',
    approxSize: '0.98 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan3.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
  ),
  AzanTrack(
    id: 'cairo_egypt',
    titleEn: 'Cairo Classic — Egyptian Maqam',
    titleBn: 'কায়রো ক্লাসিক — মিশরীয় মাকাম',
    titleAr: 'أذان القاهرة الكلاسيكي — مصر',
    masjidEn: 'Cairo, Egypt Tradition',
    masjidBn: 'কায়রো, মিশর ঐতিহ্য',
    flag: '🇪🇬',
    styleTag: 'Maqam',
    approxSize: '1.03 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan4.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
  ),
  AzanTrack(
    id: 'makkah_fajr',
    titleEn: 'Makkah Fajr — As-Salatu Khayrun Minan-Nawm',
    titleBn: 'মক্কা ফজর আযান (আস-সালাতু খাইরুম মিনান নাউম)',
    titleAr: 'أذان الفجر — مكة المكرمة',
    masjidEn: 'Special Fajr Call to Prayer',
    masjidBn: 'বিশেষ ফজর ওয়াক্তের আযান',
    flag: '🇸🇦',
    styleTag: 'Fajr',
    approxSize: '0.38 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan20.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
  ),
  AzanTrack(
    id: 'istanbul_turkey',
    titleEn: 'Istanbul Sultanahmet — Turkish Style',
    titleBn: 'ইস্তাম্বুল সুলতানআহমেত — তুর্কি সুর',
    titleAr: 'أذان إسطنبول — تركيا',
    masjidEn: 'Istanbul, Türkiye Tradition',
    masjidBn: 'ইস্তাম্বুল, তুরস্ক ঐতিহ্য',
    flag: '🇹🇷',
    styleTag: 'Ottoman',
    approxSize: '1.11 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan16.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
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
    approxSize: '0.92 MB',
    audioUrl: 'https://www.islamcan.com/audio/adhan/azan18.mp3',
    sourceCredit: 'Public Islamic Audio Archive (IslamCan)',
  ),
  AzanTrack(
    id: 'aladhan_hd_makkah',
    titleEn: 'Aladhan HD — Masjid al-Haram Recitation',
    titleBn: 'আলাযান এইচডি — মসজিদুল হারাম আযান',
    titleAr: 'أذان الحرم المكي عالي الجودة',
    masjidEn: 'High-Bitrate Haramain Studio Recording',
    masjidBn: 'হাই-বিটরেট হারামাইন রেকর্ডিং',
    flag: '🇸🇦',
    styleTag: 'HD Audio',
    approxSize: '3.4 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a1.mp3',
    sourceCredit: 'Aladhan Open Islamic CDN',
  ),
  AzanTrack(
    id: 'aladhan_hd_madinah',
    titleEn: 'Aladhan HD — Madinah Serene Call',
    titleBn: 'আলাযান এইচডি — মদিনা প্রশান্ত আযান',
    titleAr: 'أذان المدينة المنورة عالي الجودة',
    masjidEn: 'High-Bitrate Madinah Recording',
    masjidBn: 'হাই-বিটরেট মদিনা রেকর্ডিং',
    flag: '🇸🇦',
    styleTag: 'HD Audio',
    approxSize: '3.8 MB',
    audioUrl: 'https://cdn.aladhan.com/audio/adhans/a2.mp3',
    sourceCredit: 'Aladhan Open Islamic CDN',
  ),
];

AzanTrack? findAzanById(String id) {
  for (final a in kAuthenticAzanLibrary) {
    if (a.id == id) return a;
  }
  return null;
}
