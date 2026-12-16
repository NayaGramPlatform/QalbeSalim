import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class QurbaniFitrahScreen extends StatefulWidget {
  const QurbaniFitrahScreen({super.key});

  @override
  State<QurbaniFitrahScreen> createState() => _QurbaniFitrahScreenState();
}

class _QurbaniFitrahScreenState extends State<QurbaniFitrahScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  final TextEditingController _animalPriceCtrl = TextEditingController(text: '140000');
  final TextEditingController _meatWeightCtrl = TextEditingController(text: '140');
  int _shares = 7;

  final TextEditingController _fitrahPerPersonCtrl = TextEditingController(text: '115');
  int _familyMembers = 5;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _animalPriceCtrl.dispose();
    _meatWeightCtrl.dispose();
    _fitrahPerPersonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.tr('কুরবানি ও ফিতরা', 'Qurbani & Fitrah Guide'),
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(gradient: QalbePalette.heroGradient),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: IslamicGeometricPainter(color: Color(0x16FFFFFF))),
                    ),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            QalbeLocaleService.tr('নিয়ম, পশু, মাসআলা ও হিসাব', 'Rules, Animals, Masail & Calculator'),
                            style: qalbeBnStyle(color: const Color(0xFFA5F3FC), fontSize: 11, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'لَنْ يَنَالَ اللَّهَ لُحُومُهَا وَلَا دِمَاؤُهَا وَلَٰكِن يَنَالُهُ التَّقْوَىٰ مِنكُمْ',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: qalbeArabicStyle(fontSize: 19.5, color: Colors.white, height: 1.55),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          QalbeLocaleService.tr(
                            '"আল্লাহর কাছে এগুলোর গোশত ও রক্ত পৌঁছে না; বরং পৌঁছে তোমাদের তাকওয়া" · সূরা হজ্জ ২২:৩৭',
                            '"Neither their meat nor blood reaches Allah, rather it is your piety that reaches Him" · Al-Hajj 22:37',
                          ),
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.6, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 11),
                        Row(
                          children: [
                            _badgeStat(QalbeLocaleService.tr('১০–১২', '10-12'), QalbeLocaleService.tr('জিলহজ্জ', 'Dhul Hijjah')),
                            const SizedBox(width: 8),
                            _badgeStat(QalbeLocaleService.tr('৭ ভাগ', '7 Shares'), QalbeLocaleService.tr('গরু ও উট', 'Cow / Camel')),
                            const SizedBox(width: 8),
                            _badgeStat(QalbeLocaleService.tr('ঈদের আগে', 'Before Eid'), QalbeLocaleService.tr('ফিতরা', 'Fitrah')),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? QalbePalette.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(
                gradient: QalbePalette.primaryBtnGradient,
                borderRadius: BorderRadius.circular(11),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              labelStyle: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800),
              tabs: [
                Tab(text: QalbeLocaleService.tr('কুরবানি', 'Qurbani')),
                Tab(text: QalbeLocaleService.tr('পশু', 'Animals')),
                Tab(text: QalbeLocaleService.tr('ফিতরা', 'Fitrah')),
                Tab(text: QalbeLocaleService.tr('হিসাব', 'Calculator')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildQurbaniTab(isDark),
                _buildAnimalTab(isDark),
                _buildFitrahTab(isDark),
                _buildCalculatorTab(isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgeStat(String v, String l) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(v, style: qalbeBnStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w900)),
            Text(l, style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 10.5, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _ruleCard(bool isDark, int num, String title, String body, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: qalbeCardDecoration(isDark, accentBorder: color.withValues(alpha: 0.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: color,
                child: Text(toBnDigits(num), style: qalbeBnStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 9),
              Expanded(child: Text(title, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: color))),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: qalbeBnStyle(fontSize: 13, height: 1.58)),
        ],
      ),
    );
  }

  Widget _buildQurbaniTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _ruleCard(
          isDark,
          1,
          QalbeLocaleService.tr('কার ওপর কুরবানি ওয়াজিব', 'Who Must Perform Qurbani'),
          QalbeLocaleService.tr(
            '১০ জিলহজ্জ ফজর থেকে ১২ জিলহজ্জ সূর্যাস্ত পর্যন্ত সময়ের মধ্যে যে প্রাপ্তবয়স্ক, সুস্থ মস্তিষ্ক ও মুকীম মুসলিমের মালিকানায় সাড়ে ৭ ভরি সোনা, সাড়ে ৫২ ভরি রুপা বা সমমূল্যের প্রয়োজন-অতিরিক্ত সম্পদ থাকে—তাঁর ওপর কুরবানি ওয়াজিব (যাকাতের মতো এক বছর পূর্তি শর্ত নয়)।',
            'Obligatory on every sane, adult, resident Muslim possessing Nisab-level surplus wealth (52.5 tola silver equivalent) during 10–12 Dhul Hijjah.',
          ),
          QalbePalette.emerald,
        ),
        _ruleCard(
          isDark,
          2,
          QalbeLocaleService.tr('চুল ও নখ না কাটার সুন্নাহ', 'Trimming Hair & Nails'),
          QalbeLocaleService.tr(
            'জিলহজ্জের চাঁদ ওঠা থেকে কুরবানি করা পর্যন্ত নিজের হাত-পায়ের নখ, চুল ও অবাঞ্ছিত লোম না কাটা মুস্তাহাব (সহীহ মুসলিম ১৯৭৭)।',
            'It is Sunnah for the one offering Qurbani to refrain from cutting hair and nails from the 1st of Dhul Hijjah until sacrifice.',
          ),
          QalbePalette.royalBlue,
        ),
        _ruleCard(
          isDark,
          3,
          QalbeLocaleService.tr('গোশত বণ্টন ও চামড়ার বিধান', 'Meat Distribution & Hide Ruling'),
          QalbeLocaleService.tr(
            'কুরবানির গোশত ৩ ভাগ করা মুস্তাহাব: ১/৩ নিজের পরিবার, ১/৩ আত্মীয়-প্রতিবেশী এবং ১/৩ দরিদ্রদের। কসাইকে গোশত বা চামড়া পারিশ্রমিক হিসেবে দেওয়া যাবে না; চামড়ার মূল্য কেবল দরিদ্র ও যাকাতযোগ্য খাতে দান করতে হবে।',
            'Divide meat into three shares: family, relatives/neighbors, and the needy. Never pay the butcher with meat or hide.',
          ),
          QalbePalette.cyan,
        ),
      ],
    );
  }

  Widget _buildAnimalTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _ruleCard(
          isDark,
          1,
          QalbeLocaleService.tr('পশুর বয়স ও শরীক সংখ্যা', 'Animal Age & Share Limits'),
          QalbeLocaleService.tr(
            '• ছাগল, ভেড়া: পূর্ণ ১ বছর (১ জন)।\n• দুম্বা: ৬ মাসের বেশি হলে ১ বছরের মতো হৃষ্টপুষ্ট হলে চলবে (১ জন)।\n• গরু, মহিষ: পূর্ণ ২ বছর (১ থেকে সর্বোচ্চ ৭ শরীক)।\n• উট: পূর্ণ ৫ বছর (১ থেকে সর্বোচ্চ ৭ শরীক)।',
            '• Goat/Sheep: 1 full year (1 share)\n• Cow/Buffalo: 2 full years (1–7 shares)\n• Camel: 5 full years (1–7 shares)',
          ),
          QalbePalette.emerald,
        ),
        _ruleCard(
          isDark,
          2,
          QalbeLocaleService.tr('যে ত্রুটিতে কুরবানি সহীহ হয় না', 'Disqualifying Defects'),
          QalbeLocaleService.tr(
            '• এক বা উভয় চোখ অন্ধ বা স্পষ্ট দৃষ্টিহীন।\n• এমন খোঁড়া যে জবেহের স্থান পর্যন্ত হেঁটে যেতে পারে না।\n• কান, লেজ বা শিংয়ের এক-তৃতীয়াংশের বেশি কাটা বা ভাঙা।\n• হাড়জিরজিরে অতি রুগ্ন পশু বা সমস্ত দাঁত পড়া পশু।',
            'Blindness, severe lameness preventing walking to the place of sacrifice, severe ear/tail/horn damage (>1/3), or extreme emaciation.',
          ),
          const Color(0xFFDC2626),
        ),
      ],
    );
  }

  Widget _buildFitrahTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _ruleCard(
          isDark,
          1,
          QalbeLocaleService.tr('সাদাকাতুল ফিতর কার ওপর ওয়াজিব', 'Who Must Pay Fitrah'),
          QalbeLocaleService.tr(
            'ঈদুল ফিতরের দিন সুবহে সাদিকের সময় নেসাব পরিমাণ সম্পদের মালিক প্রত্যেক স্বাধীন মুসলিম নিজের এবং নিজের অধীনস্থ নাবালেগ সন্তানদের পক্ষ থেকে ফিতরা আদায় করবেন। ঈদের নামাজের আগেই আদায় করা উত্তম।',
            'Obligatory on every Muslim possessing Nisab at dawn of Eid al-Fitr for themselves and dependents, paid prior to Eid prayer.',
          ),
          QalbePalette.royalBlue,
        ),
        _ruleCard(
          isDark,
          2,
          QalbeLocaleService.tr('ফিতরার পরিমাণ (খাদ্য ও অর্থ)', 'Fitrah Quantity'),
          QalbeLocaleService.tr(
            '• গম বা আটা: অর্ধ সা‘ (প্রায় ১.৬৫ কেজি) বা সমমূল্য।\n• যব, খেজুর, কিশমিশ বা পনির: এক সা‘ (প্রায় ৩.৩০ কেজি) বা সমমূল্য।\nসামর্থ্য অনুযায়ী খেজুর বা কিশমিশের হারে দেওয়া অধিক সওয়াবের।',
            'Wheat: ~1.65 kg (half Sa‘); Dates, Barley, Raisins or Cheese: ~3.3 kg (1 full Sa‘) or equivalent market value.',
          ),
          QalbePalette.emerald,
        ),
      ],
    );
  }

  Widget _buildCalculatorTab(bool isDark) {
    final price = double.tryParse(_animalPriceCtrl.text.trim()) ?? 0;
    final meatKg = double.tryParse(_meatWeightCtrl.text.trim()) ?? 0;
    final perShareCost = _shares > 0 ? price / _shares : 0;
    final perShareMeat = _shares > 0 ? meatKg / _shares : 0;
    final thirdShare = perShareMeat / 3.0;

    final fitrahRate = double.tryParse(_fitrahPerPersonCtrl.text.trim()) ?? 0;
    final totalFitrah = fitrahRate * _familyMembers;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.35)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                QalbeLocaleService.tr('কুরবানি শরীক ও গোশত বণ্টন হিসাব', 'Qurbani Share & Meat Splitter'),
                style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _animalPriceCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: QalbeLocaleService.tr('পশুর মোট মূল্য (৳)', 'Total Price'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _meatWeightCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: QalbeLocaleService.tr('মোট গোশত (কেজি)', 'Total Meat (kg)'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${QalbeLocaleService.tr('শরীক সংখ্যা', 'Number of Shares')}: ${toBnDigits(_shares)}',
                style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w800),
              ),
              Slider(
                min: 1,
                max: 7,
                divisions: 6,
                value: _shares.toDouble(),
                activeColor: QalbePalette.emerald,
                onChanged: (v) {
                  QalbeNativeBridge.vibrate('light');
                  setState(() => _shares = v.round());
                },
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${QalbeLocaleService.tr('প্রতি শরীকের খরচ', 'Cost per Share')}: ${toBnDigits(perShareCost.toStringAsFixed(0))} ৳',
                      style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${QalbeLocaleService.tr('প্রতি শরীকের গোশত', 'Meat per Share')}: ${toBnDigits(perShareMeat.toStringAsFixed(1))} kg · ${QalbeLocaleService.tr('প্রতি ১/৩ ভাগ (নিজ / আত্মীয় / গরিব)', 'Each 1/3 portion')}: ${toBnDigits(thirdShare.toStringAsFixed(1))} kg',
                      style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.royalBlue.withValues(alpha: 0.35)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                QalbeLocaleService.tr('সাদাকাতুল ফিতর হিসাব', 'Family Fitrah Calculator'),
                style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _fitrahPerPersonCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  isDense: true,
                  labelText: QalbeLocaleService.tr('জনপ্রতি ফিতরা হার (৳)', 'Fitrah Rate per Person'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${QalbeLocaleService.tr('পরিবারের সদস্য', 'Family Members')}: ${toBnDigits(_familyMembers)}',
                      style: qalbeBnStyle(fontSize: 12.8, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: _familyMembers > 1 ? () => setState(() => _familyMembers--) : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _familyMembers++),
                    icon: const Icon(Icons.add_circle_outline_rounded, color: QalbePalette.royalBlue),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${QalbeLocaleService.tr('মোট প্রদেয় ফিতরা', 'Total Fitrah Due')}: ${toBnDigits(totalFitrah.toStringAsFixed(0))} ৳',
                  style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
