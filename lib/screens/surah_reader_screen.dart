import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/surah_library.dart';
import '../services/bookmark_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';

class SurahReaderScreen extends StatefulWidget {
  final int? initialSurahNumber;
  const SurahReaderScreen({super.key, this.initialSurahNumber});

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  String _query = '';
  final TextEditingController _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialSurahNumber != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final idx = kCompleteSurahs.indexWhere((s) => s.number == widget.initialSurahNumber);
        if (idx >= 0) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => _SurahDetailPage(surahIndex: idx)),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _query.trim().toLowerCase();
    final filtered = kCompleteSurahs.asMap().entries.where((e) {
      final s = e.value;
      if (q.isEmpty) return true;
      return s.nameBn.toLowerCase().contains(q) ||
          s.nameEn.toLowerCase().contains(q) ||
          s.nameAr.contains(q) ||
          s.number.toString() == q;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'কোরআন ও তাজবীদ পাঠ',
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'তাজবীদ কালার গাইড',
            icon: const Icon(Icons.palette_outlined, size: 21),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              showTajweedLegendSheet(context);
            },
          ),
          IconButton(
            tooltip: 'ফন্ট ও রিডিং সেটিংস',
            icon: const Icon(Icons.tune_rounded, size: 21),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              showQalbeReadingSettingsSheet(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Last Reading Resume Card
          ValueListenableBuilder<int>(
            valueListenable: QalbeReadingPrefs.notifier,
            builder: (_, __, ___) {
              final lastIdx = kCompleteSurahs.indexWhere(
                (s) => s.number == QalbeReadingPrefs.lastSurahNumber,
              );
              final targetIdx = lastIdx >= 0 ? lastIdx : 0;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(14),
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
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                              ),
                              child: const Icon(Icons.menu_book_rounded, color: Color(0xFFFDE68A), size: 23),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'সর্বশেষ পাঠ চালিয়ে যান',
                                    style: qalbeBnStyle(
                                      color: const Color(0xFFCCFBF1),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${QalbeReadingPrefs.lastSurahNameBn} · আয়াত ${toBnDigits(QalbeReadingPrefs.lastAyahNumber)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: qalbeBnStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                QalbeNativeBridge.playSound('click');
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => _SurahDetailPage(surahIndex: targetIdx),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Text(
                                  'পড়ুন',
                                  style: qalbeBnStyle(
                                    color: QalbePalette.deepSapphire,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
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
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: TextField(
              controller: _ctrl,
              onChanged: (v) => setState(() => _query = v),
              style: qalbeBnStyle(fontSize: 13.5),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'সূরার নাম বা নম্বর খুঁজুন (যেমন: ফাতিহা, কুরসী, ১১২)...',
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
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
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
              separatorBuilder: (_, __) => const SizedBox(height: 9),
              itemBuilder: (context, idx) {
                final entry = filtered[idx];
                final s = entry.value;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      QalbeNativeBridge.playSound('click');
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => _SurahDetailPage(surahIndex: entry.key)),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: qalbeCardDecoration(isDark),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.10),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: QalbePalette.royalBlue.withValues(alpha: 0.30),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              toBnDigits(s.number),
                              style: qalbeBnStyle(
                                color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                fontWeight: FontWeight.w900,
                                fontSize: 14.5,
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
                                  style: qalbeBnStyle(fontSize: 14.8, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${s.nameEn} · ${s.typeBn}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 11.2,
                                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s.nameAr,
                            textDirection: TextDirection.rtl,
                            style: qalbeArabicStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire,
                            ),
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

void showTajweedLegendSheet(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(ctx).padding.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? QalbePalette.darkBorder : const Color(0xFFD0DCE6),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.palette_rounded, color: QalbePalette.emerald, size: 22),
              const SizedBox(width: 8),
              Text(
                'তাজবীদ কালার গাইড (Tajweed Legend)',
                style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...kTajweedLegend.map((r) {
            final c = isDark ? r.darkColor : r.lightColor;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.nameBn,
                                style: qalbeBnStyle(fontSize: 13.3, fontWeight: FontWeight.w800, color: c),
                              ),
                            ),
                            Text(
                              r.nameAr,
                              textDirection: TextDirection.rtl,
                              style: qalbeArabicStyle(fontSize: 14, color: c, height: 1.2),
                            ),
                          ],
                        ),
                        Text(
                          r.ruleBn,
                          style: qalbeBnStyle(
                            fontSize: 11.8,
                            height: 1.45,
                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    ),
  );
}

class _SurahDetailPage extends StatefulWidget {
  final int surahIndex;
  const _SurahDetailPage({required this.surahIndex});

  @override
  State<_SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<_SurahDetailPage> {
  late int _surahIndex;
  int _viewTab = 0; // 0=Translation, 1=Tafsir/Fazilat, 2=Focused Arabic Mode
  int _activeAyahIdx = 0;
  bool _isPlaying = false;
  int _repeatMode = 1; // 1=1x, 3=3x, 0=Loop
  int _repeatCounter = 0;
  double _scrollProgress = 0.0;

  final ScrollController _scrollCtrl = ScrollController();
  Timer? _playerTimer;

  CompleteSurah get _surah => kCompleteSurahs[_surahIndex];

  @override
  void initState() {
    super.initState();
    _surahIndex = widget.surahIndex.clamp(0, kCompleteSurahs.length - 1);
    _saveLast(0);
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final next = max <= 0 ? 0.0 : (_scrollCtrl.offset / max).clamp(0.0, 1.0);
    if ((next - _scrollProgress).abs() > 0.015) {
      setState(() => _scrollProgress = next);
    }
  }

  void _saveLast(int ayahIdx) {
    final safeIdx = ayahIdx.clamp(0, _surah.ayahs.length - 1);
    QalbeReadingPrefs.saveLastReading(
      _surah.number,
      _surah.nameBn,
      _surah.ayahs[safeIdx].number,
    );
  }

  void _togglePlay() {
    QalbeNativeBridge.playSound('click');
    if (_isPlaying) {
      _stopPlayer();
    } else {
      setState(() {
        _isPlaying = true;
        _repeatCounter = 0;
      });
      QalbeNativeBridge.playSound('tasbih_bead');
      _playerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!mounted || !_isPlaying) return;
        _advanceGuidedAyah();
      });
    }
  }

  void _stopPlayer() {
    _playerTimer?.cancel();
    _playerTimer = null;
    if (mounted) setState(() => _isPlaying = false);
  }

  void _advanceGuidedAyah() {
    if (_repeatMode == 0) {
      // Infinite repeat current Ayah for Hifz memorization
      QalbeNativeBridge.playSound('tasbih_bead');
      return;
    }
    if (_repeatMode == 3 && _repeatCounter < 2) {
      _repeatCounter++;
      QalbeNativeBridge.playSound('tasbih_bead');
      setState(() {});
      return;
    }
    _repeatCounter = 0;
    if (_activeAyahIdx + 1 < _surah.ayahs.length) {
      setState(() => _activeAyahIdx++);
      _saveLast(_activeAyahIdx);
      QalbeNativeBridge.playSound('tasbih_bead');
    } else {
      QalbeNativeBridge.playSound('complete');
      _stopPlayer();
    }
  }

  void _switchSurah(int newIdx) {
    if (newIdx < 0 || newIdx >= kCompleteSurahs.length) return;
    _stopPlayer();
    QalbeNativeBridge.playSound('click');
    setState(() {
      _surahIndex = newIdx;
      _activeAyahIdx = 0;
      _scrollProgress = 0.0;
    });
    _saveLast(0);
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.jumpTo(0);
    }
  }

  void _cycleRepeatMode() {
    QalbeNativeBridge.playSound('toggle');
    setState(() {
      _repeatCounter = 0;
      _repeatMode = _repeatMode == 1 ? 3 : (_repeatMode == 3 ? 0 : 1);
    });
  }

  @override
  void dispose() {
    _playerTimer?.cancel();
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = _surah;

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) {
        final tajweedOn = QalbeReadingPrefs.tajweedEnabled;
        final readingFocus = QalbeReadingPrefs.readingMode || _viewTab == 2;
        final arSize = QalbeReadingPrefs.arabicSize;
        final bodySize = QalbeReadingPrefs.bodySize;
        final lineH = QalbeReadingPrefs.lineSpacing;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.nameBn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                Text(
                  s.typeBn,
                  style: qalbeBnStyle(
                    fontSize: 10.5,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                ),
              ],
            ),
            actions: [
              // Tajweed Toggle Pill Button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: GestureDetector(
                  onTap: () {
                    QalbeNativeBridge.playSound('toggle');
                    QalbeReadingPrefs.setTajweed(!tajweedOn);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: tajweedOn
                          ? QalbePalette.emerald.withValues(alpha: isDark ? 0.28 : 0.14)
                          : (isDark ? const Color(0xFF13283B) : const Color(0xFFEDF3F8)),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: tajweedOn ? QalbePalette.emerald : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: tajweedOn ? QalbePalette.emerald : QalbePalette.lightMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'তাজবীদ',
                          style: qalbeBnStyle(
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                            color: tajweedOn
                                ? (isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald)
                                : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'তাজবীদ কালার গাইড',
                icon: const Icon(Icons.palette_outlined, size: 20),
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  showTajweedLegendSheet(context);
                },
              ),
              IconButton(
                tooltip: 'ফন্ট ও রিডিং সেটিংস',
                icon: const Icon(Icons.tune_rounded, size: 20),
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  showQalbeReadingSettingsSheet(context);
                },
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3.5),
              child: QalbeReadingProgressBar(progress: _scrollProgress),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    if (!readingFocus) ...[
                      // Clean Minimal Surah Title Header
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: QalbePalette.heroGradient,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            Text(
                              s.nameAr,
                              textDirection: TextDirection.rtl,
                              style: qalbeArabicStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFFDE68A),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${s.nameBn} · ${s.nameEn}',
                              textAlign: TextAlign.center,
                              style: qalbeBnStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            if (s.showBismillah) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                  textDirection: TextDirection.rtl,
                                  style: qalbeArabicStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Translation / Tafsir / Reading Mode Tabs
                      QalbeSegmentedBar(
                        labels: const ['অনুবাদ ও উচ্চারণ', 'তাফসির ও ফজিলত', 'রিডিং মোড'],
                        selectedIndex: _viewTab,
                        activeColor: QalbePalette.royalBlue,
                        onChanged: (i) => setState(() => _viewTab = i),
                      ),
                      const SizedBox(height: 10),
                    ] else ...[
                      // Exit Reading Mode Quick Pill
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            QalbeReadingPrefs.setReadingMode(false);
                            setState(() => _viewTab = 0);
                          },
                          icon: const Icon(Icons.chrome_reader_mode_outlined, size: 16),
                          label: Text('রিডিং মোড বন্ধ করুন', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],

                    // Tafsir / Fazilat Tab View
                    if (_viewTab == 1 && !QalbeReadingPrefs.readingMode)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: qalbeCardDecoration(
                          isDark,
                          accentBorder: QalbePalette.emerald.withValues(alpha: 0.36),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'সূরার তাফসির ও ফজিলত',
                              style: qalbeBnStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: QalbePalette.emerald,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.fazilatBn,
                              style: qalbeBnStyle(fontSize: bodySize, height: lineH),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'মোট আয়াত: ${toBnDigits(s.ayahs.length)} · শ্রেণি: ${s.typeBn}',
                              style: qalbeBnStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Ayah Cards with Real Tajweed Color Highlights
                    ...s.ayahs.asMap().entries.map((entry) {
                      final i = entry.key;
                      final a = entry.value;
                      final isActive = i == _activeAyahIdx;
                      final bmId = 'surah_${s.number}_${a.number}';

                      return GestureDetector(
                        onTap: () {
                          setState(() => _activeAyahIdx = i);
                          _saveLast(i);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 11),
                          padding: const EdgeInsets.all(15),
                          decoration: qalbeCardDecoration(
                            isDark,
                            accentBorder: isActive
                                ? QalbePalette.emerald.withValues(alpha: 0.65)
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: (isActive ? QalbePalette.emerald : QalbePalette.royalBlue)
                                          .withValues(alpha: isDark ? 0.24 : 0.10),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'আয়াত ${toBnDigits(a.number)}',
                                      style: qalbeBnStyle(
                                        fontSize: 11.2,
                                        fontWeight: FontWeight.w800,
                                        color: isActive
                                            ? QalbePalette.emerald
                                            : (isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue),
                                      ),
                                    ),
                                  ),
                                  if (isActive && _isPlaying) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      'সক্রিয় পাঠ',
                                      style: qalbeBnStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: QalbePalette.emerald,
                                      ),
                                    ),
                                  ],
                                  const Spacer(),
                                  ValueListenableBuilder<List<QalbeBookmark>>(
                                    valueListenable: QalbeBookmarkService.notifier,
                                    builder: (_, __, ___) {
                                      final saved = QalbeBookmarkService.isBookmarked(bmId);
                                      return IconButton(
                                        visualDensity: VisualDensity.compact,
                                        icon: Icon(
                                          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                          color: saved
                                              ? QalbePalette.gold
                                              : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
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
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: RichText(
                                  textAlign: TextAlign.right,
                                  text: buildTajweedTextSpan(
                                    arabic: a.arabic,
                                    baseStyle: qalbeArabicStyle(
                                      fontSize: arSize,
                                      height: 1.95,
                                      color: isDark ? Colors.white : QalbePalette.deepSapphire,
                                    ),
                                    enabled: tajweedOn,
                                    isDark: isDark,
                                  ),
                                ),
                              ),
                              if (!readingFocus) ...[
                                const SizedBox(height: 10),
                                Text(
                                  a.pronunciationBn,
                                  style: qalbeBnStyle(
                                    fontSize: (bodySize - 1).clamp(11.5, 17.0),
                                    height: lineH,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? QalbePalette.brightCyan : QalbePalette.sapphire,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  a.meaningBn,
                                  style: qalbeBnStyle(
                                    fontSize: bodySize,
                                    height: lineH,
                                    color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  a.meaningEn,
                                  style: qalbeBnStyle(
                                    fontSize: (bodySize - 1.5).clamp(11.0, 16.0),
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

                    // Previous / Next Surah Navigation
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (_surahIndex > 0)
                          Expanded(
                            child: QalbeSecondaryButton(
                              label: 'আগের সূরা',
                              icon: Icons.chevron_left_rounded,
                              color: QalbePalette.royalBlue,
                              onTap: () => _switchSurah(_surahIndex - 1),
                            ),
                          ),
                        if (_surahIndex > 0 && _surahIndex < kCompleteSurahs.length - 1)
                          const SizedBox(width: 10),
                        if (_surahIndex < kCompleteSurahs.length - 1)
                          Expanded(
                            child: QalbePrimaryButton(
                              label: 'পরের সূরা',
                              icon: Icons.chevron_right_rounded,
                              onTap: () => _switchSurah(_surahIndex + 1),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Docked Offline Guided Recitation & Repeat Control Bar
              Container(
                padding: EdgeInsets.fromLTRB(14, 8, 14, MediaQuery.of(context).padding.bottom + 8),
                decoration: BoxDecoration(
                  color: isDark ? QalbePalette.darkCard : Colors.white,
                  border: Border(
                    top: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                  ),
                ),
                child: Row(
                  children: [
                    // Repeat Mode Toggle (1x / 3x / Loop)
                    GestureDetector(
                      onTap: _cycleRepeatMode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: _repeatMode != 1
                              ? QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12)
                              : (isDark ? const Color(0xFF13283B) : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _repeatMode == 0 ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                              size: 16,
                              color: _repeatMode != 1 ? QalbePalette.violet : QalbePalette.lightMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _repeatMode == 0 ? 'লুপ' : '${toBnDigits(_repeatMode)}x',
                              style: qalbeBnStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: _repeatMode != 1 ? QalbePalette.violet : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'আয়াত ${toBnDigits(s.ayahs[_activeAyahIdx].number)} / ${toBnDigits(s.ayahs.length)}',
                            style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            _isPlaying ? 'অটো-গাইড তেলাওয়াত চালু' : 'হিফজ ও অটো-গাইড প্লেয়ার',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: qalbeBnStyle(
                              fontSize: 10.5,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.skip_previous_rounded),
                      onPressed: _activeAyahIdx > 0
                          ? () {
                              QalbeNativeBridge.playSound('click');
                              setState(() => _activeAyahIdx--);
                              _saveLast(_activeAyahIdx);
                            }
                          : null,
                    ),
                    GestureDetector(
                      onTap: _togglePlay,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _isPlaying ? QalbePalette.emerald : QalbePalette.royalBlue,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.skip_next_rounded),
                      onPressed: _activeAyahIdx + 1 < s.ayahs.length
                          ? () {
                              QalbeNativeBridge.playSound('click');
                              setState(() => _activeAyahIdx++);
                              _saveLast(_activeAyahIdx);
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
