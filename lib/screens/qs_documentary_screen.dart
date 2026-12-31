import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/qs_documentary_data.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class QsDocumentaryScreen extends StatefulWidget {
  final String? initialSeriesId;

  const QsDocumentaryScreen({super.key, this.initialSeriesId});

  @override
  State<QsDocumentaryScreen> createState() => _QsDocumentaryScreenState();
}

class _QsDocumentaryScreenState extends State<QsDocumentaryScreen> {
  static const _prefsOpenedKey = 'qalbe_qs_doc_opened';

  late String _selectedSeriesId;
  final Set<String> _expandedChapterIds = <String>{};
  final Set<String> _openedChapterIds = <String>{};

  @override
  void initState() {
    super.initState();
    final hasMatch = widget.initialSeriesId != null &&
        kQsDocumentaries.any((s) => s.id == widget.initialSeriesId);
    _selectedSeriesId =
        hasMatch ? widget.initialSeriesId! : kQsDocumentaries.first.id;
    _loadOpenedChapters();
  }

  QsDocumentarySeries get _activeSeries {
    return kQsDocumentaries.firstWhere(
      (s) => s.id == _selectedSeriesId,
      orElse: () => kQsDocumentaries.first,
    );
  }

  Future<void> _loadOpenedChapters() async {
    try {
      final prefs = await QalbeNativeBridge.getPrefs();
      final saved = prefs.getStringList(_prefsOpenedKey) ?? const <String>[];
      if (!mounted) return;
      setState(() {
        _openedChapterIds.addAll(saved);
      });
    } catch (_) {
      // Ignore storage read failures gracefully.
    }
  }

  Future<void> _saveOpenedChapters() async {
    try {
      final prefs = await QalbeNativeBridge.getPrefs();
      await prefs.setStringList(_prefsOpenedKey, _openedChapterIds.toList());
    } catch (_) {
      // Ignore storage write failures gracefully.
    }
  }

  void _selectSeries(String seriesId) {
    if (_selectedSeriesId == seriesId) return;
    QalbeNativeBridge.playSound('click');
    setState(() {
      _selectedSeriesId = seriesId;
    });
  }

  void _toggleChapter(String chapterId) {
    QalbeNativeBridge.playSound('toggle');
    final expanding = !_expandedChapterIds.contains(chapterId);
    setState(() {
      if (expanding) {
        _expandedChapterIds.add(chapterId);
        _openedChapterIds.add(chapterId);
      } else {
        _expandedChapterIds.remove(chapterId);
      }
    });
    if (expanding) {
      _saveOpenedChapters();
    }
  }

  void _toggleAllInSeries(QsDocumentarySeries series) {
    QalbeNativeBridge.playSound('click');
    final allExpanded =
        series.chapters.every((c) => _expandedChapterIds.contains(c.id));
    setState(() {
      if (allExpanded) {
        for (final c in series.chapters) {
          _expandedChapterIds.remove(c.id);
        }
      } else {
        for (final c in series.chapters) {
          _expandedChapterIds.add(c.id);
          _openedChapterIds.add(c.id);
        }
      }
    });
    if (!allExpanded) {
      _saveOpenedChapters();
    }
  }

  Future<void> _copyChapter(QsDocumentaryChapter chapter, bool isBn) async {
    QalbeNativeBridge.playSound('click');
    final buffer = StringBuffer();
    buffer.writeln(QalbeLocaleService.t(chapter.titleKey));
    buffer.writeln();
    buffer.writeln(isBn ? chapter.previewBn : chapter.previewEn);
    buffer.writeln();
    buffer.writeln(isBn ? chapter.bodyBn : chapter.bodyEn);
    if (chapter.verses.isNotEmpty) {
      buffer.writeln();
      for (final v in chapter.verses) {
        buffer.writeln(v.arabic);
        if (isBn) {
          buffer.writeln(
            '${QalbeLocaleService.t('qs_doc_translit_label')}: ${v.transliterationBn}',
          );
        }
        buffer.writeln(
          '${QalbeLocaleService.t('qs_doc_meaning_label')}: ${isBn ? v.meaningBn : v.meaningEn}',
        );
        buffer.writeln(
          isBn || v.referenceEn.isEmpty ? v.reference : v.referenceEn,
        );
        buffer.writeln();
      }
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          QalbeLocaleService.t('qs_doc_copied'),
          style: qalbeBnStyle(color: Colors.white, fontSize: 12.5),
        ),
        backgroundColor: QalbePalette.emerald,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;
    final series = _activeSeries;
    final totalMinutes =
        series.chapters.fold<int>(0, (sum, c) => sum + c.readMinutes);
    final openedCount =
        series.chapters.where((c) => _openedChapterIds.contains(c.id)).length;
    final progress =
        series.chapters.isEmpty ? 0.0 : openedCount / series.chapters.length;
    final allExpanded = series.chapters.isNotEmpty &&
        series.chapters.every((c) => _expandedChapterIds.contains(c.id));

    final bgColor = isDark ? QalbePalette.darkBg : QalbePalette.lightBg;
    final inkColor = isDark ? QalbePalette.darkInk : QalbePalette.lightInk;
    final mutedColor = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;
    final accentStart = Color(series.gradientStartHex);
    final accentEnd = Color(series.gradientEndHex);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: inkColor),
        title: Text(
          QalbeLocaleService.t('qs_doc_title'),
          style: qalbeBnStyle(
            color: inkColor,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          Text(
            QalbeLocaleService.t('qs_doc_subtitle'),
            style: qalbeBnStyle(
              color: mutedColor,
              fontSize: 12.8,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          // Series switcher cards
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kQsDocumentaries.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = kQsDocumentaries[index];
                final isSelected = item.id == series.id;
                final start = Color(item.gradientStartHex);
                final end = Color(item.gradientEndHex);
                final partsCount =
                    QalbeLocaleService.formatDigits(item.chapters.length);
                return InkWell(
                  onTap: () => _selectSeries(item.id),
                  borderRadius: BorderRadius.circular(18),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    width: 256,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [start, end],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected
                          ? null
                          : (isDark
                              ? QalbePalette.darkCard
                              : QalbePalette.lightCard),
                      border: Border.all(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.34)
                            : (isDark
                                ? QalbePalette.darkBorder
                                : QalbePalette.lightBorder),
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (item.coverAssetPath != null)
                          Opacity(
                            opacity: isSelected ? 0.36 : 0.14,
                            child: Image.asset(
                              item.coverAssetPath!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        if (item.coverAssetPath != null && isSelected)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  start.withValues(alpha: 0.72),
                                  end.withValues(alpha: 0.88),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? Colors.white
                                                .withValues(alpha: 0.22)
                                            : start.withValues(alpha: 0.13),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        QalbeLocaleService.t(item.tagKey),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: qalbeBnStyle(
                                          color:
                                              isSelected ? Colors.white : start,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$partsCount ${QalbeLocaleService.t('qs_doc_parts_label')}',
                                    style: qalbeBnStyle(
                                      color: isSelected
                                          ? Colors.white.withValues(alpha: 0.92)
                                          : mutedColor,
                                      fontSize: 10.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                QalbeLocaleService.t(item.titleKey),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: qalbeBnStyle(
                                  color: isSelected ? Colors.white : inkColor,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  height: 1.32,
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
            ),
          ),
          const SizedBox(height: 16),
          // Active documentary animated hero overview card
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 340),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: ClipRRect(
              key: ValueKey(series.id),
              borderRadius: BorderRadius.circular(22),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentStart, accentEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    if (series.coverAssetPath != null)
                      Positioned.fill(
                        child: _AnimatedDocumentaryCover(
                          assetPath: series.coverAssetPath!,
                          fallbackStart: accentStart,
                          fallbackEnd: accentEnd,
                          durationSeconds: 16,
                          driftSign: 1.0,
                        ),
                      ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: series.coverAssetPath != null
                                ? [
                                    Colors.black.withValues(alpha: 0.56),
                                    accentStart.withValues(alpha: 0.68),
                                    Colors.black.withValues(alpha: 0.78),
                                  ]
                                : [
                                    accentStart.withValues(alpha: 0.92),
                                    accentEnd.withValues(alpha: 0.95),
                                  ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.auto_stories_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${QalbeLocaleService.t('qs_doc_series_label')} • ${QalbeLocaleService.formatDigits(series.chapters.length)} ${QalbeLocaleService.t('qs_doc_parts_label')}',
                                style: qalbeBnStyle(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  fontSize: 11.8,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.schedule_rounded,
                                color: Colors.white70,
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${QalbeLocaleService.formatDigits(totalMinutes)} ${QalbeLocaleService.t('qs_doc_read_time')}',
                                style: qalbeBnStyle(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  fontSize: 11.2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            QalbeLocaleService.t(series.titleKey),
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            QalbeLocaleService.t(series.subtitleKey),
                            style: qalbeBnStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 12.6,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                QalbeLocaleService.t('qs_doc_progress_label'),
                                style: qalbeBnStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${QalbeLocaleService.formatDigits(openedCount)}/${QalbeLocaleService.formatDigits(series.chapters.length)}',
                                style: qalbeBnStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.28),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              onPressed: () => _toggleAllInSeries(series),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: Icon(
                                allExpanded
                                    ? Icons.unfold_less_rounded
                                    : Icons.unfold_more_rounded,
                                size: 17,
                              ),
                              label: Text(
                                QalbeLocaleService.t(
                                  allExpanded
                                      ? 'qs_doc_collapse_all'
                                      : 'qs_doc_expand_all',
                                ),
                                style: qalbeBnStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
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
          ),
          if (!isBn) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: qalbeCardDecoration(isDark),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.translate_rounded,
                    size: 18,
                    color: QalbePalette.royalBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      QalbeLocaleService.t('qs_doc_lang_note'),
                      style: qalbeBnStyle(
                        color: mutedColor,
                        fontSize: 11.8,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Collapsible chapters with gentle staggered reveal animation
          for (var idx = 0; idx < series.chapters.length; idx++) ...[
            TweenAnimationBuilder<double>(
              key: ValueKey('${series.id}_${series.chapters[idx].id}'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 280 + (idx * 55)),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 14 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: _buildChapterCard(
                chapter: series.chapters[idx],
                index: idx,
                isDark: isDark,
                isBn: isBn,
                accent: accentStart,
                accentEnd: accentEnd,
                inkColor: inkColor,
                mutedColor: mutedColor,
              ),
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 4),
          // Footer note for upcoming documentaries
          Container(
            padding: const EdgeInsets.all(14),
            decoration: qalbeCardDecoration(isDark),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.library_add_rounded,
                  color: QalbePalette.emerald,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    QalbeLocaleService.t('qs_doc_upcoming_note'),
                    style: qalbeBnStyle(
                      color: mutedColor,
                      fontSize: 12.2,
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

  Widget _buildChapterCard({
    required QsDocumentaryChapter chapter,
    required int index,
    required bool isDark,
    required bool isBn,
    required Color accent,
    required Color accentEnd,
    required Color inkColor,
    required Color mutedColor,
  }) {
    final isExpanded = _expandedChapterIds.contains(chapter.id);
    final isOpened = _openedChapterIds.contains(chapter.id);
    final hasCover = chapter.coverAssetPath != null;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: qalbeCardDecoration(
        isDark,
        accentBorder: isExpanded ? accent.withValues(alpha: 0.48) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasCover)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _AnimatedDocumentaryCover(
                    assetPath: chapter.coverAssetPath!,
                    fallbackStart: accent,
                    fallbackEnd: accentEnd,
                    durationSeconds: 13 + (index % 3) * 2,
                    driftSign: index.isEven ? 1.0 : -1.0,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.08),
                          Colors.black.withValues(alpha: 0.22),
                          Colors.black.withValues(alpha: 0.72),
                        ],
                        stops: const [0.0, 0.55, 1.0],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.52),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${QalbeLocaleService.t('qs_doc_parts_label')} ${QalbeLocaleService.formatDigits(chapter.number)}',
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 11.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '• ${QalbeLocaleService.formatDigits(chapter.readMinutes)} ${QalbeLocaleService.t('qs_doc_read_time')}',
                            style: qalbeBnStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 10.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: () => _copyChapter(chapter, isBn),
                        tooltip: QalbeLocaleService.t('qs_doc_copied'),
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 12,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text(
                            QalbeLocaleService.t(chapter.titleKey),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: qalbeBnStyle(
                              color: Colors.white,
                              fontSize: 15.2,
                              fontWeight: FontWeight.w800,
                              height: 1.32,
                            ),
                          ),
                        ),
                        if (isOpened) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: QalbePalette.emerald,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!hasCover) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          QalbeLocaleService.formatDigits(chapter.number),
                          style: qalbeBnStyle(
                            color: accent,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.t(chapter.titleKey),
                              style: qalbeBnStyle(
                                color: inkColor,
                                fontSize: 14.8,
                                fontWeight: FontWeight.w800,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13.5,
                                  color: mutedColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${QalbeLocaleService.formatDigits(chapter.readMinutes)} ${QalbeLocaleService.t('qs_doc_read_time')}',
                                  style: qalbeBnStyle(
                                    color: mutedColor,
                                    fontSize: 11.4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (isOpened) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 14,
                                    color: QalbePalette.emerald,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _copyChapter(chapter, isBn),
                        tooltip: QalbeLocaleService.t('qs_doc_copied'),
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                _buildStyledPreview(
                  isBn ? chapter.previewBn : chapter.previewEn,
                  isDark,
                  inkColor,
                  accent,
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 260),
                  sizeCurve: Curves.easeOutCubic,
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),
                      _buildStyledBody(
                        isBn ? chapter.bodyBn : chapter.bodyEn,
                        isDark,
                        inkColor,
                        accent,
                      ),
                      if (chapter.verses.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(
                              Icons.menu_book_rounded,
                              size: 16,
                              color: QalbePalette.emerald,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              QalbeLocaleService.t('qs_doc_verse_label'),
                              style: qalbeBnStyle(
                                color: QalbePalette.emerald,
                                fontSize: 12.6,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final verse in chapter.verses) ...[
                          _buildVerseCard(
                            verse,
                            isDark,
                            isBn,
                            inkColor,
                            mutedColor,
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _toggleChapter(chapter.id),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accent,
                      side: BorderSide(color: accent.withValues(alpha: 0.45)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                      ),
                    ),
                    label: Text(
                      QalbeLocaleService.t(
                        isExpanded ? 'qs_doc_read_less' : 'qs_doc_read_more',
                      ),
                      style: qalbeBnStyle(
                        color: accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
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

  static final RegExp _kInlineHighlightRe = RegExp(
    r'(«[^»]+»|\((?:সূরা|জামে|সহিহ|সহীহ|Surah|Jami’|Sahih|[০-৯0-9]+[:：][০-৯0-9–\-]+)[^)]*\)|Qalbe Salim)',
  );
  static final RegExp _kNumberedLineRe =
      RegExp(r'^([০-৯0-9]+\.)\s+(.+)$');

  Widget _buildStyledPreview(
    String text,
    bool isDark,
    Color inkColor,
    Color accent,
  ) {
    final blocks = text
        .split('\n\n')
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty)
        .toList();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.14 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: accent, width: 3.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < blocks.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                children: _buildRichSpans(
                  blocks[i],
                  isDark,
                  inkColor.withValues(alpha: 0.94),
                  accent,
                  fontSize: 13.8,
                  height: 1.72,
                  baseWeight: i == 0 ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStyledBody(
    String text,
    bool isDark,
    Color inkColor,
    Color accent,
  ) {
    final paragraphs = text
        .split('\n\n')
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty)
        .toList();
    final widgets = <Widget>[];
    for (var i = 0; i < paragraphs.length; i++) {
      if (i > 0) widgets.add(const SizedBox(height: 12));
      final para = paragraphs[i];
      final lines = para
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();

      if (lines.length >= 2 && _isSectionHeading(lines.first)) {
        widgets.add(_buildSectionHeading(lines.first, isDark, accent));
        widgets.add(const SizedBox(height: 6));
        final rest = lines.sublist(1);
        final allNumbered =
            rest.length >= 2 && rest.every((l) => _kNumberedLineRe.hasMatch(l));
        if (allNumbered) {
          for (var j = 0; j < rest.length; j++) {
            final m = _kNumberedLineRe.firstMatch(rest[j])!;
            if (j > 0) widgets.add(const SizedBox(height: 6));
            widgets.add(
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.group(1)!,
                      style: qalbeBnStyle(
                        color: accent,
                        fontSize: 13.8,
                        fontWeight: FontWeight.w800,
                        height: 1.65,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: _buildRichSpans(
                            m.group(2)!,
                            isDark,
                            inkColor.withValues(alpha: 0.92),
                            accent,
                            fontSize: 13.6,
                            height: 1.68,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        } else {
          widgets.add(
            Text.rich(
              TextSpan(
                children: _buildRichSpans(
                  rest.join('\n'),
                  isDark,
                  inkColor.withValues(alpha: 0.92),
                  accent,
                  fontSize: 13.8,
                  height: 1.78,
                ),
              ),
            ),
          );
        }
        continue;
      }

      final callout = _matchCalloutStyle(para, isDark);
      if (callout != null) {
        widgets.add(
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: callout.bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(color: callout.barColor, width: 3.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(callout.icon, size: 15, color: callout.labelColor),
                    const SizedBox(width: 6),
                    Text(
                      callout.label,
                      style: qalbeBnStyle(
                        color: callout.labelColor,
                        fontSize: 12.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text.rich(
                  TextSpan(
                    children: _buildRichSpans(
                      callout.content,
                      isDark,
                      inkColor.withValues(alpha: 0.93),
                      callout.barColor,
                      fontSize: 13.5,
                      height: 1.72,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      widgets.add(
        Text.rich(
          TextSpan(
            children: _buildRichSpans(
              para,
              isDark,
              inkColor.withValues(alpha: 0.92),
              accent,
              fontSize: 13.8,
              height: 1.78,
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  bool _isSectionHeading(String line) {
    if (line.isEmpty || line.length > 42) return false;
    const endMarks = ['।', '.', '?', '!', ':', '”', '"', '»'];
    for (final m in endMarks) {
      if (line.endsWith(m)) return false;
    }
    return true;
  }

  Widget _buildSectionHeading(String heading, bool isDark, Color accent) {
    final color = isDark
        ? Color.lerp(accent, Colors.white, 0.25) ?? accent
        : Color.lerp(accent, const Color(0xFF0F172A), 0.16) ?? accent;
    return Row(
      children: [
        Container(
          width: 4,
          height: 17,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            heading,
            style: qalbeBnStyle(
              color: color,
              fontSize: 14.4,
              fontWeight: FontWeight.w800,
              height: 1.32,
            ),
          ),
        ),
      ],
    );
  }

  _DocCallout? _matchCalloutStyle(String para, bool isDark) {
    final rules = <({
      String prefix,
      String label,
      IconData icon,
      Color barColor,
    })>[
      (
        prefix: 'পরের পর্বে:',
        label: 'পরের পর্বে',
        icon: Icons.arrow_circle_right_rounded,
        barColor: const Color(0xFF0284C7),
      ),
      (
        prefix: 'পরের অনুসন্ধান:',
        label: 'পরের অনুসন্ধান',
        icon: Icons.arrow_circle_right_rounded,
        barColor: const Color(0xFF0284C7),
      ),
      (
        prefix: 'Next episode:',
        label: 'Next episode',
        icon: Icons.arrow_circle_right_rounded,
        barColor: const Color(0xFF0284C7),
      ),
      (
        prefix: 'Up next:',
        label: 'Up next',
        icon: Icons.arrow_circle_right_rounded,
        barColor: const Color(0xFF0284C7),
      ),
      (
        prefix: 'শিক্ষা:',
        label: 'মূল শিক্ষা',
        icon: Icons.lightbulb_rounded,
        barColor: const Color(0xFFD97706),
      ),
      (
        prefix: 'আপনার জন্য প্রশ্ন:',
        label: 'আপনার জন্য প্রশ্ন',
        icon: Icons.psychology_alt_rounded,
        barColor: const Color(0xFF059669),
      ),
    ];
    for (final r in rules) {
      if (para.startsWith(r.prefix)) {
        final content = para.substring(r.prefix.length).trim();
        if (content.isEmpty) return null;
        return _DocCallout(
          label: r.label,
          content: content,
          icon: r.icon,
          barColor: r.barColor,
          labelColor: isDark
              ? (Color.lerp(r.barColor, Colors.white, 0.32) ?? r.barColor)
              : r.barColor,
          bgColor: r.barColor.withValues(alpha: isDark ? 0.16 : 0.08),
        );
      }
    }
    return null;
  }

  List<InlineSpan> _buildRichSpans(
    String text,
    bool isDark,
    Color baseColor,
    Color accent, {
    required double fontSize,
    required double height,
    FontWeight baseWeight = FontWeight.w400,
  }) {
    final baseStyle = qalbeBnStyle(
      color: baseColor,
      fontSize: fontSize,
      fontWeight: baseWeight,
      height: height,
    );
    final quoteColor =
        isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
    final refColor =
        isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1);
    final brandColor =
        isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final m in _kInlineHighlightRe.allMatches(text)) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, m.start), style: baseStyle));
      }
      final token = m.group(0)!;
      if (token.startsWith('«')) {
        spans.add(
          TextSpan(
            text: token,
            style: qalbeBnStyle(
              color: quoteColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: height,
            ),
          ),
        );
      } else if (token == 'Qalbe Salim') {
        spans.add(
          TextSpan(
            text: token,
            style: qalbeBnStyle(
              color: brandColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: height,
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: token,
            style: qalbeBnStyle(
              color: refColor,
              fontSize: fontSize - 0.6,
              fontWeight: FontWeight.w600,
              height: height,
            ),
          ),
        );
      }
      cursor = m.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: baseStyle));
    }
    return spans;
  }

  Widget _buildVerseCard(
    QsQuranVerse verse,
    bool isDark,
    bool isBn,
    Color inkColor,
    Color mutedColor,
  ) {
    final refText =
        isBn || verse.referenceEn.isEmpty ? verse.reference : verse.referenceEn;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? QalbePalette.emerald.withValues(alpha: 0.11)
            : QalbePalette.emerald.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: QalbePalette.emerald.withValues(alpha: isDark ? 0.35 : 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              verse.arabic,
              textAlign: TextAlign.right,
              style: qalbeArabicStyle(
                color: inkColor,
                fontSize: 20.5,
                fontWeight: FontWeight.w600,
                height: 1.9,
              ),
            ),
          ),
          if (isBn) ...[
            const SizedBox(height: 10),
            Text(
              '${QalbeLocaleService.t('qs_doc_translit_label')}: ${verse.transliterationBn}',
              style: qalbeBnStyle(
                color: mutedColor,
                fontSize: 12.6,
                height: 1.55,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            '${QalbeLocaleService.t('qs_doc_meaning_label')}: ${isBn ? verse.meaningBn : verse.meaningEn}',
            style: qalbeBnStyle(
              color: inkColor.withValues(alpha: 0.94),
              fontSize: 13.1,
              fontWeight: FontWeight.w600,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              refText,
              style: qalbeBnStyle(
                color: QalbePalette.emerald,
                fontSize: 11.6,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Peaceful Ken Burns cinematic pan/zoom + subtle ambient light sheen for covers.
class _AnimatedDocumentaryCover extends StatefulWidget {
  final String assetPath;
  final Color fallbackStart;
  final Color fallbackEnd;
  final int durationSeconds;
  final double driftSign;

  const _AnimatedDocumentaryCover({
    required this.assetPath,
    required this.fallbackStart,
    required this.fallbackEnd,
    this.durationSeconds = 14,
    this.driftSign = 1.0,
  });

  @override
  State<_AnimatedDocumentaryCover> createState() =>
      _AnimatedDocumentaryCoverState();
}

class _AnimatedDocumentaryCoverState extends State<_AnimatedDocumentaryCover>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.durationSeconds),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOutSine.transform(_controller.value);
          final scale = 1.03 + (0.07 * t);
          final dx = widget.driftSign * (-6.0 + 12.0 * t);
          final dy = -3.0 + 6.0 * t;
          final sheenAlign = -1.8 + (3.6 * t);
          return Stack(
            fit: StackFit.expand,
            children: [
              Transform.translate(
                offset: Offset(dx, dy),
                child: Transform.scale(
                  scale: scale,
                  child: child,
                ),
              ),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(sheenAlign - 0.6, -1.0),
                      end: Alignment(sheenAlign + 0.6, 1.0),
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.07),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: Image.asset(
          widget.assetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [widget.fallbackStart, widget.fallbackEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DocCallout {
  final String label;
  final String content;
  final IconData icon;
  final Color barColor;
  final Color labelColor;
  final Color bgColor;

  const _DocCallout({
    required this.label,
    required this.content,
    required this.icon,
    required this.barColor,
    required this.labelColor,
    required this.bgColor,
  });
}
