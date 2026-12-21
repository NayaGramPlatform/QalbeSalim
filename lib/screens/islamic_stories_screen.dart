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
import 'islamic_knowledge_hub_screen.dart';

class IslamicStoriesScreen extends StatefulWidget {
  const IslamicStoriesScreen({super.key});

  @override
  State<IslamicStoriesScreen> createState() => _IslamicStoriesScreenState();
}

class _IslamicStoriesScreenState extends State<IslamicStoriesScreen> {
  String _filter = 'all';
  String _search = '';
  double _progress = 0.0;
  final ScrollController _scrollCtrl = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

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
    _searchCtrl.dispose();
    super.dispose();
  }

  Widget _chip(bool isDark, String key, String label, int count) {
    final active = _filter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: () {
          QalbeNativeBridge.playSound('toggle');
          setState(() {
            _filter = key;
            _progress = 0.0;
          });
          if (_scrollCtrl.hasClients) _scrollCtrl.jumpTo(0);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.primaryBtnGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Text(
            '$label (${QalbeLocaleService.formatDigits(count)})',
            style: qalbeBnStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: active
                  ? Colors.white
                  : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _search.trim().toLowerCase();
    final list = kIslamicStories.where((e) {
      if (_filter != 'all' && e.category != _filter) return false;
      if (q.isEmpty) return true;
      return e.titleBn.toLowerCase().contains(q) ||
          e.subtitleBn.toLowerCase().contains(q) ||
          e.bodyBn.toLowerCase().contains(q) ||
          e.lessonBn.toLowerCase().contains(q) ||
          e.sourceBn.toLowerCase().contains(q);
    }).toList();

    final prophetCnt = kIslamicStories.where((e) => e.category == 'prophet').length;
    final sahabaCnt = kIslamicStories.where((e) => e.category == 'sahaba').length;
    final miracleCnt = kIslamicStories.where((e) => e.category == 'miracle').length;
    final womenCnt = kIslamicStories.where((e) => e.category == 'women').length;

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Text(
            QalbeLocaleService.tr('নবী ও সাহাবীদের জীবনী', 'Prophets & Sahaba'),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          actions: [
            IconButton(
              tooltip: QalbeLocaleService.tr('ফন্ট ও রিডিং সেটিংস', 'Font & Reading Settings'),
              icon: const Icon(Icons.tune_rounded, size: 21),
              onPressed: () {
                QalbeNativeBridge.playSound('click');
                showQalbeReadingSettingsSheet(context, showTajweedToggle: false);
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3.5),
            child: QalbeReadingProgressBar(progress: _progress, color: QalbePalette.royalBlue),
          ),
        ),
        body: Column(
          children: [
            if (!QalbeReadingPrefs.readingMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
                      ),
                    ),
                    child: Stack(
                      children: [
                        const Positioned.fill(
                          child: CustomPaint(
                            painter: IslamicGeometricPainter(color: Color(0x36FFFFFF)),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 23),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${QalbeLocaleService.formatDigits(kIslamicStories.length)}টি বিস্তারিত নবী-সাহাবা জীবনী ও ইতিহাস',
                                        style: qalbeBnStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14.4,
                                          height: 1.28,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'কুরআন, সহীহ হাদীস, সীরাতে ইবনে হিশাম ও আল-বিদায়া ওয়ান-নিহায়া সূত্রে',
                                        style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.3),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 11),
                            InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                QalbeNativeBridge.playSound('click');
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const IslamicKnowledgeHubScreen()),
                                );
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.38)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.library_books_rounded, color: Colors.white, size: 17),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '৮-অংশের গবেষণামূলক সীরাত ও জ্ঞান-লাইব্রেরি খুলুন',
                                        style: qalbeBnStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 13),
                                  ],
                                ),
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
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _search = v),
                style: qalbeBnStyle(fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  hintText: 'গল্প, নবী, সাহাবা বা বিষয় খুঁজুন...',
                  hintStyle: qalbeBnStyle(
                    fontSize: 12.5,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _search.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _search = '');
                          },
                        ),
                  filled: true,
                  fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 2, 24, 2),
                children: [
                  _chip(isDark, 'all', QalbeLocaleService.tr('সবগুলো', 'All'), kIslamicStories.length),
                  _chip(isDark, 'prophet', QalbeLocaleService.tr('নবী-রাসূল', 'Prophets'), prophetCnt),
                  _chip(isDark, 'sahaba', QalbeLocaleService.tr('সাহাবা ও সালাফ', 'Sahaba & Salaf'), sahabaCnt),
                  _chip(isDark, 'women', QalbeLocaleService.tr('আদর্শ নারী', 'Noble Women'), womenCnt),
                  _chip(isDark, 'miracle', QalbeLocaleService.tr('ইতিহাস ও অলৌকিক', 'History & Miracles'), miracleCnt),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text(
                        'এই বিষয়ে কোনো গল্প পাওয়া যায়নি',
                        style: qalbeBnStyle(
                          fontSize: 13.5,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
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
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: QalbePalette.violet.withValues(alpha: isDark ? 0.22 : 0.10),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${QalbeLocaleService.formatDigits(idx + 1)}. ${item.categoryLabelBn}',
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
                                              ? (isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue)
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
                              ...item.bodyBn
                                  .split('\n\n')
                                  .map((p) => p.trim())
                                  .where((p) => p.isNotEmpty)
                                  .map(
                                    (p) {
                                      final isHeading = p.endsWith(':') && p.length < 70;
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: isHeading ? 5 : 10),
                                        child: Text(
                                          p,
                                          style: qalbeBnStyle(
                                            fontSize: isHeading
                                                ? (QalbeReadingPrefs.bodySize + 0.5)
                                                : QalbeReadingPrefs.bodySize,
                                            fontWeight: isHeading ? FontWeight.w900 : FontWeight.w500,
                                            color: isHeading
                                                ? (isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire)
                                                : null,
                                            height: isHeading ? 1.35 : QalbeReadingPrefs.lineSpacing,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                              const SizedBox(height: 12),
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
