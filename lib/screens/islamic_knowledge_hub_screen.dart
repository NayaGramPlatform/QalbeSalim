import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/islamic_knowledge_data.dart';
import '../services/bookmark_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class IslamicKnowledgeHubScreen extends StatefulWidget {
  final String initialCategory;

  const IslamicKnowledgeHubScreen({
    super.key,
    this.initialCategory = 'all',
  });

  @override
  State<IslamicKnowledgeHubScreen> createState() => _IslamicKnowledgeHubScreenState();
}

class _IslamicKnowledgeHubScreenState extends State<IslamicKnowledgeHubScreen> {
  static const String _prefKey = 'qalbe_knowledge_completed_v1';
  late String _category;
  String _query = '';
  Set<String> _completedIds = {};
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _loadProgress();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    try {
      final p = await QalbeNativeBridge.getPrefs();
      final raw = p.getString(_prefKey);
      if (raw != null && raw.isNotEmpty) {
        final list = (jsonDecode(raw) as List).map((e) => e.toString()).toSet();
        if (mounted) setState(() => _completedIds = list);
      }
    } catch (_) {}
  }

  Future<void> _toggleCompleted(String id) async {
    QalbeNativeBridge.playSound('toggle');
    final next = Set<String>.from(_completedIds);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    setState(() => _completedIds = next);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString(_prefKey, jsonEncode(next.toList()));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final secondaryInk = isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0F4C5C);
    final accentInk = isDark ? const Color(0xFF67E8F9) : const Color(0xFF0284C7);
    final borderCol = isDark ? const Color(0xFF1E4976) : const Color(0xFFBAE6FD);

    final q = _query.trim().toLowerCase();
    final filtered = kIslamicKnowledgeArticles.where((a) {
      if (_category != 'all' && a.category != _category) return false;
      if (q.isEmpty) return true;
      return a.titleBn.toLowerCase().contains(q) ||
          a.titleEn.toLowerCase().contains(q) ||
          a.subtitleBn.toLowerCase().contains(q) ||
          a.introductionBn.toLowerCase().contains(q) ||
          a.categoryLabelBn.toLowerCase().contains(q);
    }).toList();

    final total = kIslamicKnowledgeArticles.length;
    final done = _completedIds.length;
    final pct = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.tr('ইসলামিক জ্ঞান-লাইব্রেরি', 'Islamic Knowledge Library'),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
          ),
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            // Bright Serene Header Card
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(
                          colors: [Color(0xFF0A2442), Color(0xFF0B3E5E), Color(0xFF0A5253)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [Color(0xFFF0F9FF), Color(0xFFECFEFF), Color(0xFFECFDF5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderCol, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.22 : 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedIslamicPatternOverlay(
                        color: isDark ? const Color(0x16FFFFFF) : const Color(0x120284C7),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.14) : Colors.white,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: borderCol),
                          ),
                          child: Text(
                            QalbeLocaleService.tr('নবী-রাসূল · সাহাবি · ইতিহাস · তাযকিয়াহ', 'Prophets · Sahaba · History · Tazkiyah'),
                            style: qalbeBnStyle(
                              fontSize: 10.6,
                              fontWeight: FontWeight.w800,
                              color: accentInk,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          QalbeLocaleService.tr('দালিলিক জ্ঞান ও আত্মশুদ্ধি পাঠশালা', 'Authentic Knowledge & Heart Purification'),
                          style: qalbeBnStyle(
                            fontSize: 19.5,
                            fontWeight: FontWeight.w900,
                            color: primaryInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          QalbeLocaleService.tr(
                            'প্রতিটি প্রবন্ধে রয়েছে ঐতিহাসিক প্রেক্ষাপট, অপরিবর্তিত কুরআন-হাদিস ও বাস্তব আমলি শিক্ষা।',
                            'Structured scholarly narratives with unaltered Qur’an & Sahih Hadith references.',
                          ),
                          style: qalbeBnStyle(fontSize: 12, color: secondaryInk, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              QalbeLocaleService.tr('পঠিত প্রবন্ধ', 'Completed Articles'),
                              style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800, color: primaryInk),
                            ),
                            Text(
                              '${toBnDigits(done)}/${toBnDigits(total)}',
                              style: qalbeBnStyle(
                                fontSize: 11.8,
                                fontWeight: FontWeight.w900,
                                color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 7,
                            backgroundColor: isDark ? Colors.white.withValues(alpha: 0.14) : Colors.white,
                            valueColor: const AlwaysStoppedAnimation<Color>(QalbePalette.emerald),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Search Bar
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: QalbeLocaleService.tr('নবী, সাহাবি, ইতিহাস বা তাওবা খুঁজুন...', 'Search prophets, sahaba, history or Q&A...'),
                prefixIcon: const Icon(Icons.search_rounded, color: QalbePalette.cyan),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Category Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: kKnowledgeCategories.map((cat) {
                  final active = _category == cat.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        QalbeNativeBridge.playSound('toggle');
                        setState(() => _category = cat.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF0284C7)
                              : (isDark ? QalbePalette.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? const Color(0xFF0284C7)
                                : (isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                          ),
                        ),
                        child: Text(
                          QalbeLocaleService.tr(cat.labelBn, cat.labelEn),
                          style: qalbeBnStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: active
                                ? Colors.white
                                : (isDark ? QalbePalette.darkInk : const Color(0xFF0B2545)),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: qalbeCardDecoration(isDark),
                child: Center(
                  child: Text(
                    QalbeLocaleService.tr('কোনো প্রবন্ধ খুঁজে পাওয়া যায়নি', 'No matching articles found'),
                    style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                ),
              )
            else
              ...filtered.map((art) {
                final isDone = _completedIds.contains(art.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _KnowledgeArticleReaderScreen(
                            article: art,
                            completed: isDone,
                            onToggleComplete: () => _toggleCompleted(art.id),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: qalbeCardDecoration(
                        isDark,
                        accentBorder: isDone ? QalbePalette.emerald.withValues(alpha: 0.50) : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? QalbePalette.royalBlue.withValues(alpha: 0.22)
                                      : const Color(0xFFE0F2FE),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  QalbeLocaleService.tr(art.categoryLabelBn, art.categoryLabelEn),
                                  style: qalbeBnStyle(
                                    fontSize: 10.6,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? QalbePalette.brightCyan : const Color(0xFF0369A1),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${toBnDigits(art.readMinutes)} ${QalbeLocaleService.tr('মিনিট পাঠ', 'min read')}',
                                style: qalbeBnStyle(
                                  fontSize: 10.8,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                ),
                              ),
                              const Spacer(),
                              if (isDone)
                                const Icon(Icons.check_circle_rounded, color: QalbePalette.emerald, size: 18),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            QalbeLocaleService.tr(art.titleBn, art.titleEn),
                            style: qalbeBnStyle(
                              fontSize: 15.2,
                              fontWeight: FontWeight.w900,
                              color: primaryInk,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            art.subtitleBn,
                            style: qalbeBnStyle(
                              fontSize: 12.2,
                              color: isDark ? QalbePalette.darkMuted : const Color(0xFF334155),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(Icons.auto_stories_rounded, size: 14, color: accentInk),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  '${art.quranSurahRef} · ${art.hadithBookRef}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: secondaryInk,
                                  ),
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: accentInk),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _KnowledgeArticleReaderScreen extends StatefulWidget {
  final IslamicKnowledgeArticle article;
  final bool completed;
  final VoidCallback onToggleComplete;

  const _KnowledgeArticleReaderScreen({
    required this.article,
    required this.completed,
    required this.onToggleComplete,
  });

  @override
  State<_KnowledgeArticleReaderScreen> createState() => _KnowledgeArticleReaderScreenState();
}

class _KnowledgeArticleReaderScreenState extends State<_KnowledgeArticleReaderScreen> {
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.completed;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final art = widget.article;
    final bmId = 'knowledge_${art.id}';
    final primaryInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final bodyInk = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B);
    final mutedInk = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) => ValueListenableBuilder<List<QalbeBookmark>>(
        valueListenable: QalbeBookmarkService.notifier,
        builder: (_, __, ___) {
          final saved = QalbeBookmarkService.isBookmarked(bmId);
          return Scaffold(
            backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
            appBar: AppBar(
              title: Text(
                QalbeLocaleService.tr(art.categoryLabelBn, art.categoryLabelEn),
                style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
              ),
              actions: [
                IconButton(
                  tooltip: QalbeLocaleService.t('bookmarks'),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    QalbeBookmarkService.toggle(
                      QalbeBookmark(
                        id: bmId,
                        type: 'quran',
                        title: art.titleBn,
                        subtitle: art.quranSurahRef,
                        arabic: art.quranArabic,
                        body: '${art.quranTranslationBn}\n\n${art.hadithTextBn}',
                        savedAtMs: DateTime.now().millisecondsSinceEpoch,
                      ),
                    );
                  },
                  icon: Icon(
                    saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: saved ? QalbePalette.royalBlue : null,
                  ),
                ),
                IconButton(
                  tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    final txt =
                        '${art.titleBn}\n${art.subtitleBn}\n\n${art.introductionBn}\n\n${art.quranArabic}\n${art.quranTranslationBn} (${art.quranSurahRef})\n\nহাদিস: ${art.hadithTextBn} (${art.hadithBookRef})\n\nউপসংহার: ${art.conclusionBn}\n— Qalbe Salim';
                    Clipboard.setData(ClipboardData(text: txt));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 2),
                        content: Text('প্রবন্ধ কপি হয়েছে', style: qalbeBnStyle(color: Colors.white)),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 20),
                ),
              ],
            ),
            body: ListView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
              children: [
                // 1 & 2: Title + Intro
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: isDark
                        ? const LinearGradient(colors: [Color(0xFF0A2442), Color(0xFF0B3E5E)])
                        : const LinearGradient(colors: [Color(0xFFF0F9FF), Color(0xFFECFDF5)]),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1E4976) : const Color(0xFFBAE6FD),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        art.titleBn,
                        style: qalbeBnStyle(fontSize: 18, fontWeight: FontWeight.w900, color: primaryInk),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        art.subtitleBn,
                        style: qalbeBnStyle(
                          fontSize: 12.6,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFF67E8F9) : const Color(0xFF0369A1),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        art.introductionBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: bodyInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Historical Context
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: qalbeCardDecoration(isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.tr('ঐতিহাসিক প্রেক্ষাপট', 'Historical Context'),
                        style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: primaryInk),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        art.historicalContextBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: bodyInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 4. Narrative Chapters
                ...art.chapters.map((c) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: qalbeCardDecoration(isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.titleBn,
                            style: qalbeBnStyle(fontSize: 14.8, fontWeight: FontWeight.w900, color: primaryInk),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.bodyBn,
                            style: qalbeBnStyle(
                              fontSize: QalbeReadingPrefs.bodySize,
                              height: QalbeReadingPrefs.lineSpacing,
                              color: bodyInk,
                            ),
                          ),
                        ],
                      ),
                    )),

                // 5. Qur'an & Sahih Hadith Evidence
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.royalBlue.withValues(alpha: 0.30)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'কুরআনের দলিল · ${art.quranSurahRef}',
                        style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: primaryInk),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF091B2B) : const Color(0xFFF5FAFF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          art.quranArabic,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: qalbeArabicStyle(fontSize: QalbeReadingPrefs.arabicSize, color: primaryInk),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('উচ্চারণ: ${art.quranPronunciationBn}', style: qalbeBnStyle(fontSize: 12, color: mutedInk)),
                      const SizedBox(height: 4),
                      Text('অর্থ: ${art.quranTranslationBn}', style: qalbeBnStyle(fontSize: QalbeReadingPrefs.bodySize, fontWeight: FontWeight.w700, color: bodyInk)),
                      const Divider(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'হাদিস প্রমাণ · ${art.hadithBookRef}',
                              style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: primaryInk),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: QalbePalette.emerald.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              art.hadithGrade,
                              style: qalbeBnStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        art.hadithArabic,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: qalbeArabicStyle(fontSize: 19, color: primaryInk),
                      ),
                      const SizedBox(height: 6),
                      Text(art.hadithTextBn, style: qalbeBnStyle(fontSize: QalbeReadingPrefs.bodySize, color: bodyInk)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 6 & 7: Lessons & Modern Application
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: qalbeCardDecoration(isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.tr('মূল শিক্ষা ও আধুনিক জীবনে প্রয়োগ', 'Core Lessons & Modern Application'),
                        style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: primaryInk),
                      ),
                      const SizedBox(height: 8),
                      ...art.lessonsBn.map((l) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ', style: TextStyle(fontWeight: FontWeight.w900)),
                                Expanded(child: Text(l, style: qalbeBnStyle(fontSize: 13.2, color: bodyInk))),
                              ],
                            ),
                          )),
                      const Divider(height: 18),
                      Text(
                        art.modernApplicationBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: bodyInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 8: Conclusion & Reflection Question
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0E2336) : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1E4976) : const Color(0xFFA7F3D0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.tr('উপসংহার ও আত্মজিজ্ঞাসা', 'Conclusion & Reflection'),
                        style: qalbeBnStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(art.conclusionBn, style: qalbeBnStyle(fontSize: 13.2, color: bodyInk)),
                      const SizedBox(height: 8),
                      Text(
                        'আত্মজিজ্ঞাসা: ${art.reflectionQuestionBn}',
                        style: qalbeBnStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isDark ? const Color(0xFFA5F3FC) : const Color(0xFF0F4C5C),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Classical Book Citations + Difference Note
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: qalbeCardDecoration(isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.tr('গ্রন্থ ও প্রামাণ্য সূত্র', 'Verified Classical References'),
                        style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w900, color: primaryInk),
                      ),
                      const SizedBox(height: 6),
                      ...art.references.map((r) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '• ${r.citation} — ${r.book}',
                              style: qalbeBnStyle(fontSize: 11.6, color: mutedInk),
                            ),
                          )),
                      if (art.differenceNoteBn != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          art.differenceNoteBn!,
                          style: qalbeBnStyle(fontSize: 11.5, color: mutedInk, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Mark Read Button
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCompleted ? QalbePalette.emerald : QalbePalette.royalBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      setState(() => _isCompleted = !_isCompleted);
                      widget.onToggleComplete();
                    },
                    icon: Icon(_isCompleted ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
                    label: Text(
                      _isCompleted
                          ? QalbeLocaleService.tr('পাঠ সম্পন্ন হয়েছে (পরিবর্তন করুন)', 'Completed (Tap to Undo)')
                          : QalbeLocaleService.tr('প্রবন্ধটি পড়া সম্পন্ন চিহ্নিত করুন', 'Mark Article as Read'),
                      style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
