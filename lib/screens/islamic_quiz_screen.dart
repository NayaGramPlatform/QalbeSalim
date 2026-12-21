import 'dart:async';
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/islamic_quiz_data.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/qalbe_components.dart';

class IslamicQuizScreen extends StatefulWidget {
  const IslamicQuizScreen({super.key});

  @override
  State<IslamicQuizScreen> createState() => _IslamicQuizScreenState();
}

class _IslamicQuizScreenState extends State<IslamicQuizScreen> {
  int _totalXp = 0;
  int _bestStreak = 0;
  int _totalCorrectAllTime = 0;
  final Map<String, int> _bestScores = {};

  IslamicQuizCategory? _activeCategory;
  List<IslamicQuizQuestion> _questions = const [];
  int _idx = 0;
  int _score = 0;
  int _sessionXp = 0;
  int _currentStreak = 0;
  int _sessionMaxStreak = 0;
  int? _selectedOption;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final p = await SharedPreferences.getInstance();
      final scores = <String, int>{};
      for (final c in kIslamicQuizCategories) {
        scores[c.id] = p.getInt('qalbe_quiz_best_${c.id}') ?? 0;
      }
      if (!mounted) return;
      setState(() {
        _totalXp = p.getInt('qalbe_quiz_total_xp') ?? 0;
        _bestStreak = p.getInt('qalbe_quiz_best_streak') ?? 0;
        _totalCorrectAllTime = p.getInt('qalbe_quiz_total_correct') ?? 0;
        _bestScores
          ..clear()
          ..addAll(scores);
      });
    } catch (_) {}
  }

  Future<void> _saveSessionResult(IslamicQuizCategory cat) async {
    try {
      final p = await SharedPreferences.getInstance();
      final prevBest = _bestScores[cat.id] ?? 0;
      final newBest = _score > prevBest ? _score : prevBest;
      final newXp = _totalXp + _sessionXp;
      final newStreak = _sessionMaxStreak > _bestStreak ? _sessionMaxStreak : _bestStreak;
      final newCorrect = _totalCorrectAllTime + _score;

      await p.setInt('qalbe_quiz_best_${cat.id}', newBest);
      await p.setInt('qalbe_quiz_total_xp', newXp);
      await p.setInt('qalbe_quiz_best_streak', newStreak);
      await p.setInt('qalbe_quiz_total_correct', newCorrect);

      if (!mounted) return;
      setState(() {
        _bestScores[cat.id] = newBest;
        _totalXp = newXp;
        _bestStreak = newStreak;
        _totalCorrectAllTime = newCorrect;
      });
    } catch (_) {}
  }

  int _starsForScore(int score, int total) {
    if (total <= 0 || score <= 0) return 0;
    final pct = score / total;
    if (pct >= 0.84) return 3;
    if (pct >= 0.56) return 2;
    if (pct >= 0.28) return 1;
    return 0;
  }

  int get _totalEarnedStars {
    int sum = 0;
    for (final c in kIslamicQuizCategories) {
      final qCount = quizQuestionsForCategory(c.id).length;
      sum += _starsForScore(_bestScores[c.id] ?? 0, qCount);
    }
    return sum;
  }

  int get _unlockedBadgesCount {
    int count = 0;
    for (final c in kIslamicQuizCategories) {
      final qCount = quizQuestionsForCategory(c.id).length;
      if (_starsForScore(_bestScores[c.id] ?? 0, qCount) >= 2) {
        count++;
      }
    }
    return count;
  }

  (String, Color) get _rankInfo {
    if (_totalXp >= 1200) return ('ক্বালবে সালীম চ্যাম্পিয়ন', const Color(0xFFD97706));
    if (_totalXp >= 750) return ('ফিকহ ও সীরাত বিচক্ষণ', const Color(0xFF7C3AED));
    if (_totalXp >= 400) return ('কুরআন-হাদিস প্রেমী', QalbePalette.emerald);
    if (_totalXp >= 150) return ('তালেবে ইলম (জ্ঞান অন্বেষী)', QalbePalette.royalBlue);
    return ('নবীন শিক্ষার্থী', QalbePalette.cyan);
  }

  void _startCategory(IslamicQuizCategory cat) {
    unawaited(QalbeNativeBridge.playSound('click'));
    final qs = quizQuestionsForCategory(cat.id);
    setState(() {
      _activeCategory = cat;
      _questions = qs;
      _idx = 0;
      _score = 0;
      _sessionXp = 0;
      _currentStreak = 0;
      _sessionMaxStreak = 0;
      _selectedOption = null;
      _finished = false;
    });
  }

  void _exitToHub() {
    unawaited(QalbeNativeBridge.playSound('toggle'));
    setState(() {
      _activeCategory = null;
      _finished = false;
      _selectedOption = null;
    });
  }

  void _answer(int optIdx) {
    if (_selectedOption != null || _activeCategory == null) return;
    final q = _questions[_idx];
    final correct = optIdx == q.correctIndex;
    setState(() {
      _selectedOption = optIdx;
      if (correct) {
        _score++;
        _currentStreak++;
        if (_currentStreak > _sessionMaxStreak) {
          _sessionMaxStreak = _currentStreak;
        }
        final bonus = _currentStreak >= 3 ? 5 : 0;
        _sessionXp += 10 + bonus;
      } else {
        _currentStreak = 0;
      }
    });
    if (correct) {
      unawaited(QalbeNativeBridge.playSound(_currentStreak >= 3 ? 'complete' : 'tasbih_bead'));
      unawaited(QalbeNativeBridge.vibrateOnly('tasbih'));
    } else {
      unawaited(QalbeNativeBridge.playSound('toggle'));
      unawaited(QalbeNativeBridge.vibrateOnly('tasbih_complete'));
    }
  }

  Future<void> _next() async {
    unawaited(QalbeNativeBridge.playSound('click'));
    if (_idx + 1 >= _questions.length) {
      final cat = _activeCategory!;
      setState(() => _finished = true);
      await _saveSessionResult(cat);
      unawaited(QalbeNativeBridge.playSound('complete'));
    } else {
      setState(() {
        _idx++;
        _selectedOption = null;
      });
    }
  }

  void _showCertificateSheet(bool isDark) {
    unawaited(QalbeNativeBridge.playSound('complete'));
    final rank = _rankInfo;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F2634), const Color(0xFF132238)]
                : [const Color(0xFFFFFBF0), const Color(0xFFEFF9FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: QalbePalette.softGold, width: 2.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: QalbePalette.softGold.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: QalbePalette.softGold, width: 1.6),
              ),
              child: const Icon(Icons.workspace_premium_rounded, color: QalbePalette.softGold, size: 36),
            ),
            const SizedBox(height: 12),
            Text(
              'ক্বালবে সালীম · ইসলামি জ্ঞান সনদ',
              style: qalbeBnStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: QalbePalette.softGold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              rank.$1,
              textAlign: TextAlign.center,
              style: qalbeBnStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: rank.$2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'পবিত্র কুরআন, সহীহ হাদিস, ফিকহ ও সীরাত অন্বেষণে নিয়মিত অংশগ্রহণের স্বীকৃতিস্বরূপ এই ডিজিটাল সম্মাননা প্রদান করা হলো।',
              textAlign: TextAlign.center,
              style: qalbeBnStyle(
                fontSize: 13,
                height: 1.5,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _certStat(isDark, 'মোট পয়েন্ট', '${QalbeLocaleService.formatDigits(_totalXp)} XP', QalbePalette.emerald),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _certStat(isDark, 'অর্জিত তারকা', '${QalbeLocaleService.formatDigits(_totalEarnedStars)} / ১৫', QalbePalette.softGold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _certStat(isDark, 'সর্বোচ্চ স্ট্রিক', '${QalbeLocaleService.formatDigits(_bestStreak)}টি', QalbePalette.cyan),
                ),
              ],
            ),
            const SizedBox(height: 16),
            QalbePrimaryButton(
              label: QalbeLocaleService.tr('মাশাআল্লাহ · বন্ধ করুন', 'MashaAllah · Close'),
              icon: Icons.check_circle_rounded,
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Widget _certStat(bool isDark, String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            val,
            style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: qalbeBnStyle(
              fontSize: 11,
              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inQuiz = _activeCategory != null;

    return PopScope(
      canPop: !inQuiz,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && inQuiz) {
          _exitToHub();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: inQuiz
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _exitToHub,
                )
              : null,
          title: Text(
            inQuiz ? _activeCategory!.titleBn : QalbeLocaleService.t('islamic_quiz'),
            style: qalbeBnStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          actions: [
            if (!inQuiz)
              IconButton(
                tooltip: QalbeLocaleService.tr('ডিজিটাল সম্মাননা সনদ', 'Digital Certificate'),
                icon: const Icon(Icons.workspace_premium_rounded, color: QalbePalette.softGold),
                onPressed: () => _showCertificateSheet(isDark),
              )
            else
              IconButton(
                tooltip: QalbeLocaleService.tr('পুনরায় শুরু', 'Restart'),
                icon: const Icon(Icons.replay_rounded),
                onPressed: () => _startCategory(_activeCategory!),
              ),
          ],
        ),
        body: !inQuiz
            ? _buildCategoryHub(isDark)
            : (_finished ? _buildResultView(isDark) : _buildQuestionView(isDark)),
      ),
    );
  }

  Widget _buildCategoryHub(bool isDark) {
    final rank = _rankInfo;
    final totalQuestions = kIslamicQuizQuestions.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
      children: [
        // 1. Hero Rank, Rewards & Certificate Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF0D2B38), const Color(0xFF142442)]
                  : [const Color(0xFF0B6E8C), const Color(0xFF1557B0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.25 : 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.emoji_events_rounded, color: Color(0xFFA5F3FC), size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'আপনার বর্তমান পদবি',
                          style: qalbeBnStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                        Text(
                          rank.$1,
                          style: qalbeBnStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => _showCertificateSheet(isDark),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA5F3FC).withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFA5F3FC).withValues(alpha: 0.55)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.card_membership_rounded, color: Color(0xFFA5F3FC), size: 16),
                          const SizedBox(width: 5),
                          Text(
                            'সনদ',
                            style: qalbeBnStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFA5F3FC),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _heroMetric('মোট XP', QalbeLocaleService.formatDigits(_totalXp), Icons.bolt_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _heroMetric('তারকা', '${QalbeLocaleService.formatDigits(_totalEarnedStars)}/১৫', Icons.star_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _heroMetric('ব্যাজ', '${QalbeLocaleService.formatDigits(_unlockedBadgesCount)}/৫', Icons.military_tech_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _heroMetric('প্রশ্নভাণ্ডার', '${QalbeLocaleService.formatDigits(totalQuestions)}+', Icons.quiz_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Rewards & Badges Shelf
        Text(
          'অর্জন ও পুরস্কারের ব্যাজসমূহ',
          style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 86,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kIslamicQuizCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final cat = kIslamicQuizCategories[i];
              final best = _bestScores[cat.id] ?? 0;
              final qCount = quizQuestionsForCategory(cat.id).length;
              final unlocked = _starsForScore(best, qCount) >= 2;
              final accent = Color(cat.accentHex);
              return Container(
                width: 136,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: unlocked
                      ? accent.withValues(alpha: isDark ? 0.22 : 0.10)
                      : (isDark ? QalbePalette.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: unlocked
                        ? accent.withValues(alpha: 0.55)
                        : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                          size: 18,
                          color: unlocked
                              ? accent
                              : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                        ),
                        const Spacer(),
                        Text(
                          unlocked ? 'অর্জিত' : '১৪+ স্কোর',
                          style: qalbeBnStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: unlocked
                                ? accent
                                : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      cat.badgeTitleBn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: qalbeBnStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // 3. 5 Quiz Categories (25 Verified Questions Each)
        Text(
          'ক্যাটাগরি বেছে নিন (প্রতিটিতে ২৫টি বিশুদ্ধ প্রশ্ন)',
          style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        for (final cat in kIslamicQuizCategories) ...[
          _buildCategoryCard(isDark, cat),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _heroMetric(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFA5F3FC), size: 17),
          const SizedBox(height: 3),
          Text(
            value,
            style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          Text(
            label,
            style: qalbeBnStyle(
              fontSize: 10.5,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(bool isDark, IslamicQuizCategory cat) {
    final qs = quizQuestionsForCategory(cat.id);
    final total = qs.length;
    final best = _bestScores[cat.id] ?? 0;
    final stars = _starsForScore(best, total);
    final accent = Color(cat.accentHex);
    final progress = total > 0 ? (best / total).clamp(0.0, 1.0) : 0.0;

    return InkWell(
      onTap: () => _startCategory(cat),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(cat.icon, color: accent, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.titleBn,
                        style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cat.subtitleBn,
                        style: qalbeBnStyle(
                          fontSize: 12,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'খেলুন',
                    style: qalbeBnStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (int s = 1; s <= 3; s++)
                  Icon(
                    s <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 19,
                    color: s <= stars
                        ? QalbePalette.softGold
                        : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                  ),
                const SizedBox(width: 8),
                Text(
                  'সর্বোচ্চ স্কোর: ${QalbeLocaleService.formatDigits(best)} / ${QalbeLocaleService.formatDigits(total)}',
                  style: qalbeBnStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                  ),
                ),
                const Spacer(),
                Text(
                  '${QalbeLocaleService.formatDigits((progress * 100).round())}%',
                  style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w900, color: accent),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: isDark ? const Color(0xFF1A3342) : const Color(0xFFE3EEF6),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionView(bool isDark) {
    final cat = _activeCategory!;
    final accent = Color(cat.accentHex);
    final total = _questions.length;
    final q = _questions[_idx];
    final answered = _selectedOption != null;
    const bnLetters = ['ক', 'খ', 'গ', 'ঘ'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Live Stats Bar
        Row(
          children: [
            Text(
              'প্রশ্ন ${QalbeLocaleService.formatDigits(_idx + 1)} / ${QalbeLocaleService.formatDigits(total)}',
              style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
            ),
            const Spacer(),
            if (_currentStreak >= 2) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.24 : 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'স্ট্রিক ${QalbeLocaleService.formatDigits(_currentStreak)}x',
                  style: qalbeBnStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFFD97706),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '+${QalbeLocaleService.formatDigits(_sessionXp)} XP',
                style: qalbeBnStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: QalbePalette.emerald,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: (_idx + 1) / total,
            minHeight: 7,
            backgroundColor: isDark ? const Color(0xFF1A3342) : const Color(0xFFE0ECF4),
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
        const SizedBox(height: 16),

        // Question Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      q.categoryBn,
                      style: qalbeBnStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'সঠিক: ${QalbeLocaleService.formatDigits(_score)}',
                    style: qalbeBnStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: QalbePalette.emerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                q.questionBn,
                style: qalbeBnStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.48),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Options
        for (int i = 0; i < q.optionsBn.length; i++) ...[
          _optionTile(isDark, q, i, answered, bnLetters[i % bnLetters.length], accent),
          const SizedBox(height: 10),
        ],

        // Verified Explanation Card
        if (answered) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: isDark ? 0.18 : 0.09),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.42)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _selectedOption == q.correctIndex
                          ? Icons.verified_rounded
                          : Icons.info_outline_rounded,
                      size: 19,
                      color: QalbePalette.emerald,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        _selectedOption == q.correctIndex
                            ? 'সঠিক উত্তর! আলহামদুলিল্লাহ (+১০ XP)'
                            : 'সঠিক উত্তর ও প্রামাণ্য ব্যাখ্যা',
                        style: qalbeBnStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(q.explanationBn, style: qalbeBnStyle(fontSize: 13.5, height: 1.5)),
                const SizedBox(height: 6),
                Text(
                  'সূত্র: ${q.reference}',
                  style: qalbeBnStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: QalbePalette.cyan,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          QalbePrimaryButton(
            label: _idx + 1 >= total ? QalbeLocaleService.tr('ফলাফল ও পুরস্কার দেখুন', 'View Results & Award') : QalbeLocaleService.t('quiz_next_q'),
            icon: Icons.arrow_forward_rounded,
            onTap: _next,
          ),
        ],
      ],
    );
  }

  Widget _optionTile(
    bool isDark,
    IslamicQuizQuestion q,
    int i,
    bool answered,
    String letterBn,
    Color accent,
  ) {
    final isSelected = _selectedOption == i;
    final isCorrect = i == q.correctIndex;
    Color borderColor = isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder;
    Color fillColor = isDark ? QalbePalette.darkCard : Colors.white;
    Color badgeColor = accent.withValues(alpha: isDark ? 0.20 : 0.10);
    Color badgeTextColor = accent;
    IconData trailing = Icons.radio_button_unchecked_rounded;
    Color iconColor = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;

    if (answered) {
      if (isCorrect) {
        borderColor = QalbePalette.emerald;
        fillColor = QalbePalette.emerald.withValues(alpha: isDark ? 0.24 : 0.12);
        badgeColor = QalbePalette.emerald;
        badgeTextColor = Colors.white;
        trailing = Icons.check_circle_rounded;
        iconColor = QalbePalette.emerald;
      } else if (isSelected) {
        borderColor = const Color(0xFFE11D48);
        fillColor = const Color(0xFFE11D48).withValues(alpha: isDark ? 0.22 : 0.10);
        badgeColor = const Color(0xFFE11D48);
        badgeTextColor = Colors.white;
        trailing = Icons.cancel_rounded;
        iconColor = const Color(0xFFE11D48);
      }
    }

    return InkWell(
      onTap: answered ? null : () => _answer(i),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: answered && (isCorrect || isSelected) ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                letterBn,
                style: qalbeBnStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: badgeTextColor,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                q.optionsBn[i],
                style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.35),
              ),
            ),
            const SizedBox(width: 8),
            Icon(trailing, color: iconColor, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView(bool isDark) {
    final cat = _activeCategory!;
    final total = _questions.length;
    final stars = _starsForScore(_score, total);
    final accent = Color(cat.accentHex);
    final unlockedBadge = stars >= 2;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: QalbePalette.softGold.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: QalbePalette.softGold, width: 1.8),
                ),
                child: const Icon(Icons.emoji_events_rounded, size: 42, color: QalbePalette.softGold),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int s = 1; s <= 3; s++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        s <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                        size: 34,
                        color: s <= stars ? QalbePalette.softGold : QalbePalette.lightMuted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                stars == 3
                    ? 'সুবহানাল্লাহ! অসাধারণ সাফল্য!'
                    : (stars == 2 ? 'মাশাআল্লাহ! চমৎকার জ্ঞান!' : 'আলহামদুলিল্লাহ! কুইজ সম্পন্ন'),
                textAlign: TextAlign.center,
                style: qalbeBnStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                '${cat.titleBn} · স্কোর: ${QalbeLocaleService.formatDigits(_score)} / ${QalbeLocaleService.formatDigits(total)}',
                style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w800, color: accent),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _certStat(isDark, 'অর্জিত XP', '+${QalbeLocaleService.formatDigits(_sessionXp)}', QalbePalette.emerald),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _certStat(isDark, 'সর্বোচ্চ স্ট্রিক', '${QalbeLocaleService.formatDigits(_sessionMaxStreak)}x', const Color(0xFFD97706)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _certStat(isDark, 'সঠিকতার হার', '${QalbeLocaleService.formatDigits(((_score / total) * 100).round())}%', QalbePalette.cyan),
                  ),
                ],
              ),
              if (unlockedBadge) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.military_tech_rounded, color: accent, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'পুরস্কার ব্যাজ অর্জিত!',
                              style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: accent),
                            ),
                            Text(
                              cat.badgeTitleBn,
                              style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              QalbePrimaryButton(
                label: QalbeLocaleService.tr('ডিজিটাল সম্মাননা সনদ দেখুন', 'View Digital Certificate'),
                icon: Icons.workspace_premium_rounded,
                onTap: () => _showCertificateSheet(isDark),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _startCategory(cat),
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: Text(QalbeLocaleService.t('quiz_play_again'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _exitToHub,
                      icon: const Icon(Icons.grid_view_rounded, size: 18),
                      label: Text(QalbeLocaleService.tr('সব ক্যাটাগরি', 'All Categories'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
