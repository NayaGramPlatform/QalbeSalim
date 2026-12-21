import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class TasbihDhikrItem {
  final String id;
  final String titleBn;
  final String arabic;
  final String pronunciationBn;
  final String meaningBn;
  final int defaultTarget;
  final bool isCustom;

  const TasbihDhikrItem({
    required this.id,
    required this.titleBn,
    required this.arabic,
    required this.pronunciationBn,
    required this.meaningBn,
    this.defaultTarget = 33,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleBn': titleBn,
        'arabic': arabic,
        'pronunciationBn': pronunciationBn,
        'meaningBn': meaningBn,
        'defaultTarget': defaultTarget,
        'isCustom': isCustom,
      };

  static TasbihDhikrItem fromJson(Map<String, dynamic> j) => TasbihDhikrItem(
        id: (j['id'] ?? '').toString(),
        titleBn: (j['titleBn'] ?? '').toString(),
        arabic: (j['arabic'] ?? '').toString(),
        pronunciationBn: (j['pronunciationBn'] ?? '').toString(),
        meaningBn: (j['meaningBn'] ?? '').toString(),
        defaultTarget: (j['defaultTarget'] as num?)?.toInt() ?? 33,
        isCustom: j['isCustom'] == true,
      );
}

const List<TasbihDhikrItem> kBuiltInTasbihDhikrs = [
  TasbihDhikrItem(
    id: 'subhanallah',
    titleBn: 'সুবহানাল্লাহ',
    arabic: 'سُبْحَانَ اللَّهِ',
    pronunciationBn: 'সুবহানাল্লাহ',
    meaningBn: 'আল্লাহ সকল ত্রুটি ও অপূর্ণতা থেকে পবিত্র।',
    defaultTarget: 33,
  ),
  TasbihDhikrItem(
    id: 'alhamdulillah',
    titleBn: 'আলহামদুলিল্লাহ',
    arabic: 'الْحَمْدُ لِلَّهِ',
    pronunciationBn: 'আলহামদুলিল্লাহ',
    meaningBn: 'সমস্ত প্রশংসা ও কৃতজ্ঞতা একমাত্র আল্লাহর জন্য।',
    defaultTarget: 33,
  ),
  TasbihDhikrItem(
    id: 'allahuakbar',
    titleBn: 'আল্লাহু আকবার',
    arabic: 'اللَّهُ أَكْبَرُ',
    pronunciationBn: 'আল্লাহু আকবার',
    meaningBn: 'আল্লাহ সর্বশ্রেষ্ঠ ও মহান।',
    defaultTarget: 33,
  ),
  TasbihDhikrItem(
    id: 'astaghfirullah',
    titleBn: 'আস্তাগফিরুল্লাহ',
    arabic: 'أَسْتَغْفِرُ اللَّهَ',
    pronunciationBn: 'আস্তাগফিরুল্লাহ',
    meaningBn: 'আমি মহান আল্লাহর কাছে ক্ষমা প্রার্থনা করছি।',
    defaultTarget: 99,
  ),
  TasbihDhikrItem(
    id: 'lailaha',
    titleBn: 'লা ইলাহা ইল্লাল্লাহ',
    arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ',
    pronunciationBn: 'লা ইলাহা ইল্লাল্লাহ',
    meaningBn: 'আল্লাহ ব্যতীত কোনো সত্য উপাস্য নেই।',
    defaultTarget: 99,
  ),
  TasbihDhikrItem(
    id: 'durood',
    titleBn: 'দরুদ শরীফ',
    arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ',
    pronunciationBn: 'আল্লাহুম্মা সাল্লি আলা মুহাম্মাদিন ওয়া আলা আলি মুহাম্মাদ',
    meaningBn: 'হে আল্লাহ! মুহাম্মদ (সা.) ও তাঁর পরিবারবর্গের ওপর রহমত বর্ষণ করুন।',
    defaultTarget: 33,
  ),
];

class DigitalTasbihScreen extends StatefulWidget {
  const DigitalTasbihScreen({super.key});

  @override
  State<DigitalTasbihScreen> createState() => _DigitalTasbihScreenState();
}

class _DigitalTasbihScreenState extends State<DigitalTasbihScreen>
    with TickerProviderStateMixin {
  List<TasbihDhikrItem> _customDhikrs = [];
  String _selectedId = 'subhanallah';

  final Map<String, int> _currentCounts = {};
  final Map<String, int> _targets = {};
  final Map<String, int> _todayCounts = {};
  final Map<String, int> _lifetimeCounts = {};
  final List<String> _undoStack = [];
  Map<String, int> _dailyHistory = {}; // 'YYYY-MM-DD' -> total count

  bool _soundOn = QalbeNativeBridge.isSoundEnabled;
  bool _vibrationOn = QalbeNativeBridge.isVibrationEnabled;
  double _volume = QalbeNativeBridge.soundVolume;
  bool _justCompleted = false;

  late final AnimationController _rippleCtrl;
  late final AnimationController _bounceCtrl;
  late final AnimationController _celebrateCtrl;

  List<TasbihDhikrItem> get _allDhikrs => [...kBuiltInTasbihDhikrs, ..._customDhikrs];

  TasbihDhikrItem get _activeDhikr => _allDhikrs.firstWhere(
        (d) => d.id == _selectedId,
        orElse: () => kBuiltInTasbihDhikrs.first,
      );

  int get _currentCount => _currentCounts[_selectedId] ?? 0;
  int get _target => _targets[_selectedId] ?? _activeDhikr.defaultTarget;
  int get _todayDhikrCount => _todayCounts[_selectedId] ?? 0;
  int get _lifetimeDhikrCount => _lifetimeCounts[_selectedId] ?? 0;
  int get _todayGrandTotal => _dailyHistory[_todayKey] ?? 0;

  bool get _isSilent => !_soundOn && !_vibrationOn;

  String get _todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _celebrateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadState();
  }

  @override
  void dispose() {
    _rippleCtrl.dispose();
    _bounceCtrl.dispose();
    _celebrateCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final p = await QalbeNativeBridge.getPrefs();
    final customRaw = p.getString('qalbe_tasbih_custom_v3');
    final customList = <TasbihDhikrItem>[];
    if (customRaw != null && customRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(customRaw) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            customList.add(TasbihDhikrItem.fromJson(item));
          }
        }
      } catch (_) {}
    }

    final histRaw = p.getString('qalbe_tasbih_daily_history_v3');
    final histMap = <String, int>{};
    if (histRaw != null && histRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(histRaw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          if (v is num) histMap[k] = v.toInt();
        });
      } catch (_) {}
    }

    final all = [...kBuiltInTasbihDhikrs, ...customList];
    final cur = <String, int>{};
    final tgt = <String, int>{};
    final tdy = <String, int>{};
    final life = <String, int>{};

    for (final d in all) {
      cur[d.id] = p.getInt('qalbe_tasbih_cur_${d.id}') ?? 0;
      tgt[d.id] = p.getInt('qalbe_tasbih_tgt_${d.id}') ?? d.defaultTarget;
      tdy[d.id] = p.getInt('qalbe_tasbih_tdy_${_todayKey}_${d.id}') ?? 0;
      life[d.id] = p.getInt('qalbe_tasbih_life_${d.id}') ?? 0;
    }

    final savedSelected = p.getString('qalbe_tasbih_selected_v3') ?? 'subhanallah';

    if (!mounted) return;
    setState(() {
      _customDhikrs = customList;
      _dailyHistory = histMap;
      _currentCounts
        ..clear()
        ..addAll(cur);
      _targets
        ..clear()
        ..addAll(tgt);
      _todayCounts
        ..clear()
        ..addAll(tdy);
      _lifetimeCounts
        ..clear()
        ..addAll(life);
      _selectedId = all.any((d) => d.id == savedSelected) ? savedSelected : 'subhanallah';
      _soundOn = QalbeNativeBridge.isSoundEnabled;
      _vibrationOn = QalbeNativeBridge.isVibrationEnabled;
      _volume = QalbeNativeBridge.soundVolume;
    });
  }

  Future<void> _persistDhikr(String id) async {
    final p = await QalbeNativeBridge.getPrefs();
    await p.setString('qalbe_tasbih_selected_v3', _selectedId);
    await p.setInt('qalbe_tasbih_cur_$id', _currentCounts[id] ?? 0);
    await p.setInt('qalbe_tasbih_tgt_$id', _targets[id] ?? _activeDhikr.defaultTarget);
    await p.setInt('qalbe_tasbih_tdy_${_todayKey}_$id', _todayCounts[id] ?? 0);
    await p.setInt('qalbe_tasbih_life_$id', _lifetimeCounts[id] ?? 0);
    await p.setString('qalbe_tasbih_daily_history_v3', jsonEncode(_dailyHistory));
    // Also mirror today's total into Muslim Day shared key
    await p.setInt('qalbe_tasbih_today_total_$_todayKey', _todayGrandTotal);
  }

  void _onTapTasbih() {
    final id = _selectedId;
    final nextCur = _currentCount + 1;
    final target = _target;
    final reachedTarget = nextCur > 0 && nextCur % target == 0;

    // Luminous visual vibe animation
    _rippleCtrl.forward(from: 0.0);
    _bounceCtrl.forward(from: 0.0).then((_) {
      if (mounted) _bounceCtrl.reverse();
    });
    if (reachedTarget) {
      _celebrateCtrl.forward(from: 0.0);
    }

    // Restrained, serene sound & optional vibration
    if (_soundOn) {
      unawaited(QalbeNativeBridge.playSound(reachedTarget ? 'complete' : 'tasbih_bead'));
    }
    if (_vibrationOn) {
      unawaited(QalbeNativeBridge.vibrateOnly(reachedTarget ? 'tasbih_complete' : 'tasbih_tick'));
    }

    setState(() {
      _currentCounts[id] = nextCur;
      _todayCounts[id] = (_todayCounts[id] ?? 0) + 1;
      _lifetimeCounts[id] = (_lifetimeCounts[id] ?? 0) + 1;
      _dailyHistory[_todayKey] = (_dailyHistory[_todayKey] ?? 0) + 1;
      _undoStack.add(id);
      if (_undoStack.length > 50) _undoStack.removeAt(0);
      _justCompleted = reachedTarget;
    });
    unawaited(_persistDhikr(id));
  }

  void _undoLast() {
    final id = _selectedId;
    if (_currentCount <= 0) return;
    if (_soundOn) unawaited(QalbeNativeBridge.playSound('toggle'));
    setState(() {
      _currentCounts[id] = math.max(0, (_currentCounts[id] ?? 0) - 1);
      _todayCounts[id] = math.max(0, (_todayCounts[id] ?? 0) - 1);
      _lifetimeCounts[id] = math.max(0, (_lifetimeCounts[id] ?? 0) - 1);
      _dailyHistory[_todayKey] = math.max(0, (_dailyHistory[_todayKey] ?? 0) - 1);
      _justCompleted = false;
    });
    unawaited(_persistDhikr(id));
  }

  void _resetCurrent() {
    if (_currentCount == 0) return;
    if (_soundOn) unawaited(QalbeNativeBridge.playSound('toggle'));
    setState(() {
      _currentCounts[_selectedId] = 0;
      _justCompleted = false;
    });
    unawaited(_persistDhikr(_selectedId));
  }

  Future<void> _setTarget(int newTarget) async {
    if (newTarget < 1) return;
    if (_soundOn) unawaited(QalbeNativeBridge.playSound('toggle'));
    setState(() {
      _targets[_selectedId] = newTarget;
      _justCompleted = false;
    });
    await _persistDhikr(_selectedId);
  }

  Future<void> _toggleSound() async {
    final next = !_soundOn;
    setState(() => _soundOn = next);
    await QalbeNativeBridge.setSoundEnabled(next);
  }

  Future<void> _toggleVibration() async {
    final next = !_vibrationOn;
    setState(() => _vibrationOn = next);
    await QalbeNativeBridge.setVibrationEnabled(next);
    if (next) unawaited(QalbeNativeBridge.vibrateOnly('tasbih_tick'));
  }

  Future<void> _toggleSilentMode() async {
    final goSilent = !_isSilent;
    setState(() {
      _soundOn = !goSilent;
      _vibrationOn = !goSilent;
    });
    await QalbeNativeBridge.setSoundEnabled(!goSilent);
    await QalbeNativeBridge.setVibrationEnabled(!goSilent);
  }

  void _showCustomTargetDialog() {
    final ctrl = TextEditingController(text: '$_target');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(QalbeLocaleService.tr('কাস্টম টার্গেট নির্ধারণ করুন', 'Set Custom Target'), style: qalbeBnStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: QalbeLocaleService.tr('যেমন: ৩৩, ৯৯, ১০০, ৫০০, ১০০০', 'e.g., 33, 99, 100, 500, 1000'),
            hintStyle: qalbeBnStyle(fontSize: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(QalbeLocaleService.t('cancel'), style: qalbeBnStyle()),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text.trim());
              if (val != null && val >= 1 && val <= 100000) {
                _setTarget(val);
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: QalbePalette.royalBlue,
              foregroundColor: Colors.white,
            ),
            child: Text(QalbeLocaleService.tr('সেভ করুন', 'Save'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showAddCustomDhikrDialog() {
    final titleCtrl = TextEditingController();
    final arCtrl = TextEditingController();
    final pronCtrl = TextEditingController();
    final meanCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(QalbeLocaleService.tr('কাস্টম জিকির যোগ করুন', 'Add Custom Dhikr'), style: qalbeBnStyle(fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: 'জিকিরের নাম (বাংলা) *',
                  labelStyle: qalbeBnStyle(fontSize: 12.5),
                  hintText: QalbeLocaleService.tr('যেমন: সুবহানাল্লাহি ওয়া বিহামদিহি', 'e.g., SubhanAllahi wa bihamdihi'),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: arCtrl,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  labelText: 'আরবি (ঐচ্ছিক)',
                  labelStyle: qalbeBnStyle(fontSize: 12.5),
                  hintText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: pronCtrl,
                decoration: InputDecoration(
                  labelText: 'বাংলা উচ্চারণ',
                  labelStyle: qalbeBnStyle(fontSize: 12.5),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: meanCtrl,
                decoration: InputDecoration(
                  labelText: 'বাংলা অর্থ',
                  labelStyle: qalbeBnStyle(fontSize: 12.5),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'টার্গেট সংখ্যা',
                  labelStyle: qalbeBnStyle(fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(QalbeLocaleService.t('cancel'), style: qalbeBnStyle()),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              if (title.isEmpty) return;
              final tgt = (int.tryParse(targetCtrl.text.trim()) ?? 33).clamp(1, 100000);
              final item = TasbihDhikrItem(
                id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                titleBn: title,
                arabic: arCtrl.text.trim().isEmpty ? title : arCtrl.text.trim(),
                pronunciationBn: pronCtrl.text.trim().isEmpty ? title : pronCtrl.text.trim(),
                meaningBn: meanCtrl.text.trim().isEmpty ? 'ব্যক্তিগত মাসনূন জিকির' : meanCtrl.text.trim(),
                defaultTarget: tgt,
                isCustom: true,
              );
              final updated = [..._customDhikrs, item];
              final p = await QalbeNativeBridge.getPrefs();
              await p.setString('qalbe_tasbih_custom_v3', jsonEncode(updated.map((e) => e.toJson()).toList()));
              if (!mounted) return;
              setState(() {
                _customDhikrs = updated;
                _selectedId = item.id;
                _targets[item.id] = tgt;
                _currentCounts[item.id] = 0;
              });
              unawaited(_persistDhikr(item.id));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: QalbePalette.emerald,
              foregroundColor: Colors.white,
            ),
            child: Text(QalbeLocaleService.tr('যোগ করুন', 'Add'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _showHistorySheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sortedDates = _dailyHistory.keys.toList()..sort((a, b) => b.compareTo(a));

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.history_rounded, color: QalbePalette.royalBlue),
                  const SizedBox(width: 8),
                  Text(QalbeLocaleService.t('tasbih_history'), style: qalbeBnStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 12),
              Text(QalbeLocaleService.tr('আজকের জিকির বিভাজন', 'Today’s Dhikr Breakdown'), style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w800, color: QalbePalette.emerald)),
              const SizedBox(height: 6),
              ..._allDhikrs.where((d) => (_todayCounts[d.id] ?? 0) > 0 || (_lifetimeCounts[d.id] ?? 0) > 0).map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(d.titleBn, style: qalbeBnStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                        Text(
                          'আজ ${QalbeLocaleService.formatDigits(_todayCounts[d.id] ?? 0)} · মোট ${QalbeLocaleService.formatDigits(_lifetimeCounts[d.id] ?? 0)}',
                          style: qalbeBnStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                          ),
                        ),
                      ],
                    ),
                  )),
              const Divider(height: 20),
              Text(QalbeLocaleService.tr('তারিখ অনুযায়ী মোট জিকির', 'Daily Totals by Date'), style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w800, color: QalbePalette.cyan)),
              const SizedBox(height: 6),
              if (sortedDates.isEmpty)
                Text(QalbeLocaleService.tr('এখনও কোনো ইতিহাস সংরক্ষিত হয়নি। জিকির শুরু করুন!', 'No history saved yet. Start counting dhikr!'), style: qalbeBnStyle(fontSize: 12.5))
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: sortedDates.take(14).length,
                    itemBuilder: (_, i) {
                      final dateKey = sortedDates[i];
                      final cnt = _dailyHistory[dateKey] ?? 0;
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_today_rounded, size: 16, color: QalbePalette.cyan),
                        title: Text(dateKey == _todayKey ? 'আজ ($dateKey)' : dateKey, style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        trailing: Text('${QalbeLocaleService.formatDigits(cnt)} বার', style: qalbeBnStyle(fontWeight: FontWeight.w900, color: QalbePalette.emerald)),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dhikr = _activeDhikr;
    final target = _target;
    final cur = _currentCount;
    final cyclePos = cur == 0 ? 0 : ((cur - 1) % target) + 1;
    final cyclesDone = cur ~/ target;
    final progress = (cyclePos / target).clamp(0.0, 1.0);

    // Bright, serene pearl-luminous canvas in light mode (explicitly NOT dark!)
    final bgColor = isDark ? QalbePalette.darkBg : const Color(0xFFF3F9FD);
    final cardColor = isDark ? QalbePalette.darkCard : Colors.white;
    final borderColor = isDark ? QalbePalette.darkBorder : const Color(0xFFD6E8F5);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              QalbeLocaleService.t('tasbih_title'),
              style: qalbeBnStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16.5,
                color: isDark ? Colors.white : QalbePalette.deepSapphire,
              ),
            ),
            Text(
              'আজকের মোট জিকির: ${QalbeLocaleService.formatDigits(_todayGrandTotal)} বার',
              style: qalbeBnStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: QalbePalette.emerald,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'দৈনিক ইতিহাস',
            onPressed: _showHistorySheet,
            icon: const Icon(Icons.history_rounded, color: QalbePalette.royalBlue),
          ),
          IconButton(
            tooltip: 'কাস্টম জিকির যোগ করুন',
            onPressed: _showAddCustomDhikrDialog,
            icon: const Icon(Icons.add_circle_outline_rounded, color: QalbePalette.emerald),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // 1. Horizontal Dhikr Selector Pills (Bright Islamic Cyan/Blue/Green Palette)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _allDhikrs.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                if (i == _allDhikrs.length) {
                  return GestureDetector(
                    onTap: _showAddCustomDhikrDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.11),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.45)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.add_rounded, size: 17, color: QalbePalette.emerald),
                          const SizedBox(width: 4),
                          Text(
                            'কাস্টম জিকির',
                            style: qalbeBnStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: QalbePalette.emerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final item = _allDhikrs[i];
                final active = item.id == _selectedId;
                return GestureDetector(
                  onTap: () {
                    if (_soundOn) unawaited(QalbeNativeBridge.playSound('toggle'));
                    setState(() {
                      _selectedId = item.id;
                      _justCompleted = false;
                    });
                    unawaited(_persistDhikr(item.id));
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: active
                          ? const LinearGradient(
                              colors: [Color(0xFF0284C7), Color(0xFF0891B2), Color(0xFF059669)],
                            )
                          : null,
                      color: active ? null : cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? Colors.transparent : borderColor,
                      ),
                    ),
                    child: Text(
                      item.titleBn,
                      style: qalbeBnStyle(
                        fontSize: 12.8,
                        fontWeight: FontWeight.w800,
                        color: active
                            ? Colors.white
                            : (isDark ? Colors.white : QalbePalette.deepSapphire),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // 2. Luminous Bright Arabic & Meaning Display Card
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _justCompleted ? QalbePalette.emerald : borderColor,
                  width: _justCompleted ? 1.8 : 1.1,
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF0284C7).withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: IslamicGeometricPainter(
                        color: isDark ? const Color(0x0C38BDF8) : const Color(0x0C0284C7),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: QalbePalette.cyan.withValues(alpha: isDark ? 0.22 : 0.11),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                dhikr.titleBn,
                                style: qalbeBnStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? QalbePalette.brightCyan : QalbePalette.cyan,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: QalbePalette.emerald.withValues(alpha: isDark ? 0.22 : 0.11),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'টার্গেট: ${QalbeLocaleService.formatDigits(target)} বার',
                                style: qalbeBnStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: QalbePalette.emerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          dhikr.arabic,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: qalbeArabicStyle(
                            fontSize: 30,
                            height: 1.7,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0A2E4D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dhikr.pronunciationBn,
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dhikr.meaningBn,
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(
                            fontSize: 12.2,
                            height: 1.45,
                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. Target Selector Row (33 / 99 / Custom)
          Row(
            children: [
              _targetPill('৩৩ বার', target == 33, () => _setTarget(33), isDark, cardColor, borderColor),
              const SizedBox(width: 8),
              _targetPill('৯৯ বার', target == 99, () => _setTarget(99), isDark, cardColor, borderColor),
              const SizedBox(width: 8),
              _targetPill(
                (target != 33 && target != 99) ? 'কাস্টম (${QalbeLocaleService.formatDigits(target)})' : QalbeLocaleService.t('tasbih_custom'),
                target != 33 && target != 99,
                _showCustomTargetDialog,
                isDark,
                cardColor,
                borderColor,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4. Giant Luminous Circular Tasbih Button with Multi-Ring Vibe Pulse Animation
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: borderColor),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: const Color(0xFF0891B2).withValues(alpha: 0.08),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
            ),
            child: Column(
              children: [
                if (_justCompleted)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: QalbePalette.emerald.withValues(alpha: isDark ? 0.25 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      'মাশাআল্লাহ! ${QalbeLocaleService.formatDigits(target)} বারের চক্র পূর্ণ হয়েছে (মোট চক্র: ${QalbeLocaleService.formatDigits(cyclesDone)})',
                      style: qalbeBnStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isDark ? const Color(0xFF6EE7B7) : QalbePalette.deepEmerald,
                      ),
                    ),
                  ),

                // Interactive Luminous Circular Tap Zone
                GestureDetector(
                  onTap: _onTapTasbih,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 264,
                    height: 264,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_rippleCtrl, _bounceCtrl, _celebrateCtrl]),
                      builder: (_, __) {
                        final scale = 1.0 - (_bounceCtrl.value * 0.045);
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Expanding Luminous Ripple Vibe Rings on every tap
                            if (_rippleCtrl.value > 0 && _rippleCtrl.value < 1)
                              CustomPaint(
                                size: const Size(264, 264),
                                painter: _VibeRipplePainter(
                                  progress: _rippleCtrl.value,
                                  celebrate: _justCompleted,
                                ),
                              ),
                            // Outer Luminous Bead Progress Ring
                            CustomPaint(
                              size: const Size(236, 236),
                              painter: _LuminousTasbihRingPainter(
                                progress: progress,
                                beadCount: target <= 33 ? target : 33,
                                isDark: isDark,
                              ),
                            ),
                            // Central Tactile Pearl-Cyan Circular Button
                            Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 176,
                                height: 176,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: isDark
                                      ? const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [Color(0xFF0E3A5C), Color(0xFF0A4D59), Color(0xFF064E3B)],
                                        )
                                      : const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [Color(0xFFFFFFFF), Color(0xFFE8F7FD), Color(0xFFDDF7EE)],
                                        ),
                                  border: Border.all(
                                    color: _justCompleted
                                        ? QalbePalette.emerald
                                        : const Color(0xFF0EA5E9).withValues(alpha: 0.45),
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (_justCompleted ? QalbePalette.emerald : QalbePalette.cyan)
                                          .withValues(alpha: isDark ? 0.30 : 0.22),
                                      blurRadius: 24,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      QalbeLocaleService.formatDigits(cur),
                                      style: qalbeBnStyle(
                                        fontSize: 48,
                                        height: 1.05,
                                        fontWeight: FontWeight.w900,
                                        color: isDark ? Colors.white : QalbePalette.deepSapphire,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.28 : 0.10),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${QalbeLocaleService.formatDigits(cyclePos)} / ${QalbeLocaleService.formatDigits(target)}',
                                        style: qalbeBnStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w900,
                                          color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'ট্যাপ করে গুনুন',
                                      style: qalbeBnStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark ? const Color(0xFF94B2C9) : QalbePalette.cyan,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Stats Strip (Cycles / Today / Lifetime)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0E2336) : const Color(0xFFF3F9FD),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _statBox('চক্র পূর্ণ', QalbeLocaleService.formatDigits(cyclesDone), QalbePalette.emerald),
                      _statBox('আজ (এই জিকির)', QalbeLocaleService.formatDigits(_todayDhikrCount), QalbePalette.royalBlue),
                      _statBox('সর্বমোট', QalbeLocaleService.formatDigits(_lifetimeDhikrCount), QalbePalette.cyan),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Undo / Reset / Save Progress Controls
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: cur > 0 ? _undoLast : null,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                        ),
                        icon: const Icon(Icons.undo_rounded, size: 18),
                        label: Text('Undo (-১)', style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: cur > 0 ? _resetCurrent : null,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          foregroundColor: const Color(0xFFE11D48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(QalbeLocaleService.t('tasbih_reset'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await _persistDhikr(_selectedId);
                          if (_soundOn) unawaited(QalbeNativeBridge.playSound('click'));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('তাসবিহ অগ্রগতি নিরাপদে সংরক্ষিত হয়েছে', style: qalbeBnStyle()),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: QalbePalette.emerald,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                        ),
                        icon: const Icon(Icons.save_rounded, size: 18),
                        label: Text(QalbeLocaleService.t('tasbih_save'), style: qalbeBnStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 5. Sound, Vibration, Silent Mode & Volume Control Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune_rounded, size: 20, color: QalbePalette.royalBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'সাউন্ড, ভাইব্রেশন ও ভলিউম কন্ট্রোল',
                        style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900),
                      ),
                    ),
                    GestureDetector(
                      onTap: _toggleSilentMode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _isSilent
                              ? const Color(0xFFE11D48).withValues(alpha: 0.14)
                              : QalbePalette.emerald.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _isSilent ? 'সাইলেন্ট চালু' : 'সাইলেন্ট মোড',
                          style: qalbeBnStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: _isSilent ? const Color(0xFFE11D48) : QalbePalette.emerald,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _toggleBox(
                        icon: _soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                        label: _soundOn ? 'সফট সাউন্ড: চালু' : 'সাউন্ড: বন্ধ',
                        active: _soundOn,
                        color: QalbePalette.royalBlue,
                        onTap: _toggleSound,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _toggleBox(
                        icon: _vibrationOn ? Icons.vibration_rounded : Icons.do_not_disturb_on_outlined,
                        label: _vibrationOn ? 'ভাইব্রেশন: চালু' : 'ভাইব্রেশন: বন্ধ',
                        active: _vibrationOn,
                        color: QalbePalette.emerald,
                        onTap: _toggleVibration,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.volume_down_rounded,
                      size: 19,
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                    Expanded(
                      child: Slider(
                        value: _volume,
                        min: 0.0,
                        max: 1.0,
                        divisions: 10,
                        activeColor: QalbePalette.cyan,
                        onChanged: _soundOn
                            ? (v) {
                                setState(() => _volume = v);
                                QalbeNativeBridge.setSoundVolume(v);
                              }
                            : null,
                        onChangeEnd: _soundOn
                            ? (_) => QalbeNativeBridge.playSound('tasbih_bead')
                            : null,
                      ),
                    ),
                    Text(
                      '${QalbeLocaleService.formatDigits((_volume * 100).round())}%',
                      style: qalbeBnStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: QalbePalette.cyan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _targetPill(
    String label,
    bool active,
    VoidCallback onTap,
    bool isDark,
    Color cardColor,
    Color borderColor,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? QalbePalette.royalBlue
                : cardColor,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: active ? QalbePalette.royalBlue : borderColor),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: qalbeBnStyle(
              fontSize: 12.2,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.deepSapphire),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBox(String label, String val, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: qalbeBnStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _toggleBox({
    required IconData icon,
    required String label,
    required bool active,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? color.withValues(alpha: isDark ? 0.24 : 0.11)
              : (isDark ? const Color(0xFF102437) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: active ? color.withValues(alpha: 0.45) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: active ? color : QalbePalette.lightMuted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: qalbeBnStyle(
                  fontSize: 11.8,
                  fontWeight: FontWeight.w800,
                  color: active ? color : QalbePalette.lightMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VibeRipplePainter extends CustomPainter {
  final double progress;
  final bool celebrate;

  const _VibeRipplePainter({required this.progress, required this.celebrate});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseColor = celebrate ? QalbePalette.emerald : QalbePalette.cyan;

    // Ring 1 (outer wave)
    final r1 = 86 + (progress * 44);
    final alpha1 = (1.0 - progress).clamp(0.0, 1.0) * 0.45;
    final p1 = Paint()
      ..color = baseColor.withValues(alpha: alpha1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2 * (1.0 - progress * 0.5);
    canvas.drawCircle(center, r1, p1);

    // Ring 2 (soft inner halo)
    final p2Prog = (progress * 1.15 - 0.12).clamp(0.0, 1.0);
    if (p2Prog > 0 && p2Prog < 1) {
      final r2 = 84 + (p2Prog * 34);
      final alpha2 = (1.0 - p2Prog) * 0.30;
      final p2 = Paint()
        ..color = QalbePalette.royalBlue.withValues(alpha: alpha2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(center, r2, p2);
    }
  }

  @override
  bool shouldRepaint(covariant _VibeRipplePainter old) =>
      old.progress != progress || old.celebrate != celebrate;
}

class _LuminousTasbihRingPainter extends CustomPainter {
  final double progress;
  final int beadCount;
  final bool isDark;

  const _LuminousTasbihRingPainter({
    required this.progress,
    required this.beadCount,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;

    // Subtle track ring
    final trackPaint = Paint()
      ..color = isDark ? const Color(0xFF1A3650) : const Color(0xFFDAECF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5;
    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final arcPaint = Paint()
        ..shader = const SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [Color(0xFF0284C7), Color(0xFF0891B2), Color(0xFF059669), Color(0xFF0284C7)],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7.5;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }

    // Subtle bead markers along the ring
    final count = beadCount.clamp(12, 33);
    final filledCount = (progress * count).round();
    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / count);
      final pt = Offset(
        center.dx + (radius + 1) * math.cos(angle),
        center.dy + (radius + 1) * math.sin(angle),
      );
      final filled = i < filledCount;
      final dotPaint = Paint()
        ..color = filled
            ? QalbePalette.emerald
            : (isDark ? const Color(0xFF2B4E6E) : const Color(0xFFBED8EC));
      canvas.drawCircle(pt, filled ? 3.2 : 2.1, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LuminousTasbihRingPainter old) =>
      old.progress != progress || old.beadCount != beadCount || old.isDark != isDark;
}
