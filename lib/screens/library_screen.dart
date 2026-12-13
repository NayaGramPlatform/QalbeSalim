import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/asmaul_husna.dart';
import '../data/offline_library.dart';
import '../services/bookmark_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/qalbe_components.dart';
import 'janazah_guide_screen.dart';
import 'surah_reader_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _tab = 0; // 0=Quran, 1=Hadith, 2=99 Names, 3=Science & Islam, 4=Akhirah
  String _search = '';
  double _arabicSize = 23;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _search.trim().toLowerCase();

    return Column(
      children: [
        // Top Smart Search + Arabic Font Size Controls
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                  style: qalbeBnStyle(fontSize: 13.5),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: QalbeLocaleService.tr('সূরা, আয়াত, হাদিস, ৯৯ নাম বা বিজ্ঞান খুঁজুন...', 'Search Surah, Ayat, Hadith, 99 Names or Science...'),
                    hintStyle: qalbeBnStyle(
                      fontSize: 12.5,
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20, color: QalbePalette.cyan),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _search = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? QalbePalette.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: QalbeLocaleService.tr('আরবি ছোট করুন', 'Decrease Arabic size'),
                      onPressed: () {
                        QalbeNativeBridge.playSound('click');
                        setState(() => _arabicSize = (_arabicSize - 2).clamp(18, 32));
                      },
                      icon: const Icon(Icons.text_decrease_rounded, size: 18),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: QalbeLocaleService.tr('আরবি বড় করুন', 'Increase Arabic size'),
                      onPressed: () {
                        QalbeNativeBridge.playSound('click');
                        setState(() => _arabicSize = (_arabicSize + 2).clamp(18, 32));
                      },
                      icon: const Icon(Icons.text_increase_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Horizontal Category Tabs
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              _tabBtn(isDark, 0, '${QalbeLocaleService.t('tab_quran')} (${toBnDigits(kQuranAyats.length)})', Icons.menu_book_rounded),
              _tabBtn(isDark, 1, '${QalbeLocaleService.tr('সহীহ হাদিস', 'Sahih Hadith')} (${toBnDigits(kSahihHadiths.length)})', Icons.auto_stories_rounded),
              _tabBtn(isDark, 2, QalbeLocaleService.tr('৯৯ নাম', '99 Names'), Icons.auto_awesome_rounded),
              _tabBtn(isDark, 3, QalbeLocaleService.tr('বিজ্ঞান ও ইসলাম', 'Science & Islam'), Icons.science_rounded),
              _tabBtn(isDark, 4, QalbeLocaleService.tr('আখিরাত ও হৃদয়', 'Hereafter & Heart'), Icons.hourglass_bottom_rounded),
            ],
          ),
        ),

        Expanded(
          child: ValueListenableBuilder<List<QalbeBookmark>>(
            valueListenable: QalbeBookmarkService.notifier,
            builder: (_, __, ___) {
              if (_tab == 0) return _buildQuranList(isDark, q);
              if (_tab == 1) return _buildHadithList(isDark, q);
              if (_tab == 2) return _buildNamesList(isDark, q);
              if (_tab == 3) return _buildScienceList(isDark, q);
              return _buildGraveList(isDark, q);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuranList(bool isDark, String q) {
    final items = q.isEmpty
        ? kQuranAyats
        : kQuranAyats
            .where((a) =>
                a.surah.toLowerCase().contains(q) ||
                a.meaningBn.toLowerCase().contains(q) ||
                a.lessonBn.toLowerCase().contains(q))
            .toList();
    if (items.isEmpty) {
      return QalbeEmptyState(
        icon: Icons.search_off_rounded,
        title: QalbeLocaleService.tr('কোনো আয়াত পাওয়া যায়নি', 'No verses found'),
        subtitle: QalbeLocaleService.tr('অন্য শব্দ দিয়ে খুঁজে দেখুন।', 'Try searching with another keyword.'),
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
      itemCount: items.length + 1,
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  Navigator.push(ctx, MaterialPageRoute(builder: (_) => const SurahReaderScreen()));
                },
                child: Ink(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: QalbePalette.heroGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.tr('সম্পূর্ণ আল-কোরআন (১১৪ সূরা ও ১৮ নামাজ সূরা)', 'Complete Al-Quran (114 Surahs & 18 Salah Surahs)'),
                              style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13.8),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              QalbeLocaleService.tr('আরবি, বাংলা উচ্চারণ ও অর্থসহ নামাজের প্রয়োজনীয় সূরা', 'Arabic text, audio recitation & translation for all 114 Surahs'),
                              style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        final a = items[i - 1];
        return _readingCard(
          isDark: isDark,
          bookmarkId: 'quran_${a.id}',
          bookmarkType: 'quran',
          header: a.surah,
          badgeColor: QalbePalette.royalBlue,
          arabic: a.arabic,
          pronunciation: a.pronunciation,
          body: a.meaningBn,
          noteLabel: QalbeLocaleService.tr('তাফসির ও শিক্ষা', 'Tafsir & Lesson'),
          noteText: a.lessonBn,
          copyText: '${a.arabic}\n${a.meaningBn}\n— ${a.surah}',
        );
      },
    );
  }

  Widget _buildHadithList(bool isDark, String q) {
    final items = q.isEmpty
        ? kSahihHadiths
        : kSahihHadiths
            .where((h) =>
                h.titleBn.toLowerCase().contains(q) ||
                h.textBn.toLowerCase().contains(q) ||
                h.source.toLowerCase().contains(q))
            .toList();
    if (items.isEmpty) {
      return QalbeEmptyState(
        icon: Icons.search_off_rounded,
        title: QalbeLocaleService.tr('কোনো হাদিস পাওয়া যায়নি', 'No Hadith found'),
        subtitle: QalbeLocaleService.tr('অন্য শব্দ দিয়ে খুঁজে দেখুন।', 'Try searching with another keyword.'),
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final h = items[i];
        return _readingCard(
          isDark: isDark,
          bookmarkId: 'hadith_${h.id}',
          bookmarkType: 'hadith',
          header: '${QalbeLocaleService.tr('সূত্র', 'Source')}: ${h.source}',
          badgeColor: QalbePalette.emerald,
          title: h.titleBn,
          arabic: h.arabic,
          body: h.textBn,
          copyText: '${h.titleBn}\n${h.arabic}\n${h.textBn}\n— ${h.source}',
        );
      },
    );
  }

  Widget _buildNamesList(bool isDark, String q) {
    final items = q.isEmpty
        ? kAsmaulHusna
        : kAsmaulHusna
            .where((n) =>
                n.bnName.toLowerCase().contains(q) ||
                n.meaningBn.toLowerCase().contains(q) ||
                n.displayName.toLowerCase().contains(q) ||
                n.displayMeaning.toLowerCase().contains(q))
            .toList();
    if (items.isEmpty) {
      return QalbeEmptyState(
        icon: Icons.search_off_rounded,
        title: QalbeLocaleService.tr('কোনো নাম পাওয়া যায়নি', 'No Names found'),
        subtitle: QalbeLocaleService.tr('অন্য শব্দ দিয়ে খুঁজে দেখুন।', 'Try searching with another keyword.'),
      );
    }
    return GridView.builder(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (_, i) {
        final n = items[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: QalbePalette.cyan.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  toBnDigits(n.number),
                  style: qalbeBnStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: QalbePalette.cyan,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                n.arabic,
                textAlign: TextAlign.center,
                style: qalbeArabicStyle(
                  fontSize: 22,
                  height: 1.4,
                  color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepSapphire,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                n.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                n.displayMeaning,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: qalbeBnStyle(
                  fontSize: 11,
                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScienceList(bool isDark, String q) {
    final items = q.isEmpty
        ? kQuranMiracles
        : kQuranMiracles
            .where((m) =>
                m.titleBn.toLowerCase().contains(q) ||
                m.scienceNoteBn.toLowerCase().contains(q) ||
                m.meaningBn.toLowerCase().contains(q))
            .toList();
    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: QalbePalette.violet.withValues(alpha: isDark ? 0.18 : 0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: QalbePalette.violet.withValues(alpha: 0.30)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.verified_outlined, color: QalbePalette.violet, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  QalbeLocaleService.tr('বিজ্ঞান ও কুরআন নীতিমালা: কুরআন হলো হেদায়াতের কিতাব—বিজ্ঞানগ্রন্থ নয়। এখানে প্রতিটি আয়াতের প্রাসঙ্গিক প্রকৃতি ও মহাকাশ ভাবনা নির্ভরযোগ্য বৈজ্ঞানিক তথ্যের সাথে ভারসাম্যপূর্ণভাবে তুলে ধরা হয়েছে।', 'Quran & Science Note: The Quran is a Book of Guidance, not a science textbook. Each verse below pairs its reflections on nature and cosmology with verified scientific context.'),
                  style: qalbeBnStyle(fontSize: 12, height: 1.48),
                ),
              ),
            ],
          ),
        ),
        for (final m in items)
          _readingCard(
            isDark: isDark,
            bookmarkId: 'science_${m.id}',
            bookmarkType: 'science',
            header: m.surahRef,
            badgeColor: QalbePalette.violet,
            title: m.titleBn,
            arabic: m.arabic,
            pronunciation: m.pronunciation,
            body: '${m.meaningBn}\n\n${m.reflectionBn}',
            noteLabel: QalbeLocaleService.tr('বৈজ্ঞানিক প্রেক্ষাপট', 'Scientific Context'),
            noteText: m.scienceNoteBn,
            copyText: '${m.titleBn} (${m.surahRef})\n${m.arabic}\n${m.meaningBn}\n${m.scienceNoteBn}',
          ),
      ],
    );
  }

  Widget _buildGraveList(bool isDark, String q) {
    final items = q.isEmpty
        ? kGraveReminders
        : kGraveReminders
            .where((g) => g.titleBn.toLowerCase().contains(q) || g.bodyBn.toLowerCase().contains(q))
            .toList();
    return ListView.builder(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
      itemCount: items.length + 1,
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0A2A43), Color(0xFF0F4C5C), Color(0xFF0B5D51)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
                  bottom: BorderSide(color: Colors.black.withValues(alpha: 0.30), width: 3),
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x280A2A43), blurRadius: 14, offset: Offset(0, 6)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: const Color(0x66FDE68A)),
                        ),
                        child: const Icon(Icons.mosque_rounded, color: Color(0xFFFDE68A), size: 23),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.tr('জানাজার নামাজ ও কবর যিয়ারত গাইড', 'Janazah Prayer & Grave Visit Guide'),
                              style: qalbeBnStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              QalbeLocaleService.tr('৪ তাকবীর, প্রাপ্তবয়স্ক ও শিশুর দোয়া এবং দাফনের সুন্নত', '4 Takbirs, adult & child supplications, and Sunnah of burial'),
                              style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  QalbePrimaryButton(
                    label: QalbeLocaleService.tr('জানাজার নামাজের পূর্ণ নিয়ম দেখুন', 'Open Complete Janazah Guide'),
                    icon: Icons.auto_stories_rounded,
                    gradient: const LinearGradient(colors: [Color(0xFFD97706), Color(0xFFB45309)]),
                    onTap: () => Navigator.push(
                      ctx,
                      MaterialPageRoute(builder: (_) => const JanazahGuideScreen()),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final g = items[i - 1];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(g.titleBn, style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(g.bodyBn, style: qalbeBnStyle(fontSize: 13.5, height: 1.58)),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: QalbePalette.cyan.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  g.closingBn,
                  style: qalbeBnStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? QalbePalette.brightCyan : QalbePalette.sapphire,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabBtn(bool isDark, int index, String label, IconData icon) {
    final active = _tab == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          QalbeNativeBridge.playSound('click');
          setState(() => _tab = index);
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.primaryBtnGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? Colors.white : QalbePalette.royalBlue,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: qalbeBnStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: active
                      ? Colors.white
                      : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _readingCard({
    required bool isDark,
    required String bookmarkId,
    required String bookmarkType,
    required String header,
    required Color badgeColor,
    String? title,
    required String arabic,
    String? pronunciation,
    required String body,
    String? noteLabel,
    String? noteText,
    required String copyText,
  }) {
    final saved = QalbeBookmarkService.isBookmarked(bookmarkId);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
                  color: badgeColor.withValues(alpha: isDark ? 0.22 : 0.11),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  header,
                  style: qalbeBnStyle(
                    color: badgeColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: QalbeLocaleService.tr('বুকমার্ক', 'Bookmark'),
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  QalbeBookmarkService.toggle(
                    QalbeBookmark(
                      id: bookmarkId,
                      type: bookmarkType,
                      title: title ?? header,
                      subtitle: title != null ? header : (noteText ?? ''),
                      arabic: arabic,
                      body: body,
                      savedAtMs: DateTime.now().millisecondsSinceEpoch,
                    ),
                  );
                },
                icon: Icon(
                  saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  size: 20,
                  color: saved ? badgeColor : null,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  Clipboard.setData(ClipboardData(text: copyText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(QalbeLocaleService.tr('ক্লিপবোর্ডে কপি হয়েছে', 'Copied to clipboard'), style: qalbeBnStyle())),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
              ),
            ],
          ),
          if (title != null) ...[
            const SizedBox(height: 6),
            Text(title, style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
          if (arabic.isNotEmpty) ...[
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.rtl,
              child: RichText(
                textAlign: TextAlign.right,
                text: buildTajweedTextSpan(
                  arabic: arabic,
                  baseStyle: qalbeArabicStyle(
                    fontSize: _arabicSize,
                    height: 2.0,
                    color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepSapphire,
                  ),
                  enabled: bookmarkType == 'quran' && QalbeReadingPrefs.tajweedEnabled,
                  isDark: isDark,
                ),
              ),
            ),
          ],
          if (pronunciation != null && pronunciation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              pronunciation,
              style: qalbeBnStyle(
                color: QalbePalette.cyan,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(body, style: qalbeBnStyle(fontSize: QalbeReadingPrefs.bodySize, height: QalbeReadingPrefs.lineSpacing)),
          if (noteText != null && noteText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: isDark ? 0.16 : 0.07),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${noteLabel ?? QalbeLocaleService.tr('ব্যাখ্যা', 'Note')}: $noteText',
                style: qalbeBnStyle(fontSize: 12.5, height: 1.48),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
