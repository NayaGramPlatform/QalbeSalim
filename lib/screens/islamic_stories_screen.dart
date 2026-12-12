import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/islamic_stories_data.dart';
import '../services/bookmark_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class IslamicStoriesScreen extends StatefulWidget {
  const IslamicStoriesScreen({super.key});

  @override
  State<IslamicStoriesScreen> createState() => _IslamicStoriesScreenState();
}

class _IslamicStoriesScreenState extends State<IslamicStoriesScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final list = _filter == 'all'
        ? kIslamicStories
        : kIslamicStories.where((e) => e.category == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'নবী-রাসূল ও সাহাবীদের জীবনী',
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(gradient: QalbePalette.violetBtnGradient),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(color: Color(0x18FFFFFF)),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 25),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ঈমান জাগানিয়া সত্য ঘটনা ও শিক্ষা',
                                style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'কোরআন ও বিশুদ্ধ সীরাত থেকে নির্বাচিত হৃদয়স্পর্শী জীবনী',
                                style: qalbeBnStyle(color: const Color(0xFFE0E7FF), fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _chip('all', 'সবগুলো (${toBnDigits(kIslamicStories.length)})'),
                const SizedBox(width: 8),
                _chip('prophet', 'নবী-রাসূল (আ.)'),
                const SizedBox(width: 8),
                _chip('sahaba', 'সাহাবায়ে কেরাম'),
                const SizedBox(width: 8),
                _chip('women', 'আদর্শ নারী'),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final item = list[idx];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: qalbeCardDecoration(isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              item.categoryLabelBn,
                              style: qalbeBnStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                              ),
                            ),
                          ),
                          const Spacer(),
                          ValueListenableBuilder<List<QalbeBookmark>>(
                            valueListenable: QalbeBookmarkService.notifier,
                            builder: (_, __, ___) {
                              final saved = QalbeBookmarkService.isBookmarked(item.id);
                              return IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                  size: 20,
                                  color: saved ? QalbePalette.gold : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                                ),
                                onPressed: () {
                                  QalbeNativeBridge.playSound('click');
                                  QalbeBookmarkService.toggle(
                                    QalbeBookmark(
                                      id: item.id,
                                      type: 'hadith',
                                      title: item.titleBn,
                                      subtitle: item.sourceBn,
                                      arabic: item.arabicQuote,
                                      body: '${item.bodyBn}\n\nশিক্ষা: ${item.lessonBn}',
                                      savedAtMs: DateTime.now().millisecondsSinceEpoch,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            onPressed: () {
                              QalbeNativeBridge.playSound('click');
                              Clipboard.setData(ClipboardData(
                                text: '${item.titleBn}\n\n${item.arabicQuote}\n\n${item.bodyBn}\n\nশিক্ষা: ${item.lessonBn}\nসূত্র: ${item.sourceBn}',
                              ));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 1),
                                  content: Text('জীবনী কপি হয়েছে', style: qalbeBnStyle(color: Colors.white)),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(item.titleBn, style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 2),
                      Text(
                        item.subtitleBn,
                        style: qalbeBnStyle(
                          fontSize: 12,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.07),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          item.arabicQuote,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: qalbeArabicStyle(
                            fontSize: 20,
                            height: 1.75,
                            color: isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(item.bodyBn, style: qalbeBnStyle(fontSize: 13.5, height: 1.65)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.28)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_rounded, color: QalbePalette.emerald, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'আমাদের শিক্ষা: ${item.lessonBn}',
                                style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w700, height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'সূত্র: ${item.sourceBn}',
                        style: qalbeBnStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String code, String label) {
    final active = _filter == code;
    return ChoiceChip(
      selected: active,
      onSelected: (_) {
        QalbeNativeBridge.playSound('click');
        setState(() => _filter = code);
      },
      label: Text(label, style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
