import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import 'package:flutter/services.dart';
import '../data/islamic_stories_data.dart';
import '../services/bookmark_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';

class IslamicStoriesScreen extends StatefulWidget {
  const IslamicStoriesScreen({super.key});

  @override
  State<IslamicStoriesScreen> createState() => _IslamicStoriesScreenState();
}

class _IslamicStoriesScreenState extends State<IslamicStoriesScreen> {
  String _filter = 'all';
  double _progress = 0.0;
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (_scrollCtrl.offset / max).clamp(0.0, 1.0);
    if ((next - _progress).abs() > 0.015) {
      setState(() => _progress = next);
    }
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final list = _filter == 'all'
        ? kIslamicStories
        : kIslamicStories.where((e) => e.category == _filter).toList();

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.t('stories_title'),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
          ),
          actions: [
            IconButton(
              tooltip: 'ফন্ট ও রিডিং সেটিংস',
              icon: const Icon(Icons.tune_rounded, size: 21),
              onPressed: () {
                QalbeNativeBridge.playSound('click');
                showQalbeReadingSettingsSheet(context, showTajweedToggle: false);
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3.5),
            child: QalbeReadingProgressBar(progress: _progress, color: QalbePalette.violet),
          ),
        ),
        body: Column(
          children: [
            if (!QalbeReadingPrefs.readingMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(gradient: QalbePalette.violetBtnGradient),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: CustomPaint(
                            painter: IslamicGeometricPainter(color: Color(0x16FFFFFF)),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 23),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ঈমান জাগানিয়া সত্য ঘটনা ও শিক্ষা',
                                    style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14.5),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'কোরআন ও বিশুদ্ধ সীরাত থেকে নির্বাচিত প্রবন্ধ ও জীবনী',
                                    style: qalbeBnStyle(color: const Color(0xFFE0E7FF), fontSize: 11.4),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: QalbeSegmentedBar(
                labels: const ['সবগুলো', 'নবী-রাসূল', 'সাহাবা', 'আদর্শ নারী'],
                selectedIndex: _filter == 'all'
                    ? 0
                    : _filter == 'prophet'
                        ? 1
                        : _filter == 'sahaba'
                            ? 2
                            : 3,
                activeColor: QalbePalette.violet,
                onChanged: (idx) {
                  setState(() {
                    _filter = idx == 0
                        ? 'all'
                        : idx == 1
                            ? 'prophet'
                            : idx == 2
                                ? 'sahaba'
                                : 'women';
                    _progress = 0.0;
                  });
                  if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
                },
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, idx) {
                  final item = list[idx];
                  final shareBody =
                      '${item.titleBn}\n(${item.subtitleBn})\n\n${item.arabicQuote}\n\n${item.bodyBn}\n\nআমাদের শিক্ষা: ${item.lessonBn}\nসূত্র: ${item.sourceBn}\n— Qalbe Salim (قلب سليم)';

                  return Container(
                    padding: const EdgeInsets.all(17),
                    decoration: qalbeCardDecoration(isDark),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Category + Actions Row
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: QalbePalette.violet.withValues(alpha: isDark ? 0.22 : 0.10),
                                borderRadius: BorderRadius.circular(8),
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
                                  tooltip: 'বুকমার্ক',
                                  icon: Icon(
                                    saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                    size: 20,
                                    color: saved
                                        ? QalbePalette.gold
                                        : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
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
                              tooltip: 'কপি করুন',
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              onPressed: () {
                                QalbeNativeBridge.playSound('click');
                                Clipboard.setData(ClipboardData(text: shareBody));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    duration: const Duration(seconds: 1),
                                    content: Text('আর্টিকেল কপি হয়েছে', style: qalbeBnStyle(color: Colors.white)),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'শেয়ার টেক্সট কপি',
                              icon: const Icon(Icons.share_outlined, size: 18),
                              onPressed: () {
                                QalbeNativeBridge.playSound('click');
                                Clipboard.setData(ClipboardData(text: shareBody));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    duration: const Duration(seconds: 2),
                                    content: Text('শেয়ার করার জন্য সম্পূর্ণ প্রবন্ধ কপি হয়েছে', style: qalbeBnStyle(color: Colors.white)),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Distinct Bold Article Title & Subtitle
                        Text(
                          item.titleBn,
                          style: qalbeBnStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.subtitleBn,
                          style: qalbeBnStyle(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w600,
                            color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                          ),
                        ),
                        const Divider(height: 20),
                        // Reference Arabic Quote Card
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border(
                              right: BorderSide(
                                color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                width: 3.5,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                item.arabicQuote,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: qalbeArabicStyle(
                                  fontSize: (QalbeReadingPrefs.arabicSize - 4).clamp(17.0, 28.0),
                                  height: 1.8,
                                  color: isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.arabicMeaningBn,
                                style: qalbeBnStyle(
                                  fontSize: 12.2,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? const Color(0xFFE0F2FE) : QalbePalette.deepSapphire,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Dynamic Editorial Paragraph
                        Text(
                          item.bodyBn,
                          style: qalbeBnStyle(
                            fontSize: QalbeReadingPrefs.bodySize,
                            height: QalbeReadingPrefs.lineSpacing,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Highlighted Lesson Box
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: QalbePalette.emerald.withValues(alpha: isDark ? 0.15 : 0.07),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.26)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb_rounded, color: QalbePalette.emerald, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'আমাদের শিক্ষা: ${item.lessonBn}',
                                  style: qalbeBnStyle(
                                    fontSize: (QalbeReadingPrefs.bodySize - 1).clamp(12.0, 17.0),
                                    fontWeight: FontWeight.w700,
                                    height: 1.55,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Author & Source Reference Footer
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0A1926) : const Color(0xFFF6F9FC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_outlined, size: 15, color: QalbePalette.royalBlue),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'সংকলন: Qalbe Salim Research · সূত্র: ${item.sourceBn}',
                                  style: qalbeBnStyle(
                                    fontSize: 11.2,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
