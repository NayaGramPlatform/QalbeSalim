import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/global_prayer_service.dart';

enum IslamicMadhhab {
  hanafi,
  shafii,
  maliki,
  hanbali,
}

class MadhhabProfile {
  final IslamicMadhhab id;
  final String nameBn;
  final String nameAr;
  final String nameEn;
  final String imamBn;
  final String eraBn;
  final String regionsBn;
  final String asrRuleBn;
  final String overviewBn;
  final int accentHex;

  const MadhhabProfile({
    required this.id,
    required this.nameBn,
    required this.nameAr,
    required this.nameEn,
    required this.imamBn,
    required this.eraBn,
    required this.regionsBn,
    required this.asrRuleBn,
    required this.overviewBn,
    required this.accentHex,
  });
}

class MadhhabRulingTopic {
  final String id;
  final String categoryBn; // 'নামাজ', 'ওযু ও পবিত্রতা', 'বিতর ও দোয়া', 'জানাজা ও যাকাত'
  final String titleBn;
  final String subtitleBn;
  final Map<IslamicMadhhab, String> rulingsBn;
  final String sharedNoteBn;

  const MadhhabRulingTopic({
    required this.id,
    required this.categoryBn,
    required this.titleBn,
    required this.subtitleBn,
    required this.rulingsBn,
    required this.sharedNoteBn,
  });
}

class QalbeMadhhabService {
  static const String _prefKey = 'qalbe_selected_madhhab_v1';
  static final ValueNotifier<IslamicMadhhab> notifier =
      ValueNotifier<IslamicMadhhab>(IslamicMadhhab.hanafi);

  static IslamicMadhhab get current => notifier.value;
  static MadhhabProfile get currentProfile => kMadhhabProfiles[current]!;

  static Future<void> init() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_prefKey);
      if (raw != null) {
        for (final m in IslamicMadhhab.values) {
          if (m.name == raw) {
            notifier.value = m;
            break;
          }
        }
      } else {
        notifier.value = GlobalPrayerService.hanafiAsr
            ? IslamicMadhhab.hanafi
            : IslamicMadhhab.shafii;
      }
    } catch (_) {}
  }

  static Future<void> select(IslamicMadhhab madhhab) async {
    notifier.value = madhhab;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_prefKey, madhhab.name);
    } catch (_) {}
    await GlobalPrayerService.setHanafiAsr(madhhab == IslamicMadhhab.hanafi);
  }
}

const Map<IslamicMadhhab, MadhhabProfile> kMadhhabProfiles = {
  IslamicMadhhab.hanafi: MadhhabProfile(
    id: IslamicMadhhab.hanafi,
    nameBn: 'হানাফী মাজহাব',
    nameAr: 'المذهب الحنفي',
    nameEn: 'Hanafi',
    imamBn: 'ইমাম আবু হানীফা নু\'মান ইবনে ছাবিত (রহ.)',
    eraBn: '৮০ – ১৫০ হিজরি · কুফা, ইরাক',
    regionsBn: 'বাংলাদেশ, ভারত, পাকিস্তান, তুরস্ক, মধ্য এশিয়া',
    asrRuleBn: 'আসর (মিসলে সানী · ২ গুণ ছায়া)',
    overviewBn:
        'তাবেয়ী যুগের মহান ফকীহ ইমাম আবু হানীফা (রহ.) ও তাঁর ছাত্র ইমাম আবু ইউসুফ (রহ.) এবং ইমাম মুহাম্মদ (রহ.)-এর মাধ্যমে সংকলিত। কুরআন, সুন্নাহ, ইজমা, কিয়াস ও ইস্তিহসানের গভীর সমন্বয় এতে সুপরিচিত।',
    accentHex: 0xFF0E9F6E,
  ),
  IslamicMadhhab.shafii: MadhhabProfile(
    id: IslamicMadhhab.shafii,
    nameBn: 'শাফেয়ী মাজহাব',
    nameAr: 'المذهب الشافعي',
    nameEn: 'Shafi\'i',
    imamBn: 'ইমাম মুহাম্মদ ইবনে ইদরীস আশ-শাফেয়ী (রহ.)',
    eraBn: '১৫০ – ২০৪ হিজরি · মক্কা ও মিসর',
    regionsBn: 'ইন্দোনেশিয়া, মালয়েশিয়া, মিসর, ইয়েমেন, পূর্ব আফ্রিকা',
    asrRuleBn: 'আসর (মিসলে আউয়াল · ১ গুণ ছায়া)',
    overviewBn:
        'উসূলে ফিকহের প্রথম গ্রন্থ "আর-রিসালাহ"-এর রচয়িতা ইমাম শাফেয়ী (রহ.) মদিনার হাদিস ও ইরাকের ফিকহকে ভারসাম্যপূর্ণ পদ্ধতিতে সমন্বয় করেছেন।',
    accentHex: 0xFF1D63D8,
  ),
  IslamicMadhhab.maliki: MadhhabProfile(
    id: IslamicMadhhab.maliki,
    nameBn: 'মালিকী মাজহাব',
    nameAr: 'المذهب المالكي',
    nameEn: 'Maliki',
    imamBn: 'ইমাম মালিক ইবনে আনাস (রহ.)',
    eraBn: '৯৩ – ১৭৯ হিজরি · মদিনা মুনাওয়ারা',
    regionsBn: 'মরক্কো, আলজেরিয়া, তিউনিসিয়া, উত্তর ও পশ্চিম আফ্রিকা',
    asrRuleBn: 'আসর (মিসলে আউয়াল · ১ গুণ ছায়া)',
    overviewBn:
        'ইমাম দারুল হিজরাহ ও "মুয়াত্তা মালিক"-এর সংকলক ইমাম মালিক (রহ.) কুরআন-সুন্নাহর পাশাপাশি সাহাবী ও তাবেয়ীদের যুগে মদিনাবাসীর অবিচ্ছিন্ন আমল (আমলে আহলুল মদিনা)-কে বিশেষ গুরুত্ব দেন।',
    accentHex: 0xFF0891B2,
  ),
  IslamicMadhhab.hanbali: MadhhabProfile(
    id: IslamicMadhhab.hanbali,
    nameBn: 'হাম্বলী মাজহাব',
    nameAr: 'المذهب الحنبلي',
    nameEn: 'Hanbali',
    imamBn: 'ইমাম আহমাদ ইবনে হাম্বল (রহ.)',
    eraBn: '১৬৪ – ২৪১ হিজরি · বাগদাদ',
    regionsBn: 'সৌদি আরব, কাতার ও আরব উপসাগরীয় অঞ্চল',
    asrRuleBn: 'আসর (মিসলে আউয়াল · ১ গুণ ছায়া)',
    overviewBn:
        'বিশ্বখ্যাত "মুসনাদে আহমাদ"-এর সংকলক ও আহলুস সুন্নাহর অকুতোভয় ইমাম আহমাদ (রহ.) সরাসরি কুরআনের নস, সহীহ হাদিস ও সাহাবীদের ফতোয়াকে সর্বাধিক প্রাধান্য দিয়েছেন।',
    accentHex: 0xFF6D28D9,
  ),
};

const List<String> kMadhhabCategories = [
  'সব মাসআলা',
  'নামাজ',
  'ওযু ও পবিত্রতা',
  'বিতর ও দোয়া',
  'জানাজা ও যাকাত',
];

const List<MadhhabRulingTopic> kMadhhabRulingTopics = [
  MadhhabRulingTopic(
    id: 'asr_time',
    categoryBn: 'নামাজ',
    titleBn: 'আসর নামাজের ওয়াক্ত শুরু',
    subtitleBn: 'ছায়ার দৈর্ঘ্য অনুযায়ী আসরের শুরুর সময়',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'কোনো বস্তুর আসল ছায়া ব্যতীত তার ছায়া দ্বিগুণ (মিসলে সানী) হলে আসরের ওয়াক্ত শুরু হয়। (ইমাম আবু ইউসুফ ও ইমাম মুহাম্মদ রহ.-এর মতে ১ গুণ ছায়াতেই শুরু হয়।)',
      IslamicMadhhab.shafii:
          'যোহরের পর কোনো বস্তুর ছায়া আসল ছায়া বাদ দিয়ে ১ গুণ (মিসলে আউয়াল) পূর্ণ হলেই আসরের ওয়াক্ত শুরু হয়।',
      IslamicMadhhab.maliki:
          'বস্তুর ছায়া আসল ছায়া ব্যতীত ১ গুণ (মিসলে আউয়াল) হলে আসরের ওয়াক্ত শুরু হয়।',
      IslamicMadhhab.hanbali:
          'বস্তুর ছায়া আসল ছায়া ব্যতীত ১ গুণ পূর্ণ হলেই আসরের ওয়াক্ত শুরু হয়ে যায়।',
    },
    sharedNoteBn:
        'অ্যাপে আপনি যে মাজহাব নির্বাচন করবেন, নামাজের সময়সূচির আসর ওয়াক্ত স্বয়ংক্রিয়ভাবে সেই অনুযায়ী নির্ধারিত হবে।',
  ),
  MadhhabRulingTopic(
    id: 'hand_placement',
    categoryBn: 'নামাজ',
    titleBn: 'নামাজে কিয়ামে হাত বাঁধার নিয়ম',
    subtitleBn: 'তাকবীরে তাহরীমার পর হাত কোথায় রাখা সুন্নাহ',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'পুরুষদের জন্য ডান হাত বাম হাতের উপর রেখে নাভির নিচে বাঁধা সুন্নাহ (সুনানে আবু দাউদ ৭৫৬); আর নারীদের জন্য বুকের উপর রাখা উত্তম।',
      IslamicMadhhab.shafii:
          'ডান হাত বাম হাতের কব্জির উপর রেখে বুকের নিচে ও নাভির উপরে বাঁধা সুন্নাহ।',
      IslamicMadhhab.maliki:
          'মালিকী মাজহাবের প্রসিদ্ধ মতে ফরজ নামাজে হাত ছেড়ে রাখা (সাদল) অনুমোদিত ও প্রচলিত, তবে বুকের নিচে হাত বাঁধাও সহীহ হাদিসসম্মত ও জায়েয।',
      IslamicMadhhab.hanbali:
          'প্রসিদ্ধ মতে নাভির নিচে হাত বাঁধা উত্তম; তবে নাভির উপরে বা বুকের উপর বাঁধার মতও হাম্বলী ফিকহে বর্ণিত রয়েছে।',
    },
    sharedNoteBn:
        'হাত বাঁধা নামাজের সুন্নাহ ও আদব—ফরজ নয়। চার ইমামের যেকোনো সুন্নাহ পদ্ধতি অনুসরণে নামাজ পরিপূর্ণ শুদ্ধ হয়।',
  ),
  MadhhabRulingTopic(
    id: 'fatiha_behind_imam',
    categoryBn: 'নামাজ',
    titleBn: 'ইমামের পেছনে সূরা ফাতিহা পাঠ',
    subtitleBn: 'জামাতে মুক্তাদির কিরাআতের বিধান',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'জামাতে ইমামের কিরাআতই মুক্তাদির জন্য যথেষ্ট; তাই জেহরী (সশব্দ) ও সির্রী (নীরব) উভয় নামাজে মুক্তাদি চুপ থেকে মনোযোগ সহকারে ইমামের কিরাআত শুনবে। (সূরা আরাফ ৭:২০৪)',
      IslamicMadhhab.shafii:
          'ইমাম, মুক্তাদি ও একাকী—সবার জন্যই প্রতি রাকাতে সূরা ফাতিহা পাঠ করা ফরজ (রুকন), জেহরী ও সির্রী উভয় নামাজেই। (সহীহ বুখারী ৭৫৬)',
      IslamicMadhhab.maliki:
          'জেহরী নামাজে ইমামের কিরাআত মনোযোগ দিয়ে শুনবে এবং ফাতিহা পড়বে না; তবে সির্রী (যোহর-আসর) নামাজে মুক্তাদির জন্য চুপিচুপি ফাতিহা পড়া মুস্তাহাব।',
      IslamicMadhhab.hanbali:
          'জেহরী নামাজে ইমামের তেলাওয়াত চুপ করে শুনবে; আর সির্রী নামাজে এবং জেহরী নামাজে ইমামের নীরব বিরতিতে মুক্তাদির ফাতিহা পড়া মুস্তাহাব।',
    },
    sharedNoteBn:
        'উভয় মতের পেছনেই শক্তিশালী কুরআন ও সহীহ হাদিসের দলিল রয়েছে; তাই জামাতে শৃঙ্খলা ও আন্তরিক শ্রদ্ধা বজায় রাখা জরুরি।',
  ),
  MadhhabRulingTopic(
    id: 'ameen_aloud',
    categoryBn: 'নামাজ',
    titleBn: 'সূরা ফাতিহা শেষে "আমীন" বলা',
    subtitleBn: 'নীরবে বনাম সশব্দে আমীন বলার বিধান',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'ইমাম ও মুক্তাদি সবার জন্য অনুচ্চস্বরে (নীরবে) "আমীন" বলা সুন্নাহ; কারণ আমীন একটি দোয়া। (তিরমিযী ২৪৮)',
      IslamicMadhhab.shafii:
          'জেহরী নামাজে ইমাম ও মুক্তাদি সবার জন্য সশব্দে "আমীন" বলা সুন্নাহ। (সহীহ বুখারী ৭৮০)',
      IslamicMadhhab.maliki:
          'ইমাম ও মুক্তাদি অনুচ্চস্বরে (নীরবে) "আমীন" বলবেন।',
      IslamicMadhhab.hanbali:
          'জেহরী নামাজে ইমাম ও মুক্তাদি সশব্দে "আমীন" বলবেন, আর সির্রী নামাজে নীরবে বলবেন।',
    },
    sharedNoteBn:
        'সশব্দে বা নীরবে—উভয়ভাবেই আমীন বলা সুন্নাহ ও বরকতময়; এ নিয়ে মসজিদে বিবাদ করা উচিত নয়।',
  ),
  MadhhabRulingTopic(
    id: 'raf_ul_yadain',
    categoryBn: 'নামাজ',
    titleBn: 'রফউল ইয়াদাইন (হাত উত্তোলন)',
    subtitleBn: 'নামাজে তাকবীরের সময় হাত তোলার স্থানসমূহ',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'কেবল তাকবীরে তাহরীমা (প্রথম তাকবীর), বিতর নামাজে দোয়া কুনুতের আগে এবং ঈদের অতিরিক্ত তাকবীরগুলোতে হাত তোলা সুন্নাহ। (সুনানে তিরমিযী ২৫৭)',
      IslamicMadhhab.shafii:
          'চারটি স্থানে হাত তোলা সুন্নাহ: (১) তাকবীরে তাহরীমায়, (২) রুকুতে যাওয়ার সময়, (৩) রুকু থেকে ওঠার সময় এবং (৪) ২য় রাকাতের তাশাহহুদ শেষে ৩য় রাকাতে দাঁড়ানোর সময়। (সহীহ বুখারী ৭৩৯)',
      IslamicMadhhab.maliki:
          'প্রসিদ্ধ মতে শুধু তাকবীরে তাহরীমায় হাত তোলা সুন্নাহ।',
      IslamicMadhhab.hanbali:
          'তাকবীরে তাহরীমা, রুকুতে যাওয়া এবং রুকু থেকে ওঠার সময় হাত তোলা সুন্নাহ। (সহীহ বুখারী ৭৩৫)',
    },
    sharedNoteBn:
        'তাকবীরে তাহরীমায় হাত তোলার ব্যাপারে চার মাজহাবই একমত; বাকি স্থানগুলোতে আমল করা বা না করা—উভয়েই নামাজ সহীহ হয়।',
  ),
  MadhhabRulingTopic(
    id: 'witr_qunoot',
    categoryBn: 'বিতর ও দোয়া',
    titleBn: 'বিতর নামাজ ও দোয়া কুনুতের পদ্ধতি',
    subtitleBn: 'বিতরের হুকুম, রাকাত সংখ্যা ও কুনুত পড়ার স্থান',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'বিতর নামাজ ওয়াজিব। এটি ৩ রাকাত এক সালামে আদায় করতে হয়। ৩য় রাকাতে সূরা মিলানোর পর হাত তুলে তাকবীর বলে রুকুর আগে দোয়া কুনুত পড়তে হয়।',
      IslamicMadhhab.shafii:
          'বিতর সুন্নাতে মুয়াক্কাদাহ। সর্বনিম্ন ১ রাকাত, পূর্ণাঙ্গ ৩ রাকাত (২+১ সালামে পড়া উত্তম)। রমজানের শেষার্ধে রুকুর পর দোয়া কুনুত পড়া সুন্নাহ।',
      IslamicMadhhab.maliki:
          'বিতর সুন্নাতে মুয়াক্কাদাহ; ২ রাকাত শাফআ ও আলাদা ১ রাকাত বিতর আদায় করা উত্তম। বিতরে কুনুত পড়া হয় না।',
      IslamicMadhhab.hanbali:
          'বিতর সুন্নাতে মুয়াক্কাদাহ; ১, ৩ বা ততোধিক বিজোড় রাকাত পড়া যায় (২+১ উত্তম)। ৩য় রাকাতে রুকুর পর হাত তুলে দোয়া কুনুত পড়া সুন্নাহ।',
    },
    sharedNoteBn:
        'রাসূলুল্লাহ ﷺ সফরে ও মুকিম অবস্থায় কখনোই বিতর নামাজ ছাড়তেন না।',
  ),
  MadhhabRulingTopic(
    id: 'fajr_qunoot',
    categoryBn: 'বিতর ও দোয়া',
    titleBn: 'ফজরের নামাজে দোয়া কুনুত',
    subtitleBn: 'প্রতিদিন বনাম কেবল বিপদকালে (কুনুতে নাযেলাহ)',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'স্বাভাবিক অবস্থায় ফজরের নামাজে দোয়া কুনুত পড়া হয় না; তবে মুসলিম উম্মাহর বড় বিপর্যয়ের সময় ইমাম কুনুতে নাযেলাহ পাঠ করতে পারেন।',
      IslamicMadhhab.shafii:
          'ফজরের ২য় রাকাতে রুকু থেকে ওঠার পর প্রতিদিন দোয়া কুনুত ("আল্লাহুম্মাহদিনী ফীমান হাদাইত...") পড়া সুন্নাতে মুয়াক্কাদাহ।',
      IslamicMadhhab.maliki:
          'ফজরের ২য় রাকাতে রুকুর আগে নীরবে দোয়া কুনুত পড়া মুস্তাহাব।',
      IslamicMadhhab.hanbali:
          'স্বাভাবিক অবস্থায় ফজরে কুনুত পড়া হয় না; কেবল উম্মাহর মহাবিপদে কুনুতে নাযেলাহ পড়া সুন্নাহ।',
    },
    sharedNoteBn:
        'কোনো মসজিদে ইমাম ফজরে কুনুত পড়লে পেছনে দাঁড়িয়ে চুপচাপ আমীন বলা উত্তম আদব।',
  ),
  MadhhabRulingTopic(
    id: 'wudu_nullifiers',
    categoryBn: 'ওযু ও পবিত্রতা',
    titleBn: 'ওযু ভঙ্গের প্রধান কারণসমূহ',
    subtitleBn: 'রক্ত প্রবাহিত হওয়া, স্পর্শ ও ঘুমের বিধান',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'শরীরের যেকোনো স্থান থেকে রক্ত বা পুঁজ বের হয়ে গড়িয়ে পড়লে, মুখ ভরে বমি হলে এবং রুকু-সিজদাযুক্ত নামাজে অট্টহাসি দিলে ওযু ভেঙে যায়। স্ত্রীকে কেবল স্পর্শ করলে ওযু ভাঙে না।',
      IslamicMadhhab.shafii:
          'রক্ত বের হলে বা বমি হলে ওযু ভাঙে না; তবে কোনো আড়াল ছাড়া পরনারী (যার সাথে বিবাহ বৈধ, স্ত্রীসহ) স্পর্শ করলে এবং সরাসরি লজ্জাস্থান স্পর্শ করলে ওযু ভেঙে যায়।',
      IslamicMadhhab.maliki:
          'রক্ত বা বমিতে ওযু ভাঙে না; তবে কামভাব (শাহওয়াত) সহকারে স্ত্রীকে স্পর্শ করলে ওযু ভেঙে যায়, স্বাভাবিক স্পর্শে ভাঙে না।',
      IslamicMadhhab.hanbali:
          'অতিরিক্ত রক্ত প্রবাহিত হলে ওযু ভাঙে না (তবে ধুয়ে নেওয়া জরুরি), কামভাবসহ স্পর্শ করলে ওযু ভাঙে এবং উটের গোশত খেলে ওযু করতে হয় (সহীহ মুসলিম ৩৬০)।',
    },
    sharedNoteBn:
        'প্রস্রাব-পায়খানা, বায়ু নির্গমন, গভীর ঘুম এবং জ্ঞান হারানো—এসব কারণে ওযু ভঙ্গের ব্যাপারে চার মাজহাবই সম্পূর্ণ একমত।',
  ),
  MadhhabRulingTopic(
    id: 'janazah_rulings',
    categoryBn: 'জানাজা ও যাকাত',
    titleBn: 'জানাজার নামাজের নিয়মাবলি',
    subtitleBn: 'তাকবীর সংখ্যা, প্রথম তাকবীরের পর পাঠ ও সালাম',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          '৪ তাকবীর; ১ম তাকবীরের পর সানা (সুবহানাকা আল্লাহুম্মা...), ২য় তাকবীরের পর দরূদে ইবরাহীম, ৩য় তাকবীরের পর মাইয়্যিতের দোয়া এবং ৪র্থ তাকবীরের পর দুই দিকে সালাম ফেরানো।',
      IslamicMadhhab.shafii:
          '৪ তাকবীর; ১ম তাকবীরের পর সূরা ফাতিহা পড়া ফরজ, ২য় তাকবীরের পর দরূদ, ৩য় তাকবীরের পর মাইয়্যিতের দোয়া এবং ৪র্থ তাকবীরের পর সালাম। প্রতি তাকবীরে হাত তোলা সুন্নাহ।',
      IslamicMadhhab.maliki:
          '৪ তাকবীর; ১ম তাকবীরের পর মাইয়্যিতের জন্য দোয়া ও প্রশংসা (ফাতিহা জরুরি নয়) এবং ৪র্থ তাকবীরের পর ডান দিকে একবার সালাম ফেরানো।',
      IslamicMadhhab.hanbali:
          '৪ তাকবীর; ১ম তাকবীরের পর সূরা ফাতিহা, ২য় তাকবীরের পর দরূদ, ৩য় তাকবীরের পর দোয়া, ৪র্থ তাকবীরের পর ডান দিকে একবার সালাম ফেরানো।',
    },
    sharedNoteBn:
        'জানাজার নামাজ ফরজে কিফায়া এবং এতে কোনো রুকু বা সিজদা নেই—এতে চার মাজহাব একমত।',
  ),
  MadhhabRulingTopic(
    id: 'zakat_fitrah',
    categoryBn: 'জানাজা ও যাকাত',
    titleBn: 'যাকাত ও সাদাকাতুল ফিতর',
    subtitleBn: 'ব্যবহৃত স্বর্ণালংকারের যাকাত ও নগদ অর্থে ফিতরা',
    rulingsBn: {
      IslamicMadhhab.hanafi:
          'নিসাব পরিমাণ (৭.৫ ভরি স্বর্ণ বা ৫২.৫ ভরি রূপা) হলে নারীদের ব্যবহৃত স্বর্ণালংকারের উপরও যাকাত ফরজ। সাদাকাতুল ফিতর খাদ্যশস্য বা তার নগদ মূল্য—উভয়ভাবেই আদায় করা বৈধ ও গরিবদের জন্য সহজতর।',
      IslamicMadhhab.shafii:
          'স্বাভাবিক ব্যবহারের স্বর্ণালংকারের উপর যাকাত ফরজ নয় (তবে সঞ্চয়ের উদ্দেশ্যে হলে ফরজ)। ফিতরা স্থানীয় প্রধান খাদ্যশস্য (যেমন চাল ১ সা\') দিয়ে আদায় করা বাধ্যতামূলক।',
      IslamicMadhhab.maliki:
          'ব্যবহৃত বৈধ অলংকারের যাকাত ফরজ নয়। ফিতরা দেশের প্রধান খাদ্যশস্য (১ সা\') দিয়ে আদায় করতে হয়।',
      IslamicMadhhab.hanbali:
          'অধিকাংশ হাম্বলী ফকীহের মতে ব্যবহৃত অলংকারের যাকাত ফরজ নয়; তবে ইমাম আহমাদের একটি বর্ণনা অনুযায়ী সতর্কতাবশত দেওয়া উত্তম। ফিতরা খাদ্যশস্যে দেওয়া সুন্নাহ।',
    },
    sharedNoteBn:
        'নিসাব পূর্ণ হয়ে এক চন্দ্রবছর অতিক্রান্ত হলে ২.৫% যাকাত আদায় ফরজ—এতে সকল ইমাম একমত।',
  ),
];
