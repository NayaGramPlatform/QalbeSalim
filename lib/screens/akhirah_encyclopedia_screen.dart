import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/akhirah_encyclopedia_data.dart';
import '../data/source_registry.dart';
import '../services/bookmark_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

enum _EncPaperMode { light, sepia, dark }

enum _EncSummaryLang { bn, en, ar }

class AkhirahEncyclopediaScreen extends StatefulWidget {
  final String initialCategory;

  const AkhirahEncyclopediaScreen({
    super.key,
    this.initialCategory = 'all',
  });

  @override
  State<AkhirahEncyclopediaScreen> createState() =>
      _AkhirahEncyclopediaScreenState();
}

class _AkhirahEncyclopediaScreenState extends State<AkhirahEncyclopediaScreen> {
  static const String _prefKey = 'qalbe_enc_completed_v1';
  static const String _lastReadKey = 'qalbe_enc_last_read_v1';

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
            _completedIds =
                (jsonDecode(raw) as List).map((e) => e.toString()).toSet();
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

  AkhirahEncyclopediaChapter? _findChapter(String? id) {
    if (id == null) return null;
    for (final c in kAkhirahEncyclopediaChapters) {
      if (c.id == id) return c;
    }
    return null;
  }

  void _openChapter(AkhirahEncyclopediaChapter ch) {
    QalbeNativeBridge.playSound('click');
    _saveLastRead(ch.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _EncyclopediaChapterReaderScreen(
          chapter: ch,
          completed: _completedIds.contains(ch.id),
          onToggleComplete: () => _toggleCompleted(ch.id),
        ),
      ),
    );
  }

  Color _categoryAccent(String cat) {
    switch (cat) {
      case 'jannah':
        return QalbePalette.emerald;
      case 'jahannam':
        return const Color(0xFFD97706);
      case 'qiyamah':
        return QalbePalette.violet;
      case 'miracles':
      default:
        return QalbePalette.royalBlue;
    }
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'jannah':
        return Icons.park_rounded;
      case 'jahannam':
        return Icons.warning_amber_rounded;
      case 'qiyamah':
        return Icons.hourglass_bottom_rounded;
      case 'miracles':
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final mutedInk = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;
    final accentInk = isDark ? const Color(0xFF67E8F9) : const Color(0xFF0284C7);

    final nq = normalizeForIslamicSearch(_query);
    final filtered = kAkhirahEncyclopediaChapters.where((ch) {
      if (_category != 'all' && ch.category != _category) return false;
      if (nq.isEmpty) return true;
      final hay = normalizeForIslamicSearch(
        '${ch.titleBn} ${ch.titleEn} ${ch.titleAr} '
        '${ch.subtitleBn} ${ch.shortSummaryBn} ${ch.timePlaceContextBn} '
        '${ch.introductionBn} ${ch.sections.map((s) => '${s.titleBn} ${s.bodyBn}').join(' ')} '
        '${ch.glossary.map((g) => '${g.term} ${g.meaningBn}').join(' ')} '
        '${ch.references.map((r) => r.citation).join(' ')}',
      );
      return hay.contains(nq);
    }).toList();

    final total = kAkhirahEncyclopediaChapters.length;
    final done = _completedIds.length;
    final pct = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final resumeCh = _findChapter(_lastReadId);

    const categories = <(String, String)>[
      ('all', 'সবগুলো'),
      ('jannah', 'জান্নাত'),
      ('jahannam', 'জাহান্নাম'),
      ('qiyamah', 'কিয়ামত ও হাশর'),
      ('miracles', 'মুজিযা ও ইতিহাস'),
    ];

    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.tr(
              'আখিরাত ও মুজিযা',
              'Akhirah & Miracles',
            ),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 42),
          children: [
            // Vibrant Sky-Blue -> Cyan -> Emerald Hero Card
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0D47A1),
                      Color(0xFF0284C7),
                      Color(0xFF00A3E0),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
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
                      child: AnimatedIslamicPatternOverlay(
                        color: Color(0x36FFFFFF),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            QalbeLocaleService.tr(
                              '১১-পর্বের বই-মানের অধ্যায় · ৬,৩০০+ শব্দ',
                              '11-Part Book Chapters · 6,300+ Words',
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
                          QalbeLocaleService.tr(
                            'আখিরাত ও ইসলামী ইতিহাসের গভীর জ্ঞানভান্ডার',
                            'Research-Grade Akhirah & History Library',
                          ),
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
                            'জান্নাত, জাহান্নাম, কিয়ামত ও হাশর, ইসরা ও মিরাজ এবং মূসা (আ.)-এর সমুদ্র বিভক্তির ঘটনা—প্রতিটিতে কুরআন, সহীহ হাদিস, শব্দকোষ, মতভেদ ও সোর্স রেজিস্ট্রি সংযুক্ত।',
                            'Jannah, Jahannam, Qiyamah, Isra & Miraj, and Prophet Musa’s parting of the sea with unaltered Arabic texts, glossary, and canonical citations.',
                          ),
                          style: qalbeBnStyle(
                            fontSize: 12,
                            color: const Color(0xFFE0F2FE),
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              QalbeLocaleService.tr(
                                'পঠিত অধ্যায় অগ্রগতি',
                                'Chapter Progress',
                              ),
                              style: qalbeBnStyle(
                                fontSize: 11.4,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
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
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.25),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Resume Reading Card ("যেখানে ছিলাম")
            if (resumeCh != null) ...[
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openChapter(resumeCh),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: qalbeCardDecoration(
                    isDark,
                    accentBorder:
                        QalbePalette.royalBlue.withValues(alpha: 0.35),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: QalbePalette.royalBlue.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.history_edu_rounded,
                          size: 19,
                          color: QalbePalette.royalBlue,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'যেখানে ছিলাম · পড়া চালিয়ে যান',
                              style: qalbeBnStyle(
                                fontSize: 10.6,
                                fontWeight: FontWeight.w800,
                                color: accentInk,
                              ),
                            ),
                            Text(
                              resumeCh.titleBn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: qalbeBnStyle(
                                fontSize: 13.2,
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
                        color: accentInk,
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Harakat-insensitive Search Box
            Container(
              decoration: qalbeCardDecoration(isDark),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: qalbeBnStyle(fontSize: 13.5, color: primaryInk),
                decoration: InputDecoration(
                  hintText: QalbeLocaleService.tr(
                    'অধ্যায়, আয়াত, হাদিস বা পরিভাষা খুঁজুন (আরবি হরকত ছাড়াই)...',
                    'Search chapters, verses, hadith or glossary...',
                  ),
                  hintStyle: qalbeBnStyle(fontSize: 12.2, color: mutedInk),
                  prefixIcon: Icon(Icons.search_rounded, color: accentInk),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded, color: mutedInk),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Category Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: categories.map((cat) {
                  final selected = _category == cat.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        cat.$2,
                        style: qalbeBnStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : primaryInk,
                        ),
                      ),
                      selected: selected,
                      selectedColor: QalbePalette.royalBlue,
                      backgroundColor:
                          isDark ? QalbePalette.darkCard : Colors.white,
                      side: BorderSide(
                        color: selected
                            ? QalbePalette.royalBlue
                            : (isDark
                                ? QalbePalette.darkBorder
                                : QalbePalette.lightBorder),
                      ),
                      showCheckmark: false,
                      onSelected: (_) {
                        QalbeNativeBridge.playSound('click');
                        setState(() => _category = cat.$1);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            // Honest Editorial Review Banner
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2D220A)
                    : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.fact_check_outlined,
                    size: 18,
                    color: Color(0xFFD97706),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'সম্পাদকীয় স্বচ্ছতা: এই ৮টি পূর্ণাঙ্গ অধ্যায় সোর্স রেজিস্ট্রির সঙ্গে যুক্ত করে সংকলিত হয়েছে; মানবীয় আলেমের চূড়ান্ত রিভিউ সম্পন্ন না হওয়া পর্যন্ত ‘আলেম কর্তৃক যাচাইকৃত’ ব্যাজ দেখানো হয় না।',
                      style: qalbeBnStyle(
                        fontSize: 11.4,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFFFCD34D)
                            : const Color(0xFF92400E),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Chapter Cards
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: qalbeCardDecoration(isDark),
                child: Column(
                  children: [
                    Icon(Icons.menu_book_rounded, size: 36, color: mutedInk),
                    const SizedBox(height: 10),
                    Text(
                      'কোনো অধ্যায় পাওয়া যায়নি। অন্য শব্দ দিয়ে খুঁজুন।',
                      textAlign: TextAlign.center,
                      style: qalbeBnStyle(
                        fontSize: 13.2,
                        fontWeight: FontWeight.w700,
                        color: mutedInk,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(filtered.length, (i) {
                final ch = filtered[i];
                final isDone = _completedIds.contains(ch.id);
                final accent = _categoryAccent(ch.category);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => _openChapter(ch),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: qalbeCardDecoration(
                        isDark,
                        accentBorder: isDone
                            ? QalbePalette.emerald.withValues(alpha: 0.50)
                            : accent.withValues(alpha: 0.28),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  isDone
                                      ? Icons.check_circle_rounded
                                      : _categoryIcon(ch.category),
                                  color: isDone ? QalbePalette.emerald : accent,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ch.categoryLabelBn,
                                      style: qalbeBnStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: accent,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${QalbeLocaleService.formatDigits(ch.sections.length)}টি মূল পরিচ্ছেদ · ~${QalbeLocaleService.formatDigits(ch.readMinutes)} মিনিট পাঠ',
                                      style: qalbeBnStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: mutedInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 15,
                                color: accentInk,
                              ),
                            ],
                          ),
                          const SizedBox(height: 11),
                          Text(
                            ch.titleBn,
                            style: qalbeBnStyle(
                              fontSize: 15.8,
                              fontWeight: FontWeight.w900,
                              color: primaryInk,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ch.titleAr,
                            textDirection: TextDirection.rtl,
                            style: qalbeArabicStyle(
                              fontSize: 16.5,
                              color: accentInk,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ch.shortSummaryBn,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: qalbeBnStyle(
                              fontSize: 12.6,
                              color: mutedInk,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _metaTag(
                                Icons.menu_book_rounded,
                                '${QalbeLocaleService.formatDigits(ch.quranEvidences.length)} আয়াত · ${QalbeLocaleService.formatDigits(ch.hadithEvidences.length)} হাদিস',
                                isDark,
                                accent,
                              ),
                              _metaTag(
                                Icons.library_books_rounded,
                                '${QalbeLocaleService.formatDigits(ch.references.length)} রেফারেন্স',
                                isDark,
                                QalbePalette.royalBlue,
                              ),
                              _metaTag(
                                Icons.translate_rounded,
                                'BN · EN · AR',
                                isDark,
                                QalbePalette.violet,
                              ),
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

  Widget _metaTag(IconData icon, String label, bool isDark, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: qalbeBnStyle(
              fontSize: 10.6,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EncyclopediaChapterReaderScreen extends StatefulWidget {
  final AkhirahEncyclopediaChapter chapter;
  final bool completed;
  final VoidCallback onToggleComplete;

  const _EncyclopediaChapterReaderScreen({
    required this.chapter,
    required this.completed,
    required this.onToggleComplete,
  });

  @override
  State<_EncyclopediaChapterReaderScreen> createState() =>
      _EncyclopediaChapterReaderScreenState();
}

class _EncyclopediaChapterReaderScreenState
    extends State<_EncyclopediaChapterReaderScreen> {
  late bool _isCompleted;
  _EncPaperMode _paper = _EncPaperMode.light;
  _EncSummaryLang _summaryLang = _EncSummaryLang.bn;
  double _progress = 0.0;
  final ScrollController _scrollCtrl = ScrollController();
  final Map<String, GlobalKey> _tocKeys = {};

  String get _offsetKey => 'qalbe_enc_offset_${widget.chapter.id}';

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.completed;
    final lc = QalbeLocaleService.current.toLowerCase();
    if (lc.startsWith('ar')) {
      _summaryLang = _EncSummaryLang.ar;
    } else if (QalbeLocaleService.isBengali) {
      _summaryLang = _EncSummaryLang.bn;
    } else {
      _summaryLang = _EncSummaryLang.en;
    }
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sysDark = Theme.of(context).brightness == Brightness.dark;
      if (sysDark && mounted) setState(() => _paper = _EncPaperMode.dark);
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
    if ((next - _progress).abs() > 0.015) {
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

  void _jumpTo(String id) {
    final k = _tocKeys[id];
    if (k?.currentContext != null) {
      Scrollable.ensureVisible(
        k!.currentContext!,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    }
  }

  void _showTocSheet(AkhirahEncyclopediaChapter ch) {
    final items = <(String, String)>[
      ('summary', 'সংক্ষিপ্ত সারসংক্ষেপ (BN/EN/AR)'),
      ('intro', '১. ভূমিকা ও শিরোনাম'),
      ('context', '২. সময়কাল, অবস্থান ও প্রেক্ষাপট'),
      ...ch.sections.asMap().entries.map((e) => ('sec_${e.key}', e.value.titleBn)),
      ('quran', 'কুরআনের অপরিবর্তিত আয়াত ও দলিল'),
      ('hadith', 'সহীহ হাদিসের উদ্ধৃতি ও মান'),
      ('glossary', 'শব্দার্থ ও ইসলামী পরিভাষা'),
      ('scholarly', 'ধ্রুপদী ব্যাখ্যা ও মতপার্থক্য'),
      ('lessons', 'আধুনিক জীবনের শিক্ষা ও করণীয়'),
      ('conclusion', 'উপসংহার ও আত্মজিজ্ঞাসা'),
      ('refs', 'গ্রন্থ ও প্রামাণ্য সোর্স রেজিস্ট্রি'),
    ];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'অধ্যায় সূচিপত্র',
                  style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (_, i) => ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.bookmark_outline_rounded,
                        size: 18,
                        color: QalbePalette.royalBlue,
                      ),
                      title: Text(
                        items[i].$2,
                        style: qalbeBnStyle(
                          fontSize: 13.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _jumpTo(items[i].$1);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSourceSheet(String sourceId, String citation, String note) {
    final resolved = getSourceById(sourceId);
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
                  resolved?.canonicalDataset == true
                      ? Icons.verified_rounded
                      : Icons.menu_book_rounded,
                  color: resolved?.canonicalDataset == true
                      ? QalbePalette.emerald
                      : QalbePalette.royalBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resolved?.nameBn ?? sourceId,
                    style: qalbeBnStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            if (resolved != null) ...[
              const SizedBox(height: 4),
              Text(
                resolved.nameEn,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                resolved.tierLabelBn,
                style: qalbeBnStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: QalbePalette.royalBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'লেখক/সংকলক: ${resolved.authorBn}',
                style: qalbeBnStyle(fontSize: 12.4),
              ),
              Text(
                'সংস্করণ ও নীতিমালা: ${resolved.editionNoteBn}',
                style: qalbeBnStyle(fontSize: 11.8),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'উদ্ধৃতি: $citation',
              style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
            if (note.isNotEmpty)
              Text(
                'মন্তব্য/মান: $note',
                style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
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
                'সোর্স রেজিস্ট্রি সংযুক্ত। চূড়ান্ত ফিকহি ও ঐতিহাসিক অনুমোদন যোগ্য আলেমের মানবীয় রিভিউ সাপেক্ষ।',
                style: qalbeBnStyle(
                  fontSize: 11.4,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF92400E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ch = widget.chapter;
    final bmId = 'enc_${ch.id}';
    final isDarkPaper = _paper == _EncPaperMode.dark;
    final isSepia = _paper == _EncPaperMode.sepia;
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
    final isScholarVerified =
        ch.verificationStatus == ContentVerificationStatus.scholarApproved;

    BoxDecoration paperCard({Color? accent}) => BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accent ?? cardBorder,
            width: accent != null ? 1.2 : 1.0,
          ),
        );

    final summaryTitle = _summaryLang == _EncSummaryLang.bn
        ? ch.titleBn
        : _summaryLang == _EncSummaryLang.en
            ? ch.titleEn
            : ch.titleAr;
    final summaryBody = _summaryLang == _EncSummaryLang.bn
        ? ch.shortSummaryBn
        : _summaryLang == _EncSummaryLang.en
            ? ch.shortSummaryEn
            : ch.shortSummaryAr;

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) => ValueListenableBuilder<List<QalbeBookmark>>(
        valueListenable: QalbeBookmarkService.notifier,
        builder: (_, __, ___) {
          final saved = QalbeBookmarkService.isBookmarked(bmId);
          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              titleSpacing: 0,
              title: Text(
                QalbeLocaleService.isBengali
                    ? ch.categoryLabelBn.split(' ও ').first
                    : ch.categoryLabelEn.split(' & ').first,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: qalbeBnStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isDarkPaper ? const Color(0xFF7DD3FC) : const Color(0xFF0D47A1),
                ),
              ),
              actions: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: QalbeLocaleService.tr('সূচিপত্র', 'Contents'),
                  icon: const Icon(Icons.toc_rounded, size: 22),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    _showTocSheet(ch);
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: QalbeLocaleService.tr('বুকমার্ক', 'Bookmark'),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    QalbeBookmarkService.toggle(
                      QalbeBookmark(
                        id: bmId,
                        type: 'quran',
                        title: ch.titleBn,
                        subtitle: ch.categoryLabelBn,
                        arabic: ch.titleAr,
                        body: ch.shortSummaryBn,
                        savedAtMs: DateTime.now().millisecondsSinceEpoch,
                      ),
                    );
                  },
                  icon: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: saved ? QalbePalette.royalBlue : null,
                  ),
                ),
                IconButton(
                  tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    final txt =
                        '${ch.titleBn}\n${ch.titleAr}\n\n${ch.shortSummaryBn}\n\n${ch.introductionBn}\n— Qalbe Salim';
                    Clipboard.setData(ClipboardData(text: txt));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 2),
                        content: Text(
                          QalbeLocaleService.tr('অধ্যায়ের সারসংক্ষেপ কপি হয়েছে', 'Chapter summary copied'),
                          style: qalbeBnStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 20),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(3.5),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 3.5,
                  backgroundColor: cardBorder.withValues(alpha: 0.4),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    QalbePalette.emerald,
                  ),
                ),
              ),
            ),
            body: ListView(
              controller: _scrollCtrl,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 48),
              children: [
                // Paper Mode & Font Size Controls
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final m in _EncPaperMode.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(99),
                              onTap: () => setState(() => _paper = m),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _paper == m
                                      ? QalbePalette.royalBlue
                                      : cardColor,
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: _paper == m
                                        ? QalbePalette.royalBlue
                                        : cardBorder,
                                  ),
                                ),
                                child: Text(
                                  m == _EncPaperMode.light
                                      ? QalbeLocaleService.tr('হালকা', 'Light')
                                      : m == _EncPaperMode.sepia
                                          ? QalbeLocaleService.tr('সেপিয়া', 'Sepia')
                                          : QalbeLocaleService.tr('ডার্ক', 'Dark'),
                                  style: qalbeBnStyle(
                                    fontSize: 11.4,
                                    fontWeight: FontWeight.w800,
                                    color: _paper == m
                                        ? Colors.white
                                        : primaryInk,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${QalbeLocaleService.formatDigits((_progress * 100).round())}%',
                          style: qalbeBnStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: QalbePalette.emerald,
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () {
                            final cur = QalbeReadingPrefs.bodySize;
                            final next = cur < 14.0
                                ? 14.5
                                : cur < 15.5
                                    ? 16.0
                                    : cur < 17.0
                                        ? 17.5
                                        : 13.0;
                            QalbeReadingPrefs.setBodySize(next);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Text(
                              'A / A+',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: primaryInk,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Honest Editorial Verification Banner (PDF Phase 8)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isScholarVerified
                        ? QalbePalette.emerald.withValues(alpha: 0.14)
                        : const Color(0xFFFFFBEB)
                            .withValues(alpha: isDarkPaper ? 0.15 : 1.0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isScholarVerified
                          ? QalbePalette.emerald.withValues(alpha: 0.40)
                          : const Color(0xFFF59E0B).withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isScholarVerified
                            ? Icons.verified_rounded
                            : Icons.fact_check_outlined,
                        size: 16,
                        color: isScholarVerified
                            ? QalbePalette.emerald
                            : const Color(0xFFD97706),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          QalbeLocaleService.isBengali ? '${verificationLabelBn(ch.verificationStatus)} · ${translationStatusLabelBn(ch.translationStatus)}' : 'Source-compiled · Pending Scholar Review · Full text in Bengali (EN/AR summary below)',
                          style: qalbeBnStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                            color: isScholarVerified
                                ? QalbePalette.emerald
                                : (isDarkPaper
                                    ? const Color(0xFFFCD34D)
                                    : const Color(0xFF92400E)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Separate Short Summary Box (BN / EN / AR RTL switcher)
                Container(
                  key: _keyFor('summary'),
                  padding: const EdgeInsets.all(15),
                  decoration: paperCard(
                    accent: QalbePalette.violet.withValues(alpha: 0.35),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            QalbeLocaleService.tr('সংক্ষিপ্ত সারসংক্ষেপ (পূর্ণাঙ্গ অধ্যায়ের বিকল্প নয়)', 'Short Summary (not a substitute for full chapter)'),
                            style: qalbeBnStyle(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w800,
                              color: QalbePalette.violet,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final l in _EncSummaryLang.values)
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () =>
                                        setState(() => _summaryLang = l),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _summaryLang == l
                                            ? QalbePalette.violet
                                            : bgColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        l.name.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w900,
                                          color: _summaryLang == l
                                              ? Colors.white
                                              : primaryInk,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        summaryTitle,
                        textDirection: _summaryLang == _EncSummaryLang.ar
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: _summaryLang == _EncSummaryLang.ar
                            ? qalbeArabicStyle(fontSize: 19, color: primaryInk)
                            : qalbeBnStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: primaryInk,
                              ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        summaryBody,
                        textDirection: _summaryLang == _EncSummaryLang.ar
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: _summaryLang == _EncSummaryLang.ar
                            ? qalbeArabicStyle(fontSize: 16.5, color: bodyInk)
                            : qalbeBnStyle(
                                fontSize: 12.8,
                                height: 1.5,
                                color: bodyInk,
                              ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 1: Hero Title & Full Introduction
                Container(
                  key: _keyFor('intro'),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0284C7),
                        Color(0xFF0891B2),
                        Color(0xFF059669),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ch.titleBn,
                        style: qalbeBnStyle(
                          fontSize: 18.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ch.subtitleBn,
                        style: qalbeBnStyle(
                          fontSize: 12.4,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFE0F2FE),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        ch.introductionBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 2: Time & Place Context
                Container(
                  key: _keyFor('context'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(
                    accent: QalbePalette.royalBlue.withValues(alpha: 0.30),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.public_rounded,
                            size: 18,
                            color: QalbePalette.royalBlue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'সময়কাল, অবস্থান ও প্রেক্ষাপট',
                            style: qalbeBnStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: primaryInk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        ch.timePlaceContextBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize - 0.5,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: bodyInk,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 3: Detailed Chronological Sections
                ...ch.sections.asMap().entries.map(
                      (entry) => Container(
                        key: _keyFor('sec_${entry.key}'),
                        margin: const EdgeInsets.only(bottom: 13),
                        padding: const EdgeInsets.all(16),
                        decoration: paperCard(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.value.titleBn,
                              style: qalbeBnStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w900,
                                color: primaryInk,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.value.bodyBn,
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

                // Part 4: Unaltered Qur'an Evidences
                Container(
                  key: _keyFor('quran'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(
                    accent: QalbePalette.royalBlue.withValues(alpha: 0.35),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 19,
                            color: QalbePalette.royalBlue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'কুরআনের অপরিবর্তিত আয়াত ও দলিল',
                              style: qalbeBnStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: primaryInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...ch.quranEvidences.map(
                        (q) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: isDarkPaper
                                ? const Color(0xFF091B2B)
                                : isSepia
                                    ? const Color(0xFFF3E9D4)
                                    : const Color(0xFFF0F9FF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                q.surahRef,
                                style: qalbeBnStyle(
                                  fontSize: 11.4,
                                  fontWeight: FontWeight.w900,
                                  color: QalbePalette.royalBlue,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                q.arabic,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: qalbeArabicStyle(
                                  fontSize: QalbeReadingPrefs.arabicSize,
                                  color: primaryInk,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                'উচ্চারণ: ${q.pronunciationBn}',
                                style: qalbeBnStyle(
                                  fontSize: 12,
                                  color: mutedInk,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'অর্থ: ${q.translationBn}',
                                style: qalbeBnStyle(
                                  fontSize: QalbeReadingPrefs.bodySize - 0.5,
                                  fontWeight: FontWeight.w700,
                                  color: bodyInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 5: Sahih Hadith Evidences
                Container(
                  key: _keyFor('hadith'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(
                    accent: QalbePalette.emerald.withValues(alpha: 0.35),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 19,
                            color: QalbePalette.emerald,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'সহীহ হাদিসের উদ্ধৃতি ও মান',
                              style: qalbeBnStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: primaryInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...ch.hadithEvidences.map(
                        (h) => InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _showSourceSheet(
                            h.sourceId,
                            h.bookRef,
                            'মান: ${h.grade}',
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: isDarkPaper
                                  ? const Color(0xFF0A241E)
                                  : isSepia
                                      ? const Color(0xFFF3E9D4)
                                      : const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        h.bookRef,
                                        style: qalbeBnStyle(
                                          fontSize: 11.4,
                                          fontWeight: FontWeight.w900,
                                          color: isDarkPaper
                                              ? const Color(0xFF6EE7B7)
                                              : const Color(0xFF047857),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: QalbePalette.emerald
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        h.grade,
                                        style: qalbeBnStyle(
                                          fontSize: 10.4,
                                          fontWeight: FontWeight.w800,
                                          color: isDarkPaper
                                              ? const Color(0xFF6EE7B7)
                                              : const Color(0xFF047857),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  h.arabic,
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.right,
                                  style: qalbeArabicStyle(
                                    fontSize: QalbeReadingPrefs.arabicSize - 2,
                                    color: primaryInk,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  h.textBn,
                                  style: qalbeBnStyle(
                                    fontSize: QalbeReadingPrefs.bodySize - 0.5,
                                    height: QalbeReadingPrefs.lineSpacing,
                                    color: bodyInk,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'সোর্স রেজিস্ট্রি তথ্য দেখতে ট্যাপ করুন →',
                                  style: qalbeBnStyle(
                                    fontSize: 10.6,
                                    fontWeight: FontWeight.w800,
                                    color: QalbePalette.royalBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 6: Glossary
                Container(
                  key: _keyFor('glossary'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.translate_rounded,
                            size: 18,
                            color: QalbePalette.violet,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'শব্দার্থ ও ইসলামী পরিভাষা',
                            style: qalbeBnStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: primaryInk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...ch.glossary.map(
                        (g) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '• ',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: qalbeBnStyle(
                                      fontSize: 13,
                                      height: 1.45,
                                      color: bodyInk,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '${g.term}: ',
                                        style: qalbeBnStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          color: primaryInk,
                                        ),
                                      ),
                                      TextSpan(text: g.meaningBn),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 7: Scholarly Commentary & Differences of Opinion
                Container(
                  key: _keyFor('scholarly'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(
                    accent: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ধ্রুপদী আলেমগণের ব্যাখ্যা ও মতপার্থক্য',
                        style: qalbeBnStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: primaryInk,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ch.scholarlyExplanationBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize - 0.5,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: bodyInk,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDarkPaper
                              ? const Color(0xFF2D220A)
                              : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'মতভেদ ও সূক্ষ্ম তাহকীক:',
                              style: qalbeBnStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: isDarkPaper
                                    ? const Color(0xFFFCD34D)
                                    : const Color(0xFF92400E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              ch.differenceOfOpinionBn,
                              style: qalbeBnStyle(
                                fontSize: 12.6,
                                height: 1.5,
                                color: bodyInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 8: Modern Life Lessons
                Container(
                  key: _keyFor('lessons'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.task_alt_rounded,
                            size: 18,
                            color: QalbePalette.emerald,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'আধুনিক জীবনের শিক্ষা ও করণীয়',
                            style: qalbeBnStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: primaryInk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...ch.modernLessonsBn.map(
                        (l) => Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: QalbePalette.emerald,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  l,
                                  style: qalbeBnStyle(
                                    fontSize: 13.2,
                                    height: 1.45,
                                    color: bodyInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 9: Conclusion & Reflection Question
                Container(
                  key: _keyFor('conclusion'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(
                    accent: QalbePalette.royalBlue.withValues(alpha: 0.30),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'উপসংহার ও আত্মজিজ্ঞাসা',
                        style: qalbeBnStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: primaryInk,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ch.conclusionBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize - 0.5,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: bodyInk,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: QalbePalette.royalBlue
                              .withValues(alpha: isDarkPaper ? 0.16 : 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'আত্মজিজ্ঞাসা: ${ch.reflectionQuestionBn}',
                          style: qalbeBnStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isDarkPaper
                                ? const Color(0xFF7DD3FC)
                                : const Color(0xFF0369A1),
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Part 10: Clickable Bibliography Linked to Source Registry
                Container(
                  key: _keyFor('refs'),
                  padding: const EdgeInsets.all(16),
                  decoration: paperCard(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.library_books_rounded,
                            size: 18,
                            color: QalbePalette.royalBlue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'গ্রন্থপঞ্জি ও প্রামাণ্য সোর্স রেজিস্ট্রি',
                            style: qalbeBnStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: primaryInk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'যেকোনো সূত্রে ট্যাপ করলে লেখক, স্তর ও সংস্করণের বিস্তারিত দেখা যাবে।',
                        style: qalbeBnStyle(fontSize: 11.4, color: mutedInk),
                      ),
                      const SizedBox(height: 10),
                      ...ch.references.map((ref) {
                        final src = ref.resolvedSource;
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _showSourceSheet(
                            ref.sourceId,
                            ref.citation,
                            ref.note,
                          ),
                          child: Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: cardBorder),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        src?.nameBn ?? ref.sourceId,
                                        style: qalbeBnStyle(
                                          fontSize: 12.6,
                                          fontWeight: FontWeight.w900,
                                          color: QalbePalette.royalBlue,
                                        ),
                                      ),
                                      Text(
                                        ref.citation,
                                        style: qalbeBnStyle(
                                          fontSize: 11.6,
                                          color: bodyInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 17,
                                  color: mutedInk,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Mark Complete Button
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCompleted
                          ? QalbePalette.emerald
                          : QalbePalette.royalBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      setState(() => _isCompleted = !_isCompleted);
                      widget.onToggleComplete();
                    },
                    icon: Icon(
                      _isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                    ),
                    label: Text(
                      _isCompleted
                          ? 'অধ্যায়টি সম্পন্ন হয়েছে (পরিবর্তন করুন)'
                          : 'পূর্ণাঙ্গ অধ্যায় পড়া সম্পন্ন চিহ্নিত করুন',
                      style: qalbeBnStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                      ),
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
