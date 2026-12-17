import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/shirk_bidah_data.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import 'islamic_stories_screen.dart';

class ShirkBidahScreen extends StatefulWidget {
  final String initialCategory; // 'all' | 'tawheed' | 'shirk' | 'bidah' | 'tawbah'
  const ShirkBidahScreen({super.key, this.initialCategory = 'all'});

  @override
  State<ShirkBidahScreen> createState() => _ShirkBidahScreenState();
}

class _ShirkBidahScreenState extends State<ShirkBidahScreen> {
  late String _category;
  String _search = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    QalbeNativeBridge.vibrate('light');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(QalbeLocaleService.t('copied_msg')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Color _accentFor(String cat) {
    switch (cat) {
      case 'tawheed':
        return QalbePalette.royalBlue;
      case 'shirk':
        return const Color(0xFFDC2626);
      case 'bidah':
        return const Color(0xFFD97706);
      case 'tawbah':
        return QalbePalette.emerald;
      default:
        return QalbePalette.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _search.trim().toLowerCase();
    final items = kShirkBidahTopics.where((t) {
      if (_category == 'stories') {
        final combined = '${t.badgeBn} ${t.badgeEn} ${t.titleBn} ${t.titleEn}'.toLowerCase();
        if (!combined.contains('গল্প') && !combined.contains('story') && !combined.contains('ঘটনা')) {
          return false;
        }
      } else if (_category != 'all' && t.category != _category) {
        return false;
      }
      if (q.isEmpty) return true;
      return t.displayTitle.toLowerCase().contains(q) ||
          t.displayExplanation.toLowerCase().contains(q) ||
          t.displayLogic.toLowerCase().contains(q) ||
          t.titleBn.toLowerCase().contains(q) ||
          t.titleEn.toLowerCase().contains(q) ||
          t.arabicProof.contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          QalbeLocaleService.t('shirk_bidah_title'),
          style: qalbeBnStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : QalbePalette.deepSapphire,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          // AI-designed Hero Banner
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    'assets/images/tawheed_shirk_bidah_hero.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [QalbePalette.deepSapphire, QalbePalette.royalBlue, QalbePalette.emerald],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF0A2463).withValues(alpha: 0.18),
                          const Color(0xFF0A2463).withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          QalbeLocaleService.t('shirk_bidah_badge'),
                          style: qalbeBnStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        QalbeLocaleService.t('shirk_bidah_title'),
                        style: qalbeBnStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        QalbeLocaleService.t('shirk_bidah_subtitle'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: qalbeBnStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Search Bar
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: QalbeLocaleService.t('shirk_bidah_search'),
              hintStyle: qalbeBnStyle(fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      onPressed: () {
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            ),
          ),
          const SizedBox(height: 12),
          // 5 Filter Chips: All, Tawheed, Shirk, Bid'ah, Tawbah
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _catChip('all', QalbeLocaleService.tr('সব', 'All'), Icons.menu_book_rounded, isDark),
                const SizedBox(width: 8),
                _catChip('tawheed', QalbeLocaleService.t('cat_tawheed'), Icons.brightness_7_rounded, isDark),
                const SizedBox(width: 8),
                _catChip('shirk', QalbeLocaleService.t('cat_shirk'), Icons.shield_outlined, isDark),
                const SizedBox(width: 8),
                _catChip('bidah', QalbeLocaleService.t('cat_bidah'), Icons.balance_rounded, isDark),
                const SizedBox(width: 8),
                _catChip('stories', QalbeLocaleService.tr('গল্প ও ঘটনা', 'Stories'), Icons.history_edu_rounded, isDark),
                const SizedBox(width: 8),
                _catChip('tawbah', QalbeLocaleService.t('cat_tawbah'), Icons.favorite_rounded, isDark),
              ],
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () {
              QalbeNativeBridge.playSound('click');
              Navigator.push(context, MaterialPageRoute(builder: (_) => const IslamicStoriesScreen()));
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: QalbePalette.violet.withValues(alpha: isDark ? 0.18 : 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: QalbePalette.violet.withValues(alpha: 0.30)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_stories_rounded, color: QalbePalette.violet, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      QalbeLocaleService.tr(
                        '৭০+ ঈমান জাগানিয়া সত্য ঘটনা ও মুজিযা পড়ুন (নবী, সাহাবা ও ইতিহাস)',
                        'Read 25+ Inspiring Stories of Prophets & Companions',
                      ),
                      style: qalbeBnStyle(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : QalbePalette.violet,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: QalbePalette.violet),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: qalbeCardDecoration(isDark),
              child: Center(
                child: Text(
                  QalbeLocaleService.tr('কোনো ফলাফল পাওয়া যায়নি।', 'No matching topics found.'),
                  style: qalbeBnStyle(color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                ),
              ),
            )
          else
            for (final topic in items) _buildTopicCard(topic, isDark),
        ],
      ),
    );
  }

  Widget _catChip(String value, String label, IconData icon, bool isDark) {
    final active = _category == value;
    final accent = _accentFor(value);
    return GestureDetector(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        setState(() => _category = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: active ? accent : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? accent : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: active ? Colors.white : accent),
            const SizedBox(width: 6),
            Text(
              label,
              style: qalbeBnStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.deepSapphire),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicCard(AqeedahTopic topic, bool isDark) {
    final accent = _accentFor(topic.category);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark, accentBorder: accent.withValues(alpha: 0.4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  topic.displayBadge,
                  style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w900, color: accent),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                onPressed: () => _copy(
                  '${topic.displayTitle}\n\n${topic.arabicProof}\n${topic.displayProofMeaning}\n(${topic.reference})\n\n${topic.displayExplanation}\n\n${topic.displayLogic}\n\n${topic.displayAction}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            topic.displayTitle,
            style: qalbeBnStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.14 : 0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  topic.arabicProof,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: qalbeArabicStyle(
                    fontSize: 20,
                    height: 1.8,
                    color: isDark ? Colors.white : QalbePalette.deepSapphire,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black.withValues(alpha: 0.24) : Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withValues(alpha: 0.22)),
                  ),
                  child: Text(
                    topic.displayProofMeaning,
                    style: qalbeBnStyle(
                      fontSize: 12.6,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFE0F2FE) : QalbePalette.deepSapphire,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  topic.reference,
                  textAlign: TextAlign.right,
                  style: qalbeBnStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            QalbeLocaleService.tr('তাফসীর ও বিস্তারিত ব্যাখ্যা:', 'Detailed Tafsir & Explanation:'),
            style: qalbeBnStyle(
              fontSize: 11.8,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            topic.displayExplanation,
            style: qalbeBnStyle(
              fontSize: 13.5,
              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
              height: 1.62,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.18 : 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_rounded, size: 17, color: QalbePalette.royalBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    topic.displayLogic,
                    style: qalbeBnStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepSapphire,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: isDark ? 0.18 : 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified_rounded, size: 17, color: QalbePalette.emerald),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    topic.displayAction,
                    style: qalbeBnStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
