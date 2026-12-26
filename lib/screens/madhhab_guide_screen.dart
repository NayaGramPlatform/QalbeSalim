import 'dart:async';
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../data/madhhab_library.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class MadhhabGuideScreen extends StatefulWidget {
  const MadhhabGuideScreen({super.key});

  @override
  State<MadhhabGuideScreen> createState() => _MadhhabGuideScreenState();
}

class _MadhhabGuideScreenState extends State<MadhhabGuideScreen> {
  int _selectedCategoryIdx = 0;
  bool _compareAllMode = false;

  Future<void> _selectMadhhab(IslamicMadhhab m) async {
    unawaited(QalbeNativeBridge.playSound('toggle'));
    await QalbeMadhhabService.select(m);
    if (!mounted) return;
    final prof = kMadhhabProfiles[m]!;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${prof.nameBn} নির্বাচিত হয়েছে · ${prof.asrRuleBn} আপডেট হয়েছে',
          style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        backgroundColor: Color(prof.accentHex),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedCat = kMadhhabCategories[_selectedCategoryIdx];
    final filteredTopics = _selectedCategoryIdx == 0
        ? kMadhhabRulingTopics
        : kMadhhabRulingTopics.where((t) => t.categoryBn == selectedCat).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.t('madhhab_title'),
          style: qalbeBnStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: () {
                unawaited(QalbeNativeBridge.playSound('toggle'));
                setState(() => _compareAllMode = !_compareAllMode);
              },
              icon: Icon(
                _compareAllMode ? Icons.view_agenda_rounded : Icons.compare_arrows_rounded,
                size: 18,
                color: QalbePalette.cyan,
              ),
              label: Text(
                _compareAllMode ? 'আমার মাজহাব' : '৪ মাজহাব তুলনা',
                style: qalbeBnStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: QalbePalette.cyan,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<IslamicMadhhab>(
        valueListenable: QalbeMadhhabService.notifier,
        builder: (context, activeMadhhab, _) {
          final activeProfile = kMadhhabProfiles[activeMadhhab]!;
          final accent = Color(activeProfile.accentHex);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            children: [
              // 1. Respectful Unity Header Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF0E2936), const Color(0xFF10243E)]
                        : [const Color(0xFFEAF7FF), const Color(0xFFECFDF5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: accent.withValues(alpha: isDark ? 0.45 : 0.28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: isDark ? 0.25 : 0.14),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(Icons.balance_rounded, color: accent, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'আহলুস সুন্নাহর চার ইমাম ও ফিকহ',
                                style: qalbeBnStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'সক্রিয় নির্বাচন: ${activeProfile.nameBn} · ${activeProfile.asrRuleBn}',
                                style: qalbeBnStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'চার ইমাম (রহ.)-ই পবিত্র কুরআন ও সহীহ সুন্নাহর আলোকে ইজতিহাদ করেছেন। এখানে শ্রদ্ধাবোধ ও ঐক্যের সাথে চারটি মাজহাবের নির্ভরযোগ্য মাসআলা সাজানো হয়েছে।',
                      style: qalbeBnStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. 4-Madhhab Interactive Selector Grid
              Text(
                'আপনার অনুসৃত মাজহাব নির্বাচন করুন',
                style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              GridView.count(
                padding: EdgeInsets.zero,
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.52,
                children: IslamicMadhhab.values.map((m) {
                  final p = kMadhhabProfiles[m]!;
                  final isSelected = m == activeMadhhab;
                  final c = Color(p.accentHex);
                  return InkWell(
                    onTap: () => _selectMadhhab(m),
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? c.withValues(alpha: isDark ? 0.24 : 0.11)
                            : (isDark ? QalbePalette.darkCard : Colors.white),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? c
                              : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          width: isSelected ? 1.9 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.nameBn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: qalbeBnStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    color: isSelected ? c : null,
                                  ),
                                ),
                              ),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 18,
                                color: isSelected
                                    ? c
                                    : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            p.nameAr,
                            style: qalbeArabicStyle(
                              fontSize: 13,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            p.imamBn,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: qalbeBnStyle(
                              fontSize: 11,
                              height: 1.25,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // 3. Selected Imam Biography Card
              Container(
                padding: const EdgeInsets.all(15),
                decoration: qalbeCardDecoration(isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_stories_rounded, color: accent, size: 19),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${activeProfile.nameBn} পরিচিতি',
                            style: qalbeBnStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ইমাম: ${activeProfile.imamBn}',
                      style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'সময়কাল: ${activeProfile.eraBn} · অঞ্চল: ${activeProfile.regionsBn}',
                      style: qalbeBnStyle(
                        fontSize: 12,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activeProfile.overviewBn,
                      style: qalbeBnStyle(fontSize: 13, height: 1.55),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. Category Filter Bar
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kMadhhabCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final selected = idx == _selectedCategoryIdx;
                    return InkWell(
                      onTap: () {
                        unawaited(QalbeNativeBridge.playSound('toggle'));
                        setState(() => _selectedCategoryIdx = idx);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? accent
                              : (isDark ? QalbePalette.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? accent
                                : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                          ),
                        ),
                        child: Text(
                          kMadhhabCategories[idx],
                          style: qalbeBnStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 5. Fiqh Topics List
              for (final topic in filteredTopics) ...[
                _buildTopicCard(isDark, topic, activeMadhhab, accent),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopicCard(
    bool isDark,
    MadhhabRulingTopic topic,
    IslamicMadhhab activeMadhhab,
    Color accent,
  ) {
    final activeProfile = kMadhhabProfiles[activeMadhhab]!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  topic.categoryBn,
                  style: qalbeBnStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _compareAllMode ? '৪ মাজহাবের তুলনা' : activeProfile.nameBn,
                style: qalbeBnStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            topic.titleBn,
            style: qalbeBnStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            topic.subtitleBn,
            style: qalbeBnStyle(
              fontSize: 12,
              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
            ),
          ),
          const SizedBox(height: 12),
          if (!_compareAllMode) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.14 : 0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.35)),
              ),
              child: Text(
                topic.rulingsBn[activeMadhhab] ?? '',
                style: qalbeBnStyle(fontSize: 13.5, height: 1.55, fontWeight: FontWeight.w600),
              ),
            ),
          ] else ...[
            for (final m in IslamicMadhhab.values) ...[
              Builder(
                builder: (_) {
                  final mp = kMadhhabProfiles[m]!;
                  final mc = Color(mp.accentHex);
                  final isMine = m == activeMadhhab;
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMine
                          ? mc.withValues(alpha: isDark ? 0.18 : 0.09)
                          : (isDark
                              ? const Color(0xFF0E1D28)
                              : const Color(0xFFF6FAFD)),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: isMine
                            ? mc.withValues(alpha: 0.55)
                            : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: mc, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              mp.nameBn,
                              style: qalbeBnStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: mc,
                              ),
                            ),
                            if (isMine) ...[
                              const SizedBox(width: 6),
                              Text(
                                '• নির্বাচিত',
                                style: qalbeBnStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: mc,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          topic.rulingsBn[m] ?? '',
                          style: qalbeBnStyle(fontSize: 13, height: 1.5),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.handshake_rounded, size: 16, color: QalbePalette.emerald),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  topic.sharedNoteBn,
                  style: qalbeBnStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E4E79),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
