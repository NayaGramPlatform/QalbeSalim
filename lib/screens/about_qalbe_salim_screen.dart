import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/content_manifest.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'privacy_transparency_screen.dart';

class AboutQalbeSalimScreen extends StatelessWidget {
  const AboutQalbeSalimScreen({super.key});

  static const String kEmail = 'alorpoth.family@gmail.com';
  static const String kTelegramUrl = 'https://t.me/QalbeSalimOfficial';
  static const String kYoutubeUrl = 'https://youtube.com/@qalbesalimofficial?si=f6LLrB7v1XzA00ZQ';
  static const String kPlayStoreMarket = 'market://details?id=org.nayagram.qalbesalim';
  static const String kPlayStoreWeb = 'https://play.google.com/store/apps/details?id=org.nayagram.qalbesalim';

  void _toast(BuildContext context, String msg) {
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

  Future<void> _openUrl(BuildContext context, String url, {String? fallbackCopy}) async {
    QalbeNativeBridge.playSound('click');
    final ok = await QalbeNativeBridge.openExternalUrl(url);
    if (!ok && fallbackCopy != null && context.mounted) {
      await Clipboard.setData(ClipboardData(text: fallbackCopy));
      if (context.mounted) {
        _toast(context, QalbeLocaleService.t('copied_to_clipboard'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.t('about_title'),
            style: qalbeBnStyle(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: isDark ? const Color(0xFF7DD3FC) : QalbePalette.royalBlue,
            ),
          ),
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // 1. Editorial Hero Card
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 205,
                decoration: BoxDecoration(
                  gradient: QalbePalette.heroGradient,
                  boxShadow: [
                    BoxShadow(
                      color: QalbePalette.royalBlue.withValues(alpha: 0.24),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/about_qalbe_salim_hero.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF062C56).withValues(alpha: 0.86),
                            const Color(0xFF0A4D8C).withValues(alpha: 0.62),
                            const Color(0xFF0F766E).withValues(alpha: 0.78),
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ),
                    const Positioned.fill(
                      child: AnimatedIslamicPatternOverlay(
                        color: Color(0x42FFFFFF),
                        duration: Duration(seconds: 24),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.16),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/images/qalbe_salim_logo.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Qalbe Salim · قلب سليم',
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 18.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      'v${QalbeBuildManifest.appVersion} (Build ${QalbeBuildManifest.buildNumber})',
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFFFFFFF),
                                        fontSize: 12.2,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            QalbeLocaleService.t('about_mission_desc'),
                            style: qalbeBnStyle(
                              color: Colors.white.withValues(alpha: 0.94),
                              fontSize: 12.4,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 2. Google Play Store 5-Star Rating Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF0F2942)]
                      : [const Color(0xFFECFDF5), const Color(0xFFF0F9FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.42 : 0.35),
                  width: 1.4,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      5,
                      (_) => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 3),
                        child: Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    QalbeLocaleService.t('rate_play_store_title'),
                    textAlign: TextAlign.center,
                    style: qalbeBnStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : QalbePalette.lightInk,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    QalbeLocaleService.t('rate_play_store_sub'),
                    textAlign: TextAlign.center,
                    style: qalbeBnStyle(
                      fontSize: 12.4,
                      height: 1.45,
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openUrl(context, kPlayStoreMarket, fallbackCopy: kPlayStoreWeb),
                          icon: const Icon(Icons.star_rate_rounded, size: 20),
                          label: Text(
                            QalbeLocaleService.t('rate_now_btn'),
                            style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13.2),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: QalbePalette.royalBlue,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(46),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          QalbeNativeBridge.playSound('click');
                          unawaited(QalbeNativeBridge.sharePlainText(
                            'Qalbe Salim — Offline Quran, Prayer Times, Adhan, Noorani Qaida & Islamic Guide:\n$kPlayStoreWeb',
                            subject: 'Qalbe Salim Islamic App',
                          ));
                        },
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: Text(
                          QalbeLocaleService.t('share_app_btn'),
                          style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.8),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: QalbePalette.emerald,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(112, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 2b. Platform Policies, Governance & Ethical Principles
            Text(
              QalbeLocaleService.tr(
                'প্লাটফর্ম নীতিমালা ও মূল আদর্শ',
                'Platform Policies & Core Principles',
              ),
              style: qalbeBnStyle(
                fontSize: 14.8,
                fontWeight: FontWeight.w900,
                color: isDark ? const Color(0xFF7DD3FC) : QalbePalette.royalBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              QalbeLocaleService.tr(
                'ক্বালবে সালীম শুধু কোরআন-হাদিস সংগ্রাহক নয় — বিশুদ্ধতা, গোপনীয়তা, সততা ও সম্মানের স্পষ্ট নীতিমালায় পরিচালিত একটি দায়িত্বশীল ইসলামিক প্লাটফর্ম।',
                'Qalbe Salim is not just a collection of Quran & Hadith — it operates under clear policies of authenticity, privacy, honesty, and mutual respect.',
              ),
              style: qalbeBnStyle(
                fontSize: 12.0,
                height: 1.42,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
            const SizedBox(height: 10),

            _policyCard(
              isDark: isDark,
              icon: Icons.verified_rounded,
              color: QalbePalette.emerald,
              title: QalbeLocaleService.tr(
                '১. বিশুদ্ধ ও যাচাইকৃত সূত্র নীতি',
                '1. Authentic Source & Citation Policy',
              ),
              body: QalbeLocaleService.tr(
                'প্রতিটি আয়াত, হাদিস ও দলিল যথাযথ সূত্র ও নম্বরসহ উপস্থাপন করা হয়। জাল বা ভিত্তিহীন বর্ণনা পরিহার করা হয় এবং জটিল ফিকহি বিষয়ে স্থানীয় যোগ্য আলেমের পরামর্শ নেওয়ার নির্দেশনা থাকে।',
                'Every ayah, Hadith, and reference includes clear citations. Fabricated narrations are excluded, and users are guided to consult qualified local scholars for complex jurisprudence matters.',
              ),
            ),
            _policyCard(
              isDark: isDark,
              icon: Icons.fact_check_rounded,
              color: QalbePalette.royalBlue,
              title: QalbeLocaleService.tr(
                '২. সম্পাদনা সততা ও স্বচ্ছ পর্যালোচনা নীতি',
                '2. Editorial Integrity & Honest Review',
              ),
              body: QalbeLocaleService.tr(
                'কোনো বিষয় আনুষ্ঠানিকভাবে আলেম কর্তৃক অনুমোদিত না হলে তা কখনোই অনুমোদিত বলে প্রচার করা হয় না। প্রতিটি কনটেন্ট সৎ পর্যালোচনা স্ট্যাটাসসহ প্রকাশ করা হয়।',
                'No article is ever falsely labeled as scholar-approved before formal review. Every reference entry maintains an honest editorial review status.',
              ),
            ),
            _policyCard(
              isDark: isDark,
              icon: Icons.shield_rounded,
              color: QalbePalette.cyan,
              title: QalbeLocaleService.tr(
                '৩. গোপনীয়তা ও শূন্য-ট্র্যাকিং নীতি',
                '3. Privacy-First & Zero-Tracking Policy',
              ),
              body: QalbeLocaleService.tr(
                'কোনো অ্যাকাউন্ট, ক্লাউড সার্ভার, বিজ্ঞাপন, বিশ্লেষণ বা ট্র্যাকার নেই। আপনার ডায়েরি, নামাজ ট্র্যাকার, বুকমার্ক ও SHA-256 পিন শুধু আপনার ডিভাইসেই সংরক্ষিত থাকে।',
                'Zero accounts, cloud servers, ads, analytics, or trackers. Your diary, prayer logs, bookmarks, and SHA-256 hashed PIN stay exclusively on your device.',
              ),
            ),
            _policyCard(
              isDark: isDark,
              icon: Icons.wifi_off_rounded,
              color: QalbePalette.violet,
              title: QalbeLocaleService.tr(
                '৪. অফলাইন ও ন্যূনতম পারমিশন নীতি',
                '4. Offline-First & Minimal Permissions',
              ),
              body: QalbeLocaleService.tr(
                'মূল সব সেবা ১০০% অফলাইন। ইন্টারনেট কেবল আপনার ইচ্ছায় কোরআন বা আজান অডিও স্ট্রিম/ডাউনলোডের সময় লাগে। কন্টাক্টস, ক্যামেরা, মাইক্রোফোন বা অ্যাড আইডি নেওয়া হয় না।',
                'Core features work 100% offline. Internet is used solely when you choose to stream or download Quran or Adhan audio. No Contacts, Camera, Mic, or Ad ID permissions are requested.',
              ),
            ),
            _policyCard(
              isDark: isDark,
              icon: Icons.volunteer_activism_rounded,
              color: const Color(0xFFD97706),
              title: QalbeLocaleService.tr(
                '৫. অবাণিজ্যিক ও ওপেন সোর্স নীতি (GPL-3.0)',
                '5. Non-Commercial & Open Source (GPL-3.0)',
              ),
              body: QalbeLocaleService.tr(
                'ক্বালবে সালীম চিরকাল ফ্রি, বিজ্ঞাপনমুক্ত ও GNU GPL-3.0 ওপেন সোর্স লাইসেন্সে উন্মুক্ত — যেন উম্মাহর কল্যাণে সবাই স্বচ্ছভাবে ব্যবহার ও যাচাই করতে পারে।',
                'Qalbe Salim remains permanently free, ad-free, and open source under GNU GPL-3.0 so anyone can transparently audit and benefit from it.',
              ),
            ),
            _policyCard(
              isDark: isDark,
              icon: Icons.handshake_rounded,
              color: const Color(0xFF0D9488),
              title: QalbeLocaleService.tr(
                '৬. শালীনতা, মাযহাব সম্মান ও সংশোধন নীতি',
                '6. Respect, Tolerance & Correction Policy',
              ),
              body: QalbeLocaleService.tr(
                'সব স্বীকৃত মাযহাবের প্রতি সম্মান ও ভ্রাতৃত্ব বজায় রাখা হয়। কোনো বানান বা তথ্যগত ভুল চোখে পড়লে নিচের ইমেইলে জানালে তা যাচাই করে পরবর্তী আপডেটে সংশোধন করা হয়।',
                'We uphold respect across recognized schools of thought. If you spot any typo or factual issue, please email us so we can verify and correct it promptly.',
              ),
            ),

            const SizedBox(height: 6),
            // Disclaimer Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F2942)
                    : const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.40 : 0.22),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: isDark ? const Color(0xFF7DD3FC) : QalbePalette.royalBlue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      QalbeLocaleService.tr(
                        'দায়মুক্তি ঘোষণা: এই অ্যাপটি শিক্ষামূলক ও আত্মশুদ্ধিমূলক সহায়ক। এটি কোনো বিশেষজ্ঞ মুফতির ফতোয়া বা চিকিৎসকের পরামর্শের বিকল্প নয়।',
                        'Disclaimer: This app is an educational and devotional companion. It does not replace formal fatwas from qualified jurists or professional medical advice.',
                      ),
                      style: qalbeBnStyle(
                        fontSize: 11.6,
                        height: 1.42,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFE0F2FE) : QalbePalette.deepSapphire,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 3. Official Social Media & Community Channels (1-Click Open)
            Text(
              QalbeLocaleService.t('official_channels_title'),
              style: qalbeBnStyle(
                fontSize: 14.8,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : QalbePalette.royalBlue,
              ),
            ),
            const SizedBox(height: 10),

            _channelCard(
              context: context,
              isDark: isDark,
              icon: Icons.send_rounded,
              color: const Color(0xFF0088CC),
              title: QalbeLocaleService.t('telegram_channel_title'),
              subtitle: '@QalbeSalimOfficial · t.me/QalbeSalimOfficial',
              buttonLabel: QalbeLocaleService.t('join_now_btn'),
              onTap: () => _openUrl(context, kTelegramUrl, fallbackCopy: kTelegramUrl),
            ),

            _channelCard(
              context: context,
              isDark: isDark,
              icon: Icons.play_circle_fill_rounded,
              color: const Color(0xFFDC2626),
              title: QalbeLocaleService.t('youtube_channel_title'),
              subtitle: '@qalbesalimofficial · YouTube Official',
              buttonLabel: QalbeLocaleService.t('subscribe_btn'),
              onTap: () => _openUrl(context, kYoutubeUrl, fallbackCopy: kYoutubeUrl),
            ),

            _channelCard(
              context: context,
              isDark: isDark,
              icon: Icons.mark_email_read_rounded,
              color: QalbePalette.emerald,
              title: QalbeLocaleService.t('official_email_title'),
              subtitle: kEmail,
              buttonLabel: QalbeLocaleService.t('send_email_btn'),
              onTap: () => _openUrl(context, 'mailto:$kEmail?subject=Qalbe%20Salim%20Support', fallbackCopy: kEmail),
              onLongPress: () async {
                await Clipboard.setData(const ClipboardData(text: kEmail));
                if (context.mounted) {
                  _toast(context, '$kEmail · ${QalbeLocaleService.t('copied_to_clipboard')}');
                }
              },
            ),

            const SizedBox(height: 14),

            // Open Islamic Resources & Attribution
            Text(
              QalbeLocaleService.tr(
                'ওপেন ইসলামিক রিসোর্স ও কৃতজ্ঞতা',
                'Open Islamic Resources & Attribution',
              ),
              style: qalbeBnStyle(
                fontSize: 14.8,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : QalbePalette.royalBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              QalbeLocaleService.tr(
                'যাচাইকৃত রেফারেন্স ও ভবিষ্যৎ বহুভাষিক কন্টেন্ট মান উন্নয়নে নিম্নোক্ত উন্মুক্ত ইসলামিক প্রকল্পসমূহের প্রতি কৃতজ্ঞতা (এটি কোনো আনুষ্ঠানিক পার্টনারশিপ নয়)।',
                'Grateful acknowledgement to these open multilingual Islamic knowledge projects for reference integrity (no formal partnership implied).',
              ),
              style: qalbeBnStyle(
                fontSize: 11.4,
                height: 1.4,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
            const SizedBox(height: 9),
            _channelCard(
              context: context,
              isDark: isDark,
              icon: Icons.menu_book_rounded,
              color: QalbePalette.emerald,
              title: 'QuranEnc.com',
              subtitle: QalbeLocaleService.tr('উন্মুক্ত বহুভাষিক কুরআন অনুবাদ রেফারেন্স', 'Open multilingual Quran translations'),
              buttonLabel: QalbeLocaleService.tr('খুলুন', 'Open'),
              onTap: () => _openUrl(context, 'https://quranenc.com', fallbackCopy: 'https://quranenc.com'),
            ),
            _channelCard(
              context: context,
              isDark: isDark,
              icon: Icons.library_books_rounded,
              color: QalbePalette.royalBlue,
              title: 'HadeethEnc.com',
              subtitle: QalbeLocaleService.tr('উন্মুক্ত বহুভাষিক হাদিস বিশ্বকোষ', 'Open multilingual Hadith encyclopedia'),
              buttonLabel: QalbeLocaleService.tr('খুলুন', 'Open'),
              onTap: () => _openUrl(context, 'https://hadeethenc.com', fallbackCopy: 'https://hadeethenc.com'),
            ),
            _channelCard(
              context: context,
              isDark: isDark,
              icon: Icons.public_rounded,
              color: const Color(0xFF0D9488),
              title: 'IslamHouse.com',
              subtitle: QalbeLocaleService.tr('উন্মুক্ত ইসলামিক জ্ঞান ভাণ্ডার ও API হাব', 'Open Islamic content library & API hub'),
              buttonLabel: QalbeLocaleService.tr('খুলুন', 'Open'),
              onTap: () => _openUrl(context, 'https://islamhouse.com', fallbackCopy: 'https://islamhouse.com'),
            ),
            _channelCard(
              context: context,
              isDark: isDark,
              icon: Icons.code_rounded,
              color: QalbePalette.violet,
              title: 'dev.islamiccontent.org',
              subtitle: QalbeLocaleService.tr('ওপেন ইসলামিক ডেটাবেস ডকুমেন্টেশন', 'Open Islamic content API hub'),
              buttonLabel: QalbeLocaleService.tr('খুলুন', 'Open'),
              onTap: () => _openUrl(context, 'https://dev.islamiccontent.org', fallbackCopy: 'https://dev.islamiccontent.org'),
            ),

            const SizedBox(height: 8),

            // 4. Privacy & Transparency Center Shortcut
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                QalbeNativeBridge.playSound('click');
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PrivacyTransparencyScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: qalbeCardDecoration(isDark),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: QalbePalette.violet.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(Icons.verified_user_rounded, color: QalbePalette.violet, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            QalbeLocaleService.t('privacy_center_short'),
                            style: qalbeBnStyle(fontSize: 14.2, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            QalbeLocaleService.t('privacy_zero_tracking_short'),
                            style: qalbeBnStyle(
                              fontSize: 11.6,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: QalbePalette.violet),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _channelCard({
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: qalbeCardDecoration(isDark),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: qalbeBnStyle(fontSize: 14.2, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: qalbeBnStyle(
                        fontSize: 11.8,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  buttonLabel,
                  style: qalbeBnStyle(
                    color: Colors.white,
                    fontSize: 11.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _policyCard({
    required bool isDark,
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: qalbeCardDecoration(isDark),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: IslamicGeometricPainter(
                  color: color.withValues(alpha: isDark ? 0.11 : 0.08),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: color.withValues(alpha: isDark ? 0.42 : 0.22),
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: isDark ? Color.lerp(color, Colors.white, 0.35) : color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: qalbeBnStyle(
                          fontSize: 13.6,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Color.lerp(color, Colors.white, 0.48) : color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        body,
                        style: qalbeBnStyle(
                          fontSize: 11.9,
                          height: 1.44,
                          color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
