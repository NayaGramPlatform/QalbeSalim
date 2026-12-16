import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'digital_tasbih_screen.dart';
import 'surah_reader_screen.dart';
import 'world_prayer_settings_screen.dart';

/// Dedicated Reminder Details screen opened directly when tapping any Qalbe Salim notification.
/// Displays scheduled Date & Time, Hijri date, full reminder message/dua, and quick Ibadah actions.
class ReminderDetailScreen extends StatelessWidget {
  final QalbeNotificationPayload payload;

  const ReminderDetailScreen({super.key, required this.payload});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dt = DateTime.fromMillisecondsSinceEpoch(payload.timeMs);
    final formattedDateTime = QalbeLocaleService.formatDateTime(dt);
    final hijri = computeHijriDateBn(dt);

    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.t('reminder_detail_title'),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(color: Color(0x1EFFFFFF)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFA5F3FC).withValues(alpha: 0.5),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.notifications_active_rounded,
                                  color: Color(0xFFA5F3FC),
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      QalbeLocaleService.t('app_title'),
                                      style: qalbeBnStyle(
                                        color: const Color(0xFFCCFBF1),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      hijri,
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            payload.title.isNotEmpty
                                ? payload.title
                                : QalbeLocaleService.t('notifications'),
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.schedule_rounded,
                                    color: Color(0xFFA5F3FC), size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  '${QalbeLocaleService.t('reminder_scheduled_at')}: $formattedDateTime',
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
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
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: qalbeCardDecoration(isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textDirection: TextDirection.rtl,
                    style: qalbeArabicStyle(
                      fontSize: 22,
                      color: isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    payload.body.isNotEmpty
                        ? payload.body
                        : QalbeLocaleService.t('greeting'),
                    style: qalbeBnStyle(
                      fontSize: 15,
                      height: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _actionButton(
              context,
              icon: Icons.mosque_rounded,
              color: QalbePalette.emerald,
              label: QalbeLocaleService.t('reminder_open_prayer'),
              onTap: () {
                QalbeNativeBridge.playSound('click');
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WorldPrayerSettingsScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            _actionButton(
              context,
              icon: Icons.menu_book_rounded,
              color: QalbePalette.royalBlue,
              label: QalbeLocaleService.t('reminder_open_quran'),
              onTap: () {
                QalbeNativeBridge.playSound('click');
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SurahReaderScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            _actionButton(
              context,
              icon: Icons.fingerprint_rounded,
              color: QalbePalette.violet,
              label: QalbeLocaleService.t('reminder_open_tasbih'),
              onTap: () {
                QalbeNativeBridge.playSound('click');
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DigitalTasbihScreen()),
                );
              },
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  QalbeNativeBridge.playSound('complete');
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: QalbePalette.emerald,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(
                  QalbeLocaleService.t('reminder_mark_done'),
                  style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: qalbeCardDecoration(isDark),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
            ),
          ],
        ),
      ),
    );
  }
}
