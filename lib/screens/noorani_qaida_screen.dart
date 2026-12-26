import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/noorani_qaida_data.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class NooraniQaidaScreen extends StatefulWidget {
  const NooraniQaidaScreen({super.key});

  @override
  State<NooraniQaidaScreen> createState() => _NooraniQaidaScreenState();
}

class _NooraniQaidaScreenState extends State<NooraniQaidaScreen> {
  int _tab = 0; // 0: Letters (29), 1: Makhraj (17 + Diagram), 2: Harakat, 3: Joined & Madd, 4: Tajweed
  String _zoneFilter = 'all';

  Color _zoneColor(String zone) {
    switch (zone) {
      case 'jawf':
        return QalbePalette.royalBlue; // Warm Gold
      case 'halq':
        return QalbePalette.royalBlue; // Sapphire Blue
      case 'lisan':
        return QalbePalette.emerald; // Emerald Green
      case 'shafatan':
        return QalbePalette.cyan; // Luminous Cyan
      case 'khayshum':
        return QalbePalette.violet; // Royal Violet
      default:
        return QalbePalette.royalBlue;
    }
  }

  void _showLetterModal(BuildContext context, QaidaLetter letter) {
    QalbeNativeBridge.playSound('click');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = letter.isHeavy ? QalbePalette.violet : _zoneColor(letter.makhrajZone);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: isDark ? QalbePalette.darkBg : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.4),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accent, accent.withValues(alpha: 0.75)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Text(
                      letter.arabic,
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 5,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${QalbeLocaleService.t('qaida_letter_num')} ${QalbeLocaleService.formatDigits(letter.index)}/${QalbeLocaleService.formatDigits(29)}',
                                style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: accent),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: (letter.isHeavy ? QalbePalette.royalBlue : QalbePalette.emerald)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                letter.isHeavy
                                    ? QalbeLocaleService.t('qaida_heavy_badge')
                                    : QalbeLocaleService.t('qaida_light_badge'),
                                style: qalbeBnStyle(
                                  fontSize: 10.8,
                                  fontWeight: FontWeight.w800,
                                  color: letter.isHeavy ? QalbePalette.royalBlue : QalbePalette.emerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${letter.displayName} (${letter.nameEn})',
                          style: qalbeBnStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _modalInfoBox(
                isDark: isDark,
                icon: Icons.record_voice_over_rounded,
                color: accent,
                title: QalbeLocaleService.t('qaida_makhraj_label'),
                body: letter.displayMakhraj,
              ),
              const SizedBox(height: 10),
              _modalInfoBox(
                isDark: isDark,
                icon: Icons.menu_book_rounded,
                color: QalbePalette.royalBlue,
                title: QalbeLocaleService.t('qaida_how_to_read'),
                body: letter.displayHowToRead,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      QalbeLocaleService.t('qaida_harakat_examples'),
                      style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      letter.examples,
                      textAlign: TextAlign.center,
                      style: qalbeBnStyle(fontSize: 17.5, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _modalInfoBox(
                isDark: isDark,
                icon: Icons.warning_amber_rounded,
                color: QalbePalette.royalBlue,
                title: QalbeLocaleService.t('qaida_caution_label'),
                body: letter.displayCaution,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modalInfoBox({
    required bool isDark,
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w800, color: color)),
                const SizedBox(height: 3),
                Text(body, style: qalbeBnStyle(fontSize: 13, height: 1.48)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                QalbeLocaleService.t('noorani_qaida_title'),
                style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
              ),
              Text(
                QalbeLocaleService.t('noorani_qaida_sub'),
                style: qalbeBnStyle(
                  fontSize: 11,
                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                ),
              ),
            ],
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 14),
              child: Center(
                child: Text(
                  'القَاعِدَةُ النُّورَانِيَّةُ',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: QalbePalette.royalBlue,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            // 1. Editorial Hero Card
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0A4D8C), Color(0xFF0369A1), Color(0xFF0F766E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: QalbePalette.royalBlue.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.34,
                        child: Image.asset(
                          'assets/images/qaida_book_hero.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF062C56).withValues(alpha: 0.84),
                              const Color(0xFF0A4D8C).withValues(alpha: 0.68),
                              const Color(0xFF0F766E).withValues(alpha: 0.80),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                            ),
                            child: Text(
                              '📖 ${QalbeLocaleService.t('qaida_start_from_scratch')}',
                              style: qalbeBnStyle(
                                color: const Color(0xFFFFFFFF),
                                fontSize: 11.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'اقْرَأْ بِاسْمِ رَبِّكَ الَّذِي خَلَقَ',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            QalbeLocaleService.t('qaida_iqra_meaning'),
                            textAlign: TextAlign.center,
                            style: qalbeBnStyle(
                              color: const Color(0xFFE0F2FE),
                              fontSize: 12.6,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _heroStat(QalbeLocaleService.formatDigits(29), QalbeLocaleService.t('qaida_tab_letters')),
                              _heroStat(QalbeLocaleService.formatDigits(17), QalbeLocaleService.t('qaida_tab_makhraj')),
                              _heroStat(QalbeLocaleService.formatDigits(5), QalbeLocaleService.t('qaida_zones_short')),
                              _heroStat(QalbeLocaleService.formatDigits(7), QalbeLocaleService.t('qaida_heavy_short')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // 2. Crisp Scrollable 5-Tab Bar (Highly Visible Active & Inactive Buttons)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _tabChip(0, '১. ${QalbeLocaleService.t('qaida_tab_letters')}', isDark),
                  _tabChip(1, '২. ${QalbeLocaleService.t('qaida_tab_makhraj')}', isDark),
                  _tabChip(2, '৩. ${QalbeLocaleService.t('qaida_tab_harakat')}', isDark),
                  _tabChip(3, '৪. ${QalbeLocaleService.t('qaida_tab_madd')}', isDark),
                  _tabChip(4, '৫. ${QalbeLocaleService.t('qaida_tab_tajweed')}', isDark),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 3. Active Tab Content
            if (_tab == 0) ..._buildLettersTab(context, isDark),
            if (_tab == 1) ..._buildMakhrajTab(isDark),
            if (_tab == 2) ..._buildLessonList(kHarakatLessons, QalbePalette.royalBlue, isDark),
            if (_tab == 3) ...[
              _buildMaddVisualChartCard(isDark),
              ..._buildLessonList(kMurakkabatMaddLessons, QalbePalette.emerald, isDark),
            ],
            if (_tab == 4) ..._buildLessonList(kTajweedPracticeLessons, QalbePalette.violet, isDark),
          ],
        ),
      ),
    );
  }

  Widget _heroStat(String val, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Text(
              val,
              style: qalbeBnStyle(color: const Color(0xFFFFFFFF), fontSize: 16, fontWeight: FontWeight.w900),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: qalbeBnStyle(color: Colors.white, fontSize: 10.6, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(int idx, String label, bool isDark) {
    final active = _tab == idx;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          QalbeNativeBridge.playSound('click');
          setState(() => _tab = idx);
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.heroGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: active ? 1.5 : 1.2,
              color: active
                  ? QalbePalette.royalBlue
                  : (isDark ? QalbePalette.darkBorder : const Color(0xFFBBD3EB)),
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: QalbePalette.royalBlue.withValues(alpha: 0.22),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: qalbeBnStyle(
              fontSize: 12.6,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.royalBlue),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildLettersTab(BuildContext context, bool isDark) {
    return [
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: QalbePalette.royalBlue.withValues(alpha: 0.24)),
        ),
        child: Row(
          children: [
            const Icon(Icons.touch_app_rounded, color: QalbePalette.royalBlue, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                QalbeLocaleService.t('qaida_tap_letter_hint'),
                style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700, height: 1.4),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),

      // 4-Column RTL Arabic Alphabet Grid (all 29 letters)
      Directionality(
        textDirection: TextDirection.rtl,
        child: GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kQaidaLetters.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 9,
            crossAxisSpacing: 9,
            childAspectRatio: 0.86,
          ),
          itemBuilder: (ctx, i) {
            final letter = kQaidaLetters[i];
            final accent = letter.isHeavy ? QalbePalette.violet : _zoneColor(letter.makhrajZone);
            return InkWell(
              onTap: () => _showLetterModal(context, letter),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? QalbePalette.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: letter.isHeavy
                        ? QalbePalette.violet.withValues(alpha: 0.45)
                        : (isDark ? QalbePalette.darkBorder : const Color(0xFFD5E4F2)),
                    width: letter.isHeavy ? 1.5 : 1.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: isDark ? 0.12 : 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (letter.isHeavy)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: QalbePalette.violet.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          QalbeLocaleService.t('qaida_heavy_short'),
                          style: qalbeBnStyle(fontSize: 8.6, fontWeight: FontWeight.w800, color: QalbePalette.violet),
                        ),
                      ),
                    Text(
                      letter.arabic,
                      style: TextStyle(
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF0A3A66),
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        letter.displayName,
                        maxLines: 1,
                        style: qalbeBnStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),

      const SizedBox(height: 18),

      // 7 Heavy Letters Card (خ ص ض غ ط ق ظ)
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? QalbePalette.darkCard : const Color(0xFFF5F3FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: QalbePalette.violet.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.campaign_rounded, color: QalbePalette.violet, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    QalbeLocaleService.t('qaida_seven_heavy_title'),
                    style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: QalbePalette.violet),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? QalbePalette.darkBg : Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'خ   ص   ض   غ   ط   ق   ظ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: QalbePalette.violet,
                  letterSpacing: 3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              QalbeLocaleService.t('qaida_seven_heavy_desc'),
              style: qalbeBnStyle(fontSize: 12.6, height: 1.5),
            ),
          ],
        ),
      ),

      const SizedBox(height: 14),

      // Similar-Sounding Letters Caution Card
      Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 21),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    QalbeLocaleService.t('qaida_similar_caution_title'),
                    style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final item in kSimilarLetterPairs)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.07),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark ? QalbePalette.darkBg : Colors.white,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        item.pair,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: QalbePalette.royalBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        QalbeLocaleService.isBengali ? item.noteBn : item.noteEn,
                        style: qalbeBnStyle(fontSize: 12.4, fontWeight: FontWeight.w700, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildMakhrajTab(bool isDark) {
    final filtered = _zoneFilter == 'all'
        ? kSeventeenMakharij
        : kSeventeenMakharij.where((m) => m.zoneKey == _zoneFilter).toList();

    return [
      // AI-Designed Vocal Tract Diagram Card + Color Legend
      Container(
        padding: const EdgeInsets.all(14),
        decoration: qalbeCardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              QalbeLocaleService.t('qaida_makhraj_diagram_title'),
              style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isDark ? QalbePalette.darkBg : const Color(0xFFF5FAFF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: QalbePalette.royalBlue.withValues(alpha: 0.45), width: 1.4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.asset(
                  'assets/images/makhraj_guide_visual.jpg',
                  height: 230,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: QalbePalette.cyan.withValues(alpha: 0.25)),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _makhrajPinBadge('১', QalbeLocaleService.isBengali ? 'হালক (গলা): ء ه ع ح غ خ' : '1. Halq (Throat)', QalbePalette.cyan),
                  _makhrajPinBadge('২', QalbeLocaleService.isBengali ? 'লিসান (জিহ্বা): ১৮ হরফ' : '2. Lisan (Tongue)', QalbePalette.royalBlue),
                  _makhrajPinBadge('৩', QalbeLocaleService.isBengali ? 'জাওফ (তালু/ফাঁকা): ا و ي' : '3. Jawf (Palate)', QalbePalette.violet),
                  _makhrajPinBadge('৪', QalbeLocaleService.isBengali ? 'শাফাতান (ঠোঁট): ف ب م و' : '4. Shafatan (Lips)', QalbePalette.emerald),
                  _makhrajPinBadge('৫', QalbeLocaleService.isBengali ? 'খাইশূম (নাসিকা): গুন্নাহ' : '5. Khayshum (Nasal)', const Color(0xFF0D9488)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                _zonePill('all', QalbeLocaleService.t('all_label'), QalbePalette.royalBlue, isDark),
                _zonePill('jawf', QalbeLocaleService.isBengali ? 'জাওফ (ফাঁকা)' : 'Al-Jawf', QalbePalette.royalBlue, isDark),
                _zonePill('halq', QalbeLocaleService.isBengali ? 'হালক (গলা)' : 'Throat', QalbePalette.royalBlue, isDark),
                _zonePill('lisan', QalbeLocaleService.isBengali ? 'লিসান (জিহ্বা)' : 'Tongue', QalbePalette.emerald, isDark),
                _zonePill('shafatan', QalbeLocaleService.isBengali ? 'শাফাতান (ঠোঁট)' : 'Lips', QalbePalette.cyan, isDark),
                _zonePill('khayshum', QalbeLocaleService.isBengali ? 'খাইশূম (নাক)' : 'Nasal', QalbePalette.violet, isDark),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),

      for (final m in filtered)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _zoneColor(m.zoneKey),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      QalbeLocaleService.formatDigits(m.number),
                      style: qalbeBnStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.displayZone,
                          style: qalbeBnStyle(
                            fontSize: 10.8,
                            fontWeight: FontWeight.w800,
                            color: _zoneColor(m.zoneKey),
                          ),
                        ),
                        Text(
                          m.displayTitle,
                          style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _zoneColor(m.zoneKey).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      m.letters,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: _zoneColor(m.zoneKey),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                m.displayDesc,
                style: qalbeBnStyle(
                  fontSize: 12.8,
                  height: 1.5,
                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _zoneColor(m.zoneKey).withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${QalbeLocaleService.t('qaida_example_prefix')}: ${m.exampleWord}',
                  style: qalbeBnStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : QalbePalette.lightInk,
                  ),
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _zonePill(String key, String label, Color color, bool isDark) {
    final active = _zoneFilter == key;
    return InkWell(
      onTap: () {
        QalbeNativeBridge.playSound('click');
        setState(() => _zoneFilter = key);
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? color : color.withValues(alpha: isDark ? 0.18 : 0.09),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: active ? 1.0 : 0.35)),
        ),
        child: Text(
          label,
          style: qalbeBnStyle(
            fontSize: 11.4,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : color,
          ),
        ),
      ),
    );
  }

  Widget _makhrajPinBadge(String num, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Text(
              num,
              style: qalbeBnStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildMaddVisualChartCard(bool isDark) {
    final isBn = QalbeLocaleService.isBengali;
    final rows = [
      (
        isBn ? 'মাদ্দে আসলি ও বদল' : 'Madd Asli & Badal',
        isBn ? '২ হরকত' : '2 Beats',
        'قَالَ · قِيلَ · يَقُولُ · آمَنُوا',
        2,
        QalbePalette.emerald,
      ),
      (
        isBn ? 'মাদ্দে মুত্তাসিল ও মুনফাসিল' : 'Muttasil & Munfasil',
        isBn ? '৪–৫ হরকত' : '4–5 Beats',
        'جَاءَ · السَّمَاءُ · يَا أَيُّهَا',
        4,
        QalbePalette.royalBlue,
      ),
      (
        isBn ? 'মাদ্দে আরিদ ও লীন' : 'Madd Arid & Leen',
        isBn ? '২/৪/৬ হরকত' : '2/4/6 Beats',
        'الْعَالَمِينَ · خَوْفٍ · قُرَيْشٍ',
        4,
        QalbePalette.cyan,
      ),
      (
        isBn ? 'মাদ্দে লাযিম' : 'Madd Lazim',
        isBn ? 'পূর্ণ ৬ হরকত' : 'Full 6 Beats',
        'وَلَا الضَّالِّينَ · الٓمٓ · الْحَاقَّةُ',
        6,
        QalbePalette.violet,
      ),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10203A) : const Color(0xFFF5FAFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: QalbePalette.royalBlue.withValues(alpha: 0.35),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: isDark ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  QalbeLocaleService.tr('ভিজ্যুয়াল মাদ্দ ওয়েভ চার্ট', 'Visual Madd Waveform Guide'),
                  style: qalbeBnStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: QalbePalette.emerald,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  QalbeLocaleService.tr('২ · ৪–৫ · ৬ হরকত', '2 · 4–5 · 6 Beats'),
                  style: qalbeBnStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w800,
                    color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final r in rows)
            Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0A172E) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: r.$5.withValues(alpha: 0.30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.$1,
                          style: qalbeBnStyle(
                            fontSize: 12.6,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : QalbePalette.deepSapphire,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: r.$5,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          r.$2,
                          style: qalbeBnStyle(
                            fontSize: 10.6,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    height: 22,
                    child: CustomPaint(
                      painter: _MaddWavePainter(beats: r.$4, color: r.$5),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r.$3,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFFE0F2FE) : const Color(0xFF0A3A66),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            QalbeLocaleService.tr(
              'নিচের প্রতিটি মাদ্দ ও মুরাক্কাবাত তখতিতে ৫টি করে সহীহ কুরআনি উদাহরণ দেওয়া হয়েছে—আঙুলের কর গুনে অনুশীলন করুন।',
              'Each Takhti page below includes 5 authentic Quranic word examples—practice aloud counting every beat steadily.',
            ),
            style: qalbeBnStyle(
              fontSize: 12,
              height: 1.45,
              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildLessonList(List<QaidaLessonCard> items, Color accent, bool isDark) {
    final isBn = QalbeLocaleService.isBengali;
    final pageBg = isDark ? const Color(0xFF10203A) : const Color(0xFFF5FAFF);
    final frameColor = QalbePalette.cyan;
    return items.map((item) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: pageBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: frameColor.withValues(alpha: isDark ? 0.42 : 0.55),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accent.withValues(alpha: isDark ? 0.28 : 0.22),
              width: 1.1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Book Header Ribbon: Takhti Number + Rule Category Badge
              Row(
                children: [
                  if (item.displayTakhti.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [accent, accent.withValues(alpha: 0.78)],
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        item.displayTakhti,
                        style: qalbeBnStyle(
                          fontSize: 10.8,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                  ],
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: frameColor.withValues(alpha: isDark ? 0.22 : 0.14),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        item.displayBadge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: qalbeBnStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isDark ? const Color(0xFF0284C7) : QalbePalette.deepSapphire,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                item.displayTitle,
                style: qalbeBnStyle(
                  fontSize: 15.6,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : const Color(0xFF0A2E5C),
                ),
              ),
              const SizedBox(height: 10),
              // Illuminated Arabic Plaque
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0A172E) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: frameColor.withValues(alpha: 0.40)),
                ),
                child: Text(
                  item.arabicSample,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFFE0F2FE) : const Color(0xFF0A3A66),
                    height: 1.55,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item.displayDesc,
                style: qalbeBnStyle(
                  fontSize: 13,
                  height: 1.58,
                  color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B),
                ),
              ),
              if (item.fiveExamples.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  isBn
                      ? '✦ কুরআনি ৫টি উদাহরণ (অনুশীলন বোর্ড):'
                      : '✦ 5 Quranic Practice Examples:',
                  style: qalbeBnStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (int i = 0; i < item.fiveExamples.length; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: isDark
                              ? accent.withValues(alpha: 0.16)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: accent.withValues(alpha: isDark ? 0.38 : 0.28),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: accent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                QalbeLocaleService.formatDigits(i + 1),
                                style: qalbeBnStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              item.fiveExamples[i],
                              style: qalbeBnStyle(
                                fontSize: 13.4,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : const Color(0xFF0A3A66),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '✦ ${QalbeLocaleService.t('qaida_practice_prefix')}: ${item.practiceRow}',
                    style: qalbeBnStyle(
                      fontSize: 13.6,
                      fontWeight: FontWeight.w800,
                      color: QalbePalette.emerald,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }).toList();
  }
}


class _MaddWavePainter extends CustomPainter {
  final int beats;
  final Color color;

  const _MaddWavePainter({required this.beats, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      bgPaint,
    );

    final activeRatio = (beats / 6.0).clamp(0.25, 1.0);
    final waveWidth = size.width * activeRatio;
    final wavePaint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    const steps = 60;
    final cycles = beats.toDouble();
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * waveWidth;
      final y = size.height / 2 + math.sin(t * cycles * math.pi * 2) * (size.height * 0.36);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, wavePaint);

    // Draw beat marker dots
    final dotPaint = Paint()..color = color;
    for (int b = 1; b <= beats; b++) {
      final bx = (b / beats) * waveWidth;
      canvas.drawCircle(Offset(bx.clamp(3.0, size.width - 3.0), size.height / 2), 3.4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MaddWavePainter oldDelegate) =>
      oldDelegate.beats != beats || oldDelegate.color != color;
}
