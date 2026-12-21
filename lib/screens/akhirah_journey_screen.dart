import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/akhirah_journey_data.dart';
import '../data/source_registry.dart';
import '../services/bookmark_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'akhirah_encyclopedia_screen.dart';

class AkhirahJourneyScreen extends StatefulWidget {
  const AkhirahJourneyScreen({super.key});

  @override
  State<AkhirahJourneyScreen> createState() => _AkhirahJourneyScreenState();
}

class _AkhirahJourneyScreenState extends State<AkhirahJourneyScreen> {
  static const String _prefKey = 'qalbe_akhirah_completed_v1';
  Set<String> _completedIds = {};

  @override
  void initState() {
    super.initState();
    _loadProgress();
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
    final total = kAkhirahJourneyChapters.length;
    final done = _completedIds.length;
    final pct = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    final primaryInk = isDark ? Colors.white : const Color(0xFF0B2545);
    final secondaryInk = isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0F4C5C);
    final accentInk = isDark ? const Color(0xFF67E8F9) : const Color(0xFF0284C7);

    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.tr('পরকালের যাত্রা · আখিরাত শিক্ষা', 'Journey of Akhirah'),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
          ),
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
          children: [
            // Vibrant Sky-Blue -> Cyan -> Emerald Progress Banner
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
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: AnimatedIslamicPatternOverlay(
                        color: Color(0x18FFFFFF),
                      ),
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
                            QalbeLocaleService.tr('কুরআন ও সহিহ হাদিস ভিত্তিক ৭ অধ্যায়', '7 Authentic Chapters · Quran & Sahih Hadith'),
                            style: qalbeBnStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          QalbeLocaleService.tr('আখিরাত ও পরকালের প্রস্তুতি', 'Preparing for the Eternal Hereafter'),
                          style: qalbeBnStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          QalbeLocaleService.tr(
                            'দুনিয়ার পরীক্ষা, বারযাখ, হাশর, মীযান, পুলসিরাত ও জান্নাত-জাহান্নামের দালিলিক পাঠ',
                            'Verified reflections on Dunya, Barzakh, Hashar, Mizan, Sirat, and Jannah',
                          ),
                          style: qalbeBnStyle(
                            fontSize: 12.2,
                            color: const Color(0xFFE0F2FE),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              QalbeLocaleService.tr('অধ্যায় পাঠ অগ্রগতি', 'Reading Progress'),
                              style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                            Text(
                              '${QalbeLocaleService.formatDigits(done)}/${QalbeLocaleService.formatDigits(total)} ${QalbeLocaleService.tr('সম্পন্ন', 'Completed')}',
                              style: qalbeBnStyle(
                                fontSize: 11.5,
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
            const SizedBox(height: 14),

            // New 5-Chapter Book-Grade Encyclopedia CTA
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
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0EA5E9), Color(0xFF059669)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF059669).withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_stories_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            QalbeLocaleService.tr(
                              'নতুন · ৫টি পূর্ণাঙ্গ গবেষণাভিত্তিক অধ্যায়',
                              'NEW · 5 Full-Length Encyclopedia Chapters',
                            ),
                            style: qalbeBnStyle(
                              fontSize: 10.6,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFCCFBF1),
                            ),
                          ),
                          Text(
                            QalbeLocaleService.tr(
                              'আখিরাত ও মুজিযা এনসাইক্লোপিডিয়া (৬,৩০০+ শব্দ)',
                              'Akhirah & Miracles Encyclopedia (6,300+ words)',
                            ),
                            style: qalbeBnStyle(
                              fontSize: 13.6,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Chapter Cards
            ...List.generate(kAkhirahJourneyChapters.length, (idx) {
              final ch = kAkhirahJourneyChapters[idx];
              final isDone = _completedIds.contains(ch.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _AkhirahChapterReaderScreen(
                          chapter: ch,
                          completed: isDone,
                          onToggleComplete: () => _toggleCompleted(ch.id),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: qalbeCardDecoration(
                      isDark,
                      accentBorder: isDone
                          ? QalbePalette.emerald.withValues(alpha: 0.55)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: isDone
                                    ? QalbePalette.emeraldGradient
                                    : const LinearGradient(
                                        colors: [Color(0xFF0284C7), Color(0xFF0891B2)],
                                      ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: isDone
                                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                                  : Text(
                                      QalbeLocaleService.formatDigits(idx + 1),
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    QalbeLocaleService.tr(ch.titleBn, ch.titleEn),
                                    style: qalbeBnStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: primaryInk,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    QalbeLocaleService.tr(ch.subtitleBn, ch.subtitleEn),
                                    style: qalbeBnStyle(
                                      fontSize: 12,
                                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(Icons.arrow_forward_ios_rounded, size: 15, color: accentInk),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0A1D2E) : const Color(0xFFF0F9FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.menu_book_rounded, size: 14, color: accentInk),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${ch.quranSurahRef} · ${ch.hadithSource}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: secondaryInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // Scholarly Verification & Consultation Note
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0E2336) : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF1F4E5F) : const Color(0xFFA7F3D0),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    size: 19,
                    color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      QalbeLocaleService.tr(
                        'সতর্কতা ও উৎস: প্রতিটি অধ্যায় বিশুদ্ধ কুরআন ও সহিহ/হাসান হাদিসের আলোকে সংকলিত। ব্যক্তিগত জটিল ফিকহি মাসআলায় সর্বদা যোগ্য ও বিশ্বস্ত আলেমের সরাসরি পরামর্শ নিন।',
                        'Authenticity Notice: Compiled from the Holy Quran and authentic Hadith. Always consult a qualified local scholar for complex personal Fiqh questions.',
                      ),
                      style: qalbeBnStyle(
                        fontSize: 11.6,
                        color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF065F46),
                        fontWeight: FontWeight.w600,
                      ),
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

class _AkhirahChapterReaderScreen extends StatefulWidget {
  final AkhirahChapterEntry chapter;
  final bool completed;
  final VoidCallback onToggleComplete;

  const _AkhirahChapterReaderScreen({
    required this.chapter,
    required this.completed,
    required this.onToggleComplete,
  });

  @override
  State<_AkhirahChapterReaderScreen> createState() => _AkhirahChapterReaderScreenState();
}

class _AkhirahChapterReaderScreenState extends State<_AkhirahChapterReaderScreen> {
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.completed;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ch = widget.chapter;
    final bmId = 'akhirah_${ch.id}';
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
                QalbeLocaleService.tr(ch.titleBn, ch.titleEn),
                style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900),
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
                        title: ch.titleBn,
                        subtitle: ch.quranSurahRef,
                        arabic: ch.quranArabic,
                        body: '${ch.quranTranslationBn}\n\n${ch.hadithTextBn}',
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
                        '${ch.titleBn}\n${ch.subtitleBn}\n\n${ch.quranArabic}\n${ch.quranTranslationBn}\n(${ch.quranSurahRef})\n\nহাদিস: ${ch.hadithTextBn} (${ch.hadithSource})\n\nদোয়া: ${ch.duaArabic}\n${ch.duaMeaningBn}\n— Qalbe Salim';
                    Clipboard.setData(ClipboardData(text: txt));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 2),
                        content: Text('অধ্যায়ের সারসংক্ষেপ কপি হয়েছে', style: qalbeBnStyle(color: Colors.white)),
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
                // Honest Editorial Gate Notice (PDF Phase 8)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: ch.verificationStatus == ContentVerificationStatus.scholarApproved
                        ? QalbePalette.emerald.withValues(alpha: 0.14)
                        : const Color(0xFFFFFBEB).withValues(alpha: isDark ? 0.14 : 1.0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: ch.verificationStatus == ContentVerificationStatus.scholarApproved
                          ? QalbePalette.emerald.withValues(alpha: 0.40)
                          : const Color(0xFFF59E0B).withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        ch.verificationStatus == ContentVerificationStatus.scholarApproved
                            ? Icons.verified_rounded
                            : Icons.fact_check_outlined,
                        size: 16,
                        color: ch.verificationStatus == ContentVerificationStatus.scholarApproved
                            ? QalbePalette.emerald
                            : const Color(0xFFD97706),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${verificationLabelBn(ch.verificationStatus)} · ${translationStatusLabelBn(ch.translationStatus)}',
                          style: qalbeBnStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: ch.verificationStatus == ContentVerificationStatus.scholarApproved
                                ? QalbePalette.emerald
                                : (isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Intro card
                Container(
                  padding: const EdgeInsets.all(16),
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
                      Text(
                        ch.subtitleBn,
                        style: qalbeBnStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFA5F3FC),
                        ),
                      ),
                      const SizedBox(height: 8),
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

                // Quran Evidence
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.royalBlue.withValues(alpha: 0.30)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.menu_book_rounded, size: 18, color: QalbePalette.royalBlue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'কুরআনের দলিল · ${ch.quranSurahRef}',
                              style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: primaryInk),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF091B2B) : const Color(0xFFF5FAFF),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          ch.quranArabic,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: qalbeArabicStyle(
                            fontSize: QalbeReadingPrefs.arabicSize,
                            color: primaryInk,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'উচ্চারণ: ${ch.quranPronunciationBn}',
                        style: qalbeBnStyle(fontSize: 12.2, color: mutedInk),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'অর্থ: ${ch.quranTranslationBn}',
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize,
                          fontWeight: FontWeight.w700,
                          color: bodyInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Hadith Evidence
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.30)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.verified_rounded, size: 18, color: QalbePalette.emerald),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'হাদিসের আলোকে · ${ch.hadithSource}',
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
                              ch.hadithGrade,
                              style: qalbeBnStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ch.hadithTextBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize,
                          height: QalbeReadingPrefs.lineSpacing,
                          color: bodyInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Detailed Sections
                ...ch.sections.map((sec) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: qalbeCardDecoration(isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            QalbeLocaleService.tr(sec.headingBn, sec.headingEn),
                            style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: primaryInk),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sec.contentBn,
                            style: qalbeBnStyle(
                              fontSize: QalbeReadingPrefs.bodySize,
                              height: QalbeReadingPrefs.lineSpacing,
                              color: bodyInk,
                            ),
                          ),
                        ],
                      ),
                    )),

                // Actionable Lessons
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: qalbeCardDecoration(isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.task_alt_rounded, size: 18, color: QalbePalette.violet),
                          const SizedBox(width: 8),
                          Text(
                            QalbeLocaleService.tr('আমলি শিক্ষা ও করণীয়', 'Actionable Lessons'),
                            style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: primaryInk),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...ch.actionableLessonsBn.map((l) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ', style: TextStyle(fontWeight: FontWeight.w900)),
                                Expanded(
                                  child: Text(
                                    l,
                                    style: qalbeBnStyle(fontSize: 13.2, color: bodyInk),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Recommended Dua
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        QalbeLocaleService.tr('এই অধ্যায়ের মাসনূন দোয়া', 'Recommended Supplication'),
                        style: qalbeBnStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ch.duaArabic,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: qalbeArabicStyle(fontSize: 22, color: primaryInk),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ch.duaMeaningBn,
                        style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w700, color: bodyInk),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Reference & Scholar Notice
                Text(
                  'তথ্যসূত্র: ${ch.referenceBook}\n${ch.scholarlyNoteBn}',
                  style: qalbeBnStyle(fontSize: 11.4, color: mutedInk),
                ),
                const SizedBox(height: 18),

                // Mark Complete Button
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
                          : QalbeLocaleService.tr('অধ্যায়টি পড়া সম্পন্ন চিহ্নিত করুন', 'Mark Chapter as Read'),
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
