import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/family_sunnah_library.dart';
import '../services/baby_names_loader.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'bookmarks_screen.dart';
import 'islamic_quiz_screen.dart';
import 'ramadan_calendar_screen.dart';
import 'youth_guidance_screen.dart';

class FamilySunnahScreen extends StatefulWidget {
  const FamilySunnahScreen({super.key});

  @override
  State<FamilySunnahScreen> createState() => _FamilySunnahScreenState();
}

class _FamilySunnahScreenState extends State<FamilySunnahScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _loveCtrl;
  int _section = 0;
  String _genderFilter = 'all';
  String _categoryFilter = 'all'; // all, prophet, sahabi, allah_name, quranic
  String _letterFilter = 'all';
  int _namesSubTab = 0; // 0 = All Halal Names (746+), 1 = Favorites, 2 = Forbidden Names
  String _search = '';
  String? _copiedId;
  int _featuredOffset = 0;
  int _visibleLimit = 60;
  final TextEditingController _searchCtrl = TextEditingController();

  void _onNamesChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _loveCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400))..repeat();
    BabyNamesLoader.namesNotifier.addListener(_onNamesChanged);
    BabyNamesLoader.favoritesNotifier.addListener(_onNamesChanged);
    BabyNamesLoader.ensureLoaded();
  }

  @override
  void dispose() {
    BabyNamesLoader.namesNotifier.removeListener(_onNamesChanged);
    BabyNamesLoader.favoritesNotifier.removeListener(_onNamesChanged);
    _loveCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _copyText(String id, String text, String label) async {
    QalbeNativeBridge.vibrate('tasbih_tick');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _copiedId = id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(QalbeLocaleService.isBengali ? '$label কপি হয়েছে' : '$label copied', style: qalbeBnStyle(color: Colors.white)),
        duration: const Duration(milliseconds: 1400),
        backgroundColor: QalbePalette.emerald,
      ),
    );
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted && _copiedId == id) {
        setState(() => _copiedId = null);
      }
    });
  }

  Widget _guideCard(SunnahGuideItem item, bool isDark, Color accent) {
    final copied = _copiedId == item.id;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark, accentBorder: accent.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titleBn,
                      style: qalbeBnStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.reference,
                      style: qalbeBnStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  final full = '${item.titleBn}\n${item.arabic ?? ""}\n${item.quranHadithBn}\nবিজ্ঞান: ${item.scienceNoteBn}\nসূত্র: ${item.reference}';
                  _copyText(item.id, full.trim(), QalbeLocaleService.tr('তথ্য', 'Details'));
                },
                icon: Icon(
                  copied ? Icons.check_circle_rounded : Icons.copy_rounded,
                  size: 20,
                  color: copied ? QalbePalette.emerald : accent,
                ),
                tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
              ),
            ],
          ),
          if (item.arabic != null && item.arabic!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF06142A) : accent.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    item.arabic!,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: qalbeArabicStyle(
                      fontSize: 20,
                      color: isDark ? Colors.white : QalbePalette.deepSapphire,
                      height: 1.9,
                    ),
                  ),
                  if (item.pronunciation != null && item.pronunciation!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${QalbeLocaleService.tr('উচ্চারণ', 'Transliteration')}: ${item.pronunciation!}',
                      style: qalbeBnStyle(
                        fontSize: 12,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            item.quranHadithBn,
            style: qalbeBnStyle(
              fontSize: 13.5,
              height: 1.65,
              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0B253A) : const Color(0xFFEBF8FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF0284C7).withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.biotech_rounded, size: 16, color: QalbePalette.skyBlue),
                    const SizedBox(width: 6),
                    Text(
                      QalbeLocaleService.tr('আধুনিক চিকিৎসা ও বিজ্ঞান', 'Modern Medicine & Science'),
                      style: qalbeBnStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? QalbePalette.brightCyan : QalbePalette.skyBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.scienceNoteBn,
                  style: qalbeBnStyle(
                    fontSize: 12.5,
                    height: 1.55,
                    color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF092820) : const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.3)),
            ),
            child: Text(
              '${QalbeLocaleService.tr('আমল ও পরামর্শ', 'Practice & Advice')}: ${item.actionTipBn}',
              style: qalbeBnStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    if (Scaffold.maybeOf(context) != null) return content;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      appBar: AppBar(
        title: Text(QalbeLocaleService.t('family_sunnah_title'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(top: false, child: content),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _search.trim().toLowerCase();
    final allNames = BabyNamesLoader.allNames;
    final favSet = BabyNamesLoader.favorites;
    final basePool = _namesSubTab == 1
        ? allNames.where((n) => favSet.contains(n.id)).toList()
        : allNames;
    final totalBoyCount = basePool.where((n) => n.gender == 'boy').length;
    final totalGirlCount = basePool.where((n) => n.gender == 'girl').length;

    // Build script-aware alphabet list tailored to the active language
    final availableLettersSet = <String>{};
    for (final n in basePool) {
      if (_genderFilter != 'all' && n.gender != _genderFilter) continue;
      if (_categoryFilter != 'all' && n.resolvedCategory != _categoryFilter) continue;
      final init = n.initialForCurrentLocale();
      if (init.isNotEmpty) availableLettersSet.add(init);
    }
    const bnOrder = ['অ', 'আ', 'ই', 'ঈ', 'উ', 'এ', 'ও', 'ক', 'খ', 'গ', 'চ', 'জ', 'ত', 'থ', 'দ', 'ধ', 'ন', 'প', 'ফ', 'ব', 'ভ', 'ম', 'য', 'র', 'ল', 'শ', 'স', 'হ'];
    const hiOrder = ['अ', 'आ', 'इ', 'ई', 'उ', 'ए', 'ओ', 'क', 'क़', 'ख', 'ग', 'च', 'ज', 'ज़', 'त', 'थ', 'द', 'ध', 'न', 'प', 'फ', 'फ़', 'ब', 'म', 'य', 'र', 'ल', 'व', 'श', 'स', 'ह'];
    const arOrder = ['أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي'];
    final availableLetters = availableLettersSet.toList()
      ..sort((a, b) {
        final code = QalbeLocaleService.current;
        final order = QalbeLocaleService.isBengali
            ? bnOrder
            : (code == 'hi' ? hiOrder : ((code == 'ar' || code == 'ur' || code == 'fa') ? arOrder : const <String>[]));
        if (order.isNotEmpty) {
          final ia = order.indexOf(a);
          final ib = order.indexOf(b);
          if (ia != -1 && ib != -1) return ia.compareTo(ib);
          if (ia != -1) return -1;
          if (ib != -1) return 1;
        }
        return a.compareTo(b);
      });
    final effectiveLetter = (_letterFilter == 'all' || availableLettersSet.contains(_letterFilter))
        ? _letterFilter
        : 'all';

    final filteredNames = basePool.where((n) {
      if (_genderFilter != 'all' && n.gender != _genderFilter) return false;
      if (_categoryFilter != 'all' && n.resolvedCategory != _categoryFilter) return false;
      if (effectiveLetter != 'all' && n.initialForCurrentLocale() != effectiveLetter) return false;
      if (query.isEmpty) return true;
      return n.bnName.toLowerCase().contains(query) ||
          n.resolvedEnName.toLowerCase().contains(query) ||
          n.resolvedHiName.toLowerCase().contains(query) ||
          n.meaningBn.toLowerCase().contains(query) ||
          n.displayMeaning.toLowerCase().contains(query) ||
          n.arabic.contains(query) ||
          n.noteBn.toLowerCase().contains(query) ||
          n.displayNote.toLowerCase().contains(query);
    }).toList();

    final daySeed = DateTime.now().year * 366 + DateTime.now().month * 31 + DateTime.now().day;
    final featuredName = allNames.isNotEmpty
        ? allNames[(daySeed + _featuredOffset) % allNames.length]
        : null;
    final visibleNames = filteredNames.length > _visibleLimit
        ? filteredNames.sublist(0, _visibleLimit)
        : filteredNames;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 14, 16, MediaQuery.paddingOf(context).bottom + 18),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const IslamicQuizScreen()));
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: QalbePalette.primaryBtnGradient,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.quiz_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 5),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              QalbeLocaleService.tr('কুইজ', 'Quiz'),
                              maxLines: 1,
                              style: qalbeBnStyle(color: Colors.white, fontSize: 12.2, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RamadanCalendarScreen()));
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: QalbePalette.violetBtnGradient,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.nights_stay_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 5),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              QalbeLocaleService.t('ramadan_mode'),
                              maxLines: 1,
                              style: qalbeBnStyle(color: Colors.white, fontSize: 12.2, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksScreen()));
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: QalbePalette.emeraldGradient,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bookmark_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 5),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              QalbeLocaleService.tr('বুকমার্ক', 'Saved'),
                              maxLines: 1,
                              style: qalbeBnStyle(color: Colors.white, fontSize: 12.2, fontWeight: FontWeight.w800),
                            ),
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
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
          decoration: BoxDecoration(
            gradient: QalbePalette.heroGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: QalbePalette.sapphire.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: CustomPaint(
                  painter: IslamicGeometricPainter(color: Color(0x38FFFFFF)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.family_restroom_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      QalbeLocaleService.tr('ইসলামি পরিবার, সন্তান ও দাম্পত্য', 'Islamic Family, Children & Marriage'),
                      style: qalbeBnStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      QalbeLocaleService.tr('পবিত্র কোরআন, সহিহ হাদিস ও আধুনিক চিকিৎসা বিজ্ঞান', 'Holy Quran, Sahih Hadith & Modern Health Guidance'),
                      style: qalbeBnStyle(
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.85),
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
        const SizedBox(height: 14),
        Row(
          children: [
            _tabChip(0, QalbeLocaleService.tr('নাম ও নিয়ম', 'Names & Rules'), Icons.child_care_rounded, isDark),
            const SizedBox(width: 8),
            _tabChip(1, QalbeLocaleService.tr('জন্মের আগে-পরে', 'Birth & Care'), Icons.volunteer_activism_rounded, isDark),
            const SizedBox(width: 8),
            _tabChip(2, QalbeLocaleService.tr('দাম্পত্য বিধান', 'Marriage'), Icons.favorite_rounded, isDark),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () {
            QalbeNativeBridge.playSound('click');
            Navigator.push(context, MaterialPageRoute(builder: (_) => const YouthGuidanceScreen()));
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF064E3B).withValues(alpha: 0.55), const Color(0xFF0C4A6E).withValues(alpha: 0.45)]
                    : [const Color(0xFFECFDF5), const Color(0xFFF0F9FF)],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.38)),
            ),
            child: Row(
              children: [
                const Icon(Icons.psychology_alt_rounded, color: QalbePalette.emerald, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    QalbeLocaleService.tr(
                      'যৌবন, চরিত্র সুরক্ষা, মযী-মনী ফিকহ ও বিবাহ প্রস্তুতি (প্রশ্নোত্তর)',
                      'Youth Guidance, Purity Fiqh & Marriage Prep Q&A',
                    ),
                    style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w800, color: isDark ? Colors.white : QalbePalette.emerald),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: QalbePalette.emerald),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (_section == 0) ...[
          Text(
            QalbeLocaleService.tr('সন্তানের নাম রাখার ইসলামি নিয়ম', 'Islamic Rules for Naming a Child'),
            style: qalbeBnStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(height: 10),
          _buildEditorialPhotoBanner(
            assetPath: 'assets/images/islamic_baby_names_hero.jpg',
            title: QalbeLocaleService.t('baby_names_hero_title'),
            subtitle: QalbeLocaleService.t('baby_names_hero_sub'),
            accent: QalbePalette.royalBlue,
            showLoveGlow: false,
          ),
          const SizedBox(height: 12),
          // Featured Name of the Day Hero Card
          if (featuredName != null) ...[
            _buildFeaturedNameCard(featuredName, favSet.contains(featuredName.id), isDark),
            const SizedBox(height: 12),
          ],
          // 3-way sub-tab: Halal Names (746+) | Favorites | Forbidden Names
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? QalbePalette.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1), width: 1.2),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: GestureDetector(
                    onTap: () {
                      QalbeNativeBridge.playSound('toggle');
                      setState(() {
                        _namesSubTab = 0;
                        _visibleLimit = 60;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                      decoration: BoxDecoration(
                        gradient: _namesSubTab == 0
                            ? const LinearGradient(colors: [QalbePalette.royalBlue, QalbePalette.skyBlue])
                            : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${QalbeLocaleService.t('baby_names_valid_tab')} (${QalbeLocaleService.formatDigits(allNames.length)})',
                          maxLines: 1,
                          style: qalbeBnStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _namesSubTab == 0
                                ? Colors.white
                                : (isDark ? QalbePalette.darkInk : QalbePalette.deepSapphire),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 3,
                  child: GestureDetector(
                    onTap: () {
                      QalbeNativeBridge.playSound('toggle');
                      setState(() {
                        _namesSubTab = 1;
                        _visibleLimit = 60;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                      decoration: BoxDecoration(
                        gradient: _namesSubTab == 1
                            ? const LinearGradient(colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)])
                            : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '♥ ${QalbeLocaleService.t('baby_fav_tab')} (${QalbeLocaleService.formatDigits(favSet.length)})',
                          maxLines: 1,
                          style: qalbeBnStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _namesSubTab == 1
                                ? Colors.white
                                : (isDark ? QalbePalette.darkInk : const Color(0xFF9D174D)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  flex: 4,
                  child: GestureDetector(
                    onTap: () {
                      QalbeNativeBridge.playSound('toggle');
                      setState(() => _namesSubTab = 2);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                      decoration: BoxDecoration(
                        gradient: _namesSubTab == 2
                            ? const LinearGradient(colors: [Color(0xFFDC2626), Color(0xFFEA580C)])
                            : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${QalbeLocaleService.t('baby_names_forbidden_tab')} (${QalbeLocaleService.formatDigits(kForbiddenNamingRules.length)})',
                          maxLines: 1,
                          style: qalbeBnStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _namesSubTab == 2
                                ? Colors.white
                                : (isDark ? QalbePalette.darkInk : const Color(0xFF991B1B)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_namesSubTab == 2) ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626).withValues(alpha: isDark ? 0.16 : 0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.gavel_rounded, color: Color(0xFFDC2626), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      QalbeLocaleService.t('baby_names_forbidden_intro'),
                      style: qalbeBnStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF7F1D1D),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final fRule in kForbiddenNamingRules) _buildForbiddenNameCard(fRule, isDark),
            const SizedBox(height: 8),
            for (final rule in kNamingRules) _guideCard(rule, isDark, QalbePalette.royalBlue),
          ] else ...[
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() {
                _search = v;
                _visibleLimit = 60;
              }),
              decoration: InputDecoration(
                hintText: QalbeLocaleService.t('baby_names_search_hint'),
                hintStyle: qalbeBnStyle(fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          QalbeNativeBridge.playSound('click');
                          _searchCtrl.clear();
                          setState(() {
                            _search = '';
                            _visibleLimit = 60;
                          });
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
                filled: true,
                fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _genderChip('all', '${QalbeLocaleService.tr('সব', 'All')} (${QalbeLocaleService.formatDigits(basePool.length)})', isDark),
                const SizedBox(width: 8),
                _genderChip('boy', '${QalbeLocaleService.tr('ছেলে', 'Boys')} (${QalbeLocaleService.formatDigits(totalBoyCount)})', isDark),
                const SizedBox(width: 8),
                _genderChip('girl', '${QalbeLocaleService.tr('মেয়ে', 'Girls')} (${QalbeLocaleService.formatDigits(totalGirlCount)})', isDark),
              ],
            ),
            const SizedBox(height: 10),
            // Category Filter Chips (All, Prophets, Sahaba, Names of Allah, Quranic)
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _categoryChip('all', QalbeLocaleService.t('baby_cat_all'), isDark),
                  const SizedBox(width: 6),
                  _categoryChip('prophet', QalbeLocaleService.t('baby_cat_prophet'), isDark),
                  const SizedBox(width: 6),
                  _categoryChip('sahabi', QalbeLocaleService.t('baby_cat_sahabi'), isDark),
                  const SizedBox(width: 6),
                  _categoryChip('awliya', QalbeLocaleService.tr('অলি ও ইমাম', 'Awliya & Imams'), isDark),
                  const SizedBox(width: 6),
                  _categoryChip('allah_name', QalbeLocaleService.t('baby_cat_allah'), isDark),
                  const SizedBox(width: 6),
                  _categoryChip('quranic', QalbeLocaleService.t('baby_cat_quranic'), isDark),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Script-Aware Regional Alphabet Filter Bar (Bn অ-হ / Ar أ-ي / Hi अ-ह / Latin A-Z)
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _letterChip('all', QalbeLocaleService.t('all_letters'), effectiveLetter == 'all', isDark),
                  const SizedBox(width: 6),
                  for (final ch in availableLetters) ...[
                    _letterChip(ch, ch, effectiveLetter == ch, isDark),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (filteredNames.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: qalbeCardDecoration(isDark),
                child: Center(
                  child: Text(
                    _namesSubTab == 1
                        ? QalbeLocaleService.t('baby_fav_empty')
                        : QalbeLocaleService.tr('কোনো নাম পাওয়া যায়নি। অন্য অক্ষর বা শব্দ দিয়ে খুঁজুন।', 'No names found. Try another letter or search term.'),
                    textAlign: TextAlign.center,
                    style: qalbeBnStyle(
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                  ),
                ),
              )
            else ...[
              for (final n in visibleNames) _buildBabyNameCard(n, favSet.contains(n.id), isDark),
              if (filteredNames.length > visibleNames.length)
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 8),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      QalbeNativeBridge.playSound('click');
                      setState(() => _visibleLimit += 80);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: BorderSide(color: QalbePalette.royalBlue.withValues(alpha: 0.65), width: 1.4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.expand_more_rounded, color: QalbePalette.royalBlue),
                    label: Text(
                      '${QalbeLocaleService.t('baby_show_more')} (${QalbeLocaleService.formatDigits(filteredNames.length - visibleNames.length)})',
                      style: qalbeBnStyle(fontWeight: FontWeight.w800, color: QalbePalette.royalBlue),
                    ),
                  ),
                ),
            ],
          ],
        ] else if (_section == 1) ...[
          _buildEditorialPhotoBanner(
            assetPath: 'assets/images/parenting_family_warmth.jpg',
            title: QalbeLocaleService.tr('মা-বাবার স্নেহ ও সুন্নাহময় নতুন জীবন', 'Warmth of Islamic Parenting & New Life'),
            subtitle: QalbeLocaleService.tr('গর্ভাবস্থা থেকে নবজাতকের সুন্নাহ ও আধুনিক যত্ন', 'From pregnancy care to Sunnah welcoming of your newborn'),
            accent: QalbePalette.emerald,
            showLoveGlow: true,
          ),
          const SizedBox(height: 14),
          Text(
            QalbeLocaleService.tr('সন্তান জন্মের আগে (গর্ভাবস্থায়) করণীয়', 'Guidance During Pregnancy'),
            style: qalbeBnStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in kPreBirthGuide) _guideCard(item, isDark, QalbePalette.emerald),
          const SizedBox(height: 8),
          Text(
            QalbeLocaleService.tr('সন্তান জন্মের পরে গুরুত্বপূর্ণ সুন্নাহ ও চিকিৎসা', 'Post-Birth Sunnah & Modern Care'),
            style: qalbeBnStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in kPostBirthGuide) _guideCard(item, isDark, QalbePalette.cyan),
        ] else ...[
          _buildEditorialPhotoBanner(
            assetPath: 'assets/images/marital_love_hero.jpg',
            title: QalbeLocaleService.tr('সাকীনা, মাওয়াদ্দাহ ও হালাল ভালোবাসা', 'Sakinah, Mawaddah & Halal Marital Love'),
            subtitle: QalbeLocaleService.tr('وَجَعَلَ بَيْنَكُم مَّوَدَّةً وَرَحْمَةً · প্রশান্ত, কোমল ও বরকতময় দাম্পত্য জীবন', '“And He placed between you affection and mercy” (Quran 30:21)'),
            accent: const Color(0xFFEC4899),
            showLoveGlow: true,
          ),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E173B), const Color(0xFF2B1330)]
                    : [const Color(0xFFFFF1F5), const Color(0xFFF5F3FF)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFEC4899).withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.favorite_rounded, color: Color(0xFFEC4899), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    QalbeLocaleService.tr('ইসলামে হালাল দাম্পত্য জীবন ইবাদত, ভালোবাসা, পবিত্রতা ও প্রশান্তির মাধ্যম। নিচের প্রতিটি বিস্তারিত গাইড পবিত্র কোরআন, নবীজি ﷺ-এর কোমল সুন্নাহ এবং আধুনিক চিকিৎসা ও মনোবিজ্ঞানের আলোকে সাজানো হয়েছে।', 'In Islam, lawful married life is a sanctuary of love, worship, mercy, and peace. Each detailed guide below blends the Quran, Prophetic Sunnah, and modern family psychology.'),
                    style: qalbeBnStyle(
                      fontSize: 12.6,
                      height: 1.55,
                      color: isDark ? QalbePalette.darkInk : QalbePalette.deepSapphire,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final item in kMaritalIntimacyGuide) _guideCard(item, isDark, const Color(0xFFDB2777)),
        ],
      ],
    );
  }

  Widget _buildEditorialPhotoBanner({
    required String assetPath,
    required String title,
    required String subtitle,
    required Color accent,
    required bool showLoveGlow,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.06),
                    const Color(0xCC0D1829),
                  ],
                ),
              ),
            ),
          ),
          if (showLoveGlow)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _loveCtrl,
                builder: (_, __) {
                  final t = _loveCtrl.value;
                  final pulse = 0.85 + 0.22 * math.sin(t * 2 * math.pi);
                  return IgnorePointer(
                    child: Stack(
                      children: [
                        for (int i = 0; i < 6; i++)
                          Positioned(
                            right: 16.0 + (i * 34.0) % 130,
                            bottom: 24.0 + (((t + i * 0.17) % 1.0) * 115.0),
                            child: Opacity(
                              opacity: (math.sin(((t + i * 0.17) % 1.0) * math.pi)).clamp(0.0, 0.85),
                              child: Transform.scale(
                                scale: 0.75 + (i % 3) * 0.18,
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFFF6B9D).withValues(alpha: 0.7),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    size: 15 + (i % 3) * 4,
                                    color: i.isEven ? const Color(0xFFFFB3C6) : const Color(0xFFA5F3FC),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Transform.scale(
                            scale: pulse,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFEC4899), Color(0xFF7C3AED)],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFEC4899).withValues(alpha: 0.65),
                                    blurRadius: 14,
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: qalbeBnStyle(color: Colors.white, fontSize: 16.2, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: qalbeBnStyle(color: const Color(0xFFFFE4E6), fontSize: 11.6, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabChip(int idx, String label, IconData icon, bool isDark) {
    final active = _section == idx;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          QalbeNativeBridge.vibrate('tasbih_tick');
          setState(() => _section = idx);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.primaryBtnGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: active
                    ? Colors.white
                    : (isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: qalbeBnStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? Colors.white
                      : (isDark ? Colors.white : QalbePalette.deepSapphire),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedNameCard(IslamicBabyName n, bool isFav, bool isDark) {
    final isBoy = n.gender == 'boy';
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isBoy
              ? const [Color(0xFF0D47A1), Color(0xFF0284C7), Color(0xFF00A3E0)]
              : const [Color(0xFF065F46), Color(0xFF059669), Color(0xFF0D9488)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: (isBoy ? QalbePalette.royalBlue : QalbePalette.emerald).withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: IslamicGeometricPainter(color: Color(0x32FFFFFF)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '✨ ${QalbeLocaleService.t('baby_featured_title')}',
                  style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  setState(() => _featuredOffset += 7);
                },
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shuffle_rounded, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        QalbeLocaleService.tr('অন্য নাম', 'Next'),
                        style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.displayName,
                      style: qalbeBnStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${QalbeLocaleService.tr('অর্থ', 'Meaning')}: ${n.displayMeaning}',
                      style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.94)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      n.displayNote,
                      style: qalbeBnStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.82)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                n.arabic,
                style: qalbeArabicStyle(fontSize: 26, color: Colors.white, height: 1.3),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: () {
                  QalbeNativeBridge.vibrate('tasbih_tick');
                  BabyNamesLoader.toggleFavorite(n.id);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: isFav ? const Color(0xFFEC4899) : Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: Colors.white, size: 15),
                      const SizedBox(width: 5),
                      Text(
                        QalbeLocaleService.t('baby_fav_tab'),
                        style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _copyText(
                  'feat-${n.id}',
                  '${n.displayName} (${n.arabic})\n${QalbeLocaleService.tr('অর্থ', 'Meaning')}: ${n.displayMeaning}\n${n.displayNote}',
                  n.displayName,
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.copy_rounded, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(QalbeLocaleService.tr('কপি', 'Copy'), style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  QalbeNativeBridge.playSound('click');
                  QalbeNativeBridge.sharePlainText(
                    '✨ ${n.displayName} (${n.arabic})\n${QalbeLocaleService.tr('অর্থ', 'Meaning')}: ${n.displayMeaning}\n${n.displayNote}\n— Qalbe Salim',
                    subject: n.displayName,
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.share_rounded, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(QalbeLocaleService.tr('শেয়ার', 'Share'), style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _categoryChip(String value, String label, bool isDark) {
    final active = _categoryFilter == value;
    return GestureDetector(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        setState(() {
          _categoryFilter = value;
          _visibleLimit = 60;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? QalbePalette.emerald : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? QalbePalette.emerald : (isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1)),
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: qalbeBnStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : (isDark ? QalbePalette.darkInk : QalbePalette.deepSapphire),
          ),
        ),
      ),
    );
  }

  Widget _buildBabyNameCard(IslamicBabyName n, bool isFav, bool isDark) {
    final accent = n.gender == 'boy' ? QalbePalette.skyBlue : QalbePalette.emerald;
    final cat = n.resolvedCategory;
    final String heritageLabel;
    final Color heritageColor;
    switch (cat) {
      case 'prophet':
        heritageLabel = QalbeLocaleService.tr('নবী/রাসূল', 'Prophet');
        heritageColor = QalbePalette.royalBlue;
        break;
      case 'sahabi':
        heritageLabel = QalbeLocaleService.tr('সাহাবী/সাহাবিয়া', 'Companion');
        heritageColor = QalbePalette.emerald;
        break;
      case 'awliya':
        heritageLabel = QalbeLocaleService.tr('অলি ও ইমাম', 'Awliya / Imam');
        heritageColor = QalbePalette.violet;
        break;
      case 'allah_name':
        heritageLabel = QalbeLocaleService.tr('আল্লাহর নামযুক্ত', 'Divine Attribute');
        heritageColor = QalbePalette.cyan;
        break;
      case 'quranic':
        heritageLabel = QalbeLocaleService.tr('কুরআনিক', 'Quranic');
        heritageColor = QalbePalette.skyBlue;
        break;
      default:
        heritageLabel = QalbeLocaleService.tr('হালাল আরবি', 'Halal Arabic');
        heritageColor = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: qalbeCardDecoration(
        isDark,
        accentBorder: accent.withValues(alpha: 0.38),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              n.initialForCurrentLocale(),
              style: qalbeBnStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      n.displayName,
                      style: qalbeBnStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                      ),
                    ),
                    if (n.displayName != n.arabic)
                      Text(
                        n.arabic,
                        style: qalbeArabicStyle(
                          fontSize: 17,
                          height: 1.2,
                          color: n.gender == 'boy'
                              ? (isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue)
                              : QalbePalette.emerald,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: heritageColor.withValues(alpha: isDark ? 0.16 : 0.09),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: heritageColor.withValues(alpha: 0.32)),
                  ),
                  child: Text(
                    heritageLabel,
                    style: qalbeBnStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white.withValues(alpha: 0.9) : heritageColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${QalbeLocaleService.tr('অর্থ', 'Meaning')}: ${n.displayMeaning}',
                  style: qalbeBnStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  n.displayNote,
                  style: qalbeBnStyle(
                    fontSize: 11.5,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  QalbeNativeBridge.vibrate('tasbih_tick');
                  BabyNamesLoader.toggleFavorite(n.id);
                },
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 19,
                  color: isFav ? const Color(0xFFEC4899) : (isDark ? QalbePalette.darkMuted : const Color(0xFF94A3B8)),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _copyText(
                  'name-${n.id}',
                  '${n.displayName} (${n.arabic})\n${QalbeLocaleService.tr('অর্থ', 'Meaning')}: ${n.displayMeaning}\n${n.displayNote}',
                  n.displayName,
                ),
                icon: Icon(
                  _copiedId == 'name-${n.id}' ? Icons.check_circle_rounded : Icons.copy_rounded,
                  size: 18,
                  color: _copiedId == 'name-${n.id}' ? QalbePalette.emerald : QalbePalette.cyan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _genderChip(String value, String label, bool isDark) {
    final active = _genderFilter == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          QalbeNativeBridge.playSound('click');
          setState(() => _genderFilter = value);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? QalbePalette.royalBlue
                : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? QalbePalette.royalBlue
                  : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Text(
            label,
            style: qalbeBnStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active
                  ? Colors.white
                  : (isDark ? QalbePalette.darkInk : QalbePalette.deepSapphire),
            ),
          ),
        ),
      ),
    );
  }

  Widget _letterChip(String value, String label, bool active, bool isDark) {
    return GestureDetector(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        setState(() => _letterFilter = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? QalbePalette.royalBlue
              : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? QalbePalette.royalBlue
                : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
          ),
        ),
        child: Text(
          label,
          style: qalbeBnStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: active
                ? Colors.white
                : (isDark ? Colors.white : QalbePalette.deepSapphire),
          ),
        ),
      ),
    );
  }

  Widget _buildForbiddenNameCard(ForbiddenNameRule rule, bool isDark) {
    final accent = rule.severity == 'haram'
        ? const Color(0xFFDC2626)
        : (rule.severity == 'makruh' ? const Color(0xFFD97706) : QalbePalette.emerald);
    final badgeText = rule.severity == 'haram'
        ? QalbeLocaleService.t('severity_haram')
        : (rule.severity == 'makruh'
            ? QalbeLocaleService.t('severity_makruh')
            : QalbeLocaleService.t('severity_sunnah'));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark, accentBorder: accent.withValues(alpha: 0.45)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  badgeText,
                  style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w900, color: accent),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  rule.reference,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            rule.displayTitle,
            style: qalbeBnStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.14 : 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              rule.arabicProof,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: qalbeArabicStyle(
                fontSize: 19,
                height: 1.75,
                color: isDark ? Colors.white : QalbePalette.deepSapphire,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            rule.displayLogic,
            style: qalbeBnStyle(
              fontSize: 13.2,
              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.25)),
            ),
            child: Text(
              rule.displayExamples,
              style: qalbeBnStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w700,
                color: accent,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              rule.displayAlternative,
              style: qalbeBnStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w700,
                color: isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
