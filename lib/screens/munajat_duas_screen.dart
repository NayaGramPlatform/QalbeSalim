import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/munajat_library.dart';
import '../services/bookmark_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';

class MunajatDuasScreen extends StatefulWidget {
  final String initialCategory;
  const MunajatDuasScreen({super.key, this.initialCategory = 'all'});

  @override
  State<MunajatDuasScreen> createState() => _MunajatDuasScreenState();
}

class _MunajatDuasScreenState extends State<MunajatDuasScreen> {
  late String _category;
  String _query = '';
  bool _showEn = true;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  List<MunajatDuaItem> get _filtered {
    final q = _query.trim().toLowerCase();
    return kMunajatDuas.where((item) {
      final catOk = _category == 'all' || item.category == _category;
      if (!catOk) return false;
      if (q.isEmpty) return true;
      return item.titleBn.toLowerCase().contains(q) ||
          item.subtitleBn.toLowerCase().contains(q) ||
          item.meaningBn.toLowerCase().contains(q) ||
          item.pronunciationBn.toLowerCase().contains(q) ||
          item.arabic.contains(_query.trim());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _filtered;

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'দোয়া কুনুত ও মুনাজাত (১৮টি)',
              style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
            ),
            actions: [
              IconButton(
                tooltip: _showEn ? 'English অনুবাদ লুকান' : 'English অনুবাদ দেখান',
                onPressed: () {
                  QalbeNativeBridge.playSound('toggle');
                  setState(() => _showEn = !_showEn);
                },
                icon: Icon(
                  Icons.translate_rounded,
                  color: _showEn ? QalbePalette.royalBlue : QalbePalette.lightMuted,
                ),
              ),
              IconButton(
                tooltip: 'পড়ার সেটিংস',
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  showReadingControlsSheet(context);
                },
                icon: const Icon(Icons.text_fields_rounded, color: QalbePalette.cyan),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              // Editorial Hero Banner
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: CustomPaint(
                          painter: IslamicGeometricPainter(color: Color(0x16FFFFFF)),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                            ),
                            child: const Icon(Icons.volunteer_activism_rounded, color: Color(0xFFFDE68A), size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'দোয়া কুনুত, নামাজ ও কুরআনী মুনাজাত',
                                  style: qalbeBnStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'বিতরের দোয়া কুনুত সহ ১৮টি প্রমাণিত মাসনূন ও কুরআনী মুনাজাত — আরবি, উচ্চারণ, অর্থ ও সহীহ সূত্রসহ।',
                                  style: qalbeBnStyle(
                                    color: const Color(0xFFE0F2FE),
                                    fontSize: 11.5,
                                    height: 1.4,
                                  ),
                                ),
                              ],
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
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'দোয়া কুনুত, রব্বানা, পিতা-মাতা বা দরূদ খুঁজুন...',
                  hintStyle: qalbeBnStyle(fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFD5E1EC)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFD5E1EC)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Clean Category Bar
              QalbeSegmentedBar<String>(
                selected: _category,
                accentColor: QalbePalette.royalBlue,
                onChanged: (v) => setState(() => _category = v),
                items: const [
                  QalbeSegmentItem(value: 'all', label: 'সব (১৮)'),
                  QalbeSegmentItem(value: 'qunoot', label: 'দোয়া কুনুত'),
                  QalbeSegmentItem(value: 'rabbana', label: 'রব্বানা মুনাজাত'),
                  QalbeSegmentItem(value: 'namaz', label: 'নামাজের দোয়া'),
                ],
              ),
              const SizedBox(height: 12),

              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      'এই নামে কোনো দোয়া পাওয়া যায়নি।',
                      style: qalbeBnStyle(color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                    ),
                  ),
                )
              else
                ...List.generate(items.length, (index) {
                  final d = items[index];
                  return _buildDuaCard(context, d, index + 1, isDark);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDuaCard(BuildContext context, MunajatDuaItem d, int index, bool isDark) {
    final isQunoot = d.category == 'qunoot';
    final accent = isQunoot
        ? QalbePalette.emerald
        : d.category == 'rabbana'
            ? QalbePalette.royalBlue
            : d.category == 'namaz'
                ? QalbePalette.cyan
                : QalbePalette.violet;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isQunoot
              ? accent.withValues(alpha: isDark ? 0.55 : 0.45)
              : (isDark ? QalbePalette.darkBorder : const Color(0xFFD8E4EF)),
          width: isQunoot ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header strip
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    toBnDigits(index),
                    style: qalbeBnStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.titleBn,
                        style: qalbeBnStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                          color: isDark ? Colors.white : QalbePalette.deepSapphire,
                        ),
                      ),
                      Text(
                        d.subtitleBn,
                        style: qalbeBnStyle(
                          fontSize: 11,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: QalbeBookmarkService.notifier,
                  builder: (_, __, ___) {
                    final saved = QalbeBookmarkService.isSaved(d.id);
                    return IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: saved ? 'বুকমার্ক সরান' : 'বুকমার্ক করুন',
                      icon: Icon(
                        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: saved ? QalbePalette.gold : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                        size: 21,
                      ),
                      onPressed: () async {
                        await QalbeBookmarkService.toggle(QalbeBookmark(
                          id: d.id,
                          type: 'dua',
                          title: d.titleBn,
                          subtitle: d.referenceBn,
                          arabic: d.arabic,
                          body: '${d.pronunciationBn}\n\n${d.meaningBn}',
                          savedAtMs: DateTime.now().millisecondsSinceEpoch,
                        ));
                      },
                    );
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'দোয়া কপি করুন',
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 19,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    Clipboard.setData(ClipboardData(
                      text: '${d.titleBn}\n\n${d.arabic}\n\nউচ্চারণ: ${d.pronunciationBn}\n\nঅর্থ: ${d.meaningBn}\n\nসূত্র: ${d.referenceBn}\n— Qalbe Salim',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('দোয়া কপি করা হয়েছে', style: qalbeBnStyle()),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Arabic (Tajweed-aware)
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: SelectableText.rich(
                    buildTajweedTextSpan(
                      arabic: d.arabic,
                      baseStyle: qalbeArabicStyle(
                        fontSize: QalbeReadingPrefs.arabicSize,
                        height: 2.05,
                        color: isDark ? Colors.white : const Color(0xFF0B2239),
                      ),
                      enabled: QalbeReadingPrefs.tajweedEnabled,
                      isDark: isDark,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(height: 12),

                // Bangla Pronunciation
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF102538) : const Color(0xFFF4F8FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'বাংলা উচ্চারণ',
                        style: qalbeBnStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        d.pronunciationBn,
                        style: qalbeBnStyle(
                          fontSize: QalbeReadingPrefs.bodySize - 0.5,
                          height: QalbeReadingPrefs.lineSpacing,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Bangla Meaning
                Text(
                  'বাংলা অর্থ: ${d.meaningBn}',
                  style: qalbeBnStyle(
                    fontSize: QalbeReadingPrefs.bodySize,
                    height: QalbeReadingPrefs.lineSpacing,
                  ),
                ),

                if (_showEn) ...[
                  const SizedBox(height: 8),
                  Text(
                    d.meaningEn,
                    style: qalbeBnStyle(
                      fontSize: QalbeReadingPrefs.bodySize - 1.5,
                      height: 1.5,
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 10),

                // Occasion & Reference
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0E2032) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? QalbePalette.darkBorder : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 14, color: accent),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              d.occasionBn,
                              style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.verified_outlined, size: 14, color: QalbePalette.emerald),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'সূত্র: ${d.referenceBn}',
                              style: qalbeBnStyle(
                                fontSize: 11,
                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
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
        ],
      ),
    );
  }
}
