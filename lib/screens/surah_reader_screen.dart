import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/surah_library.dart';
import '../services/bookmark_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({super.key});

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  String _query = '';
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _query.trim().toLowerCase();
    final filtered = kCompleteSurahs.where((s) {
      if (q.isEmpty) return true;
      return s.nameBn.toLowerCase().contains(q) ||
          s.nameEn.toLowerCase().contains(q) ||
          s.nameAr.contains(q) ||
          s.number.toString() == q;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'পূর্ণাঙ্গ সূরা পাঠ',
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(color: Color(0x18FFFFFF)),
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
                          ),
                          child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'নামাজ ও দৈনন্দিন প্রয়োজনীয় সূরা',
                                style: qalbeBnStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'আরবি, বাংলা উচ্চারণ, বাংলা ও ইংরেজি অর্থসহ (${toBnDigits(kCompleteSurahs.length)}টি সূরা)',
                                style: qalbeBnStyle(
                                  color: const Color(0xFFCCFBF1),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: TextField(
              controller: _ctrl,
              onChanged: (v) => setState(() => _query = v),
              style: qalbeBnStyle(fontSize: 13.5),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'সূরার নাম খুঁজুন (যেমন: ফাতিহা, কুরসী, ইখলাস)...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20, color: QalbePalette.cyan),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _ctrl.clear();
                          setState(() => _query = '');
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
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final s = filtered[idx];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => _SurahDetailPage(surah: s)),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: qalbeCardDecoration(isDark),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: QalbePalette.sapphireGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              toBnDigits(s.number),
                              style: qalbeBnStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.nameBn,
                                  style: qalbeBnStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${s.nameEn} · ${s.typeBn}',
                                  style: qalbeBnStyle(
                                    fontSize: 11.5,
                                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                s.nameAr,
                                textDirection: TextDirection.rtl,
                                style: qalbeArabicStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 13,
                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SurahDetailPage extends StatefulWidget {
  final CompleteSurah surah;
  const _SurahDetailPage({required this.surah});

  @override
  State<_SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<_SurahDetailPage> {
  double _arabicSize = 25;
  bool _showPronunciation = true;
  bool _showEnglish = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = widget.surah;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.nameBn,
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'আরবি ছোট করুন',
            icon: const Icon(Icons.text_decrease_rounded, size: 20),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              setState(() => _arabicSize = (_arabicSize - 2).clamp(18, 36));
            },
          ),
          IconButton(
            tooltip: 'আরবি বড় করুন',
            icon: const Icon(Icons.text_increase_rounded, size: 20),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              setState(() => _arabicSize = (_arabicSize + 2).clamp(18, 36));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: IslamicGeometricPainter(color: Color(0x18FFFFFF)),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        s.nameAr,
                        textDirection: TextDirection.rtl,
                        style: qalbeArabicStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFDE68A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.nameBn} · ${s.nameEn}',
                        textAlign: TextAlign.center,
                        style: qalbeBnStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.typeBn,
                        style: qalbeBnStyle(
                          fontSize: 12,
                          color: const Color(0xFFCCFBF1),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          s.fazilatBn,
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(
                            fontSize: 12,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                      ),
                      if (s.showBismillah) ...[
                        const SizedBox(height: 12),
                        Text(
                          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                          textDirection: TextDirection.rtl,
                          style: qalbeArabicStyle(
                            fontSize: 22,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilterChip(
                  selected: _showPronunciation,
                  onSelected: (v) {
                    QalbeNativeBridge.playSound('toggle');
                    setState(() => _showPronunciation = v);
                  },
                  label: Text('বাংলা উচ্চারণ', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilterChip(
                  selected: _showEnglish,
                  onSelected: (v) {
                    QalbeNativeBridge.playSound('toggle');
                    setState(() => _showEnglish = v);
                  },
                  label: Text('English Meaning', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...s.ayahs.map((a) {
            final bmId = 'surah_${s.number}_${a.number}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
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
                            color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.22 : 0.10),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'আয়াত ${toBnDigits(a.number)}',
                            style: qalbeBnStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                            ),
                          ),
                        ),
                        const Spacer(),
                        ValueListenableBuilder<List<QalbeBookmark>>(
                          valueListenable: QalbeBookmarkService.notifier,
                          builder: (_, __, ___) {
                            final saved = QalbeBookmarkService.isBookmarked(bmId);
                            return IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: Icon(
                                saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                color: saved ? QalbePalette.gold : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                                size: 20,
                              ),
                              onPressed: () {
                                QalbeNativeBridge.playSound('click');
                                QalbeBookmarkService.toggle(
                                  QalbeBookmark(
                                    id: bmId,
                                    type: 'quran',
                                    title: '${s.nameBn} (${toBnDigits(a.number)})',
                                    subtitle: '${s.nameEn} ${s.number}:${a.number}',
                                    arabic: a.arabic,
                                    body: a.meaningBn,
                                    savedAtMs: DateTime.now().millisecondsSinceEpoch,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                          ),
                          onPressed: () {
                            QalbeNativeBridge.playSound('click');
                            Clipboard.setData(ClipboardData(
                              text: '${a.arabic}\n${a.pronunciationBn}\n${a.meaningBn}\n— ${s.nameBn} (${s.number}:${a.number})',
                            ));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                duration: const Duration(seconds: 1),
                                content: Text('আয়াত কপি হয়েছে', style: qalbeBnStyle(color: Colors.white)),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      a.arabic,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: qalbeArabicStyle(
                        fontSize: _arabicSize,
                        height: 1.9,
                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                      ),
                    ),
                    if (_showPronunciation) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: QalbePalette.cyan.withValues(alpha: isDark ? 0.14 : 0.07),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'উচ্চারণ: ${a.pronunciationBn}',
                          style: qalbeBnStyle(
                            fontSize: 13,
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                            color: isDark ? QalbePalette.brightCyan : QalbePalette.sapphire,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      a.meaningBn,
                      style: qalbeBnStyle(
                        fontSize: 13.8,
                        height: 1.6,
                        color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                      ),
                    ),
                    if (_showEnglish) ...[
                      const SizedBox(height: 6),
                      Text(
                        a.meaningEn,
                        style: qalbeBnStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
