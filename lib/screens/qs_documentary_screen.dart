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
            height: 112,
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
                    duration: const Duration(milliseconds: 220),
                    width: 248,
                    padding: const EdgeInsets.all(14),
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
                            ? Colors.white.withValues(alpha: 0.28)
                            : (isDark
                                ? QalbePalette.darkBorder
                                : QalbePalette.lightBorder),
                        width: isSelected ? 1.4 : 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : start.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  QalbeLocaleService.t(item.tagKey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    color: isSelected ? Colors.white : start,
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
                                    ? Colors.white.withValues(alpha: 0.9)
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
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Active documentary overview & reading progress card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [accentStart, accentEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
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
                        color: Colors.white.withValues(alpha: 0.92),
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
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 11.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  QalbeLocaleService.t(series.titleKey),
                  style: qalbeBnStyle(
                    color: Colors.white,
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  QalbeLocaleService.t(series.subtitleKey),
                  style: qalbeBnStyle(
                    color: Colors.white.withValues(alpha: 0.9),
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
                        color: Colors.white.withValues(alpha: 0.9),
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
                    backgroundColor: Colors.white.withValues(alpha: 0.24),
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
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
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
          if (!isBn) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: qalbeCardDecoration(isDark),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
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
          // Collapsible chapters
          for (final chapter in series.chapters) ...[
            _buildChapterCard(
              chapter: chapter,
              isDark: isDark,
              isBn: isBn,
              accent: accentStart,
              inkColor: inkColor,
              mutedColor: mutedColor,
            ),
            const SizedBox(height: 12),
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
    required bool isDark,
    required bool isBn,
    required Color accent,
    required Color inkColor,
    required Color mutedColor,
  }) {
    final isExpanded = _expandedChapterIds.contains(chapter.id);
    final isOpened = _openedChapterIds.contains(chapter.id);

    return Container(
      decoration: qalbeCardDecoration(
        isDark,
        accentBorder: isExpanded ? accent.withValues(alpha: 0.45) : null,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          Text(
            isBn ? chapter.previewBn : chapter.previewEn,
            style: qalbeBnStyle(
              color: inkColor.withValues(alpha: 0.92),
              fontSize: 13.8,
              height: 1.72,
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 240),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  isBn ? chapter.bodyBn : chapter.bodyEn,
                  style: qalbeBnStyle(
                    color: inkColor.withValues(alpha: 0.92),
                    fontSize: 13.8,
                    height: 1.78,
                  ),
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
                    _buildVerseCard(verse, isDark, isBn, inkColor, mutedColor),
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
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 20,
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
    );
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
