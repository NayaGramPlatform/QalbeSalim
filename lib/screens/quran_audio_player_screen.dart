import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/quran_114_service.dart';
import '../services/quran_audio_service.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class QuranAudioPlayerScreen extends StatefulWidget {
  final int? initialSurahNumber;
  final int? initialAyahNumber;
  final bool autoPlay;

  const QuranAudioPlayerScreen({
    super.key,
    this.initialSurahNumber,
    this.initialAyahNumber,
    this.autoPlay = false,
  });

  @override
  State<QuranAudioPlayerScreen> createState() => _QuranAudioPlayerScreenState();
}

class _QuranAudioPlayerScreenState extends State<QuranAudioPlayerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl;
  StreamSubscription<String>? _remoteSub;

  List<QuranSurahEntry> _surahs = const [];
  bool _loadingSurahs = true;
  int _surahNum = 1;
  int _ayahNum = 1;
  SurahAudioCacheStatus? _cacheStatus;
  String? _errorBanner;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    final pb = QuranAudioService.playbackNotifier.value;
    _surahNum = widget.initialSurahNumber ?? (pb.isActive ? pb.surah : 1);
    _ayahNum = widget.initialAyahNumber ?? (pb.isActive ? pb.ayah : 1);

    QuranAudioService.playbackNotifier.addListener(_onPlaybackChange);
    QuranAudioService.downloadNotifier.addListener(_onDownloadChange);
    QuranAudioService.reciterIdNotifier.addListener(_refreshCacheStatus);
    _remoteSub = QuranAudioService.remoteCommandStream.listen(_onRemoteCommand);

    _loadSurahs();
  }

  @override
  void dispose() {
    _remoteSub?.cancel();
    QuranAudioService.playbackNotifier.removeListener(_onPlaybackChange);
    QuranAudioService.downloadNotifier.removeListener(_onDownloadChange);
    QuranAudioService.reciterIdNotifier.removeListener(_refreshCacheStatus);
    _waveCtrl.dispose();
    super.dispose();
  }

  QuranSurahEntry? get _currentSurah {
    if (_surahs.isEmpty) return null;
    final idx = (_surahNum - 1).clamp(0, _surahs.length - 1);
    return _surahs[idx];
  }

  QuranAyahEntry? get _currentAyah {
    final s = _currentSurah;
    if (s == null || s.ayahs.isEmpty) return null;
    final idx = (_ayahNum - 1).clamp(0, s.ayahs.length - 1);
    return s.ayahs[idx];
  }

  String _surahTitle(QuranSurahEntry s) =>
      QalbeLocaleService.isBengali ? s.nameBn : s.nameEn;

  Future<void> _loadSurahs() async {
    await QuranAudioService.init();
    try {
      final list = await Quran114Service.loadAll();
      if (!mounted) return;
      setState(() {
        _surahs = list;
        _loadingSurahs = false;
      });
      await _refreshCacheStatus();
      final pb = QuranAudioService.playbackNotifier.value;
      if (pb.isPlaying) {
        _waveCtrl.repeat();
      } else if (widget.autoPlay) {
        await _playCurrent();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingSurahs = false);
    }
  }

  Future<void> _refreshCacheStatus() async {
    final s = _currentSurah;
    if (s == null) return;
    final st = await QuranAudioService.getSurahStatus(
      surah: s.number,
      totalAyahs: s.ayahs.length,
    );
    if (!mounted) return;
    setState(() => _cacheStatus = st);
  }

  void _onDownloadChange() {
    final dl = QuranAudioService.downloadNotifier.value;
    if (!mounted || dl == null) return;
    if (dl.errorCode != null) {
      setState(() => _errorBanner = QuranAudioService.errorMessageBn(dl.errorCode));
    } else if (dl.done && dl.surah == _surahNum) {
      setState(() => _errorBanner = null);
      _refreshCacheStatus();
    }
  }

  void _onRemoteCommand(String cmd) {
    if (!mounted) return;
    if (cmd == 'next') {
      _nextAyah();
    } else if (cmd == 'previous') {
      _prevAyah();
    }
  }

  void _onPlaybackChange() {
    if (!mounted) return;
    final pb = QuranAudioService.playbackNotifier.value;
    if (pb.isPlaying) {
      if (!_waveCtrl.isAnimating) _waveCtrl.repeat();
      if (_errorBanner != null) setState(() => _errorBanner = null);
    } else {
      if (_waveCtrl.isAnimating) _waveCtrl.stop();
    }

    if (pb.state == 'error') {
      setState(() => _errorBanner = QuranAudioService.errorMessageBn(pb.errorCode));
      return;
    }

    if ((pb.state == 'playing' || pb.state == 'loading') &&
        (pb.surah != _surahNum || pb.ayah != _ayahNum) &&
        pb.surah >= 1 &&
        pb.surah <= _surahs.length) {
      final changedSurah = pb.surah != _surahNum;
      setState(() {
        _surahNum = pb.surah;
        _ayahNum = pb.ayah;
      });
      if (changedSurah) {
        unawaited(_refreshCacheStatus());
      }
    }
    // Global QuranAudioService now owns continuous Ayah-to-Ayah background auto-advance!
  }

  Future<void> _playCurrent() async {
    final s = _currentSurah;
    if (s == null) return;
    setState(() => _errorBanner = null);
    await QuranAudioService.playAyah(
      surah: s.number,
      ayah: _ayahNum,
      surahTitle: _surahTitle(s),
    );
  }

  void _togglePlayPause() {
    QalbeNativeBridge.playSound('click');
    final pb = QuranAudioService.playbackNotifier.value;
    final isSame = pb.surah == _surahNum &&
        pb.ayah == _ayahNum &&
        pb.reciterId == QuranAudioService.reciterIdNotifier.value;
    if (isSame && pb.isPlaying) {
      unawaited(QuranAudioService.pause());
    } else if (isSame && pb.isPaused) {
      unawaited(QuranAudioService.resume());
    } else {
      unawaited(_playCurrent());
    }
  }

  void _nextAyah() {
    QalbeNativeBridge.playSound('click');
    final s = _currentSurah;
    if (s == null) return;
    if (_ayahNum < s.ayahs.length) {
      setState(() => _ayahNum++);
    } else if (_surahNum < _surahs.length) {
      setState(() {
        _surahNum++;
        _ayahNum = 1;
      });
      unawaited(_refreshCacheStatus());
    }
    unawaited(_playCurrent());
  }

  void _prevAyah() {
    QalbeNativeBridge.playSound('click');
    if (_surahs.isEmpty) return;
    if (_ayahNum > 1) {
      setState(() => _ayahNum--);
    } else if (_surahNum > 1) {
      final prevSurah = _surahs[_surahNum - 2];
      setState(() {
        _surahNum = prevSurah.number;
        _ayahNum = prevSurah.ayahs.length;
      });
      unawaited(_refreshCacheStatus());
    }
    unawaited(_playCurrent());
  }

  void _cycleSpeed() {
    QalbeNativeBridge.playSound('toggle');
    const speeds = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    final curIdx = speeds.indexWhere((v) => (v - QuranAudioService.speed).abs() < 0.05);
    final next = speeds[(curIdx + 1) % speeds.length];
    unawaited(QuranAudioService.setSpeed(next));
    setState(() {});
  }

  void _cycleRepeat() {
    QalbeNativeBridge.playSound('toggle');
    final cur = QuranAudioService.repeatModeNotifier.value;
    final values = QuranRepeatMode.values;
    final next = values[(values.indexOf(cur) + 1) % values.length];
    QuranAudioService.setRepeatMode(next);
  }

  String _repeatLabel(QuranRepeatMode mode) {
    switch (mode) {
      case QuranRepeatMode.normal:
        return QalbeLocaleService.t('repeat_normal');
      case QuranRepeatMode.ayah3x:
        return QalbeLocaleService.t('repeat_ayah_3x');
      case QuranRepeatMode.ayahLoop:
        return QalbeLocaleService.t('repeat_ayah_loop');
      case QuranRepeatMode.surahLoop:
        return QalbeLocaleService.t('repeat_surah');
    }
  }

  void _showReciterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return ValueListenableBuilder<String>(
          valueListenable: QuranAudioService.reciterIdNotifier,
          builder: (_, activeId, __) => Container(
            decoration: BoxDecoration(
              color: isDark ? QalbePalette.darkCard : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.fromLTRB(18, 14, 18, MediaQuery.of(ctx).padding.bottom + 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  QalbeLocaleService.t('select_reciter'),
                  style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: kVerifiedReciters.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final r = kVerifiedReciters[idx];
                      final selected = r.id == activeId;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: selected
                                ? QalbePalette.emerald
                                : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          ),
                        ),
                        tileColor: selected
                            ? QalbePalette.emerald.withValues(alpha: isDark ? 0.20 : 0.08)
                            : null,
                        leading: Icon(
                          selected ? Icons.graphic_eq_rounded : Icons.headphones_rounded,
                          color: selected ? QalbePalette.emerald : QalbePalette.cyan,
                        ),
                        title: Text(
                          r.displayName,
                          style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                        ),
                        subtitle: Text(
                          '${r.displayStyle} · ${r.displayCountry} · ${r.bitrateLabel}',
                          style: qalbeBnStyle(fontSize: 11.5),
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_circle_rounded, color: QalbePalette.emerald)
                            : null,
                        onTap: () async {
                          QalbeNativeBridge.playSound('toggle');
                          await QuranAudioService.selectReciter(r.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                          await _refreshCacheStatus();
                          if (QuranAudioService.playbackNotifier.value.isPlaying) {
                            await _playCurrent();
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPlaylistSheet() async {
    final cachedSet = await QuranAudioService.getCachedSurahs();
    if (!mounted) return;
    String query = '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final q = query.trim().toLowerCase();
            final filtered = _surahs.where((s) {
              if (q.isEmpty) return true;
              return s.nameEn.toLowerCase().contains(q) ||
                  s.nameBn.toLowerCase().contains(q) ||
                  s.meaningEn.toLowerCase().contains(q) ||
                  s.nameAr.contains(query.trim()) ||
                  s.number.toString() == q;
            }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.5,
              maxChildSize: 0.92,
              builder: (_, ctrl) => Container(
                decoration: BoxDecoration(
                  color: isDark ? QalbePalette.darkCard : Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.queue_music_rounded, color: QalbePalette.royalBlue),
                        const SizedBox(width: 8),
                        Text(
                          '${QalbeLocaleService.t('playlist')} (${QalbeLocaleService.formatDigits(114)})',
                          style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      onChanged: (v) => setModalState(() => query = v),
                      decoration: InputDecoration(
                        hintText: QalbeLocaleService.t('search_surah'),
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.separated(
                        controller: ctrl,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (_, idx) {
                          final s = filtered[idx];
                          final active = s.number == _surahNum;
                          return ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: active
                                    ? QalbePalette.royalBlue
                                    : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                              ),
                            ),
                            tileColor: active
                                ? QalbePalette.royalBlue.withValues(alpha: isDark ? 0.22 : 0.08)
                                : null,
                            leading: CircleAvatar(
                              radius: 17,
                              backgroundColor: active
                                  ? QalbePalette.royalBlue
                                  : QalbePalette.cyan.withValues(alpha: 0.16),
                              child: Text(
                                QalbeLocaleService.formatDigits(s.number),
                                style: qalbeBnStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: active ? Colors.white : QalbePalette.cyan,
                                ),
                              ),
                            ),
                            title: Text(
                              _surahTitle(s),
                              style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                            subtitle: Text(
                              '${s.isMakki ? QalbeLocaleService.t('makki') : QalbeLocaleService.t('madani')} · ${QalbeLocaleService.formatDigits(s.ayahs.length)} ${QalbeLocaleService.t('ayahs_label')}',
                              style: qalbeBnStyle(fontSize: 11),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (cachedSet.contains(s.number))
                                  Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: QalbePalette.emerald.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.5)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.offline_pin_rounded, size: 12, color: QalbePalette.emerald),
                                        const SizedBox(width: 3),
                                        Text(
                                          QalbeLocaleService.tr('অফলাইন', 'Offline'),
                                          style: const TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: QalbePalette.emerald,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Text(
                                  s.nameAr,
                                  style: qalbeArabicStyle(fontSize: 18, height: 1.2),
                                ),
                              ],
                            ),
                            onTap: () {
                              QalbeNativeBridge.playSound('click');
                              Navigator.pop(ctx);
                              setState(() {
                                _surahNum = s.number;
                                _ayahNum = 1;
                                                        });
                              unawaited(_refreshCacheStatus());
                              unawaited(_playCurrent());
                            },
                          );
                        },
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

  void _showSleepTimerSheet() {
    const presets = [0, 5, 10, 15, 30, 45, 60];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? QalbePalette.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).padding.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bedtime_rounded, color: QalbePalette.violet),
                  const SizedBox(width: 8),
                  Text(
                    QalbeLocaleService.t('sleep_timer'),
                    style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...presets.map((m) => ChoiceChip(
                        label: Text(
                          m == 0
                              ? QalbeLocaleService.t('sleep_off')
                              : '${QalbeLocaleService.formatDigits(m)} ${QalbeLocaleService.t('minutes_short')}',
                          style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                        ),
                        selected: m == 0
                            ? (QuranAudioService.sleepRemainingSecNotifier.value == 0 &&
                                !QuranAudioService.sleepEndOfSurahNotifier.value)
                            : false,
                        onSelected: (_) {
                          QalbeNativeBridge.playSound('toggle');
                          unawaited(QuranAudioService.setSleepTimerMinutes(m));
                          Navigator.pop(ctx);
                        },
                      )),
                  ChoiceChip(
                    label: Text(
                      QalbeLocaleService.t('sleep_end_surah'),
                      style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                    ),
                    selected: QuranAudioService.sleepEndOfSurahNotifier.value,
                    onSelected: (_) {
                      QalbeNativeBridge.playSound('toggle');
                      unawaited(QuranAudioService.setSleepTimerMinutes(0, endOfSurah: true));
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surah = _currentSurah;
    final ayah = _currentAyah;

    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
        appBar: AppBar(
          title: Text(
            QalbeLocaleService.t('quran_audio_title'),
            style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 15.5),
          ),
          actions: [
            IconButton(
              tooltip: QalbeLocaleService.t('playlist'),
              onPressed: _surahs.isEmpty ? null : _showPlaylistSheet,
              icon: const Icon(Icons.queue_music_rounded, color: QalbePalette.royalBlue),
            ),
            IconButton(
              tooltip: QalbeLocaleService.t('select_reciter'),
              onPressed: _showReciterSheet,
              icon: const Icon(Icons.record_voice_over_rounded, color: QalbePalette.emerald),
            ),
          ],
        ),
        body: _loadingSurahs || surah == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: QalbePalette.emerald),
                    const SizedBox(height: 12),
                    Text(QalbeLocaleService.t('loading'), style: qalbeBnStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              )
            : ValueListenableBuilder<QuranAudioPlaybackState>(
                valueListenable: QuranAudioService.playbackNotifier,
                builder: (_, pb, __) {
                  final isThisActive = pb.surah == surah.number && pb.ayah == _ayahNum;
                  final isPlaying = isThisActive && pb.isPlaying;
                  final isLoading = isThisActive && pb.isLoading;
                  final posMs = isThisActive ? pb.positionMs : 0;
                  final durMs = isThisActive && pb.durationMs > 0 ? pb.durationMs : 1;
                  final sliderVal = posMs.clamp(0, durMs).toDouble();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                    children: [
                      // 1. Flagship Quran Calligraphy Cover Art Card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                          child: Stack(
                            children: [
                              const Positioned.fill(
                                child: CustomPaint(
                                  painter: IslamicGeometricPainter(color: Color(0x1EFFFFFF)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.18),
                                            borderRadius: BorderRadius.circular(99),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                pb.isOffline || (_cacheStatus?.isComplete ?? false)
                                                    ? Icons.offline_pin_rounded
                                                    : Icons.cloud_done_rounded,
                                                size: 14,
                                                color: const Color(0xFFFDE68A),
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                pb.isOffline || (_cacheStatus?.isComplete ?? false)
                                                    ? QalbeLocaleService.t('offline_ready')
                                                    : QalbeLocaleService.t('playing_now'),
                                                style: qalbeBnStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.24),
                                            borderRadius: BorderRadius.circular(99),
                                          ),
                                          child: Text(
                                            '${QalbeLocaleService.t('ayah_label')} ${QalbeLocaleService.formatDigits(_ayahNum)} / ${QalbeLocaleService.formatDigits(surah.ayahs.length)}',
                                            style: qalbeBnStyle(
                                              color: const Color(0xFFCCFBF1),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    // Animated Luminous Sanctuary Emblem + Rotating Golden Halo + Live 24-Bar Equalizer
                                    AnimatedBuilder(
                                      animation: _waveCtrl,
                                      builder: (_, __) {
                                        final phase = _waveCtrl.value * 2 * math.pi;
                                        final pulse = pb.isPlaying ? (1.0 + 0.06 * math.sin(phase)) : 1.0;
                                        return Column(
                                          children: [
                                            SizedBox(
                                              width: 152,
                                              height: 152,
                                              child: Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  // Outer Breathing Cyan-Gold Aura Ring
                                                  Transform.scale(
                                                    scale: pulse * 1.08,
                                                    child: Container(
                                                      width: 146,
                                                      height: 146,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: const Color(0xFF67E8F9).withValues(alpha: pb.isPlaying ? 0.52 : 0.22),
                                                          width: 1.8,
                                                        ),
                                                        boxShadow: pb.isPlaying
                                                            ? [
                                                                BoxShadow(
                                                                  color: const Color(0xFF22D3EE).withValues(alpha: 0.35),
                                                                  blurRadius: 26,
                                                                  spreadRadius: 2,
                                                                ),
                                                              ]
                                                            : null,
                                                      ),
                                                    ),
                                                  ),
                                                  // Rotating Orbital Dot Halo
                                                  Transform.rotate(
                                                    angle: pb.isPlaying ? phase : 0,
                                                    child: SizedBox(
                                                      width: 140,
                                                      height: 140,
                                                      child: Align(
                                                        alignment: Alignment.topCenter,
                                                        child: Container(
                                                          width: 9,
                                                          height: 9,
                                                          decoration: const BoxDecoration(
                                                            shape: BoxShape.circle,
                                                            color: Color(0xFFFDE68A),
                                                            boxShadow: [
                                                              BoxShadow(color: Color(0xFFF59E0B), blurRadius: 8),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  // Photorealistic Sanctuary Medallion + Arabic Calligraphy
                                                  Transform.scale(
                                                    scale: pulse,
                                                    child: Container(
                                                      width: 124,
                                                      height: 124,
                                                      clipBehavior: Clip.antiAlias,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: const Color(0xFFFDE68A).withValues(alpha: 0.85),
                                                          width: 2.5,
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black.withValues(alpha: 0.32),
                                                            blurRadius: 22,
                                                            offset: const Offset(0, 8),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Stack(
                                                        fit: StackFit.expand,
                                                        children: [
                                                          Image.asset(
                                                            'assets/images/spiritual_audio_sanctuary.jpg',
                                                            fit: BoxFit.cover,
                                                          ),
                                                          Container(
                                                            color: const Color(0x9906243D),
                                                          ),
                                                          Center(
                                                            child: Padding(
                                                              padding: const EdgeInsets.all(10),
                                                              child: FittedBox(
                                                                fit: BoxFit.scaleDown,
                                                                child: Text(
                                                                  surah.nameAr,
                                                                  textDirection: TextDirection.rtl,
                                                                  style: qalbeArabicStyle(
                                                                    color: const Color(0xFFFDE68A),
                                                                    fontSize: 32,
                                                                    fontWeight: FontWeight.w700,
                                                                    height: 1.3,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            // Live 22-Bar Harmonic Equalizer Wave
                                            SizedBox(
                                              height: 26,
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: List.generate(22, (i) {
                                                  final norm = (i - 10.5).abs() / 10.5;
                                                  final wave = pb.isPlaying
                                                      ? (0.28 + 0.72 * (0.5 + 0.5 * math.sin(phase * 2 + i * 0.55))) * (1.0 - norm * 0.45)
                                                      : 0.18;
                                                  return Container(
                                                    width: 3.4,
                                                    height: (6 + wave * 20).clamp(5.0, 26.0),
                                                    margin: const EdgeInsets.symmetric(horizontal: 1.8),
                                                    decoration: BoxDecoration(
                                                      borderRadius: BorderRadius.circular(99),
                                                      gradient: LinearGradient(
                                                        begin: Alignment.bottomCenter,
                                                        end: Alignment.topCenter,
                                                        colors: [
                                                          const Color(0xFF22D3EE).withValues(alpha: 0.85),
                                                          const Color(0xFFFDE68A),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                }),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      '${QalbeLocaleService.formatDigits(surah.number)}. ${_surahTitle(surah)}',
                                      textAlign: TextAlign.center,
                                      style: qalbeBnStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    InkWell(
                                      onTap: _showReciterSheet,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        child: ValueListenableBuilder<String>(
                                          valueListenable: QuranAudioService.reciterIdNotifier,
                                          builder: (_, __, ___) => Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.headphones_rounded,
                                                  size: 14, color: Color(0xFF99F6E4)),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  QuranAudioService.currentReciter.displayName,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: qalbeBnStyle(
                                                    color: const Color(0xFFCCFBF1),
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(Icons.keyboard_arrow_down_rounded,
                                                  size: 16, color: Color(0xFF99F6E4)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    // Live Animated Sound Wave
                                    SizedBox(
                                      height: 36,
                                      child: AnimatedBuilder(
                                        animation: _waveCtrl,
                                        builder: (_, __) => Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: List.generate(21, (i) {
                                            final phase = (_waveCtrl.value * 2 * math.pi) + (i * 0.45);
                                            final h = isPlaying
                                                ? 8.0 + (math.sin(phase).abs() * 24.0)
                                                : (i % 3 == 0 ? 12.0 : 6.0);
                                            return Container(
                                              width: 4,
                                              height: h,
                                              margin: const EdgeInsets.symmetric(horizontal: 2.2),
                                              decoration: BoxDecoration(
                                                color: isPlaying
                                                    ? const Color(0xFFFDE68A)
                                                    : Colors.white.withValues(alpha: 0.35),
                                                borderRadius: BorderRadius.circular(99),
                                              ),
                                            );
                                          }),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Background Playback & Sleep Timer Status Chips
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          if (isPlaying || pb.isPaused)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.12),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.notifications_active_rounded,
                                      size: 13, color: QalbePalette.emerald),
                                  const SizedBox(width: 5),
                                  Text(
                                    QalbeLocaleService.t('background_playback'),
                                    style: qalbeBnStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ValueListenableBuilder<int>(
                            valueListenable: QuranAudioService.sleepRemainingSecNotifier,
                            builder: (_, sec, __) => ValueListenableBuilder<bool>(
                              valueListenable: QuranAudioService.sleepEndOfSurahNotifier,
                              builder: (_, endSurah, __) {
                                if (sec <= 0 && !endSurah) return const SizedBox.shrink();
                                final label = endSurah
                                    ? QalbeLocaleService.t('sleep_end_surah')
                                    : QuranAudioService.formatDurationMs(sec * 1000);
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: QalbePalette.violet.withValues(alpha: isDark ? 0.25 : 0.12),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.bedtime_rounded,
                                          size: 13, color: QalbePalette.violet),
                                      const SizedBox(width: 5),
                                      Text(
                                        '${QalbeLocaleService.t('sleep_timer')}: $label',
                                        style: qalbeBnStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),

                      // Error / Retry Recovery Banner
                      if (_errorBanner != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE11D48).withValues(alpha: isDark ? 0.20 : 0.10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE11D48).withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: Color(0xFFE11D48), size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorBanner!,
                                  style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ),
                              TextButton(
                                onPressed: () => unawaited(_playCurrent()),
                                child: Text(
                                  QalbeLocaleService.t('retry'),
                                  style: qalbeBnStyle(
                                    fontWeight: FontWeight.w900,
                                    color: const Color(0xFFE11D48),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // 2. Synchronized Ayah Spotlight Card (Animated Audio Wave + Color-Coded Tajweed + Tap Rule Explanation)
                      if (ayah != null) ...[
                        const SizedBox(height: 12),
                        AnimatedContainer(
                          duration: Duration(milliseconds: QalbePlatformPrefs.reduceMotion ? 0 : 240),
                          padding: const EdgeInsets.all(16),
                          decoration: qalbeCardDecoration(
                            isDark,
                            accentBorder: isPlaying
                                ? QalbePalette.royalBlue.withValues(alpha: 0.65)
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.10),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Text(
                                      '${QalbeLocaleService.t('audio_now_reciting')} · ${QalbeLocaleService.t('ayah_label')} ${toBnDigits(ayah.number)}',
                                      style: qalbeBnStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  _AudioWaveBars(active: isPlaying && !QalbePlatformPrefs.reduceMotion),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: RichText(
                                  textAlign: TextAlign.right,
                                  text: buildTajweedTextSpan(
                                    arabic: ayah.arabic,
                                    baseStyle: qalbeArabicStyle(
                                      fontSize: QalbeReadingPrefs.arabicSize,
                                      height: 1.95,
                                      color: isDark ? Colors.white : QalbePalette.deepSapphire,
                                    ),
                                    enabled: QalbeReadingPrefs.tajweedEnabled,
                                    isDark: isDark,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                QalbeLocaleService.isBengali ? ayah.meaningBn : ayah.meaningEn,
                                style: qalbeBnStyle(
                                  fontSize: QalbeReadingPrefs.bodySize,
                                  height: 1.52,
                                  color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Interactive Tajweed Rules Bar (Tap any rule for explanation)
                              Text(
                                QalbeLocaleService.t('audio_tap_tajweed'),
                                style: qalbeBnStyle(
                                  fontSize: 10.6,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: kTajweedLegend.map((rule) {
                                  final c = isDark ? rule.darkColor : rule.lightColor;
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () {
                                      QalbeNativeBridge.playSound('click');
                                      showModalBottomSheet<void>(
                                        context: context,
                                        backgroundColor: Colors.transparent,
                                        builder: (ctx) => Container(
                                          decoration: BoxDecoration(
                                            color: isDark ? QalbePalette.darkCard : Colors.white,
                                            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                          ),
                                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 14,
                                                    height: 14,
                                                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Text(
                                                      rule.displayName,
                                                      style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                                                    ),
                                                  ),
                                                  Text(
                                                    rule.nameAr,
                                                    textDirection: TextDirection.rtl,
                                                    style: qalbeArabicStyle(fontSize: 19, color: c, height: 1.3),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                rule.displayRule,
                                                style: qalbeBnStyle(fontSize: 13.5, height: 1.55),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: c.withValues(alpha: isDark ? 0.20 : 0.10),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(color: c.withValues(alpha: 0.35)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            rule.nameAr,
                                            style: qalbeArabicStyle(fontSize: 12.5, height: 1.2, color: c),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 12),
                              // Quick Synchronized Ayah Jumper Strip
                              SizedBox(
                                height: 34,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: surah.ayahs.length,
                                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                                  itemBuilder: (_, idx) {
                                    final aNum = idx + 1;
                                    final isCur = aNum == _ayahNum;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () {
                                        QalbeNativeBridge.playSound('click');
                                        setState(() => _ayahNum = aNum);
                                        unawaited(_playCurrent());
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 160),
                                        padding: const EdgeInsets.symmetric(horizontal: 11),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isCur
                                              ? QalbePalette.royalBlue
                                              : (isDark ? const Color(0xFF0A1C2C) : const Color(0xFFF1F7FC)),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: isCur
                                                ? QalbePalette.royalBlue
                                                : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                                          ),
                                        ),
                                        child: Text(
                                          toBnDigits(aNum),
                                          style: qalbeBnStyle(
                                            fontSize: 11.8,
                                            fontWeight: FontWeight.w800,
                                            color: isCur ? Colors.white : null,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // 3. Progress Slider + Timestamps
                      const SizedBox(height: 12),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4.5,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                          activeTrackColor: QalbePalette.royalBlue,
                          inactiveTrackColor:
                              isDark ? QalbePalette.darkBorder : const Color(0xFFD5E3EE),
                          thumbColor: QalbePalette.emerald,
                        ),
                        child: Slider(
                          value: sliderVal,
                          min: 0,
                          max: durMs.toDouble(),
                          onChanged: isThisActive && pb.durationMs > 0
                              ? (v) => unawaited(QuranAudioService.seekTo(v.round()))
                              : null,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              QuranAudioService.formatDurationMs(posMs),
                              style: qalbeBnStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                              ),
                            ),
                            Text(
                              isLoading
                                  ? QalbeLocaleService.t('buffering')
                                  : QuranAudioService.formatDurationMs(
                                      isThisActive ? pb.durationMs : 0,
                                    ),
                              style: qalbeBnStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 4. Primary Transport Controls (Prev | -10s | Play/Pause | +10s | Next)
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            tooltip: QalbeLocaleService.t('previous'),
                            onPressed: _prevAyah,
                            iconSize: 30,
                            icon: const Icon(Icons.skip_previous_rounded),
                          ),
                          IconButton(
                            tooltip: '-10s',
                            onPressed: () {
                              QalbeNativeBridge.playSound('click');
                              unawaited(QuranAudioService.seekRelative(-10000));
                            },
                            iconSize: 28,
                            icon: const Icon(Icons.replay_10_rounded),
                          ),
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: QalbePalette.primaryBtnGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: QalbePalette.royalBlue.withValues(alpha: 0.38),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: isLoading
                                  ? const Padding(
                                      padding: EdgeInsets.all(20),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                            ),
                          ),
                          IconButton(
                            tooltip: '+10s',
                            onPressed: () {
                              QalbeNativeBridge.playSound('click');
                              unawaited(QuranAudioService.seekRelative(10000));
                            },
                            iconSize: 28,
                            icon: const Icon(Icons.forward_10_rounded),
                          ),
                          IconButton(
                            tooltip: QalbeLocaleService.t('next'),
                            onPressed: _nextAyah,
                            iconSize: 30,
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        ],
                      ),

                      // 5. Secondary Control Row (Speed | Repeat | Download | Sleep Timer | Stop)
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        decoration: qalbeCardDecoration(isDark),
                        child: Row(
                          children: [
                            Expanded(
                              child: _controlChip(
                                icon: Icons.speed_rounded,
                                label: '${QuranAudioService.speed}x',
                                color: QalbePalette.royalBlue,
                                onTap: _cycleSpeed,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ValueListenableBuilder<QuranRepeatMode>(
                                valueListenable: QuranAudioService.repeatModeNotifier,
                                builder: (_, mode, __) => _controlChip(
                                  icon: mode == QuranRepeatMode.ayahLoop
                                      ? Icons.repeat_one_rounded
                                      : Icons.repeat_rounded,
                                  label: _repeatLabel(mode),
                                  color: mode == QuranRepeatMode.normal
                                      ? (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)
                                      : QalbePalette.emerald,
                                  onTap: _cycleRepeat,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ValueListenableBuilder<SurahDownloadProgress?>(
                                valueListenable: QuranAudioService.downloadNotifier,
                                builder: (_, dl, __) {
                                  final downloadingThis = dl != null && dl.active && dl.surah == surah.number;
                                  final complete = _cacheStatus?.isComplete ?? false;
                                  return _controlChip(
                                    icon: downloadingThis
                                        ? Icons.downloading_rounded
                                        : (complete ? Icons.offline_pin_rounded : Icons.download_rounded),
                                    label: downloadingThis
                                        ? '${dl.downloaded}/${dl.total}'
                                        : (complete
                                            ? QalbeLocaleService.t('offline_ready')
                                            : QalbeLocaleService.t('download_surah')),
                                    color: complete ? QalbePalette.emerald : QalbePalette.cyan,
                                    onTap: () async {
                                      QalbeNativeBridge.playSound('click');
                                      if (downloadingThis) {
                                        await QuranAudioService.cancelDownload();
                                      } else if (complete) {
                                        await QuranAudioService.deleteSurahAudio(
                                          surah: surah.number,
                                          totalAyahs: surah.ayahs.length,
                                        );
                                        await _refreshCacheStatus();
                                      } else {
                                        await QuranAudioService.downloadSurah(
                                          surah: surah.number,
                                          totalAyahs: surah.ayahs.length,
                                        );
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _controlChip(
                                icon: Icons.bedtime_rounded,
                                label: QalbeLocaleService.t('sleep_timer'),
                                color: QalbePalette.violet,
                                onTap: _showSleepTimerSheet,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _controlChip(
                                icon: Icons.stop_circle_outlined,
                                label: QalbeLocaleService.t('stop'),
                                color: const Color(0xFFE11D48),
                                onTap: () {
                                  QalbeNativeBridge.playSound('click');
                                  unawaited(QuranAudioService.stop());
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _controlChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            SizedBox(
              height: 15,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: qalbeBnStyle(fontSize: 10.2, fontWeight: FontWeight.w800, color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle animated audio-wave indicator synchronized with active Quran recitation.
class _AudioWaveBars extends StatefulWidget {
  final bool active;
  const _AudioWaveBars({required this.active});

  @override
  State<_AudioWaveBars> createState() => _AudioWaveBarsState();
}

class _AudioWaveBarsState extends State<_AudioWaveBars> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    if (widget.active) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _AudioWaveBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.active && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const colors = [QalbePalette.royalBlue, QalbePalette.cyan, QalbePalette.emerald, QalbePalette.violet, QalbePalette.royalBlue];
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(5, (i) {
            final phase = ((_ctrl.value + i * 0.19) % 1.0);
            final wave = phase < 0.5 ? (phase * 2.0) : ((1.0 - phase) * 2.0);
            final h = widget.active ? (6.0 + wave * 14.0) : 6.0;
            return Container(
              width: 3.2,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: colors[i],
                borderRadius: BorderRadius.circular(99),
              ),
            );
          }),
        );
      },
    );
  }
}
