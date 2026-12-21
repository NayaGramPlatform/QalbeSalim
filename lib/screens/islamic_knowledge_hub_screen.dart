import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/islamic_knowledge_data.dart';
import '../data/source_registry.dart';
import '../services/bookmark_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';
import 'akhirah_encyclopedia_screen.dart';

enum _BookPaperMode { light, sepia, dark }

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
  static const String _lastReadKey = 'qalbe_knowledge_last_read_v1';
  late String _category;
  String _query = '';
  Set<String> _completedIds = {};
  String? _lastReadId;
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
      final last = p.getString(_lastReadKey);
      if (mounted) {
        setState(() {
          if (raw != null && raw.isNotEmpty) {
            _completedIds = (jsonDecode(raw) as List).map((e) => e.toString()).toSet();
          }
          _lastReadId = (last != null && last.isNotEmpty) ? last : null;
        });
      }
    } catch (_) {}
  }

  Future<void> _saveLastRead(String id) async {
    if (mounted) setState(() => _lastReadId = id);
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setString(_lastReadKey, id);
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

  IslamicKnowledgeArticle? _findArticle(String? id) {
    if (id == null) return null;
    for (final a in kIslamicKnowledgeArticles) {
      if (a.id == id) return a;
    }
    return null;
  }

  void _openArticle(IslamicKnowledgeArticle art) {
    QalbeNativeBridge.playSound('click');
    _saveLastRead(art.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _KnowledgeArticleReaderScreen(
          article: art,
          completed: _completedIds.contains(art.id),
          onToggleComplete: () => _toggleCompleted(art.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final secondaryInk = isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0F4C5C);
    final accentInk = isDark ? const Color(0xFF67E8F9) : const Color(0xFF0284C7);

    // Phase 7: Diacritic-insensitive multi-field search across chapters, refs & era
    final nq = normalizeForIslamicSearch(_query);
    final filtered = kIslamicKnowledgeArticles.where((a) {
      if (_category != 'all' && a.category != _category) return false;
      if (nq.isEmpty) return true;
      final haystack = normalizeForIslamicSearch(
        '${a.titleBn} ${a.titleEn} ${a.subtitleBn} ${a.introductionBn} '
        '${a.categoryLabelBn} ${a.eraBn ?? ''} ${a.locationBn ?? ''} '
        '${a.quranSurahRef} ${a.hadithBookRef} '
        '${a.chapters.map((c) => '${c.titleBn} ${c.bodyBn}').join(' ')} '
        '${a.lessonsBn.join(' ')}',
      );
      return haystack.contains(nq);
    }).toList();

    final total = kIslamicKnowledgeArticles.length;
    final done = _completedIds.length;
    final pct = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final resumeArt = _findArticle(_lastReadId);

    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.tr('ইসলামিক জ্ঞান-লাইব্রেরি', 'Islamic Knowledge Library'),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
          ),
          actions: [
            IconButton(
              tooltip: QalbeLocaleService.tr('স্বীকৃত সোর্স রেজিস্ট্রি', 'Source Registry'),
              icon: const Icon(Icons.library_books_rounded, size: 21),
              onPressed: () {
                QalbeNativeBridge.playSound('click');
                _showSourceRegistrySheet(context, isDark);
              },
            ),
          ],
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 42),
          children: [
            // Vibrant Sky-Blue -> Cyan -> Emerald Header Card
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.24),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: AnimatedIslamicPatternOverlay(color: Color(0x18FFFFFF)),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                          ),
                          child: Text(
                            QalbeLocaleService.tr(
                              'সোর্স রেজিস্ট্রি ও বই-পাঠ মোডসহ · ${QalbeLocaleService.formatDigits(kQalbeSourceRegistry.length)}টি ধ্রুপদী উৎস',
                              'Book Reader & ${kQalbeSourceRegistry.length} Verified Classical Sources',
                            ),
                            style: qalbeBnStyle(
                              fontSize: 10.6,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          QalbeLocaleService.tr('দালিলিক জ্ঞান ও আত্মশুদ্ধি পাঠশালা', 'Authentic Knowledge & Heart Purification'),
                          style: qalbeBnStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          QalbeLocaleService.tr(
                            'প্রতিটি অধ্যায়ে রয়েছে ঐতিহাসিক যুগ-স্থান, অপরিবর্তিত কুরআন-হাদিস, সূচিপত্র ও সোর্স রেজিস্ট্রি যাচাই তথ্য।',
                            'Historical era context, unaltered Qur’an & Hadith, Table of Contents, and transparent source status.',
                          ),
                          style: qalbeBnStyle(
                            fontSize: 12,
                            color: const Color(0xFFE0F2FE),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              QalbeLocaleService.tr('পঠিত প্রবন্ধ অগ্রগতি', 'Completed Articles'),
                              style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            Text(
                              '${QalbeLocaleService.formatDigits(done)}/${QalbeLocaleService.formatDigits(total)}',
                              style: qalbeBnStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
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
                            backgroundColor: Colors.white.withValues(alpha: 0.25),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Quick CTA to the 5-chapter Akhirah & Miracles Encyclopedia
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                QalbeNativeBridge.playSound('click');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AkhirahEncyclopediaScreen(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: qalbeCardDecoration(
                  isDark,
                  accentBorder: QalbePalette.emerald.withValues(alpha: 0.40),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: QalbePalette.emeraldGradient,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        size: 19,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'নতুন · ১১-পর্বের বই-মানের সংকলন',
                            style: qalbeBnStyle(
                              fontSize: 10.6,
                              fontWeight: FontWeight.w800,
                              color: QalbePalette.emerald,
                            ),
                          ),
                          Text(
                            'আখিরাত ও মুজিযা এনসাইক্লোপিডিয়া (৫টি বড় অধ্যায়)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: qalbeBnStyle(
                              fontSize: 13.1,
                              fontWeight: FontWeight.w900,
                              color: primaryInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: QalbePalette.emerald,
                    ),
                  ],
                ),
              ),
            ),

            // Resume Reading Card ("যেখানে ছিলাম")
            if (resumeArt != null) ...[
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openArticle(resumeArt),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: qalbeCardDecoration(
                    isDark,
                    accentBorder: QalbePalette.royalBlue.withValues(alpha: 0.35),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          gradient: QalbePalette.primaryBtnGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.history_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.tr('যেখানে ছিলাম · পাঠ চালিয়ে যান', 'Resume Reading'),
                              style: qalbeBnStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                              ),
                            ),
                            Text(
                              resumeArt.titleBn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: qalbeBnStyle(
                                fontSize: 13.2,
                                fontWeight: FontWeight.w800,
                                color: primaryInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.play_arrow_rounded, color: accentInk, size: 24),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Harakat-insensitive Search Bar
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: QalbeLocaleService.tr(
                  'নবী, সাহাবি, যুগ, আয়াত বা হাদিস সূত্র খুঁজুন...',
                  'Search prophet, era, ayah, hadith or topic...',
                ),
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
                          gradient: active ? QalbePalette.primaryBtnGradient : null,
                          color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? Colors.transparent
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
                final isScholarVerified = art.verificationStatus == ContentVerificationStatus.scholarApproved;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _openArticle(art),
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
                                '${QalbeLocaleService.formatDigits(art.readMinutes)} ${QalbeLocaleService.tr('মিনিট পাঠ', 'min read')}',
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
                          if (art.eraBn != null || art.locationBn != null) ...[
                            const SizedBox(height: 7),
                            Text(
                              '${art.eraBn ?? ''}${art.eraBn != null && art.locationBn != null ? ' · ' : ''}${art.locationBn ?? ''}',
                              style: qalbeBnStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: accentInk,
                              ),
                            ),
                          ],
                          const SizedBox(height: 9),
                          Row(
                            children: [
                              Icon(
                                isScholarVerified ? Icons.verified_rounded : Icons.fact_check_outlined,
                                size: 14,
                                color: isScholarVerified ? QalbePalette.emerald : const Color(0xFFD97706),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  '${art.quranSurahRef} · ${verificationLabelBn(art.verificationStatus)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 10.8,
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

void _showSourceRegistrySheet(BuildContext context, bool isDark) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (_, ctrl) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'স্বীকৃত সোর্স রেজিস্ট্রি (${QalbeLocaleService.formatDigits(kQalbeSourceRegistry.length)}টি গ্রন্থ)',
              style: qalbeBnStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(
              'কুরআন, সহীহ হাদীস, তাফসীর ও প্রাচীন নির্ভরযোগ্য ইতিহাসগ্রন্থের মানভিত্তিক তালিকা।',
              style: qalbeBnStyle(
                fontSize: 11.8,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                controller: ctrl,
                itemCount: kQalbeSourceRegistry.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final s = kQalbeSourceRegistry[i];
                  return Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F2438) : const Color(0xFFF4F9FE),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark ? QalbePalette.darkBorder : const Color(0xFFD6E6F5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.nameBn,
                          style: qalbeBnStyle(fontSize: 13.8, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          s.tierLabelBn,
                          style: qalbeBnStyle(
                            fontSize: 10.8,
                            fontWeight: FontWeight.w800,
                            color: s.canonicalDataset ? QalbePalette.emerald : QalbePalette.royalBlue,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(s.authorBn, style: qalbeBnStyle(fontSize: 11.6)),
                        Text(
                          s.editionNoteBn,
                          style: qalbeBnStyle(
                            fontSize: 11,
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
      ),
    ),
  );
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
  _BookPaperMode _paper = _BookPaperMode.light;
  double _progress = 0.0;
  final ScrollController _scrollCtrl = ScrollController();
  final Map<String, GlobalKey> _tocKeys = {};

  String get _offsetKey => 'qalbe_art_offset_${widget.article.id}';

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.completed;
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sysDark = Theme.of(context).brightness == Brightness.dark;
      if (sysDark && mounted) setState(() => _paper = _BookPaperMode.dark);
      _restoreOffset();
    });
  }

  Future<void> _restoreOffset() async {
    try {
      final p = await QalbeNativeBridge.getPrefs();
      final saved = p.getDouble(_offsetKey) ?? 0.0;
      if (saved > 120 && _scrollCtrl.hasClients && mounted) {
        final max = _scrollCtrl.position.maxScrollExtent;
        if (max > 0) {
          _scrollCtrl.animateTo(
            saved.clamp(0.0, max),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      }
    } catch (_) {}
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (_scrollCtrl.offset / max).clamp(0.0, 1.0);
    if ((next - _progress).abs() > 0.02) {
      setState(() => _progress = next);
    }
  }

  Future<void> _saveOffset() async {
    if (!_scrollCtrl.hasClients) return;
    try {
      final p = await QalbeNativeBridge.getPrefs();
      await p.setDouble(_offsetKey, _scrollCtrl.offset);
    } catch (_) {}
  }

  @override
  void dispose() {
    _saveOffset();
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String id) => _tocKeys.putIfAbsent(id, () => GlobalKey());

  void _jumpToSection(String id) {
    final k = _tocKeys[id];
    if (k?.currentContext != null) {
      Scrollable.ensureVisible(
        k!.currentContext!,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    }
  }

  void _showTocSheet(IslamicKnowledgeArticle art) {
    final entries = <(String, String)>[
      ('intro', '১. ভূমিকা ও শিরোনাম'),
      ('context', '২. ঐতিহাসিক প্রেক্ষাপট'),
      ...art.chapters.asMap().entries.map((e) => ('ch_${e.key}', e.value.titleBn)),
      ('evidence', 'কুরআন ও সহীহ হাদীসের দলিল'),
      ('lessons', 'মূল শিক্ষা ও আধুনিক প্রয়োগ'),
      ('conclusion', 'উপসংহার ও আত্মজিজ্ঞাসা'),
      ('refs', 'গ্রন্থ ও প্রামাণ্য সূত্র'),
    ];
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('অধ্যায় সূচিপত্র', style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: entries.length,
                itemBuilder: (_, i) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.bookmark_outline_rounded, size: 18, color: QalbePalette.royalBlue),
                  title: Text(entries[i].$2, style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w700)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _jumpToSection(entries[i].$1);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSourceDetail(KnowledgeReferenceItem r) {
    final resolved = r.resolvedSource;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  resolved?.canonicalDataset == true ? Icons.verified_rounded : Icons.menu_book_rounded,
                  color: resolved?.canonicalDataset == true ? QalbePalette.emerald : QalbePalette.royalBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resolved?.nameBn ?? r.book,
                    style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('উদ্ধৃতি: ${r.citation}', style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            if (resolved != null) ...[
              const SizedBox(height: 6),
              Text(resolved.tierLabelBn, style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w800, color: QalbePalette.royalBlue)),
              const SizedBox(height: 4),
              Text('লেখক/সংকলক: ${resolved.authorBn}', style: qalbeBnStyle(fontSize: 12.2)),
              Text('সংস্করণ/নোট: ${resolved.editionNoteBn}', style: qalbeBnStyle(fontSize: 11.8)),
            ],
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: Text(
                r.needsReview
                    ? 'নোট: এই রেফারেন্সটি অতিরিক্ত তাহকীকের জন্য চিহ্নিত (needs_review)।'
                    : 'সোর্স রেজিস্ট্রি সংযুক্ত। চূড়ান্ত ফিকহি ও ঐতিহাসিক অনুমোদন যোগ্য আলেমের রিভিউ সাপেক্ষ।',
                style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w700, color: const Color(0xFF92400E)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final art = widget.article;
    final bmId = 'knowledge_${art.id}';
    final isDarkPaper = _paper == _BookPaperMode.dark;
    final isSepia = _paper == _BookPaperMode.sepia;
    final bgColor = isDarkPaper
        ? QalbePalette.darkBg
        : isSepia
            ? const Color(0xFFF8F1E1)
            : QalbePalette.lightBg;
    final cardColor = isDarkPaper
        ? QalbePalette.darkCard
        : isSepia
            ? const Color(0xFFFFFBF2)
            : Colors.white;
    final cardBorder = isDarkPaper
        ? QalbePalette.darkBorder
        : isSepia
            ? const Color(0xFFE2D3B5)
            : QalbePalette.lightBorder;
    final primaryInk = isDarkPaper
        ? Colors.white
        : isSepia
            ? const Color(0xFF3B2E1E)
            : const Color(0xFF0B2545);
    final bodyInk = isDarkPaper
        ? const Color(0xFFE2E8F0)
        : isSepia
            ? const Color(0xFF473724)
            : const Color(0xFF1E293B);
    final mutedInk = isDarkPaper
        ? QalbePalette.darkMuted
        : isSepia
            ? const Color(0xFF7A654B)
            : QalbePalette.lightMuted;
    final isScholarVerified = art.verificationStatus == ContentVerificationStatus.scholarApproved;

    BoxDecoration paperCard({Color? accent}) => BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accent ?? cardBorder),
        );

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) => ValueListenableBuilder<List<QalbeBookmark>>(
        valueListenable: QalbeBookmarkService.notifier,
        builder: (_, __, ___) {
          final saved = QalbeBookmarkService.isBookmarked(bmId);
          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              title: Text(
                QalbeLocaleService.tr(art.categoryLabelBn, art.categoryLabelEn),
                style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
              ),
              actions: [
                IconButton(
                  tooltip: 'সূচিপত্র',
                  onPressed: () => _showTocSheet(art),
                  icon: const Icon(Icons.toc_rounded, size: 22),
                ),
                IconButton(
                  tooltip: 'ফন্ট ও পাঠ সেটিংস',
                  onPressed: () => showQalbeReadingSettingsSheet(context, showTajweedToggle: false),
                  icon: const Icon(Icons.text_fields_rounded, size: 20),
                ),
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
                  icon: const Icon(Icons.copy_rounded, size: 19),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(3.5),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 3.5,
                  backgroundColor: Colors.black.withValues(alpha: 0.08),
                  valueColor: const AlwaysStoppedAnimation<Color>(QalbePalette.cyan),
                ),
              ),
            ),
            body: ListView(
              controller: _scrollCtrl,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 44),
              children: [
                // Book Paper Mode Switcher + Honest Verification Status Bar
                Row(
                  children: [
                    for (final m in _BookPaperMode.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setState(() => _paper = m),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: _paper == m ? QalbePalette.primaryBtnGradient : null,
                              color: _paper == m ? null : cardColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _paper == m ? Colors.transparent : cardBorder),
                            ),
                            child: Text(
                              m == _BookPaperMode.light
                                  ? 'লাইট'
                                  : m == _BookPaperMode.sepia
                                      ? 'সেপিয়া'
                                      : 'ডার্ক',
                              style: qalbeBnStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w800,
                                color: _paper == m ? Colors.white : primaryInk,
                              ),
                            ),
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      '${QalbeLocaleService.formatDigits((_progress * 100).round())}%',
                      style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: mutedInk),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Honest Editorial Verification Gate Banner (PDF Phase 8)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: isScholarVerified
                        ? QalbePalette.emerald.withValues(alpha: 0.14)
                        : const Color(0xFFFFFBEB).withValues(alpha: isDarkPaper ? 0.14 : 1.0),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isScholarVerified
                          ? QalbePalette.emerald.withValues(alpha: 0.40)
                          : const Color(0xFFF59E0B).withValues(alpha: 0.50),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isScholarVerified ? Icons.verified_rounded : Icons.fact_check_outlined,
                        size: 17,
                        color: isScholarVerified ? QalbePalette.emerald : const Color(0xFFD97706),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${verificationLabelBn(art.verificationStatus)} · ${translationStatusLabelBn(art.translationStatus)}',
                          style: qalbeBnStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                            color: isScholarVerified
                                ? QalbePalette.emerald
                                : (isDarkPaper ? const Color(0xFFFCD34D) : const Color(0xFF92400E)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 1 & 2: Vibrant Title + Intro
                KeyedSubtree(
                  key: _keyFor('intro'),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0284C7), Color(0xFF0891B2), Color(0xFF059669)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (art.eraBn != null || art.locationBn != null) ...[
                          Text(
                            '${art.eraBn ?? ''}${art.eraBn != null && art.locationBn != null ? ' · ' : ''}${art.locationBn ?? ''}',
                            style: qalbeBnStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFA5F3FC),
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                        Text(
                          art.titleBn,
                          style: qalbeBnStyle(fontSize: 18.5, fontWeight: FontWeight.w900, color: Colors.white, height: 1.3),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          art.subtitleBn,
                          style: qalbeBnStyle(
                            fontSize: 12.6,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFE0F2FE),
                          ),
                        ),
                        const SizedBox(height: 11),
                        Text(
                          art.introductionBn,
                          style: qalbeBnStyle(
                            fontSize: QalbeReadingPrefs.bodySize,
                            height: QalbeReadingPrefs.lineSpacing,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Historical Context
                KeyedSubtree(
                  key: _keyFor('context'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: paperCard(),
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
                ),
                const SizedBox(height: 12),

                // 4. Narrative Chapters
                ...art.chapters.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final c = entry.value;
                  return KeyedSubtree(
                    key: _keyFor('ch_$idx'),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: paperCard(),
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
                    ),
                  );
                }),

                // 5. Qur'an & Sahih Hadith Evidence
                KeyedSubtree(
                  key: _keyFor('evidence'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: paperCard(accent: QalbePalette.royalBlue.withValues(alpha: 0.35)),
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
                            color: isDarkPaper
                                ? const Color(0xFF091B2B)
                                : isSepia
                                    ? const Color(0xFFF3E8D0)
                                    : const Color(0xFFF5FAFF),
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
                ),
                const SizedBox(height: 12),

                // 6 & 7: Lessons & Modern Application
                KeyedSubtree(
                  key: _keyFor('lessons'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: paperCard(),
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
                                  Text('• ', style: TextStyle(fontWeight: FontWeight.w900, color: primaryInk)),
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
                ),
                const SizedBox(height: 12),

                // 8: Conclusion & Reflection Question
                KeyedSubtree(
                  key: _keyFor('conclusion'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkPaper
                          ? const Color(0xFF0E2336)
                          : isSepia
                              ? const Color(0xFFEDE4CE)
                              : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDarkPaper
                            ? const Color(0xFF1E4976)
                            : isSepia
                                ? const Color(0xFFD5C39E)
                                : const Color(0xFFA7F3D0),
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
                            color: isDarkPaper ? const Color(0xFF6EE7B7) : primaryInk,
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
                            color: isDarkPaper ? const Color(0xFFA5F3FC) : primaryInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Interactive Footnote Source Registry Cards (PDF Phase 2 & 6)
                KeyedSubtree(
                  key: _keyFor('refs'),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: paperCard(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          QalbeLocaleService.tr('গ্রন্থ ও সোর্স রেজিস্ট্রি (বিস্তারিত দেখতে ট্যাপ করুন)', 'Verified References (Tap for Source Details)'),
                          style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w900, color: primaryInk),
                        ),
                        const SizedBox(height: 8),
                        ...art.references.map((r) => Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _showSourceDetail(r),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: isDarkPaper
                                        ? const Color(0xFF0A1D2E)
                                        : isSepia
                                            ? const Color(0xFFF3E8D0)
                                            : const Color(0xFFF4F9FE),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: cardBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.menu_book_rounded, size: 15, color: QalbePalette.royalBlue),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${r.citation} — ${r.book}',
                                          style: qalbeBnStyle(fontSize: 11.6, color: bodyInk, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                      Icon(Icons.info_outline_rounded, size: 15, color: mutedInk),
                                    ],
                                  ),
                                ),
                              ),
                            )),
                        if (art.differenceNoteBn != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            art.differenceNoteBn!,
                            style: qalbeBnStyle(fontSize: 11.4, color: mutedInk, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ],
                    ),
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
