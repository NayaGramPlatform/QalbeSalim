import 'package:flutter/material.dart';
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
  int _idx = 0;
  int _score = 0;
  int _bestScore = 0;
  int? _selectedOption;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final p = await QalbeNativeBridge.getPrefs();
    if (!mounted) return;
    setState(() => _bestScore = p.getInt('qalbe_quiz_best') ?? 0);
  }

  Future<void> _answer(int optIdx) async {
    if (_selectedOption != null) return;
    final q = kIslamicQuizQuestions[_idx];
    final correct = optIdx == q.correctIndex;
    QalbeNativeBridge.vibrate(correct ? 'victory' : 'tasbih_tick');
    setState(() {
      _selectedOption = optIdx;
      if (correct) _score++;
    });
    if (_score > _bestScore) {
      _bestScore = _score;
      final p = await QalbeNativeBridge.getPrefs();
      await p.setInt('qalbe_quiz_best', _bestScore);
    }
  }

  void _next() {
    QalbeNativeBridge.playSound('click');
    if (_idx + 1 >= kIslamicQuizQuestions.length) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _idx++;
        _selectedOption = null;
      });
    }
  }

  void _restart() {
    QalbeNativeBridge.playSound('toggle');
    setState(() {
      _idx = 0;
      _score = 0;
      _selectedOption = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = kIslamicQuizQuestions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('ইসলামিক জ্ঞান কুইজ', style: qalbeBnStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: QalbePalette.violet.withValues(alpha: isDark ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'সেরা: ${toBnDigits(_bestScore)}/${toBnDigits(total)}',
                  style: qalbeBnStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _finished
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: qalbeCardDecoration(isDark),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events_rounded, size: 64, color: QalbePalette.softGold),
                      const SizedBox(height: 12),
                      Text(
                        'মাশাআল্লাহ! কুইজ সম্পন্ন',
                        style: qalbeBnStyle(fontSize: 21, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'আপনার স্কোর: ${toBnDigits(_score)} / ${toBnDigits(total)}',
                        style: qalbeBnStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: QalbePalette.emerald,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'নিয়মিত কুরআন ও সহীহ হাদিস চর্চায় আল্লাহ আমাদের জ্ঞান বাড়িয়ে দিন।',
                        textAlign: TextAlign.center,
                        style: qalbeBnStyle(
                          fontSize: 13.5,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                      const SizedBox(height: 20),
                      QalbePrimaryButton(
                        label: 'আবার খেলুন',
                        icon: Icons.replay_rounded,
                        onTap: _restart,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : _buildQuestionView(isDark, total),
    );
  }

  Widget _buildQuestionView(bool isDark, int total) {
    final q = kIslamicQuizQuestions[_idx];
    final answered = _selectedOption != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Progress Bar
        Row(
          children: [
            Text(
              'প্রশ্ন ${toBnDigits(_idx + 1)} / ${toBnDigits(total)}',
              style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              'স্কোর: ${toBnDigits(_score)}',
              style: qalbeBnStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: QalbePalette.emerald,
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
            valueColor: const AlwaysStoppedAnimation<Color>(QalbePalette.royalBlue),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: QalbePalette.cyan.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  q.categoryBn,
                  style: qalbeBnStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: QalbePalette.cyan,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                q.questionBn,
                style: qalbeBnStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Options
        for (int i = 0; i < q.optionsBn.length; i++) ...[
          _optionTile(isDark, q, i, answered),
          const SizedBox(height: 10),
        ],

        // Explanation & Reference Card
        if (answered) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: isDark ? 0.18 : 0.09),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedOption == q.correctIndex ? 'সঠিক উত্তর! আলহামদুলিল্লাহ' : 'সঠিক উত্তর ও ব্যাখ্যা',
                  style: qalbeBnStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                  ),
                ),
                const SizedBox(height: 6),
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
            label: _idx + 1 >= total ? 'ফলাফল দেখুন' : 'পরবর্তী প্রশ্ন',
            icon: Icons.arrow_forward_rounded,
            onTap: _next,
          ),
        ],
      ],
    );
  }

  Widget _optionTile(bool isDark, IslamicQuizQuestion q, int i, bool answered) {
    final isSelected = _selectedOption == i;
    final isCorrect = i == q.correctIndex;
    Color borderColor = isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder;
    Color? fillColor = isDark ? QalbePalette.darkCard : Colors.white;
    IconData trailing = Icons.radio_button_unchecked_rounded;
    Color iconColor = isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted;

    if (answered) {
      if (isCorrect) {
        borderColor = QalbePalette.emerald;
        fillColor = QalbePalette.emerald.withValues(alpha: isDark ? 0.24 : 0.12);
        trailing = Icons.check_circle_rounded;
        iconColor = QalbePalette.emerald;
      } else if (isSelected) {
        borderColor = const Color(0xFFE11D48);
        fillColor = const Color(0xFFE11D48).withValues(alpha: isDark ? 0.22 : 0.10);
        trailing = Icons.cancel_rounded;
        iconColor = const Color(0xFFE11D48);
      }
    }

    return InkWell(
      onTap: answered ? null : () => _answer(i),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: answered && (isCorrect || isSelected) ? 1.8 : 1.0),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                q.optionsBn[i],
                style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ),
            Icon(trailing, color: iconColor, size: 22),
          ],
        ),
      ),
    );
  }
}
