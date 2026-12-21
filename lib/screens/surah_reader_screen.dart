import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/surah_library.dart';
import '../services/bookmark_service.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import 'quran_audio_player_screen.dart';
import '../services/quran_114_service.dart';
import '../services/quran_audio_service.dart';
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
    unawaited(QuranAudioService.init());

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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading114 = false;
        _loadError = QalbeLocaleService.t('audio_err_playback');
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
        titleSpacing: 0,
        title: Text(
          QalbeLocaleService.tr('পবিত্র কোরআন', 'Holy Quran'),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
        ),
        actions: [
          IconButton(
            tooltip: QalbeLocaleService.t('open_full_player'),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuranAudioPlayerScreen()),
              );
            },
            icon: const Icon(Icons.play_circle_fill_rounded, color: QalbePalette.royalBlue, size: 22),
          ),
          IconButton(
            tooltip: QalbeLocaleService.t('select_reciter'),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              showReciterPickerSheet(context);
            },
            icon: const Icon(Icons.headphones_rounded, color: QalbePalette.emerald, size: 21),
          ),
          IconButton(
            tooltip: QalbeLocaleService.t('settings_title'),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            onPressed: () {
              QalbeNativeBridge.playSound('click');
              showReadingControlsSheet(context);
            },
            icon: const Icon(Icons.text_fields_rounded, color: QalbePalette.royalBlue, size: 21),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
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
                            painter: IslamicGeometricPainter(color: Color(0x36FFFFFF)),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.20),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.34)),
                                  ),
                                  child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        QalbeLocaleService.t('quran_114_sub'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: qalbeBnStyle(
                                          color: const Color(0xFFE0F2FE),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        '${QalbeReadingPrefs.lastSurahNameBn} · ${QalbeLocaleService.t('ayah_label')} ${QalbeLocaleService.formatDigits(QalbeReadingPrefs.lastAyahNumber)}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: qalbeBnStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  QalbeNativeBridge.playSound('click');
                                  _openSurahByNumber(
                                    QalbeReadingPrefs.lastSurahNumber,
                                    initialAyah: QalbeReadingPrefs.lastAyahNumber,
                                  );
                                },
                                icon: const Icon(Icons.auto_stories_rounded, size: 16),
                                label: Text(
                                  QalbeLocaleService.t('continue_reading'),
                                  style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 12.2),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF0D47A1),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  minimumSize: const Size(0, 36),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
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

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: QalbeSegmentedBar(
              labels: [QalbeLocaleService.tr('সম্পূর্ণ ১১৪ সূরা (৬,২৩৬)', 'All 114 Surahs (6,236)'), QalbeLocaleService.tr('১৮টি নামাজ সূরা', '18 Prayer Surahs')],
              selectedIndex: _libraryMode == 'all114' ? 0 : 1,
              activeColor: QalbePalette.royalBlue,
              onChanged: (i) {
                final v = i == 0 ? 'all114' : 'namaz18';
                setState(() => _libraryMode = v);
                if (v == 'all114' && _all114.isEmpty) _ensure114Loaded();
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: _libraryMode == 'all114'
                    ? QalbeLocaleService.tr('সূরার নাম, নম্বর (১-১১৪) বা আয়াতের অর্থ খুঁজুন...', 'Search Surah name, number (1-114) or verse...')
                    : QalbeLocaleService.tr('১৮টি নামাজের সূরার নাম বা নম্বর খুঁজুন...', 'Search 18 prayer Surahs...'),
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
                        nameBn: QalbeLocaleService.isBengali ? s.nameBn : s.nameEn,
                        nameAr: s.nameAr,
                        subtitle: '${s.typeBn} · উচ্চারণ, শব্দে শব্দে ও ক্বারী অডিও',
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
                            Text(QalbeLocaleService.tr('সম্পূর্ণ ১১৪ সূরা (৬,২৩৬ আয়াত) প্রস্তুত হচ্ছে...', 'Loading all 114 Surahs (6,236 ayahs)...'), style: qalbeBnStyle(fontSize: 13)),
                          ],
                        ),
                      )
                    : _loadError != null
                        ? Center(child: Text(_loadError!, style: qalbeBnStyle()))
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            children: [
                              ...filtered114.map((s) {
                                final enriched =
                                    kCompleteSurahs.where((c) => c.number == s.number && c.number != 2).toList();
                                final hasPron = enriched.isNotEmpty;
                                return _surahListTile(
                                  isDark: isDark,
                                  number: s.number,
                                  nameBn: QalbeLocaleService.isBengali ? s.nameBn : s.nameEn,
                                  nameAr: s.nameAr,
                                  subtitle:
                                      '${(s.isMakki ? QalbeLocaleService.t('makki') : QalbeLocaleService.t('madani'))} · ${QalbeLocaleService.formatDigits(s.ayahs.length)} ${QalbeLocaleService.t('ayahs_label')} · ${QalbeLocaleService.isBengali ? s.nameEn : s.meaningEn}',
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
                                  QalbeLocaleService.tr('আয়াতের অনুবাদে মিল পাওয়া গেছে (${QalbeLocaleService.formatDigits(ayahHits.length)}টি)', 'Matching ayahs (${ayahHits.length})'),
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
                                          '${hit.surahNameBn} · আয়াত ${QalbeLocaleService.formatDigits(hit.ayahNumber)}',
                                          style: qalbeBnStyle(
                                              fontWeight: FontWeight.w800, fontSize: 13, color: QalbePalette.royalBlue),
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
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: isDark ? 0.22 : 0.11),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
                ),
                child: Text(
                  QalbeLocaleService.formatDigits(number),
                  style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 13, color: badgeColor),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nameBn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: qalbeBnStyle(
                        fontSize: 11.2,
                        height: 1.25,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 106),
                child: Text(
                  nameAr,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeArabicStyle(
                    fontSize: 16,
                    height: 1.3,
                    color: isDark ? QalbePalette.brightCyan : const Color(0xFF0D47A1),
                  ),
                ),
              ),
            ],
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
      nameBn: QalbeLocaleService.isBengali ? s.nameBn : s.nameEn,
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
      nameBn: QalbeLocaleService.isBengali ? s.nameBn : s.nameEn,
      nameEn: '${s.nameEn} (${s.meaningEn})',
      typeBn: '${(s.isMakki ? QalbeLocaleService.t('makki') : QalbeLocaleService.t('madani'))} · ${QalbeLocaleService.formatDigits(s.ayahs.length)} ${QalbeLocaleService.t('ayahs_label')}',
      fazilatBn: namazEnrichment?.fazilatBn ??
          'পবিত্র আল-কোরআনের ${QalbeLocaleService.formatDigits(s.number)} নং সূরা (${(s.isMakki ? QalbeLocaleService.t('makki') : QalbeLocaleService.t('madani'))}, মোট ${QalbeLocaleService.formatDigits(s.ayahs.length)} আয়াত)। বিশুদ্ধ উসমানী আরবি লিপি, মাওলানা মুহিউদ্দীন খান বাংলা অনুবাদ ও Saheeh International ইংরেজি অর্থসহ।',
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

  String _viewMode = 'translation';
  bool _showEnglish = true;
  int _activeAyahIdx = 0;

  // Repeat mode: 0 = normal surah play, 1 = repeat ayah 3x, 2 = loop ayah, 3 = loop surah
  int _repeatMode = 0;
  double _playbackSpeed = QuranAudioService.speed;
  SurahAudioCacheStatus? _cacheStatus;
  String? _audioErrorBanner;
  bool _handledCompletionForCurrent = false;

  @override
  void initState() {
    super.initState();
    final idx = widget.surah.ayahs.indexWhere((a) => a.number == widget.initialAyahNumber);
    _activeAyahIdx = idx >= 0 ? idx : 0;
    _saveLast(_activeAyahIdx);
    QuranAudioService.playbackNotifier.addListener(_onAudioEvent);
    QuranAudioService.downloadNotifier.addListener(_onDownloadEvent);
    QuranAudioService.reciterIdNotifier.addListener(_refreshCacheStatus);
    _refreshCacheStatus();
  }

  @override
  void dispose() {
    QuranAudioService.playbackNotifier.removeListener(_onAudioEvent);
    QuranAudioService.downloadNotifier.removeListener(_onDownloadEvent);
    QuranAudioService.reciterIdNotifier.removeListener(_refreshCacheStatus);
    _scrollController.dispose();
    // Intentionally NOT stopping QuranAudioService so Background Playback continues seamlessly!
    super.dispose();
  }

  Future<void> _refreshCacheStatus() async {
    final st = await QuranAudioService.getSurahStatus(
      surah: widget.surah.number,
      totalAyahs: widget.surah.ayahs.length,
    );
    if (!mounted) return;
    setState(() => _cacheStatus = st);
  }

  void _onDownloadEvent() {
    final dl = QuranAudioService.downloadNotifier.value;
    if (dl == null || dl.surah != widget.surah.number) return;
    if (dl.errorCode != null) {
      setState(() => _audioErrorBanner = QuranAudioService.errorMessageBn(dl.errorCode));
    } else if (dl.done) {
      setState(() => _audioErrorBanner = null);
      _refreshCacheStatus();
    }
  }

  void _onAudioEvent() {
    final pb = QuranAudioService.playbackNotifier.value;
    if (pb.surah != widget.surah.number) return;
    if (pb.state == 'error') {
      if (mounted) {
        setState(() => _audioErrorBanner = QuranAudioService.errorMessageBn(pb.errorCode));
      }
      return;
    }
    if (pb.state == 'playing' || pb.state == 'loading') {
      _handledCompletionForCurrent = false;
      final newIdx = widget.surah.ayahs.indexWhere((a) => a.number == pb.ayah);
      if (newIdx >= 0 && newIdx != _activeAyahIdx && mounted) {
        setState(() {
          _activeAyahIdx = newIdx;
          _audioErrorBanner = null;
        });
        _saveLast(newIdx);
      } else if (_audioErrorBanner != null && mounted) {
        setState(() => _audioErrorBanner = null);
      }
      return;
    }
    if (pb.state == 'completed' && !_handledCompletionForCurrent) {
      _handledCompletionForCurrent = true;
      // Global QuranAudioService now handles seamless background Ayah-to-Ayah auto-advance!
      _refreshCacheStatus();
    }
  }

  void _saveLast(int idx) {
    if (idx < 0 || idx >= widget.surah.ayahs.length) return;
    QalbeReadingPrefs.saveLastReading(
      widget.surah.number,
      widget.surah.nameBn,
      widget.surah.ayahs[idx].number,
    );
  }

  void _playAyahAtIndex(int idx) {
    if (idx < 0 || idx >= widget.surah.ayahs.length) return;
    setState(() {
      _activeAyahIdx = idx;
      _audioErrorBanner = null;
    });
    _saveLast(idx);
    final ayahNum = widget.surah.ayahs[idx].number;
    unawaited(QuranAudioService.playAyah(surah: widget.surah.number, ayah: ayahNum, surahTitle: QalbeLocaleService.isBengali ? widget.surah.nameBn : widget.surah.nameEn));
  }

  void _togglePlayPause() {
    final pb = QuranAudioService.playbackNotifier.value;
    final currentAyahNum = widget.surah.ayahs[_activeAyahIdx].number;
    final sameAyah = pb.surah == widget.surah.number &&
        pb.ayah == currentAyahNum &&
        pb.reciterId == QuranAudioService.reciterIdNotifier.value;

    if (sameAyah && pb.isPlaying) {
      unawaited(QuranAudioService.pause());
    } else if (sameAyah && pb.isPaused) {
      unawaited(QuranAudioService.resume());
    } else {
      _playAyahAtIndex(_activeAyahIdx);
    }
  }

  void _cycleSpeed() {
    const speeds = [0.75, 1.0, 1.25, 1.5];
    final idx = speeds.indexOf(_playbackSpeed);
    final next = speeds[(idx + 1) % speeds.length];
    setState(() => _playbackSpeed = next);
    unawaited(QuranAudioService.setSpeed(next));
  }

  void _cycleRepeat() {
    setState(() {
      _repeatMode = (_repeatMode + 1) % 4;
    });
    const map = [
      QuranRepeatMode.normal,
      QuranRepeatMode.ayah3x,
      QuranRepeatMode.ayahLoop,
      QuranRepeatMode.surahLoop,
    ];
    QuranAudioService.setRepeatMode(map[_repeatMode]);
  }

  String get _repeatLabel {
    switch (_repeatMode) {
      case 1:
        return '৩x';
      case 2:
        return QalbeLocaleService.t('ayah_label');
      case 3:
        return 'সূরা';
      default:
        return '১x';
    }
  }

  String _fmtMs(int ms) {
    final totalSec = (ms / 1000).floor().clamp(0, 36000);
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '${QalbeLocaleService.formatDigits(m)}:${QalbeLocaleService.formatDigits(s.toString().padLeft(2, '0'))}';
  }

  void _showAyahJumpDialog() {
    final controller = TextEditingController(text: '${widget.surah.ayahs[_activeAyahIdx].number}');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(QalbeLocaleService.tr('নির্দিষ্ট আয়াতে যান', 'Go to Ayah'), style: qalbeBnStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: QalbeLocaleService.tr('১ থেকে ${QalbeLocaleService.formatDigits(widget.surah.ayahs.length)} এর মধ্যে লিখুন', 'Enter 1 to ${widget.surah.ayahs.length}'),
            hintStyle: qalbeBnStyle(fontSize: 13),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('বাতিল', style: qalbeBnStyle())),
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
    final progress = s.ayahs.isEmpty ? 0.0 : (_activeAyahIdx + 1) / s.ayahs.length;

    return ValueListenableBuilder<int>(
      valueListenable: QalbeReadingPrefs.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(QalbeLocaleService.isBengali ? s.nameBn : s.nameEn, style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 15.5)),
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
              IconButton(
                tooltip: 'ক্বারী নির্বাচন',
                onPressed: () => showReciterPickerSheet(context),
                icon: const Icon(Icons.headphones_rounded, color: QalbePalette.emerald),
              ),
              if (s.ayahs.length > 10)
                IconButton(
                  tooltip: QalbeLocaleService.tr('আয়াতে যান', 'Go to Ayah'),
                  onPressed: _showAyahJumpDialog,
                  icon: const Icon(Icons.low_priority_rounded, color: QalbePalette.cyan),
                ),
              IconButton(
                tooltip: 'তাজবীদ রঙ',
                onPressed: () => showTajweedLegendSheet(context),
                icon: const Icon(Icons.palette_outlined, color: QalbePalette.violet),
              ),
              IconButton(
                tooltip: 'ফন্ট সেটিংস',
                onPressed: () => showReadingControlsSheet(context),
                icon: const Icon(Icons.text_fields_rounded, color: QalbePalette.royalBlue),
              ),
            ],
          ),
          body: Column(
            children: [
              QalbeReadingProgressBar(progress: progress, color: QalbePalette.emerald),

              // Reciter & Offline Download Status Strip
              ValueListenableBuilder<String>(
                valueListenable: QuranAudioService.reciterIdNotifier,
                builder: (_, __, ___) {
                  final reciter = QuranAudioService.currentReciter;
                  return ValueListenableBuilder<SurahDownloadProgress?>(
                    valueListenable: QuranAudioService.downloadNotifier,
                    builder: (_, dl, __) {
                      final isDownloadingThis = dl != null &&
                          dl.surah == s.number &&
                          dl.reciterId == reciter.id &&
                          dl.active;
                      final isComplete = _cacheStatus?.isComplete ?? false;

                      return Container(
                        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? QalbePalette.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark ? QalbePalette.darkBorder : const Color(0xFFD8E6F2),
                          ),
                        ),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => showReciterPickerSheet(context),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.record_voice_over_rounded, size: 17, color: QalbePalette.royalBlue),
                                  const SizedBox(width: 6),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 160),
                                    child: Text(
                                      reciter.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down_rounded, size: 17),
                                ],
                              ),
                            ),
                            const Spacer(),
                            if (isDownloadingThis) ...[
                              Text(
                                '${QalbeLocaleService.formatDigits(dl.downloaded)}/${QalbeLocaleService.formatDigits(dl.total)}',
                                style: qalbeBnStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: QalbePalette.cyan,
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => QuranAudioService.cancelDownload(),
                                child: const Icon(Icons.cancel_rounded, size: 19, color: Color(0xFFE11D48)),
                              ),
                            ] else if (isComplete) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: QalbePalette.emerald.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'অফলাইন প্রস্তুত (${_cacheStatus!.sizeLabel})',
                                  style: qalbeBnStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: QalbePalette.emerald,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () async {
                                  await QuranAudioService.deleteSurahAudio(
                                    surah: s.number,
                                    totalAyahs: s.ayahs.length,
                                  );
                                  await _refreshCacheStatus();
                                },
                                child: const Icon(Icons.delete_outline_rounded, size: 18, color: QalbePalette.lightMuted),
                              ),
                            ] else
                              GestureDetector(
                                onTap: () {
                                  setState(() => _audioErrorBanner = null);
                                  QuranAudioService.downloadSurah(
                                    surah: s.number,
                                    totalAyahs: s.ayahs.length,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.11),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.download_for_offline_rounded,
                                          size: 15, color: QalbePalette.royalBlue),
                                      const SizedBox(width: 4),
                                      Text(
                                        'অফলাইন ডাউনলোড',
                                        style: qalbeBnStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: QalbePalette.royalBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),

              if (_audioErrorBanner != null)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE11D48).withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE11D48).withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off_rounded, size: 17, color: Color(0xFFE11D48)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _audioErrorBanner!,
                          style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: const Color(0xFFBE123C)),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _audioErrorBanner = null),
                        child: const Icon(Icons.close_rounded, size: 16, color: Color(0xFFBE123C)),
                      ),
                    ],
                  ),
                ),

              // View Mode Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: QalbeSegmentedBar(
                  labels: [QalbeLocaleService.t('reading_mode_translation'), QalbeLocaleService.t('reading_mode_wbw'), QalbeLocaleService.t('reading_mode_tajweed')],
                  selectedIndex: const ['translation', 'word', 'mushaf'].indexOf(_viewMode).clamp(0, 2),
                  activeColor: QalbePalette.royalBlue,
                  onChanged: (i) => setState(() => _viewMode = const ['translation', 'word', 'mushaf'][i]),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  itemCount: s.ayahs.length + 1,
                  itemBuilder: (_, index) {
                    if (index == 0) return _buildSurahHeaderCard(s, isDark);
                    final ayIdx = index - 1;
                    final ayah = s.ayahs[ayIdx];
                    final isActive = ayIdx == _activeAyahIdx;
                    return _buildAyahCard(context, s, ayah, ayIdx, isActive, isDark);
                  },
                ),
              ),

              // Docked Real Quran Recitation Audio Player Bar (Online + Offline + Seekbar + Background)
              ValueListenableBuilder<QuranAudioPlaybackState>(
                valueListenable: QuranAudioService.playbackNotifier,
                builder: (_, pb, __) {
                  final isThisSurah = pb.surah == s.number;
                  final playing = isThisSurah && pb.isPlaying;
                  final loading = isThisSurah && pb.isLoading;
                  final durMs = isThisSurah ? pb.durationMs : 0;
                  final posMs = isThisSurah ? pb.positionMs.clamp(0, durMs > 0 ? durMs : 1) : 0;

                  return Container(
                    padding: EdgeInsets.fromLTRB(12, 6, 12, MediaQuery.of(context).padding.bottom + 8),
                    decoration: BoxDecoration(
                      color: isDark ? QalbePalette.darkCard : Colors.white,
                      border: Border(
                        top: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (durMs > 0)
                          Row(
                            children: [
                              Text(_fmtMs(posMs), style: qalbeBnStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 3,
                                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                                  ),
                                  child: Slider(
                                    value: posMs.toDouble(),
                                    min: 0,
                                    max: durMs.toDouble(),
                                    activeColor: QalbePalette.emerald,
                                    onChanged: (v) => QuranAudioService.seekTo(v.round()),
                                  ),
                                ),
                              ),
                              Text(_fmtMs(durMs), style: qalbeBnStyle(fontSize: 10.5, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        Row(
                          children: [
                            // Speed control
                            GestureDetector(
                              onTap: _cycleSpeed,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
                                decoration: BoxDecoration(
                                  color: QalbePalette.cyan.withValues(alpha: isDark ? 0.22 : 0.11),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  '${_playbackSpeed}x',
                                  style: qalbeBnStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: QalbePalette.cyan,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            // Repeat mode (Normal / 3x Ayah / Loop Ayah / Loop Surah)
                            GestureDetector(
                              onTap: _cycleRepeat,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _repeatMode != 0
                                      ? QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12)
                                      : (isDark ? const Color(0xFF13283B) : const Color(0xFFF1F5F9)),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _repeatMode == 2 ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                                      size: 14,
                                      color: _repeatMode != 0 ? QalbePalette.violet : QalbePalette.lightMuted,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      _repeatLabel,
                                      style: qalbeBnStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: _repeatMode != 0 ? QalbePalette.violet : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${QalbeLocaleService.t('ayah_label')} ${QalbeLocaleService.formatDigits(s.ayahs[_activeAyahIdx].number)} / ${QalbeLocaleService.formatDigits(s.ayahs.length)}',
                                    style: qalbeBnStyle(fontSize: 11.8, fontWeight: FontWeight.w900),
                                  ),
                                  Text(
                                    loading
                                        ? 'তিলাওয়াত লোড হচ্ছে...'
                                        : playing
                                            ? (pb.isOffline ? 'অফলাইন তিলাওয়াত চলছে' : 'আসল ক্বারী তিলাওয়াত চলছে')
                                            : 'আসল ক্বারী অডিও প্লেয়ার',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: qalbeBnStyle(
                                      fontSize: 10.2,
                                      color: playing
                                          ? QalbePalette.emerald
                                          : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.skip_previous_rounded),
                              onPressed: _activeAyahIdx > 0 ? () => _playAyahAtIndex(_activeAyahIdx - 1) : null,
                            ),
                            GestureDetector(
                              onTap: _togglePlayPause,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: playing ? QalbePalette.emerald : QalbePalette.royalBlue,
                                  shape: BoxShape.circle,
                                ),
                                child: loading
                                    ? const Padding(
                                        padding: EdgeInsets.all(10),
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                      )
                                    : Icon(
                                        playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 23,
                                      ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.skip_next_rounded),
                              onPressed: _activeAyahIdx + 1 < s.ayahs.length
                                  ? () => _playAyahAtIndex(_activeAyahIdx + 1)
                                  : null,
                            ),
                            if (playing || (isThisSurah && pb.isPaused))
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'বন্ধ করুন',
                                icon: const Icon(Icons.stop_rounded, size: 20, color: Color(0xFFE11D48)),
                                onPressed: () => QuranAudioService.stop(),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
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
            style: qalbeArabicStyle(fontSize: 26, height: 1.5, color: const Color(0xFFA5F3FC)),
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
                    '${QalbeLocaleService.t('ayah_label')} ${QalbeLocaleService.formatDigits(ayah.number)}',
                    style: qalbeBnStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: isActive ? QalbePalette.royalBlue : QalbePalette.cyan,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Direct Play Ayah Button
                GestureDetector(
                  onTap: () => _playAyahAtIndex(ayIdx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.11),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 14, color: QalbePalette.emerald),
                        const SizedBox(width: 2),
                        Text(
                          QalbeLocaleService.t('play'),
                          style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                ValueListenableBuilder<List<QalbeBookmark>>(
                  valueListenable: QalbeBookmarkService.notifier,
                  builder: (_, __, ___) {
                    final saved = QalbeBookmarkService.isBookmarked(bookmarkId);
                    return IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: saved ? QalbeLocaleService.tr('বুকমার্ক সরান', 'Remove Bookmark') : QalbeLocaleService.tr('আয়াত বুকমার্ক করুন', 'Bookmark Ayah'),
                      icon: Icon(
                        saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        size: 20,
                        color: saved ? QalbePalette.gold : QalbePalette.lightMuted,
                      ),
                      onPressed: () async {
                        await QalbeBookmarkService.toggle(QalbeBookmark(
                          id: bookmarkId,
                          type: 'quran',
                          title: '${s.nameBn} · আয়াত ${QalbeLocaleService.formatDigits(ayah.number)}',
                          subtitle: s.nameEn,
                          arabic: ayah.arabic,
                          body: (QalbeLocaleService.isBengali ? ayah.meaningBn : (ayah.meaningEn.isNotEmpty ? ayah.meaningEn : ayah.meaningBn)),
                          savedAtMs: DateTime.now().millisecondsSinceEpoch,
                        ));
                      },
                    );
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: QalbeLocaleService.tr('আয়াত কপি করুন', 'Copy Ayah'),
                  icon: const Icon(Icons.copy_rounded, size: 18, color: QalbePalette.lightMuted),
                  onPressed: () {
                    QalbeNativeBridge.playSound('click');
                    Clipboard.setData(ClipboardData(
                      text: '${ayah.arabic}\n\n${ayah.meaningBn}\n(${s.nameBn} ${s.number}:${ayah.number})\n— Qalbe Salim',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(QalbeLocaleService.t('copied'), style: qalbeBnStyle()),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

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
                                    (QalbeLocaleService.isBengali ? w.meaningBn : (w.meaningEn.isNotEmpty ? w.meaningEn : w.meaningBn)),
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

            if (_viewMode != 'mushaf') ...[
              if (QalbeLocaleService.isBengali && ayah.pronunciationBn != null && ayah.pronunciationBn!.isNotEmpty) ...[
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
                (QalbeLocaleService.isBengali ? ayah.meaningBn : (ayah.meaningEn.isNotEmpty ? ayah.meaningEn : ayah.meaningBn)),
                style: qalbeBnStyle(
                  fontSize: QalbeReadingPrefs.bodySize,
                  height: QalbeReadingPrefs.lineSpacing,
                ),
              ),
              if (QalbeLocaleService.isBengali && _showEnglish && ayah.meaningEn.isNotEmpty) ...[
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

void showReciterPickerSheet(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return ValueListenableBuilder<String>(
        valueListenable: QuranAudioService.reciterIdNotifier,
        builder: (_, activeId, __) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'বিশ্বস্ত ক্বারী নির্বাচন করুন',
                    style: qalbeBnStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'একবার ডাউনলোড বা প্লে করলে অডিও ফোনে সংরক্ষিত হয় — পরে ইন্টারনেট ছাড়াই শুনতে পারবেন।',
                    style: qalbeBnStyle(
                      fontSize: 11.8,
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...kVerifiedReciters.map((r) {
                    final selected = r.id == activeId;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.10)
                            : (isDark ? const Color(0xFF0F2438) : const Color(0xFFF6FAFD)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? QalbePalette.emerald
                              : (isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0)),
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        onTap: () async {
                          await QuranAudioService.selectReciter(r.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        leading: CircleAvatar(
                          backgroundColor: (selected ? QalbePalette.emerald : QalbePalette.royalBlue)
                              .withValues(alpha: 0.16),
                          child: Icon(
                            selected ? Icons.check_circle_rounded : Icons.record_voice_over_rounded,
                            color: selected ? QalbePalette.emerald : QalbePalette.royalBlue,
                            size: 20,
                          ),
                        ),
                        title: Text(r.nameBn, style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                        subtitle: Text(
                          '${r.displayStyle} · ${r.displayCountry} · ${r.bitrateLabel}',
                          style: qalbeBnStyle(fontSize: 11),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0D2134) : const Color(0xFFF1F7FC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 16, color: QalbePalette.cyan),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'অডিও উৎস ও লাইসেন্স: EveryAyah.com ওপেন কুরআনী শিক্ষামূলক আর্কাইভ (HTTPS)। প্রতিটি রেকর্ডিং আসল প্রখ্যাত ক্বারীদের—কোনো নকল বা AI কণ্ঠ নয়।',
                            style: qalbeBnStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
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
        },
      );
    },
  );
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
                          decoration: BoxDecoration(
                            color: isDark ? r.darkColor : r.lightColor,
                            shape: BoxShape.circle,
                          ),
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
