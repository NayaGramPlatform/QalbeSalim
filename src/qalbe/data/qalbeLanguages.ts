export interface QalbeLanguage {
  code: string;
  nativeName: string;
  englishName: string;
  dir: 'ltr' | 'rtl';
  tier: 'full' | 'core';
}

export const QALBE_28_LANGUAGES: QalbeLanguage[] = [
  { code: 'bn', nativeName: 'বাংলা', englishName: 'Bengali', dir: 'ltr', tier: 'full' },
  { code: 'en', nativeName: 'English', englishName: 'English', dir: 'ltr', tier: 'full' },
  { code: 'ar', nativeName: 'العربية', englishName: 'Arabic', dir: 'rtl', tier: 'core' },
  { code: 'ur', nativeName: 'اردو', englishName: 'Urdu', dir: 'rtl', tier: 'core' },
  { code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi', dir: 'ltr', tier: 'core' },
  { code: 'id', nativeName: 'Bahasa Indonesia', englishName: 'Indonesian', dir: 'ltr', tier: 'core' },
  { code: 'ms', nativeName: 'Bahasa Melayu', englishName: 'Malay', dir: 'ltr', tier: 'core' },
  { code: 'tr', nativeName: 'Türkçe', englishName: 'Turkish', dir: 'ltr', tier: 'core' },
  { code: 'fa', nativeName: 'فارسی', englishName: 'Persian', dir: 'rtl', tier: 'core' },
  { code: 'ps', nativeName: 'پښتو', englishName: 'Pashto', dir: 'rtl', tier: 'core' },
  { code: 'fr', nativeName: 'Français', englishName: 'French', dir: 'ltr', tier: 'core' },
  { code: 'de', nativeName: 'Deutsch', englishName: 'German', dir: 'ltr', tier: 'core' },
  { code: 'es', nativeName: 'Español', englishName: 'Spanish', dir: 'ltr', tier: 'core' },
  { code: 'pt', nativeName: 'Português', englishName: 'Portuguese', dir: 'ltr', tier: 'core' },
  { code: 'ru', nativeName: 'Русский', englishName: 'Russian', dir: 'ltr', tier: 'core' },
  { code: 'zh', nativeName: '中文', englishName: 'Chinese', dir: 'ltr', tier: 'core' },
  { code: 'ja', nativeName: '日本語', englishName: 'Japanese', dir: 'ltr', tier: 'core' },
  { code: 'ko', nativeName: '한국어', englishName: 'Korean', dir: 'ltr', tier: 'core' },
  { code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil', dir: 'ltr', tier: 'core' },
  { code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu', dir: 'ltr', tier: 'core' },
  { code: 'ml', nativeName: 'മലയാളം', englishName: 'Malayalam', dir: 'ltr', tier: 'core' },
  { code: 'sw', nativeName: 'Kiswahili', englishName: 'Swahili', dir: 'ltr', tier: 'core' },
  { code: 'ha', nativeName: 'Hausa', englishName: 'Hausa', dir: 'ltr', tier: 'core' },
  { code: 'so', nativeName: 'Soomaali', englishName: 'Somali', dir: 'ltr', tier: 'core' },
  { code: 'uz', nativeName: 'Oʻzbekcha', englishName: 'Uzbek', dir: 'ltr', tier: 'core' },
  { code: 'az', nativeName: 'Azərbaycan', englishName: 'Azerbaijani', dir: 'ltr', tier: 'core' },
  { code: 'th', nativeName: 'ไทย', englishName: 'Thai', dir: 'ltr', tier: 'core' },
  { code: 'it', nativeName: 'Italiano', englishName: 'Italian', dir: 'ltr', tier: 'core' },
];

export type UiTextKey =
  | 'brand'
  | 'tagline'
  | 'navHome'
  | 'navLibrary'
  | 'navKnowledge'
  | 'navNamaz'
  | 'navFamily'
  | 'navDiary'
  | 'navAkhirah'
  | 'nextPrayer'
  | 'qiblaCompass'
  | 'todaysLesson'
  | 'dailyQuranHadith'
  | 'knowledgeProgress';

const UI_STRINGS: Record<string, Record<UiTextKey, string>> = {
  bn: {
    brand: 'ক্বালবে সালীম',
    tagline: 'প্রশান্ত হৃদয়ের ইসলামিক জ্ঞান প্ল্যাটফর্ম',
    navHome: 'হোম',
    navLibrary: 'কোরআন',
    navKnowledge: 'জ্ঞানভাণ্ডার',
    navNamaz: 'নামাজ',
    navFamily: 'পরিবার',
    navDiary: 'ডায়েরি',
    navAkhirah: 'আখিরাত',
    nextPrayer: 'পরবর্তী ওয়াক্ত',
    qiblaCompass: 'কিবলা কম্পাস',
    todaysLesson: 'আজকের ইসলামিক শিক্ষা',
    dailyQuranHadith: 'দৈনিক কুরআন ও হাদিস',
    knowledgeProgress: 'ব্যক্তিগত জ্ঞান অর্জনের অগ্রগতি',
  },
  en: {
    brand: 'Qalbe Salim',
    tagline: 'Peaceful Heart Islamic Knowledge Platform',
    navHome: 'Home',
    navLibrary: 'Quran',
    navKnowledge: 'Knowledge',
    navNamaz: 'Prayer',
    navFamily: 'Family',
    navDiary: 'Diary',
    navAkhirah: 'Akhirah',
    nextPrayer: 'Next Prayer',
    qiblaCompass: 'Qibla Compass',
    todaysLesson: "Today's Islamic Lesson",
    dailyQuranHadith: "Daily Qur'an & Hadith",
    knowledgeProgress: 'Personal Knowledge Progress',
  },
  ar: {
    brand: 'قلب سليم',
    tagline: 'منصة المعرفة الإسلامية للقلب المطمئن',
    navHome: 'الرئيسية',
    navLibrary: 'القرآن',
    navKnowledge: 'المعرفة',
    navNamaz: 'الصلاة',
    navFamily: 'الأسرة',
    navDiary: 'اليوميات',
    navAkhirah: 'الآخرة',
    nextPrayer: 'الصلاة القادمة',
    qiblaCompass: 'اتجاه القبلة',
    todaysLesson: 'درس اليوم الإسلامي',
    dailyQuranHadith: 'القرآن والحديث اليومي',
    knowledgeProgress: 'تقدم المعرفة الشخصية',
  },
  ur: {
    brand: 'قلبِ سلیم',
    tagline: 'پرسکون دل کے لیے اسلامی علمی پلیٹ فارم',
    navHome: 'ہوم',
    navLibrary: 'قرآن',
    navKnowledge: 'علم',
    navNamaz: 'نماز',
    navFamily: 'خاندان',
    navDiary: 'ڈائری',
    navAkhirah: 'آخرت',
    nextPrayer: 'اگلی نماز',
    qiblaCompass: 'قبلہ کمپاس',
    todaysLesson: 'آج کا اسلامی سبق',
    dailyQuranHadith: 'روزانہ قرآن و حدیث',
    knowledgeProgress: 'ذاتی علمی پیش رفت',
  },
  id: {
    brand: 'Qalbe Salim',
    tagline: 'Platform Ilmu Islam Hati Tenang',
    navHome: 'Beranda',
    navLibrary: 'Quran',
    navKnowledge: 'Ilmu',
    navNamaz: 'Salat',
    navFamily: 'Keluarga',
    navDiary: 'Catatan',
    navAkhirah: 'Akhirat',
    nextPrayer: 'Salat Berikutnya',
    qiblaCompass: 'Kompas Kiblat',
    todaysLesson: 'Pelajaran Islam Hari Ini',
    dailyQuranHadith: "Qur'an & Hadis Harian",
    knowledgeProgress: 'Progres Ilmu Pribadi',
  },
  tr: {
    brand: 'Kalbi Selim',
    tagline: 'Huzurlu Kalp İslami İlim Platformu',
    navHome: 'Ana Sayfa',
    navLibrary: 'Kuran',
    navKnowledge: 'İlim',
    navNamaz: 'Namaz',
    navFamily: 'Aile',
    navDiary: 'Günlük',
    navAkhirah: 'Ahiret',
    nextPrayer: 'Sonraki Vakit',
    qiblaCompass: 'Kıble Pusulası',
    todaysLesson: 'Günün İslami Dersi',
    dailyQuranHadith: 'Günlük Kur’an ve Hadis',
    knowledgeProgress: 'Kişisel İlim İlerlemesi',
  },
  hi: {
    brand: 'क़ल्बे सलीम',
    tagline: 'शांत हृदय इस्लामी ज्ञान मंच',
    navHome: 'होम',
    navLibrary: 'क़ुरआन',
    navKnowledge: 'ज्ञान',
    navNamaz: 'नमाज़',
    navFamily: 'परिवार',
    navDiary: 'डायरी',
    navAkhirah: 'आख़िरत',
    nextPrayer: 'अगली नमाज़',
    qiblaCompass: 'क़िबला कंपास',
    todaysLesson: 'आज की इस्लामी शिक्षा',
    dailyQuranHadith: 'दैनिक क़ुरआन और हदीस',
    knowledgeProgress: 'व्यक्तिगत ज्ञान प्रगति',
  },
};

export function getUiText(langCode: string, key: UiTextKey): string {
  const dict = UI_STRINGS[langCode] || UI_STRINGS.en;
  return dict[key] || UI_STRINGS.bn[key];
}

export function getLanguageByCode(code: string): QalbeLanguage {
  return QALBE_28_LANGUAGES.find((l) => l.code === code) || QALBE_28_LANGUAGES[0];
}
