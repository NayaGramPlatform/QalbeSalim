import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/content_manifest.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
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
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 17),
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
                      : [const Color(0xFFFFFBEB), const Color(0xFFF0F9FF)],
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
}
