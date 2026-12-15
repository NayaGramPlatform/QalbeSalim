import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/family_sunnah_library.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import 'bookmarks_screen.dart';
import 'islamic_quiz_screen.dart';
import 'ramadan_calendar_screen.dart';

class FamilySunnahScreen extends StatefulWidget {
  const FamilySunnahScreen({super.key});

  @override
  State<FamilySunnahScreen> createState() => _FamilySunnahScreenState();
}

class _FamilySunnahScreenState extends State<FamilySunnahScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _loveCtrl;
  int _section = 0;
  String _genderFilter = 'all';
  String _search = '';
  String? _copiedId;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loveCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3400))..repeat();
  }

  @override
  void dispose() {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _search.trim().toLowerCase();
    final filteredNames = kIslamicBabyNames.where((n) {
      if (_genderFilter != 'all' && n.gender != _genderFilter) return false;
      if (query.isEmpty) return true;
      return n.bnName.toLowerCase().contains(query) ||
          n.meaningBn.toLowerCase().contains(query) ||
          n.arabic.contains(query) ||
          n.noteBn.toLowerCase().contains(query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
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
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: QalbePalette.primaryBtnGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.quiz_rounded, color: Colors.white, size: 17),
                        const SizedBox(width: 6),
                        Text(QalbeLocaleService.tr('কুইজ', 'Quiz'), style: qalbeBnStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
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
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: QalbePalette.violetBtnGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.nights_stay_rounded, color: Colors.white, size: 17),
                        const SizedBox(width: 6),
                        Text(QalbeLocaleService.t('ramadan_mode'), style: qalbeBnStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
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
                    padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: QalbePalette.emeraldGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bookmark_rounded, color: Colors.white, size: 17),
                        const SizedBox(width: 6),
                        Text(QalbeLocaleService.tr('বুকমার্ক', 'Saved'), style: qalbeBnStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(18),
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
        const SizedBox(height: 16),
        if (_section == 0) ...[
          Text(
            QalbeLocaleService.tr('সন্তানের নাম রাখার ইসলামি নিয়ম', 'Islamic Rules for Naming a Child'),
            style: qalbeBnStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
            ),
          ),
          const SizedBox(height: 10),
          for (final rule in kNamingRules) _guideCard(rule, isDark, QalbePalette.royalBlue),
          const SizedBox(height: 8),
          Text(
            QalbeLocaleService.tr('অর্থবহ ৪৪টি ইসলামি নাম (ছেলে ও মেয়ে)', '44 Meaningful Islamic Baby Names (Boys & Girls)'),
            style: qalbeBnStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: QalbeLocaleService.tr('নাম বা অর্থ খুঁজুন (যেমন: আব্দুল্লাহ, আয়েশা)...', 'Search name or meaning (e.g. Abdullah, Aisha)...'),
              hintStyle: qalbeBnStyle(fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        QalbeNativeBridge.playSound('click');
                        _searchCtrl.clear();
                        setState(() => _search = '');
                      },
                      icon: const Icon(Icons.close_rounded),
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _genderChip('all', '${QalbeLocaleService.tr('সব', 'All')} (${toBnDigits(kIslamicBabyNames.length)})', isDark),
              const SizedBox(width: 8),
              _genderChip('boy', '${QalbeLocaleService.tr('ছেলে', 'Boys')} (${toBnDigits(22)})', isDark),
              const SizedBox(width: 8),
              _genderChip('girl', '${QalbeLocaleService.tr('মেয়ে', 'Girls')} (${toBnDigits(22)})', isDark),
            ],
          ),
          const SizedBox(height: 12),
          if (filteredNames.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: qalbeCardDecoration(isDark),
              child: Center(
                child: Text(
                  QalbeLocaleService.tr('কোনো নাম পাওয়া যায়নি। অন্য শব্দ দিয়ে খুঁজুন।', 'No names found. Try another search term.'),
                  style: qalbeBnStyle(
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                ),
              ),
            )
          else
            for (final n in filteredNames)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: qalbeCardDecoration(
                  isDark,
                  accentBorder: (n.gender == 'boy' ? QalbePalette.skyBlue : QalbePalette.emerald)
                      .withValues(alpha: 0.35),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: (n.gender == 'boy' ? QalbePalette.skyBlue : QalbePalette.emerald)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        toBnDigits(n.id),
                        style: qalbeBnStyle(
                          fontWeight: FontWeight.w700,
                          color: n.gender == 'boy' ? QalbePalette.skyBlue : QalbePalette.emerald,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                n.bnName,
                                style: qalbeBnStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : QalbePalette.deepSapphire,
                                ),
                              ),
                              const SizedBox(width: 8),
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
                          const SizedBox(height: 3),
                          Text(
                            '${QalbeLocaleService.tr('অর্থ', 'Meaning')}: ${n.meaningBn}',
                            style: qalbeBnStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            n.noteBn,
                            style: qalbeBnStyle(
                              fontSize: 11.5,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _copyText(
                        'name-${n.id}',
                        '${n.bnName} (${n.arabic})\nঅর্থ: ${n.meaningBn}\n${n.noteBn}',
                        QalbeLocaleService.isBengali ? '${n.bnName} নামটি' : n.bnName,
                      ),
                      icon: Icon(
                        _copiedId == 'name-${n.id}'
                            ? Icons.check_circle_rounded
                            : Icons.copy_rounded,
                        size: 19,
                        color: _copiedId == 'name-${n.id}'
                            ? QalbePalette.emerald
                            : QalbePalette.cyan,
                      ),
                    ),
                  ],
                ),
              ),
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
                                    color: i.isEven ? const Color(0xFFFFB3C6) : const Color(0xFFFDE68A),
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
                                  colors: [Color(0xFFEC4899), Color(0xFFF59E0B)],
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
}
