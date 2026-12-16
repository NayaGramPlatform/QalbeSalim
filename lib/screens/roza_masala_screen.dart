import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/ramadan_countdown_widget.dart';

class _RozaBreakItem {
  final String titleBn;
  final String titleEn;
  final String status; // 'safe' | 'qaza' | 'kaffarah'
  final String detailBn;
  final String detailEn;
  const _RozaBreakItem({
    required this.titleBn,
    required this.titleEn,
    required this.status,
    required this.detailBn,
    required this.detailEn,
  });
}

class RozaMasalaScreen extends StatefulWidget {
  const RozaMasalaScreen({super.key});

  @override
  State<RozaMasalaScreen> createState() => _RozaMasalaScreenState();
}

class _RozaMasalaScreenState extends State<RozaMasalaScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  String _search = '';
  String _statusFilter = 'all'; // 'all' | 'safe' | 'qaza' | 'kaffarah'

  static const List<_RozaBreakItem> _items = [
    _RozaBreakItem(
      titleBn: 'ভুলে খাওয়া বা পান করা',
      titleEn: 'Eating or Drinking Forgetfully',
      status: 'safe',
      detailBn: 'রোজার কথা ভুলে গিয়ে পেট ভরে খেলেও বা পান করলেও রোজা ভাঙে না (সহীহ বুখারী ১৯৩৩)। তবে স্মরণ হওয়ামাত্র মুখে থাকা খাবার ফেলে দিতে হবে।',
      detailEn: 'Forgetfully eating or drinking does not break the fast (Sahih Bukhari 1933). Stop immediately once remembered.',
    ),
    _RozaBreakItem(
      titleBn: 'অনিচ্ছায় বমি হওয়া',
      titleEn: 'Unintentional Vomiting',
      status: 'safe',
      detailBn: 'মুখ ভরে বা অল্প—অনিচ্ছাকৃত বমি হলে রোজা ভাঙবে না। তবে ইচ্ছাকৃতভাবে গলায় আঙুল দিয়ে মুখ ভরে বমি করলে কাজা ওয়াজিব।',
      detailEn: 'Involuntary vomiting does not nullify the fast; deliberately inducing a mouthful breaks the fast (Qaza required).',
    ),
    _RozaBreakItem(
      titleBn: 'চোখের ড্রপ বা সুরমা ব্যবহার',
      titleEn: 'Eye Drops or Kohl (Surma)',
      status: 'safe',
      detailBn: 'চোখে ড্রপ বা সুরমা ব্যবহার করলে রোজা ভাঙে না, যদিও গলায় সামান্য স্বাদ অনুভূত হয়।',
      detailEn: 'Eye drops or kohl do not invalidate the fast, even if a mild taste reaches the throat.',
    ),
    _RozaBreakItem(
      titleBn: 'ইনজেকশন বা টিকা নেওয়া (শিরা/মাংসে)',
      titleEn: 'Medical Injections or Vaccines',
      status: 'safe',
      detailBn: 'রোগের চিকিৎসার জন্য মাংসপেশি বা শিরায় সাধারণ ইনজেকশন ও ভ্যাকসিনে রোজা ভাঙে না। তবে খাদ্য-শক্তিবর্ধক গ্লুকোজ স্যালাইন জরুরি প্রয়োজন ছাড়া এড়িয়ে চলা উচিত।',
      detailEn: 'Non-nutritional intramuscular or intravenous medical injections/vaccines do not break the fast.',
    ),
    _RozaBreakItem(
      titleBn: 'মিসওয়াক বা ব্রাশ (টুথপেস্ট ছাড়া)',
      titleEn: 'Miswak or Dry Toothbrush',
      status: 'safe',
      detailBn: 'কাঁচা বা শুকনো মিসওয়াক করলে রোজা ভাঙে না, বরং সুন্নাত। টুথপেস্ট বা মাজন গলায় চলে যাওয়ার ঝুঁকি থাকায় রোজায় তা ব্যবহার মাকরূহ।',
      detailEn: 'Using Miswak is Sunnah and completely safe. Avoid toothpaste during fasting hours to prevent swallowing.',
    ),
    _RozaBreakItem(
      titleBn: 'রক্ত পরীক্ষা বা রক্ত দান',
      titleEn: 'Blood Test or Blood Donation',
      status: 'safe',
      detailBn: 'টেস্টের জন্য রক্ত দেওয়া বা জরুরি রক্ত দানে রোজা ভাঙে না; তবে এতে অতি দুর্বল হয়ে পড়লে সতর্ক থাকতে হবে।',
      detailEn: 'Drawing blood for lab tests or donation does not invalidate the fast, provided one does not become critically weak.',
    ),
    _RozaBreakItem(
      titleBn: 'সুগন্ধি, আতর বা ফুলের ঘ্রাণ',
      titleEn: 'Perfume, Attar or Fragrance',
      status: 'safe',
      detailBn: 'আতর, সুগন্ধি বা পারফিউম ব্যবহার করলে রোজা ভাঙে না। তবে ধূপ, আগরবাতি বা কয়েলের ধোঁয়া ইচ্ছাকৃত নাক-মুখ দিয়ে টানা যাবে না।',
      detailEn: 'Applying perfume/attar does not break fasting; intentionally inhaling smoke or incense does.',
    ),
    _RozaBreakItem(
      titleBn: 'গরমে গোসল বা মাথায় পানি দেওয়া',
      titleEn: 'Bathing or Cooling with Water',
      status: 'safe',
      detailBn: 'গরম ও পিপাসার তীব্রতা কমাতে গোসল করলে বা ভেজা কাপড় গায়ে দিলে রোজার কোনো ক্ষতি হয় না।',
      detailEn: 'Taking a shower or pouring cool water to relieve heat does not affect the fast.',
    ),
    _RozaBreakItem(
      titleBn: 'স্বপ্নদোষ হওয়া বা ফরয গোসলে বিলম্ব',
      titleEn: 'Wet Dream or Delaying Ghusl',
      status: 'safe',
      detailBn: 'দিনের বেলা ঘুমের মধ্যে স্বপ্নদোষ হলে রোজা ভাঙে না। ফরয গোসল অবস্থায় সাহরি খেলেও রোজা সহীহ হয়, তবে ফজরের আগেই পবিত্র হওয়া উত্তম।',
      detailEn: 'Nocturnal/daytime emission during sleep does not break the fast; perform Ghusl promptly.',
    ),
    _RozaBreakItem(
      titleBn: 'থুতু বা কফ গিলে ফেলা',
      titleEn: 'Swallowing Normal Saliva',
      status: 'safe',
      detailBn: 'মুখের স্বাভাবিক থুতু গিলে ফেললে রোজা ভাঙে না। তবে একসাথে অনেক থুতু জমিয়ে ইচ্ছাকৃত গিলে ফেলা মাকরূহ।',
      detailEn: 'Swallowing normal saliva does not break the fast.',
    ),
    _RozaBreakItem(
      titleBn: 'নাকের বা কানের ড্রপ গলায় পৌঁছানো',
      titleEn: 'Nasal Drops Reaching Throat',
      status: 'qaza',
      detailBn: 'নাকের ড্রপ বা স্প্রে সরাসরি গলা বা পাকস্থলীতে পৌঁছালে রোজা ভেঙে যায় এবং শুধু একটি কাজা আদায় করতে হবে। কানের পর্দা ছিদ্র না থাকলে ড্রপে ভাঙে না।',
      detailEn: 'Nasal drops/sprays that enter the throat break the fast (1 Qaza later).',
    ),
    _RozaBreakItem(
      titleBn: 'শ্বাসকষ্টের ইনহেলার ব্যবহার',
      titleEn: 'Asthma Inhaler',
      status: 'qaza',
      detailBn: 'অধিকাংশ ফিকহবিদের মতে ইনহেলারের ঔষধের সূক্ষ্ম কণা ফুসফুস-গলায় প্রবেশ করায় রোজা ভেঙে যায় (জরুরি অবস্থায় ব্যবহার করে পরে কাজা আদায় করবেন)।',
      detailEn: 'Most jurists hold inhaler particles invalidate the fast; use during breathing emergencies and make up 1 Qaza day.',
    ),
    _RozaBreakItem(
      titleBn: 'ওযু বা কুলির সময় অনিচ্ছায় পানি গলায় যাওয়া',
      titleEn: 'Accidental Water Swallowing While Wudu',
      status: 'qaza',
      detailBn: 'রোজা স্মরণ থাকা অবস্থায় কুলি বা নাকে পানি দিতে গিয়ে ভুলবশত ভেতরে পানি চলে গেলে রোজা ভেঙে যায়—শুধু কাজা ওয়াজিব, কাফফারা নেই।',
      detailEn: 'Accidentally swallowing water during wudu while remembering the fast requires 1 Qaza day (no Kaffarah).',
    ),
    _RozaBreakItem(
      titleBn: 'সাহরির সময় শেষ ভেবে বা ভুল সূর্যাস্তে খাওয়া',
      titleEn: 'Eating Thinking Fajr Has Not Started / Sun Set',
      status: 'qaza',
      detailBn: 'ভোর হয়ে যাওয়ার পরও রাত আছে ভেবে সাহরি খেলে বা সূর্যাস্তের আগেই মাগরিব হয়ে গেছে ভেবে ইফতার করলে একটি কাজা রোজা আদায় করতে হবে।',
      detailEn: 'Eating past Fajr or before actual sunset by mistake requires 1 Qaza fast.',
    ),
    _RozaBreakItem(
      titleBn: 'দাঁতের রক্ত থুতুর চেয়ে বেশি হয়ে গলায় গেলে',
      titleEn: 'Bleeding Gums Swallowed (> Saliva)',
      status: 'qaza',
      detailBn: 'দাঁতের মাড়ি থেকে বের হওয়া রক্ত যদি থুতুর সমান বা বেশি হয় এবং তা পেটে যায়, তবে রোজা ভেঙে যাবে ও কাজা করতে হবে।',
      detailEn: 'If gum blood equals or exceeds saliva and is swallowed, the fast breaks (Qaza required).',
    ),
    _RozaBreakItem(
      titleBn: 'ইচ্ছাকৃত খাবার খাওয়া, পানি পান বা ধূমপান',
      titleEn: 'Intentionally Eating, Drinking or Smoking',
      status: 'kaffarah',
      detailBn: 'কোনো শরঈ ওযর ছাড়া রমজানের ফরয রোজায় ইচ্ছাকৃত পানাহার বা ধূমপান করলে রোজা ভেঙে যায়; তওবাসহ কাজা এবং ৬০ দিন ধারাবাহিক রোজা/কাফফারা ওয়াজিব হয়।',
      detailEn: 'Deliberately eating, drinking, or smoking without valid excuse incurs both Qaza and Kaffarah (60 consecutive fasts or feeding 60 needy).',
    ),
  ];

  static const List<Map<String, String>> _masalas = [
    {
      'qBn': 'কার ওপর রোজা ফরয?',
      'qEn': 'Who is Obliged to Fast?',
      'aBn': 'প্রত্যেক সুস্থ মস্তিষ্কসম্পন্ন, প্রাপ্তবয়স্ক (বালেগ) ও সামর্থ্যবান মুসলিম নর-নারীর ওপর রমজানের রোজা রাখা ফরয।',
      'aEn': 'Fasting Ramadan is obligatory on every sane, adult (post-puberty), physically able Muslim.',
    },
    {
      'qBn': 'রোজার নিয়ত কখন ও কীভাবে করতে হয়?',
      'qEn': 'When & How to Make Intention (Niyyah)?',
      'aBn': 'মনের দৃঢ় সংকল্পই নিয়ত। রমজানের ফরয রোজার নিয়ত সুবহে সাদিকের আগেই করা সুন্নত; সাহরি খাওয়াও নিয়তের অন্তর্ভুক্ত। আরবি পড়া ফরয নয়, তবে পড়া উত্তম।',
      'aEn': 'Intention is a firm resolve in the heart before Fajr; waking for Suhoor itself counts as Niyyah.',
    },
    {
      'qBn': 'সাহরি খাওয়ার হুকুম ও উত্তম সময়',
      'qEn': 'Ruling & Best Time for Suhoor',
      'aBn': 'সাহরি খাওয়া সুন্নত ও বরকতময়। এক ঢোক পানি দিয়ে হলেও সাহরি খাওয়া উচিত; রাতের শেষ ভাগে সুবহে সাদিকের আগে আগে খাওয়া মুস্তাহাব।',
      'aEn': 'Suhoor is a blessed Sunnah even with a sip of water, ideally taken late right before Fajr.',
    },
    {
      'qBn': 'ইফতার কখন ও কী দিয়ে করবেন?',
      'qEn': 'When & What to Break Fast With?',
      'aBn': 'সূর্য সম্পূর্ণ অস্ত যাওয়ার পরপরই দেরি না করে ইফতার করা সুন্নত। খেজুর বা খোরমা দিয়ে, তা না থাকলে পবিত্র পানি দিয়ে ইফতার শুরু করুন।',
      'aEn': 'Break fast promptly at sunset with dates, or pure water if dates are unavailable.',
    },
    {
      'qBn': 'মুসাফির ও অসুস্থ ব্যক্তির বিধান',
      'qEn': 'Travelers & Patients',
      'aBn': 'শরঈ সফর (প্রায় ৭৮ কিমি+) অথবা রোজা রাখলে রোগ বেড়ে যাওয়ার আশঙ্কা থাকলে রোজা না রেখে পরে সুস্থ/মুকীম অবস্থায় কাজা আদায় করার অবকাশ আছে।',
      'aEn': 'Travelers (48+ miles) and ill individuals may defer fasts and make them up (Qaza) later.',
    },
    {
      'qBn': 'অতিবৃদ্ধ বা চিররোগীর ফিদইয়া বিধান',
      'qEn': 'Fidyah for Chronic Illness / Elderly',
      'aBn': 'বার্ধক্য বা স্থায়ী রোগের কারণে জীবনে আর রোজা রাখার সম্ভাবনা না থাকলে প্রতিটি রোজার বদলে একজন দরিদ্রকে দুই বেলা তৃপ্তি সহকারে খাবার বা ১ ফিতরা সমপরিমাণ অর্থ (ফিদইয়া) দেবেন।',
      'aEn': 'Those permanently unable to fast due to old age or chronic illness pay Fidyah (feeding one needy person per missed day).',
    },
  ];

  static const List<Map<String, String>> _fazilatHadiths = [
    {
      'titleBn': 'আগের সমস্ত গুনাহ মাফ',
      'titleEn': 'Forgiveness of Past Sins',
      'ar': 'مَنْ صَامَ رَمَضَانَ إِيمَانًا وَاحْتِسَابًا غُفِرَ لَهُ مَا تَقَدَّمَ مِنْ ذَنْبِهِ',
      'bn': 'যে ব্যক্তি ঈমানের সাথে ও সওয়াবের আশায় রমজানের রোজা রাখে, তার পূর্ববর্তী গুনাহসমূহ ক্ষমা করে দেওয়া হয়।',
      'en': 'Whoever fasts Ramadan out of sincere faith and seeking reward will have his previous sins forgiven.',
      'ref': 'সহীহ বুখারী ৩৮, ১৯০১',
    },
    {
      'titleBn': 'রোজার প্রতিদান আল্লাহ নিজে দেবেন',
      'titleEn': 'Allah Personally Rewards Fasting',
      'ar': 'قَالَ اللَّهُ كُلُّ عَمَلِ ابْنِ آدَمَ لَهُ إِلَّا الصِّيَامَ فَإِنَّهُ لِي وَأَنَا أَجْزِي بِهِ',
      'bn': 'আল্লাহ বলেন: আদম সন্তানের প্রতিটি আমল তার নিজের জন্য, কেবল রোজা ছাড়া; রোজা আমার জন্য এবং এর প্রতিদান আমি নিজেই দেব।',
      'en': 'Allah says: Every deed of the son of Adam is for him except fasting—it is for Me, and I Myself reward it.',
      'ref': 'সহীহ বুখারী ১৯০৪',
    },
    {
      'titleBn': 'রোজাদারের জন্য জান্নাতের "রাইয়ান" দরজা',
      'titleEn': 'Gate of Ar-Rayyan in Paradise',
      'ar': 'إِنَّ فِي الْجَنَّةِ بَابًا يُقَالُ لَهُ الرَّيَّانُ يَدْخُلُ مِنْهُ الصَّائِمُونَ يَوْمَ الْقِيَامَةِ',
      'bn': 'জান্নাতে "রাইয়ান" নামে একটি বিশেষ দরজা আছে, যা দিয়ে কিয়ামতের দিন কেবল রোজাদাররাই প্রবেশ করবে।',
      'en': 'In Paradise there is a gate called Ar-Rayyan through which only fasting believers will enter.',
      'ref': 'সহীহ বুখারী ১৮৯৬',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    QalbeNativeBridge.playSound('click');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(QalbeLocaleService.t('copied_msg'), style: qalbeBnStyle())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final safeCount = _items.where((e) => e.status == 'safe').length;
    final breakCount = _items.where((e) => e.status != 'safe').length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.tr('রোজার মাসআলা ও ফজিলত', 'Fasting Rules & Virtues'),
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
                            QalbeLocaleService.tr('কুরআন ও হানাফি/জমহুর ফিকহ অনুযায়ী', 'Quran & Authentic Fiqh Guide'),
                            style: qalbeBnStyle(color: const Color(0xFFA5F3FC), fontSize: 11, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'يَا أَيُّهَا الَّذِينَ آمَنُوا كُتِبَ عَلَيْكُمُ الصِّيَامُ',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: qalbeArabicStyle(fontSize: 21, color: Colors.white, height: 1.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          QalbeLocaleService.tr(
                            '"হে মুমিনগণ! তোমাদের ওপর রোজা ফরয করা হয়েছে" · সূরা বাকারা ২:১৮৩',
                            '"O believers, fasting has been prescribed upon you" · Al-Baqarah 2:183',
                          ),
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.8, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _heroStat(toBnDigits(safeCount), QalbeLocaleService.tr('ভাঙে না', 'Valid')),
                            const SizedBox(width: 8),
                            _heroStat(toBnDigits(breakCount), QalbeLocaleService.tr('ভেঙে যায়', 'Breaks Fast')),
                            const SizedBox(width: 8),
                            _heroStat(toBnDigits(_masalas.length), QalbeLocaleService.tr('মাসআলা', 'Q&A Rules')),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: LiveRamadanCountdownBanner(compact: true),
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
                Tab(text: QalbeLocaleService.tr('ভাঙে কি?', 'Breaks?')),
                Tab(text: QalbeLocaleService.tr('মাসআলা', 'Rules')),
                Tab(text: QalbeLocaleService.tr('নিয়ত ও দোয়া', 'Duas')),
                Tab(text: QalbeLocaleService.tr('ফজিলত', 'Virtues')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildBreaksTab(isDark),
                _buildMasalaTab(isDark),
                _buildNiyyahTab(isDark),
                _buildFazilatTab(isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroStat(String val, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(val, style: qalbeBnStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
            Text(label, style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 10.8, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _buildBreaksTab(bool isDark) {
    final q = _search.trim().toLowerCase();
    final filtered = _items.where((it) {
      if (_statusFilter != 'all' && it.status != _statusFilter) return false;
      if (q.isEmpty) return true;
      return it.titleBn.toLowerCase().contains(q) ||
          it.titleEn.toLowerCase().contains(q) ||
          it.detailBn.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            isDense: true,
            hintText: QalbeLocaleService.tr('খুঁজুন (যেমন: ইনজেকশন, বমি, ড্রপ, মিসওয়াক)...', 'Search (e.g., injection, drops, vomit)...'),
            hintStyle: qalbeBnStyle(fontSize: 12.2),
            prefixIcon: const Icon(Icons.search_rounded, color: QalbePalette.cyan, size: 20),
            filled: true,
            fillColor: isDark ? QalbePalette.darkCard : Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip('all', QalbeLocaleService.tr('সব', 'All'), QalbePalette.royalBlue, isDark),
              const SizedBox(width: 7),
              _chip('safe', QalbeLocaleService.tr('ভাঙে না', 'Does Not Break'), QalbePalette.emerald, isDark),
              const SizedBox(width: 7),
              _chip('qaza', QalbeLocaleService.tr('শুধু কাজা', 'Qaza Only'), QalbePalette.cyan, isDark),
              const SizedBox(width: 7),
              _chip('kaffarah', QalbeLocaleService.tr('কাজা ও কাফফারা', 'Qaza & Kaffarah'), const Color(0xFFDC2626), isDark),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final it in filtered) _breakCard(it, isDark),
      ],
    );
  }

  Widget _chip(String key, String label, Color color, bool isDark) {
    final active = _statusFilter == key;
    return GestureDetector(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        setState(() => _statusFilter = key);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? color : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? color : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder)),
        ),
        child: Text(
          label,
          style: qalbeBnStyle(
            fontSize: 11.8,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.deepSapphire),
          ),
        ),
      ),
    );
  }

  Widget _breakCard(_RozaBreakItem it, bool isDark) {
    final bool safe = it.status == 'safe';
    final bool kaff = it.status == 'kaffarah';
    final Color color = safe ? QalbePalette.emerald : (kaff ? const Color(0xFFDC2626) : QalbePalette.cyan);
    final String badge = safe
        ? QalbeLocaleService.tr('ভাঙে না', 'Valid')
        : (kaff ? QalbeLocaleService.tr('ভাঙে · কাজা ও কাফফারা', 'Breaks · Qaza & Kaffarah') : QalbeLocaleService.tr('ভাঙে · শুধু কাজা', 'Breaks · Qaza'));

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: qalbeCardDecoration(isDark, accentBorder: color.withValues(alpha: 0.35)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(11)),
          child: Icon(safe ? Icons.check_circle_rounded : Icons.warning_amber_rounded, color: color, size: 20),
        ),
        title: Text(
          QalbeLocaleService.isBengali ? it.titleBn : it.titleEn,
          style: qalbeBnStyle(fontSize: 13.6, fontWeight: FontWeight.w800),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
              child: Text(badge, style: qalbeBnStyle(fontSize: 10.6, fontWeight: FontWeight.w900, color: color)),
            ),
          ),
        ),
        children: [
          Text(
            QalbeLocaleService.isBengali ? it.detailBn : it.detailEn,
            style: qalbeBnStyle(fontSize: 13, height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _buildMasalaTab(bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: _masalas.length,
      itemBuilder: (_, idx) {
        final m = _masalas[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: qalbeCardDecoration(isDark),
          child: ExpansionTile(
            initiallyExpanded: idx == 0,
            leading: CircleAvatar(
              radius: 15,
              backgroundColor: QalbePalette.royalBlue.withValues(alpha: 0.14),
              child: Text(toBnDigits(idx + 1), style: qalbeBnStyle(color: QalbePalette.royalBlue, fontWeight: FontWeight.w900, fontSize: 12)),
            ),
            title: Text(
              QalbeLocaleService.isBengali ? m['qBn']! : m['qEn']!,
              style: qalbeBnStyle(fontSize: 13.8, fontWeight: FontWeight.w800),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            children: [
              Text(
                QalbeLocaleService.isBengali ? m['aBn']! : m['aEn']!,
                style: qalbeBnStyle(fontSize: 13.2, height: 1.55),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNiyyahTab(bool isDark) {
    final duas = [
      (
        QalbeLocaleService.tr('সাহরি ও রোজার নিয়ত', 'Suhoor & Fasting Intention'),
        'نَوَيْتُ أَنْ أَصُومَ غَدًا مِنْ شَهْرِ رَمَضَانَ الْمُبَارَكِ فَرْضًا لَكَ يَا اللَّهُ فَتَقَبَّلْ مِنِّي إِنَّكَ أَنْتَ السَّمِيعُ الْعَلِيمُ',
        QalbeLocaleService.tr(
          'উচ্চারণ: নাওয়াইতু আন আছূমা গাদাম মিন শাহরি রামাদ্বানাল মুবারাকি ফারদ্বাল্লাকা ইয়া আল্লাহু ফাতাক্বাব্বাল মিন্নী ইন্নাকা আনতাস সামীউল আলীম।',
          'I intend to keep tomorrow’s obligatory fast of Ramadan for Your sake, O Allah; accept it from me.',
        ),
        QalbeLocaleService.tr('অর্থ: হে আল্লাহ! আগামীকাল আপনার সন্তুষ্টির উদ্দেশ্যে পবিত্র রমজানের ফরয রোজা রাখার নিয়ত করলাম; আমার পক্ষ থেকে কবুল করুন।', 'Meaning: O Allah, I intend to fast tomorrow in Ramadan solely for You.'),
      ),
      (
        QalbeLocaleService.tr('ইফতারের দোয়া (মাসনূন)', 'Sunnah Iftar Dua'),
        'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
        QalbeLocaleService.tr(
          'উচ্চারণ: যাহাবায যামাউ ওয়াবতাল্লাতিল উরূকু ওয়া ছাবাতাল আজরু ইনশাআল্লাহ (আবু দাউদ ২৩৫৭)।',
          'Dhahaba az-zama’u wabtallatil ‘urooqu wa thabatal ajru inshaAllah (Abu Dawud 2357).',
        ),
        QalbeLocaleService.tr('অর্থ: পিপাসা দূর হলো, শিরা-উপশিরা সিক্ত হলো এবং ইনশাআল্লাহ সওয়াব নির্ধারিত হলো।', 'Thirst has gone, the veins are moistened, and reward is assured if Allah wills.'),
      ),
      (
        QalbeLocaleService.tr('ইফতারের প্রচলিত দোয়া', 'Classic Iftar Supplication'),
        'اللَّهُمَّ لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ',
        QalbeLocaleService.tr(
          'উচ্চারণ: আল্লাহুম্মা লাকা সুমতু ওয়া আলা রিযক্বিকা আফতারতু।',
          'Allahumma laka sumtu wa ‘ala rizqika aftartu (Abu Dawud 2358).',
        ),
        QalbeLocaleService.tr('অর্থ: হে আল্লাহ! আপনারই জন্য রোজা রেখেছি এবং আপনারই দেওয়া রিযিক দিয়ে ইফতার করছি।', 'O Allah! For You I have fasted and upon Your provision I break my fast.'),
      ),
      (
        QalbeLocaleService.tr('লাইলাতুল কদরের বিশেষ দোয়া', 'Laylatul Qadr Supplication'),
        'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
        QalbeLocaleService.tr(
          'উচ্চারণ: আল্লাহুম্মা ইন্নাকা আফুউউন তুহিব্বুল আফওয়া ফা‘ফু আন্নী (তিরমিযী ৩৫১৩)।',
          'Allahumma innaka ‘Afuwwun tuhibbul ‘afwa fa‘fu ‘anni (Tirmidhi 3513).',
        ),
        QalbeLocaleService.tr('অর্থ: হে আল্লাহ! আপনি পরম ক্ষমাশীল, ক্ষমা করতে ভালোবাসেন; অতএব আমাকে ক্ষমা করে দিন।', 'O Allah, You are Most Forgiving and love to forgive, so forgive me.'),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final d in duas)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(15),
            decoration: qalbeCardDecoration(isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(d.$1, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue)),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      onPressed: () => _copy('${d.$1}\n${d.$2}\n${d.$3}\n${d.$4}'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    d.$2,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: qalbeArabicStyle(fontSize: 20, height: 1.75),
                  ),
                ),
                const SizedBox(height: 8),
                Text(d.$3, style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w700, color: QalbePalette.emerald, height: 1.45)),
                const SizedBox(height: 4),
                Text(d.$4, style: qalbeBnStyle(fontSize: 12.8, height: 1.5)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFazilatTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final h in _fazilatHadiths)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(15),
            decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.35)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_stories_rounded, color: QalbePalette.emerald, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        QalbeLocaleService.isBengali ? h['titleBn']! : h['titleEn']!,
                        style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: QalbePalette.emerald.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                      child: Text(QalbeLocaleService.tr('সহীহ', 'Sahih'), style: qalbeBnStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: QalbePalette.emerald)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  h['ar']!,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: qalbeArabicStyle(fontSize: 20, height: 1.75),
                ),
                const SizedBox(height: 8),
                Text(
                  QalbeLocaleService.isBengali ? h['bn']! : h['en']!,
                  style: qalbeBnStyle(fontSize: 13.2, height: 1.55),
                ),
                const SizedBox(height: 6),
                Text(h['ref']!, style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w700, color: QalbePalette.royalBlue)),
              ],
            ),
          ),
      ],
    );
  }
}
