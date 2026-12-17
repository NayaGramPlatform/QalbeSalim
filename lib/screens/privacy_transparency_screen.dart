import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/content_manifest.dart';
import '../services/azan_manager_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class _TransparencyItem {
  final int number;
  final IconData icon;
  final Color color;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;

  const _TransparencyItem({
    required this.number,
    required this.icon,
    required this.color,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
  });

  String get title => QalbeLocaleService.isBengali ? titleBn : titleEn;
  String get body => QalbeLocaleService.isBengali ? bodyBn : bodyEn;
}

class PrivacyTransparencyScreen extends StatefulWidget {
  const PrivacyTransparencyScreen({super.key});

  @override
  State<PrivacyTransparencyScreen> createState() => _PrivacyTransparencyScreenState();
}

class _PrivacyTransparencyScreenState extends State<PrivacyTransparencyScreen> {
  static const List<_TransparencyItem> _sections = [
    _TransparencyItem(
      number: 1,
      icon: Icons.favorite_rounded,
      color: QalbePalette.royalBlue,
      titleEn: '1. Our Mission & Vision',
      titleBn: '১. আমাদের লক্ষ্য ও ভিশন',
      bodyEn:
          'Qalbe Salim (قلب سليم — "A Sound, Peaceful Heart") is built to serve Muslims worldwide with a calm, distraction-free, ad-free Islamic companion grounded in authentic knowledge, everyday worship tools, and strict respect for user privacy.',
      bodyBn:
          'ক্বালবে সালীম (قلب سليم — প্রশান্ত ও পবিত্র হৃদয়) তৈরি হয়েছে বিশ্বের সকল মুসলিমের জন্য একটি শান্ত, বিজ্ঞাপনমুক্ত ও নির্ভরযোগ্য ইসলামি সঙ্গী হিসেবে—যেখানে সহীহ জ্ঞান, দৈনন্দিন ইবাদতের সহায়ক টুল এবং সর্বোচ্চ প্রাইভেসি নিশ্চিত করা হয়।',
    ),
    _TransparencyItem(
      number: 2,
      icon: Icons.auto_stories_rounded,
      color: QalbePalette.cyan,
      titleEn: '2. Purpose of Qalbe Salim',
      titleBn: '২. ক্বালবে সালীমের উদ্দেশ্য',
      bodyEn:
          'Provide offline-first access to the 114 Surahs of the Holy Quran, curated Sahih Hadith, Duas, Prayer & Hijri schedules, Qibla compass, Digital Tasbih, Muezzin Azan library, and personal spiritual self-accountability tools in 28+ languages.',
      bodyBn:
          '১১৪ সূরার পবিত্র কোরআন, সহীহ হাদিস, দোয়া-মুনাজাত, নামাজ ও হিজরি সময়সূচি, কিবলা কম্পাস, ডিজিটাল তাসবিহ, মুয়াজ্জিন আযান লাইব্রেরি এবং আত্মশুদ্ধির টুলগুলো ২৮+ ভাষায় অফলাইন-ফার্স্টভাবে পৌঁছে দেওয়া।',
    ),
    _TransparencyItem(
      number: 3,
      icon: Icons.verified_user_rounded,
      color: QalbePalette.emerald,
      titleEn: '3. Privacy Policy',
      titleBn: '৩. প্রাইভেসি পলিসি',
      bodyEn:
          'Qalbe Salim is designed as a 100% local-first application covered by independent Policy Revision QS-PRV-2.0. It requires no account signup, contains zero advertising SDKs, zero third-party analytics trackers, and never transmits your personal diary, bookmarks, prayer streaks, or PIN to any server.',
      bodyBn:
          'ক্বালবে সালীম ১০০% লোকাল-ফার্স্ট অ্যাপ, যা স্বতন্ত্র প্রাইভেসি পলিসি ভার্সন QS-PRV-2.0 দ্বারা সুরক্ষিত। এতে কোনো অ্যাকাউন্ট লগইন, বিজ্ঞাপন SDK বা ট্র্যাকার নেই। আপনার গোপন ডায়েরি, বুকমার্ক, নামাজের হিসাব বা পিন কখনোই কোনো সার্ভারে পাঠানো হয় না।',
    ),
    _TransparencyItem(
      number: 4,
      icon: Icons.storage_rounded,
      color: QalbePalette.royalBlue,
      titleEn: '4. Data Collection & Usage (Audited)',
      titleBn: '৪. ডেটা সংগ্রহ ও ব্যবহার (অডিটকৃত)',
      bodyEn:
          '• Stored ONLY locally on your device (SharedPreferences & private app files): selected language, world city/timezone coordinates (for offline 5-waqt, Sehri, Iftar & Tahajjud astronomy), prayer checklist, tasbih counters, bookmarks, private diary notes, SHA-256 hashed optional PIN, 3 local notification channel alerts, and user-downloaded Quran/Azan audio.\n• External network calls: ONLY when you explicitly stream or download Quran recitation audio (EveryAyah / Islamic Network) or Azan recordings (IslamCan / Aladhan CDN). No personal identifiers are attached.',
      bodyBn:
          '• শুধুমাত্র আপনার ফোনের লোকাল স্টোরেজে সংরক্ষিত হয়: নির্বাচিত ভাষা, শহরের টাইমজোন (অফলাইন ৫ ওয়াক্ত, সাহরি, ইফতার ও তাহাজ্জুদ গণনার জন্য), নামাজ ও তাসবিহ কাউন্টার, বুকমার্ক, গোপন ডায়েরি, SHA-256 হ্যাশকৃত পিন, ৩ ধরনের লোকাল নোটিফিকেশন ও ডাউনলোড করা কোরআন/আযান অডিও।\n• ইন্টারনেট ব্যবহার: কেবল তখনই যখন আপনি নিজ ইচ্ছায় কোরআন তেলাওয়াত বা আযান অডিও স্ট্রিম/ডাউনলোড করেন। কোনো ব্যক্তিগত তথ্য পাঠানো হয় না।',
    ),
    _TransparencyItem(
      number: 5,
      icon: Icons.lock_rounded,
      color: QalbePalette.violet,
      titleEn: '5. Data Security',
      titleBn: '৫. ডেটা নিরাপত্তা',
      bodyEn:
          '• Optional 4-digit App Lock PIN is stored locally as a salted SHA-256 hash (never plain text), with Android Biometric authentication support.\n• Optional Screenshot & Screen Recording Shield uses Android FLAG_SECURE.\n• AndroidManifest sets android:allowBackup="false" so private diary notes are not silently uploaded to cloud backups.\n• All optional audio downloads use HTTPS.',
      bodyBn:
          '• ৪ সংখ্যার অ্যাপ লক পিন সল্টেড SHA-256 হ্যাশ হিসেবে নিরাপদে ফোনে সংরক্ষিত হয় এবং বায়োমেট্রিক আনলক সমর্থন করে।\n• স্ক্রিনশট ও স্ক্রিন রেকর্ডিং সুরক্ষার জন্য Android FLAG_SECURE ব্যবহার করা হয়েছে।\n• android:allowBackup="false" থাকায় ব্যক্তিগত ডায়েরি ক্লাউডে ব্যাকআপ হয় না।\n• সকল অডিও ডাউনলোড নিরাপদ HTTPS-এর মাধ্যমে হয়।',
    ),
    _TransparencyItem(
      number: 6,
      icon: Icons.admin_panel_settings_rounded,
      color: QalbePalette.cyan,
      titleEn: '6. Permissions Explanation (Exact Manifest Audit)',
      titleBn: '৬. পারমিশনের ব্যাখ্যা (ম্যানিফেস্ট অডিট)',
      bodyEn:
          'Requested permissions:\n• INTERNET & ACCESS_NETWORK_STATE — strictly for optional user-triggered Quran & Azan audio streaming/downloads.\n• POST_NOTIFICATIONS — to deliver prayer times, pre-prayer alerts, and daily Quran/Hadith/Tasbih reminders.\n• FOREGROUND_SERVICE & FOREGROUND_SERVICE_MEDIA_PLAYBACK — for smooth background Quran audio playback with lock-screen media controls.\n• VIBRATE & WAKE_LOCK — for Tasbih haptic feedback and uninterrupted audio/reminder delivery.\n• ACCESS_COARSE_LOCATION (Optional, User-Triggered Only) — only when you tap Detect Location to select your nearest city for prayer times; never tracked in the background.\n• RECEIVE_BOOT_COMPLETED — strictly to restore your scheduled prayer, Jumu\'ah, and worship reminders after device reboot.\n• USE_BIOMETRIC — for optional fingerprint/face unlock of your private diary.\n\nNOT requested: Precise GPS/Fine Location, Contacts, Camera, Microphone, or Advertising ID (AD_ID).',
      bodyBn:
          'ব্যবহৃত পারমিশনসমূহ:\n• INTERNET ও ACCESS_NETWORK_STATE — কেবল আপনার অনুরোধকৃত কোরআন ও আযান অডিও শোনা/ডাউনলোডের জন্য।\n• POST_NOTIFICATIONS — নামাজের ওয়াক্ত, ওয়াক্ত-পূর্ব সতর্কতা ও দৈনিক কোরআন/হাদিস/তাসবিহ রিমাইন্ডারের জন্য।\n• FOREGROUND_SERVICE_MEDIA_PLAYBACK — লক-স্ক্রিন কন্ট্রোলসহ ব্যাকগ্রাউন্ডে কোরআন তেলাওয়াত চালানোর জন্য।\n• VIBRATE ও WAKE_LOCK — তাসবিহ হ্যাপটিক ভাইব্রেশন ও নিরবচ্ছিন্ন অডিওর জন্য।\n• ACCESS_COARSE_LOCATION (ঐচ্ছিক, কেবল আপনার ট্যাপে) — নামাজের সময়ের জন্য নিকটতম শহর শনাক্ত করতে; ব্যাকগ্রাউন্ডে কখনোই লোকেশন ট্র্যাক করা হয় না।\n• RECEIVE_BOOT_COMPLETED — ফোন রিস্টার্টের পর আপনার সেট করা নামাজ, জুমআ ও ইবাদতের রিমাইন্ডার পুনরায় চালু রাখার জন্য।\n• USE_BIOMETRIC — ঐচ্ছিক ফিঙ্গারপ্রিন্ট/ফেস লকের জন্য।\n\nযেসব পারমিশন কখনোই নেওয়া হয় না: সুনির্দিষ্ট GPS/Fine Location, কন্টাক্টস, ক্যামেরা, মাইক্রোফোন ও অ্যাড আইডি (AD_ID)।',
    ),
    _TransparencyItem(
      number: 7,
      icon: Icons.delete_sweep_rounded,
      color: Color(0xFFDC2626),
      titleEn: '7. Account & Data Deletion',
      titleBn: '৭. অ্যাকাউন্ট ও ডেটা মুছে ফেলা',
      bodyEn:
          'Because Qalbe Salim stores no cloud account or server profile, you hold complete ownership of your data. You can clear downloaded audio caches or permanently wipe all local notes, bookmarks, counters, and preferences at any time using the buttons below—or simply by uninstalling the app.',
      bodyBn:
          'ক্বালবে সালীমে কোনো ক্লাউড অ্যাকাউন্ট বা সার্ভার প্রোফাইল না থাকায় আপনার সকল ডেটার পূর্ণ নিয়ন্ত্রণ আপনার হাতেই। নিচের বাটন ব্যবহার করে যেকোনো সময় অডিও ক্যাশ বা সকল লোকাল ডেটা স্থায়ীভাবে মুছে ফেলতে পারবেন।',
    ),
    _TransparencyItem(
      number: 8,
      icon: Icons.copyright_rounded,
      color: QalbePalette.royalBlue,
      titleEn: '8. Copyright & Intellectual Property',
      titleBn: '৮. কপিরাইট ও মেধাস্বত্ব',
      bodyEn:
          'The Qalbe Salim application interface, original code, layout architecture, and visual branding are developed under the Qalbe Salim / NayaGram Labs open Islamic project. The Holy Quran text and classical Islamic heritage texts belong to the Ummah and are not claimed as proprietary.\n\nPublisher Note: Formal corporate registration or trademark numbers are intentionally not claimed here until confirmed by the publisher.',
      bodyBn:
          'ক্বালবে সালীম অ্যাপের ডিজাইন, মূল সোর্স কোড ও ব্র্যান্ডিং Qalbe Salim / NayaGram Labs ওপেন ইসলামি প্রজেক্টের অধীনে নির্মিত। পবিত্র কোরআনের আরবি টেক্সট ও সহীহ হাদিসের মূল উৎস উম্মাহর সম্পদ এবং কোনো ব্যক্তিগত কপিরাইট দাবি করা হয় না।',
    ),
    _TransparencyItem(
      number: 9,
      icon: Icons.extension_rounded,
      color: QalbePalette.emerald,
      titleEn: '9. Third-Party Content & Licensing',
      titleBn: '৯. থার্ড-পার্টি কনটেন্ট ও লাইসেন্স',
      bodyEn:
          'Built with open-source technologies including Flutter (BSD-3-Clause), AndroidX Media3 ExoPlayer (Apache 2.0), Shared Preferences & Local Auth plugins (BSD), and system/Noto Sans Bengali typography fallbacks. All third-party libraries remain property of their respective authors.',
      bodyBn:
          'অ্যাপটি নির্মাণে ব্যবহৃত ওপেন-সোর্স প্রযুক্তি: Flutter (BSD-3-Clause), AndroidX Media3 ExoPlayer (Apache 2.0), Shared Preferences ও Local Auth প্লাগইন এবং Noto Sans Bengali ফন্ট সাপোর্ট।',
    ),
    _TransparencyItem(
      number: 10,
      icon: Icons.menu_book_rounded,
      color: QalbePalette.cyan,
      titleEn: '10. Quran and Hadith Sources',
      titleBn: '১০. কোরআন ও হাদিসের উৎস',
      bodyEn:
          '• Holy Quran: Uthmani Arabic script covering all 114 Surahs with Bengali and multi-language translation datasets and word-by-word meanings.\n• Hadith & Duas: Curated selections referencing Sahih al-Bukhari, Sahih Muslim, Sunan Abi Dawud, Jami at-Tirmidhi, and Riyad as-Salihin.\n• Note: Translations are study aids; original Arabic Quranic verses and authentic Arabic Hadith are always preserved unmodified. Please report any typographical error for scholarly review.',
      bodyBn:
          '• পবিত্র কোরআন: ১১৪ সূরার উসমানী আরবি টেক্সট, বাংলা ও আন্তর্জাতিক অনুবাদ এবং শব্দে শব্দে অর্থ।\n• হাদিস ও দোয়া: সহীহ বুখারী, সহীহ মুসলিম, সুনানে আবু দাউদ, জামে তিরমিযী ও রিয়াদুস সালেহীন-এর রেফারেন্সসহ সংকলন।\n• মূল আরবি আয়াত ও হাদিস সর্বদা অবিকৃত রাখা হয়। কোনো মুদ্রণজনিত ত্রুটি চোখে পড়লে অনুগ্রহ করে রিপোর্ট করুন।',
    ),
    _TransparencyItem(
      number: 11,
      icon: Icons.graphic_eq_rounded,
      color: QalbePalette.violet,
      titleEn: '11. Audio Recording Credits',
      titleBn: '১১. অডিও রেকর্ডিং ক্রেডিট',
      bodyEn:
          '• Quran Recitations: Verified ayah-by-ayah streams provided via EveryAyah public Islamic recitation archives (Alafasy, Abdul Basit, Al-Husary, As-Sudais, Al-Muaiqly, Al-Minshawy).\n• Muezzin Azan Library: Public Islamic Azan recordings hosted by IslamCan and Aladhan CDN, plus optional local audio files chosen by the user.\n• Qalbe Salim does not use AI voice cloning and does not imply personal endorsement by any reciter or masjid.',
      bodyBn:
          '• কোরআন তেলাওয়াত: EveryAyah পাবলিক ইসলামি আর্কাইভ থেকে আয়াতভিত্তিক ভেরিফায়েড তেলাওয়াত।\n• মুয়াজ্জিন আযান লাইব্রেরি: IslamCan ও Aladhan CDN-এর পাবলিক ইসলামি আযান রেকর্ডিং এবং ব্যবহারকারীর নিজস্ব ফোনের অডিও।\n• কোনো AI ভয়েস ক্লোনিং ব্যবহার করা হয়নি।',
    ),
    _TransparencyItem(
      number: 12,
      icon: Icons.support_agent_rounded,
      color: QalbePalette.royalBlue,
      titleEn: '12. Contact & Support',
      titleBn: '১২. যোগাযোগ ও সাপোর্ট',
      bodyEn:
          'Maintained by: Qalbe Salim / NayaGram Labs\nPackage ID: org.nayagram.qalbesalim\nVersion: v${QalbeBuildManifest.appVersion} (Build ${QalbeBuildManifest.buildNumber})\nOfficial Email: alorpoth.family@gmail.com\nTelegram: https://t.me/QalbeSalimOfficial\nYouTube: https://youtube.com/@qalbesalimofficial',
      bodyBn:
          'পরিচালনায়: Qalbe Salim / NayaGram Labs\nপ্যাকেজ আইডি: org.nayagram.qalbesalim\nভার্সন: v${QalbeBuildManifest.appVersion} (বিল্ড ${QalbeBuildManifest.buildNumber})\nঅফিশিয়াল ইমেইল: alorpoth.family@gmail.com\nটেলিগ্রাম চ্যানেল: https://t.me/QalbeSalimOfficial\nইউটিউব চ্যানেল: https://youtube.com/@qalbesalimofficial',
    ),
    _TransparencyItem(
      number: 13,
      icon: Icons.gavel_rounded,
      color: QalbePalette.violet,
      titleEn: '13. Terms of Use',
      titleBn: '১৩. ব্যবহারের শর্তাবলি',
      bodyEn:
          'Qalbe Salim is provided free of charge for personal, non-commercial religious education and daily worship assistance. Prayer times and Qibla bearings are computed mathematically from your selected city coordinates and device sensors; please cross-check with your local masjid when needed.',
      bodyBn:
          'ক্বালবে সালীম ব্যক্তিগত ও অবাণিজ্যিক দ্বীনি শিক্ষা ও ইবাদতের সহায়তার জন্য সম্পূর্ণ বিনামূল্যে প্রদান করা হয়। নামাজের সময়সূচি ও কিবলা গাণিতিক সূত্রে ও ফোনের সেন্সরে নির্ণীত হয়—প্রয়োজনে স্থানীয় মসজিদের সময়ের সাথে মিলিয়ে নিন।',
    ),
  ];

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: QalbePalette.royalBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(msg, style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Future<void> _clearAudioCaches() async {
    QalbeNativeBridge.playSound('click');
    await QalbeNativeBridge.clearAllQuranAudioCache();
    await AzanManagerService.clearAllDownloaded();
    _snack(QalbeLocaleService.tr('সকল ডাউনলোড করা অডিও ক্যাশ পরিষ্কার হয়েছে।', 'All downloaded audio caches cleared.'));
  }

  Future<void> _confirmResetAllLocalData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          QalbeLocaleService.t('privacy_reset_data'),
          style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        content: Text(
          QalbeLocaleService.t('privacy_reset_confirm'),
          style: qalbeBnStyle(fontSize: 13.2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(QalbeLocaleService.t('cancel'), style: qalbeBnStyle()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(QalbeLocaleService.t('reset'), style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final p = await SharedPreferences.getInstance();
    await p.clear();
    await QalbeNativeBridge.clearAllQuranAudioCache();
    await AzanManagerService.clearAllDownloaded();
    _snack(QalbeLocaleService.tr('সকল লোকাল ডেটা সফলভাবে রিসেট করা হয়েছে।', 'All local device data has been reset.'));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.t('privacy_center_short'),
            style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            // Hero Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: QalbePlatformPrefs.activeHeroGradient,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset('assets/images/qalbe_salim_logo.png', width: 46, height: 46),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.t('privacy_center_title'),
                              style: qalbeBnStyle(
                                color: Colors.white,
                                fontSize: 15.2,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'v${QalbeBuildManifest.appVersion} (Build ${QalbeBuildManifest.buildNumber}) · Policy QS-PRV-2.0',
                              style: qalbeBnStyle(
                                color: const Color(0xFFBAE6FD),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, color: Color(0xFFA7F3D0), size: 17),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            QalbeLocaleService.t('privacy_zero_tracking'),
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 11.6,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // All 13 Audited Sections (Collapsible Clean Cards)
            ..._sections.map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: qalbeCardDecoration(isDark),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: s.number <= 4 || s.number == 6,
                      tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: s.color.withValues(alpha: isDark ? 0.22 : 0.10),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(s.icon, color: s.color, size: 19),
                      ),
                      title: Text(
                        s.title,
                        style: qalbeBnStyle(
                          fontSize: 13.8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            s.body,
                            style: qalbeBnStyle(
                              fontSize: 12.6,
                              height: 1.52,
                              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),

            const SizedBox(height: 8),
            // Real Data Control Actions
            Container(
              padding: const EdgeInsets.all(15),
              decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.royalBlue.withValues(alpha: 0.3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      QalbeNativeBridge.playSound('click');
                      QalbeNativeBridge.openExternalUrl(
                        'https://nayagramplatform.github.io/PrivacyArticleCenter/qalbe-salim/',
                      );
                    },
                    icon: const Icon(Icons.public_rounded, size: 18),
                    label: Text(
                      QalbeLocaleService.tr(
                        'অনলাইন প্রাইভেসি পলিসি পেজ খুলুন (QS-PRV-2.0)',
                        'Open Online Privacy Policy (QS-PRV-2.0)',
                      ),
                      style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: QalbePalette.emerald,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                    ),
                  ),
                  const SizedBox(height: 9),
                  OutlinedButton.icon(
                    onPressed: _clearAudioCaches,
                    icon: const Icon(Icons.cleaning_services_rounded, size: 18),
                    label: Text(QalbeLocaleService.t('privacy_clear_cache'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: QalbePalette.royalBlue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                    ),
                  ),
                  const SizedBox(height: 9),
                  ElevatedButton.icon(
                    onPressed: _confirmResetAllLocalData,
                    icon: const Icon(Icons.delete_forever_rounded, size: 18),
                    label: Text(
                      QalbeLocaleService.t('privacy_reset_data'),
                      style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
