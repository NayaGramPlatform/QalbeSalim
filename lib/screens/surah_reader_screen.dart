import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/surah_library.dart';
import '../services/bookmark_service.dart';
import '../services/native_bridge.dart';
import '../services/quran_114_service.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';

class SurahReaderScreen extends StatefulWidget {
  final int? initialSurahNumber;
  final bool startInAll114;

  const SurahReaderScreen({
    super.key,
    this.initialSurahNumber,
    this.startInAll114 = false,
  });

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  // 'all114' or 'namaz18'
  late String _libraryMode;
  String _searchQuery = '';
  bool _loading114 = false;
  String? _loadError;
  List<QuranSurahEntry> _all114 = const [];

  @override
  void initState() {
    super.initState();
    _libraryMode = widget.startInAll114 ? 'all114' : 'namaz18';
    _ensure114Loaded();

    if (widget.initialSurahNumber != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openSurahByNumber(widget.initialSurahNumber!);
      });
    }
  }

  Future<void> _ensure114Loaded() async {
    if (Quran114Service.isLoaded) {
      setState(() => _all114 = Quran114Service.cachedSurahs);
      return;
    }
    setState(() {
      _loading114 = true;
      _loadError = null;
    });
    try {
      final list = await Quran114Service.loadAll();
      if (!mounted) return;
      setState(() {
        _all114 = list;
        _loading114 = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading114 = false;
        _loadError = 'কোরআন ডেটা লোড করতে সমস্যা হয়েছে।';
      });
    }
  }

  Future<void> _openSurahByNumber(int surahNum, {int initialAyah = 1}) async {
    final namazMatch = kCompleteSurahs.where((s) => s.number == surahNum).toList();
    if (_libraryMode == 'namaz18' && namazMatch.isNotEmpty) {
      _pushDetail(_UnifiedSurah.fromComplete(namazMatch.first), initialAyah: initialAyah);
      return;
    }
    final all = Quran114Service.isLoaded ? Quran114Service.cachedSurahs : await Quran114Service.loadAll();
    if (!mounted) return;
    if (surahNum >= 1 && surahNum <= all.length) {
      final s114 = all[surahNum - 1];
      final pronLookup = namazMatch.isNotEmpty ? namazMatch.first : null;
      _pushDetail(_UnifiedSurah.from114(s114, namazEnrichment: pronLookup), initialAyah: initialAyah);
    } else if (namazMatch.isNotEmpty) {
      _pushDetail(_UnifiedSurah.fromComplete(namazMatch.first), initialAyah: initialAyah);
    }
  }

  void _pushDetail(_UnifiedSurah surah, {int initialAyah = 1}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SurahDetailScreen(surah: surah, initialAyahNumber: initialAyah),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _searchQuery.trim().toLowerCase();

    final filtered18 = kCompleteSurahs.where((s) {
      if (q.isEmpty) return true;
      return s.nameBn.toLowerCase().contains(q) ||
          s.nameEn.toLowerCase().contains(q) ||
          s.nameAr.contains(_searchQuery.trim()) ||
          s.number.toString() == q;
    }).toList();

    final filtered114 = _all114.where((s) {
      if (q.isEmpty) return true;
      return s.nameBn.toLowerCase().contains(q) ||
          s.nameEn.toLowerCase().contains(q) ||
          s.meaningEn.toLowerCase().contains(q) ||
          s.nameAr.contains(_searchQuery.trim()) ||
          s.number.toString() == q;
    }).toList();

    final ayahHits = (_libraryMode == 'all114' && q.length >= 3 && Quran114Service.isLoaded)
        ? Quran114Service.search(_searchQuery, limit: 18)
        : const <QuranSearchHit>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'আল-কোরআন · ১১৪ সূরা ও ১৮ নামাজ সূরা',
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
        ),
        actions: [
          IconButton(
            tooltip: 'তাজবীদ রঙ নির্দেশিকা',
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              showTajweedLegendSheet(context);
            },
            icon: const Icon(Icons.palette_outlined, color: QalbePalette.violet),
          ),
          IconButton(
            tooltip: 'পড়ার ফন্ট ও সেটিংস',
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              showReadingControlsSheet(context);
            },
            icon: const Icon(Icons.text_fields_rounded, color: QalbePalette.royalBlue),
          ),
        ],
      ),
      body: Column(
        children: [
          // Resume Last Reading Banner
          ValueListenableBuilder<int>(
            valueListenable: QalbeReadingPrefs.notifier,
            builder: (_, __, ___) {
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
                                    'সর্বশেষ পাঠ চালিয়ে যান · ৬,২৩৬ আয়াত অফলাইন',
                                    style: qalbeBnStyle(
                                      color: const Color(0xFFCCFBF1),
                                      fontSize: 10.5,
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
                            ElevatedButton(
                              onPressed: () {
                                QalbeNativeBridge.playSound('click');
                                _openSurahByNumber(
                                  QalbeReadingPrefs.lastSurahNumber,
                                  initialAyah: QalbeReadingPrefs.lastAyahNumber,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: QalbePalette.deepSapphire,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text('পড়ুন', style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 12)),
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

          // Mode Switcher: 114 Complete Surahs vs 18 Essential Namaz Surahs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: QalbeSegmentedBar<String>(
              selected: _libraryMode,
              accentColor: QalbePalette.royalBlue,
              onChanged: (v) {
                setState(() => _libraryMode = v);
                if (v == 'all114' && _all114.isEmpty) _ensure114Loaded();
              },
              items: const [
                QalbeSegmentItem(value: 'all114', label: 'সম্পূর্ণ ১১৪ সূরা (৬,২৩৬ আয়াত)'),
                QalbeSegmentItem(value: 'namaz18', label: '১৮টি নামাজের সূরা (উচ্চারণসহ)'),
              ],
            ),
          ),

          // Search Box
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: _libraryMode == 'all114'
                    ? 'সূরার নাম, নম্বর (১-১১৪) বা আয়াতের অর্থ খুঁজুন...'
                    : '১৮টি নামাজের সূরার নাম বা নম্বর খুঁজুন...',
                hintStyle: qalbeBnStyle(fontSize: 12.5),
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
          ),

          // Surah List
          Expanded(
            child: _libraryMode == 'namaz18'
                ? ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered18.length,
                    itemBuilder: (_, idx) {
                      final s = filtered18[idx];
                      return _surahListTile(
                        isDark: isDark,
                        number: s.number,
                        nameBn: s.nameBn,
                        nameAr: s.nameAr,
                        subtitle: '${s.typeBn} · বাংলা উচ্চারণ, তাফসীর ও শব্দে শব্দে',
                        badgeColor: QalbePalette.emerald,
                        onTap: () {
                          QalbeNativeBridge.playSound('click');
                          _pushDetail(_UnifiedSurah.fromComplete(s));
                        },
                      );
                    },
                  )
                : _loading114
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 12),
                            Text('সম্পূর্ণ ১১৪ সূরা (৬,২৩৬ আয়াত) প্রস্তুত হচ্ছে...', style: qalbeBnStyle(fontSize: 13)),
                          ],
                        ),
                      )
                    : _loadError != null
                        ? Center(child: Text(_loadError!, style: qalbeBnStyle()))
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            children: [
                              ...filtered114.map((s) {
                                final enriched = kCompleteSurahs.where((c) => c.number == s.number && c.number != 2).toList();
                                final hasPron = enriched.isNotEmpty;
                                return _surahListTile(
                                  isDark: isDark,
                                  number: s.number,
                                  nameBn: s.nameBn,
                                  nameAr: s.nameAr,
                                  subtitle:
                                      '${s.revelationBn} · ${toBnDigits(s.ayahs.length)} আয়াত · ${s.nameEn}${hasPron ? " · উচ্চারণসহ" : ""}',
                                  badgeColor: hasPron ? QalbePalette.emerald : QalbePalette.royalBlue,
                                  onTap: () {
                                    QalbeNativeBridge.playSound('click');
                                    _pushDetail(_UnifiedSurah.from114(
                                      s,
                                      namazEnrichment: hasPron ? enriched.first : null,
                                    ));
                                  },
                                );
                              }),
                              if (ayahHits.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  'আয়াতের অনুবাদে মিল পাওয়া গেছে (${toBnDigits(ayahHits.length)}টি)',
                                  style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: QalbePalette.cyan),
                                ),
                                const SizedBox(height: 8),
                                ...ayahHits.map((hit) => Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        color: isDark ? QalbePalette.darkCard : Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: isDark ? QalbePalette.darkBorder : const Color(0xFFD8E4EF),
                                        ),
                                      ),
                                      child: ListTile(
                                        onTap: () {
                                          QalbeNativeBridge.playSound('click');
                                          _openSurahByNumber(hit.surahNumber, initialAyah: hit.ayahNumber);
                                        },
                                        title: Text(
                                          '${hit.surahNameBn} · আয়াত ${toBnDigits(hit.ayahNumber)}',
                                          style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13, color: QalbePalette.royalBlue),
                                        ),
                                        subtitle: Text(
                                          hit.meaningBn,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: qalbeBnStyle(fontSize: 12),
                                        ),
                                      ),
                                    )),
                              ],
                            ],
                          ),
          ),
        ],
      ),
    );
  }

  Widget _surahListTile({
    required bool isDark,
    required int number,
    required String nameBn,
    required String nameAr,
    required String subtitle,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: isDark ? QalbePalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: isDark ? 0.22 : 0.11),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
          ),
          child: Text(
            toBnDigits(number),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: badgeColor),
          ),
        ),
        title: Text(
          nameBn,
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: qalbeBnStyle(
            fontSize: 11.2,
            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
          ),
        ),
        trailing: Text(
          nameAr,
          style: qalbeArabicStyle(
            fontSize: 17,
            height: 1.3,
            color: isDark ? QalbePalette.brightCyan : QalbePalette.deepSapphire,
          ),
        ),
      ),
    );
  }
}

class _UnifiedAyah {
  final int number;
  final String arabic;
  final String? pronunciationBn;
  final String meaningBn;
  final String meaningEn;

  const _UnifiedAyah({
    required this.number,
    required this.arabic,
    this.pronunciationBn,
    required this.meaningBn,
    required this.meaningEn,
  });
}

class _UnifiedSurah {
  final int number;
  final String nameAr;
  final String nameBn;
  final String nameEn;
  final String typeBn;
  final String fazilatBn;
  final bool showBismillah;
  final List<_UnifiedAyah> ayahs;

  const _UnifiedSurah({
    required this.number,
    required this.nameAr,
    required this.nameBn,
    required this.nameEn,
    required this.typeBn,
    required this.fazilatBn,
    required this.showBismillah,
    required this.ayahs,
  });

  factory _UnifiedSurah.fromComplete(CompleteSurah s) {
    return _UnifiedSurah(
      number: s.number,
      nameAr: s.nameAr,
      nameBn: s.nameBn,
      nameEn: s.nameEn,
      typeBn: s.typeBn,
      fazilatBn: s.fazilatBn,
      showBismillah: s.showBismillah,
      ayahs: s.ayahs
          .map((a) => _UnifiedAyah(
                number: a.number,
                arabic: a.arabic,
                pronunciationBn: a.pronunciationBn,
                meaningBn: a.meaningBn,
                meaningEn: a.meaningEn,
              ))
          .toList(),
    );
  }

  factory _UnifiedSurah.from114(QuranSurahEntry s, {CompleteSurah? namazEnrichment}) {
    final pronMap = <int, String>{};
    if (namazEnrichment != null) {
      for (final a in namazEnrichment.ayahs) {
        pronMap[a.number] = a.pronunciationBn;
      }
    }
    return _UnifiedSurah(
      number: s.number,
      nameAr: s.nameAr,
      nameBn: s.nameBn,
      nameEn: '${s.nameEn} (${s.meaningEn})',
      typeBn: '${s.revelationBn} · ${toBnDigits(s.ayahs.length)} আয়াত',
      fazilatBn: namazEnrichment?.fazilatBn ??
          'পবিত্র আল-কোরআনের ${toBnDigits(s.number)} নং সূরা (${s.revelationBn}, মোট ${toBnDigits(s.ayahs.length)} আয়াত)। বিশুদ্ধ উসমানী আরবি লিপি, মাওলানা মুহিউদ্দীন খান বাংলা অনুবাদ ও Saheeh International ইংরেজি অর্থসহ।',
      showBismillah: s.showBismillah,
      ayahs: s.ayahs
          .map((a) => _UnifiedAyah(
                number: a.number,
                arabic: a.arabic,
                pronunciationBn: pronMap[a.number],
                meaningBn: a.meaningBn,
                meaningEn: a.meaningEn,
              ))
          .toList(),
    );
  }
}

class _SurahDetailScreen extends StatefulWidget {
  final _UnifiedSurah surah;
  final int initialAyahNumber;

  const _SurahDetailScreen({
    required this.surah,
    this.initialAyahNumber = 1,
  });

  @override
  State<_SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<_SurahDetailScreen> {
  final ScrollController _scrollController = ScrollController();

  // 'translation' | 'word' | 'mushaf'
  String _viewMode = 'translation';
  bool _showEnglish = true;
  int _activeAyahIdx = 0;
  bool _isPlaying = false;
  int _repeatMode = 1; // 1 = normal, 3 = repeat ayah 3x, 0 = loop ayah
  int _currentAyahRepeatDone = 0;
  double _playbackSpeed = 1.0; // 0.75, 1.0, 1.25, 1.5
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    final idx = widget.surah.ayahs.indexWhere((a) => a.number == widget.initialAyahNumber);
    _activeAyahIdx = idx >= 0 ? idx : 0;
    _saveLast(_activeAyahIdx);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _saveLast(int idx) {
    if (idx < 0 || idx >= widget.surah.ayahs.length) return;
    QalbeReadingPrefs.saveLastReading(
      widget.surah.number,
      widget.surah.nameBn,
      widget.surah.ayahs[idx].number,
    );
  }

  void _cycleSpeed() {
    QalbeNativeBridge.playSound('toggle');
    const speeds = [0.75, 1.0, 1.25, 1.5];
    final nextIdx = (speeds.indexOf(_playbackSpeed) + 1) % speeds.length;
    setState(() => _playbackSpeed = speeds[nextIdx]);
    if (_isPlaying) {
      _scheduleNextTick();
    }
  }

  void _cycleRepeatMode() {
    QalbeNativeBridge.playSound('toggle');
    setState(() {
      if (_repeatMode == 1) {
        _repeatMode = 3;
      } else if (_repeatMode == 3) {
        _repeatMode = 0;
      } else {
        _repeatMode = 1;
      }
      _currentAyahRepeatDone = 0;
    });
  }

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _currentAyahRepeatDone = 0;
      _scheduleNextTick();
    } else {
      _autoTimer?.cancel();
    }
  }

  void _scheduleNextTick() {
    _autoTimer?.cancel();
    if (!_isPlaying) return;
    final currentAyah = widget.surah.ayahs[_activeAyahIdx];
    final wordCount = currentAyah.arabic.split(' ').length.clamp(3, 40);
    final baseMs = (wordCount * 780).clamp(2600, 16000);
    final scaledMs = (baseMs / _playbackSpeed).round();
    _autoTimer = Timer(Duration(milliseconds: scaledMs), () {
      if (!mounted || !_isPlaying) return;
      if (_repeatMode == 0) {
        // Loop current ayah quietly (subtle haptic only, no audio effect over Quran)
        HapticFeedback.selectionClick();
        _scheduleNextTick();
        return;
      }
      if (_repeatMode == 3 && _currentAyahRepeatDone < 2) {
        _currentAyahRepeatDone++;
        HapticFeedback.selectionClick();
        _scheduleNextTick();
        return;
      }
      _currentAyahRepeatDone = 0;
      if (_activeAyahIdx + 1 < widget.surah.ayahs.length) {
        setState(() => _activeAyahIdx++);
        _saveLast(_activeAyahIdx);
        HapticFeedback.selectionClick();
        _scheduleNextTick();
      } else {
        setState(() => _isPlaying = false);
      }
    });
  }

  void _showAyahJumpDialog() {
    final controller = TextEditingController(text: '${widget.surah.ayahs[_activeAyahIdx].number}');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('নির্দিষ্ট আয়াতে যান', style: qalbeBnStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: '১ থেকে ${toBnDigits(widget.surah.ayahs.length)} এর মধ্যে লিখুন',
            hintStyle: qalbeBnStyle(fontSize: 13),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('বাতিল', style: qalbeBnStyle()),
          ),
          ElevatedButton(
            onPressed: () {
              final n = int.tryParse(controller.text.trim());
              if (n != null) {
                final idx = widget.surah.ayahs.indexWhere((a) => a.number == n);
                if (idx >= 0) {
                  setState(() => _activeAyahIdx = idx);
                  _saveLast(idx);
                }
              }
              Navigator.pop(ctx);
            },
            child: Text('যান', style: qalbeBnStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = widget.surah;
    final progress = (s.ayahs.isEmpty) ? 0.0 : (_activeAyahIdx + 1) / s.ayahs.length;

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.nameBn,
                  style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
                ),
                Text(
                  s.typeBn,
                  style: qalbeBnStyle(
                    fontSize: 11,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                ),
              ],
            ),
            actions: [
              if (s.ayahs.length > 10)
                IconButton(
                  tooltip: 'আয়াতে যান',
                  onPressed: _showAyahJumpDialog,
                  icon: const Icon(Icons.low_priority_rounded, color: QalbePalette.emerald),
                ),
              IconButton(
                tooltip: 'তাজবীদ রঙ নির্দেশিকা',
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  showTajweedLegendSheet(context);
                },
                icon: const Icon(Icons.palette_outlined, color: QalbePalette.violet),
              ),
              IconButton(
                tooltip: 'ফন্ট ও তাজবীদ সেটিংস',
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  showReadingControlsSheet(context);
                },
                icon: const Icon(Icons.text_fields_rounded, color: QalbePalette.royalBlue),
              ),
            ],
          ),
          body: Column(
            children: [
              // Reading Progress Bar
              QalbeReadingProgressBar(
                progress: progress,
                color: QalbePalette.emerald,
              ),

              // View Mode Bar (Translation / Word-by-Word / Clean Mushaf)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: QalbeSegmentedBar<String>(
                  selected: _viewMode,
                  accentColor: QalbePalette.royalBlue,
                  onChanged: (v) => setState(() => _viewMode = v),
                  items: const [
                    QalbeSegmentItem(value: 'translation', label: 'অনুবাদ ও তাফসীর'),
                    QalbeSegmentItem(value: 'word', label: 'শব্দে শব্দে'),
                    QalbeSegmentItem(value: 'mushaf', label: 'মুসহাফ মোড'),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  itemCount: s.ayahs.length + 1,
                  itemBuilder: (_, index) {
                    if (index == 0) {
                      return _buildSurahHeaderCard(s, isDark);
                    }
                    final ayIdx = index - 1;
                    final ayah = s.ayahs[ayIdx];
                    final isActive = ayIdx == _activeAyahIdx;
                    return _buildAyahCard(context, s, ayah, ayIdx, isActive, isDark);
                  },
                ),
              ),

              // Docked Offline Hifz Auto-Guide, Speed & Repeat Control Bar
              Container(
                padding: EdgeInsets.fromLTRB(12, 8, 12, MediaQuery.of(context).padding.bottom + 8),
                decoration: BoxDecoration(
                  color: isDark ? QalbePalette.darkCard : Colors.white,
                  border: Border(
                    top: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                  ),
                ),
                child: Row(
                  children: [
                    // Speed Button (0.75x / 1.0x / 1.25x / 1.5x)
                    GestureDetector(
                      onTap: _cycleSpeed,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                        decoration: BoxDecoration(
                          color: QalbePalette.cyan.withValues(alpha: isDark ? 0.22 : 0.11),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_playbackSpeed}x',
                          style: qalbeBnStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: QalbePalette.cyan,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Repeat Mode Toggle (1x / 3x / Loop)
                    GestureDetector(
                      onTap: _cycleRepeatMode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                        decoration: BoxDecoration(
                          color: _repeatMode != 1
                              ? QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12)
                              : (isDark ? const Color(0xFF13283B) : const Color(0xFFF1F5F9)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _repeatMode == 0 ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                              size: 15,
                              color: _repeatMode != 1 ? QalbePalette.violet : QalbePalette.lightMuted,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              _repeatMode == 0 ? 'লুপ' : '${toBnDigits(_repeatMode)}x',
                              style: qalbeBnStyle(
                                fontSize: 11,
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
                            style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            _isPlaying ? 'অফলাইন হিফজ অটো-গাইড চালু' : 'হিফজ অটো-স্ক্রল গাইড (অফলাইন)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: qalbeBnStyle(
                              fontSize: 10.2,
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
                              setState(() => _activeAyahIdx--);
                              _saveLast(_activeAyahIdx);
                            }
                          : null,
                    ),
                    GestureDetector(
                      onTap: _togglePlay,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _isPlaying ? QalbePalette.emerald : QalbePalette.royalBlue,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.skip_next_rounded),
                      onPressed: _activeAyahIdx + 1 < s.ayahs.length
                          ? () {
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

  Widget _buildSurahHeaderCard(_UnifiedSurah s, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: QalbePalette.heroGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            s.nameAr,
            style: qalbeArabicStyle(fontSize: 26, height: 1.5, color: const Color(0xFFFDE68A)),
          ),
          Text(
            '${s.nameBn} · ${s.nameEn}',
            textAlign: TextAlign.center,
            style: qalbeBnStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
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
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                style: qalbeArabicStyle(fontSize: 21, height: 1.6, color: Colors.white),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            s.fazilatBn,
            textAlign: TextAlign.center,
            style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.8, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAyahCard(
    BuildContext context,
    _UnifiedSurah s,
    _UnifiedAyah ayah,
    int ayIdx,
    bool isActive,
    bool isDark,
  ) {
    final bookmarkId = 'quran_${s.number}_${ayah.number}';
    return GestureDetector(
      onTap: () {
        setState(() => _activeAyahIdx = ayIdx);
        _saveLast(ayIdx);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(15, 12, 15, 14),
        decoration: BoxDecoration(
          color: isActive
              ? QalbePalette.royalBlue.withValues(alpha: isDark ? 0.18 : 0.06)
              : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive
                ? QalbePalette.royalBlue
                : (isDark ? QalbePalette.darkBorder : const Color(0xFFD8E4EF)),
            width: isActive ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Meta Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: (isActive ? QalbePalette.royalBlue : QalbePalette.cyan)
                        .withValues(alpha: isDark ? 0.25 : 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'আয়াত ${toBnDigits(ayah.number)}',
                    style: qalbeBnStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: isActive ? QalbePalette.royalBlue : QalbePalette.cyan,
                    ),
                  ),
                ),
                const Spacer(),
                ValueListenableBuilder<int>(
                  valueListenable: QalbeBookmarkService.notifier,
                  builder: (_, __, ___) {
                    final saved = QalbeBookmarkService.isSaved(bookmarkId);
                    return IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: saved ? 'বুকমার্ক সরান' : 'আয়াত বুকমার্ক করুন',
                      icon: Icon(
                        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        size: 20,
                        color: saved ? QalbePalette.gold : QalbePalette.lightMuted,
                      ),
                      onPressed: () async {
                        await QalbeBookmarkService.toggle(QalbeBookmark(
                          id: bookmarkId,
                          type: 'quran',
                          title: '${s.nameBn} · আয়াত ${toBnDigits(ayah.number)}',
                          subtitle: s.nameEn,
                          arabic: ayah.arabic,
                          body: ayah.meaningBn,
                          savedAtMs: DateTime.now().millisecondsSinceEpoch,
                        ));
                      },
                    );
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'আয়াত কপি করুন',
                  icon: const Icon(Icons.copy_rounded, size: 18, color: QalbePalette.lightMuted),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    Clipboard.setData(ClipboardData(
                      text: '${ayah.arabic}\n\n${ayah.meaningBn}\n(${s.nameBn} ${s.number}:${ayah.number})\n— Qalbe Salim',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('আয়াত কপি করা হয়েছে', style: qalbeBnStyle()),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Arabic Uthmani Text with Tajweed Color Coding
            Directionality(
              textDirection: TextDirection.rtl,
              child: SelectableText.rich(
                buildTajweedTextSpan(
                  arabic: ayah.arabic,
                  baseStyle: qalbeArabicStyle(
                    fontSize: QalbeReadingPrefs.arabicSize,
                    height: 2.1,
                    color: isDark ? Colors.white : const Color(0xFF0B2239),
                  ),
                  enabled: QalbeReadingPrefs.tajweedEnabled,
                  isDark: isDark,
                ),
                textAlign: TextAlign.right,
              ),
            ),

            // Word-by-Word Interactive Chips
            if (_viewMode == 'word') ...[
              const SizedBox(height: 12),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: Quran114Service.wordByWordForAyah(s.number, ayah.number, ayah.arabic)
                      .map((w) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF102538) : const Color(0xFFF3F8FC),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: w.exact
                                    ? QalbePalette.cyan.withValues(alpha: 0.35)
                                    : (isDark ? QalbePalette.darkBorder : const Color(0xFFE2E8F0)),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  w.arabic,
                                  style: qalbeArabicStyle(
                                    fontSize: 18,
                                    height: 1.4,
                                    color: isDark ? Colors.white : QalbePalette.deepSapphire,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    w.meaningBn,
                                    style: qalbeBnStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: w.exact
                                          ? (isDark ? const Color(0xFF6EE7B7) : QalbePalette.emerald)
                                          : QalbePalette.lightMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],

            // Translation & Pronunciation (hidden in pure Mushaf mode)
            if (_viewMode != 'mushaf') ...[
              if (ayah.pronunciationBn != null && ayah.pronunciationBn!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF102538) : const Color(0xFFF4F8FC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'উচ্চারণ: ${ayah.pronunciationBn!}',
                    style: qalbeBnStyle(
                      fontSize: QalbeReadingPrefs.bodySize - 0.5,
                      height: QalbeReadingPrefs.lineSpacing,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 9),
              Text(
                ayah.meaningBn,
                style: qalbeBnStyle(
                  fontSize: QalbeReadingPrefs.bodySize,
                  height: QalbeReadingPrefs.lineSpacing,
                ),
              ),
              if (_showEnglish && ayah.meaningEn.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  ayah.meaningEn,
                  style: qalbeBnStyle(
                    fontSize: QalbeReadingPrefs.bodySize - 1.5,
                    height: 1.45,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

void showTajweedLegendSheet(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'তাজবীদ রঙ নির্দেশিকা (Tajweed Guide)',
                style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                'শুদ্ধ উচ্চারণে কোরআন তেলাওয়াতের জন্য শব্দ-ভিত্তিক তাজবীদ রঙ',
                style: qalbeBnStyle(
                  fontSize: 12,
                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                ),
              ),
              const SizedBox(height: 12),
              ...kTajweedLegend.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(color: isDark ? r.darkColor : r.lightColor, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.nameBn, style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                              Text(
                                r.ruleBn,
                                style: qalbeBnStyle(
                                  fontSize: 11.5,
                                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      );
    },
  );
}
