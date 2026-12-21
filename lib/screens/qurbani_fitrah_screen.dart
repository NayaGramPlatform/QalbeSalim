import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    _tabCtrl = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _animalPriceCtrl.dispose();
    _meatWeightCtrl.dispose();
    _fitrahPerPersonCtrl.dispose();
    super.dispose();
  }

  void _copy(String text, String label) {
    QalbeNativeBridge.playSound('click');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label ${QalbeLocaleService.tr('কপি হয়েছে', 'copied')}', style: qalbeBnStyle(color: Colors.white)),
        backgroundColor: QalbePalette.emerald,
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.tr('কুরবানির ইতিহাস ও ফিতরা', 'Qurbani History & Fitrah'),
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
                            QalbeLocaleService.tr('ইতিহাস, নিয়ম, পশু, ফিতরা ও হিসাব', 'History, Rules, Animals, Fitrah & Calculator'),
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
                            'অর্থ: “আল্লাহর কাছে এগুলোর গোশত ও রক্ত পৌঁছে না; বরং পৌঁছে তোমাদের তাকওয়া।” · সূরা হজ্জ ২২:৩৭',
                            'Meaning: “Neither their meat nor blood reaches Allah, rather it is your piety that reaches Him.” · Al-Hajj 22:37',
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
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isDark ? QalbePalette.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
            child: TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicator: BoxDecoration(
                gradient: QalbePalette.primaryBtnGradient,
                borderRadius: BorderRadius.circular(11),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              labelPadding: const EdgeInsets.symmetric(horizontal: 14),
              labelStyle: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w800),
              tabs: [
                Tab(text: QalbeLocaleService.tr('ইতিহাস', 'History')),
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
                _buildHistoryTab(isDark),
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

  Widget _historyStageCard({
    required bool isDark,
    required int num,
    required String eraBadge,
    required String title,
    required String arabic,
    required String meaning,
    required String reference,
    required String storyBody,
    required String lesson,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark, accentBorder: color.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: color,
                child: Text(QalbeLocaleService.formatDigits(num), style: qalbeBnStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.22 : 0.10),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(eraBadge, style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy_rounded, size: 17),
                onPressed: () => _copy('$title\n\n$arabic\nঅর্থ: $meaning ($reference)\n\n$storyBody\n\nশিক্ষা: $lesson', title),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: qalbeBnStyle(
              fontSize: 15.2,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.15 : 0.06),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: color.withValues(alpha: 0.24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: qalbeArabicStyle(
                    fontSize: 19,
                    height: 1.8,
                    color: isDark ? Colors.white : QalbePalette.deepSapphire,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  meaning,
                  style: qalbeBnStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepSapphire,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reference,
                  textAlign: TextAlign.right,
                  style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            storyBody,
            style: qalbeBnStyle(fontSize: 13.2, height: 1.62),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 17, color: QalbePalette.emerald),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    lesson,
                    style: qalbeBnStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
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

  Widget _buildHistoryTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
      children: [
        _historyStageCard(
          isDark: isDark,
          num: 1,
          eraBadge: QalbeLocaleService.tr('পর্ব ১ · প্রথম মানবযুগ', 'Stage 1 · Dawn of Humanity'),
          title: QalbeLocaleService.tr(
            'মানব ইতিহাসের প্রথম কুরবানি: হাবিল ও কাবিলের ঘটনা',
            'First Sacrifice in Human History: Habil & Qabil',
          ),
          arabic: 'وَاتْلُ عَلَيْهِمْ نَبَأَ ابْنَيْ آدَمَ بِالْحَقِّ إِذْ قَرَّبَا قُرْبَانًا فَتُقُبِّلَ مِنْ أَحَدِهِمَا وَلَمْ يُتَقَبَّلْ مِنَ الْآخَرِ ... قَالَ إِنَّمَا يَتَقَبَّلُ اللَّهُ مِنَ الْمُتَّقِينَ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “আর আপনি তাদেরকে আদমের দুই পুত্রের সত্য বৃত্তান্ত শোনান—যখন তারা উভয়ে কুরবানি পেশ করেছিল, তখন একজনের পক্ষ থেকে তা কবুল হলো এবং অপরজনের থেকে কবুল হলো না... সে (হাবিল) বলল: আল্লাহ তো কেবল মুত্তাকিদের (আল্লাহভীরুদের) থেকেই কুরবানি কবুল করেন।”',
            'Meaning: “Recite to them the truth of Adam’s two sons when they offered a sacrifice, and it was accepted from one and not the other... He said: Indeed, Allah only accepts from the God-fearing.”',
          ),
          reference: QalbeLocaleService.tr('সূরা আল-মায়িদাহ · ৫:২৭', 'Surah Al-Maidah · 5:27'),
          storyBody: QalbeLocaleService.tr(
            'কুরবানির সূচনা পৃথিবীর শুরু থেকেই হযরত আদম (আ.)-এর দুই পুত্র হাবিল ও কাবিলের মাধ্যমে। হাবিল ছিলেন পশুপালক ও গভীর আল্লাহভীরু; তিনি আল্লাহর সন্তুষ্টির জন্য তাঁর পালের সবচেয়ে সুস্থ ও উৎকৃষ্ট দুম্বাটি কুরবানি হিসেবে নিবেদন করেন। অন্যদিকে কাবিল ছিলেন কৃষক; তিনি অহংকার ও অবহেলাবশত তাঁর শস্যের সবচেয়ে নিকৃষ্ট ও পচা অংশটি পেশ করেন। তখন আসমান থেকে আগুন নেমে হাবিলের কুরবানি গ্রহণ করে নেয় এবং কাবিলেরটি প্রত্যাখ্যাত হয়। কুরআনের এই ঘটনা প্রমাণ করে—কুরবানির মূল প্রাণ হলো মনের তাকওয়া ও নিখাদ ভালোবাসা, বাহ্যিক প্রদর্শনী নয়।',
            'The earliest Qurbani recorded in the Quran occurred between Adam’s sons Habil and Qabil. Habil offered his finest, healthiest sheep with pure sincerity, while Qabil carelessly offered poor grain. Allah accepted Habil’s offering, establishing the eternal principle: sincerity and Taqwa define acceptance.',
          ),
          lesson: QalbeLocaleService.tr(
            'শিক্ষা: পশু কেনা বা দান করার ক্ষেত্রে সেরা ও হালাল সম্পদ বেছে নেওয়াই তাকওয়ার পরিচয়।',
            'Lesson: Always offer the finest of your lawful wealth purely for Allah’s sake.',
          ),
          color: QalbePalette.royalBlue,
        ),
        _historyStageCard(
          isDark: isDark,
          num: 2,
          eraBadge: QalbeLocaleService.tr('পর্ব ২ · মিল্লাতে ইবরাহীম', 'Stage 2 · Ibrahim & Ismail (AS)'),
          title: QalbeLocaleService.tr(
            'হযরত ইবরাহীম (আ.) ও ইসমাঈল (আ.)-এর অভূতপূর্ব আত্মত্যাগ',
            'The Supreme Sacrifice of Ibrahim & Ismail (AS)',
          ),
          arabic: 'فَلَمَّا بَلَغَ مَعَهُ السَّعْيَ قَالَ يَا بُنَيَّ إِنِّي أَرَىٰ فِي الْمَنَامِ أَنِّي أَذْبَحُكَ فَانظُرْ مَاذَا تَرَىٰ ۚ قَالَ يَا أَبَتِ افْعَلْ مَا تُؤْمَرُ ۖ سَتَجِدُنِي إِن شَاءَ اللَّهُ مِنَ الصَّابِرِينَ ۝ وَفَدَيْنَاهُ بِذِبْحٍ عَظِيمٍ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “অতঃপর সে (ইসমাঈল) যখন পিতার সাথে চলাফেরা করার বয়সে পৌঁছাল, ইবরাহীম বললেন: হে প্রিয় বৎস! আমি স্বপ্নে দেখেছি যে তোমাকে জবেহ করছি; এখন তোমার অভিমত কী? সে বলল: হে আমার পিতা! আপনাকে যা আদেশ করা হয়েছে তা-ই করুন। ইনশাআল্লাহ আমাকে ধৈর্যশীলদের অন্তর্ভুক্ত পাবেন... আর আমি একটি মহান কুরবানির বিনিময়ে তাঁকে মুক্ত করলাম।”',
            'Meaning: “When he reached the age of striving with him, he said: O my son, I saw in a dream that I am sacrificing you, so what is your view? He said: O father, do as you are commanded; you will find me patient, inshaAllah... And We ransomed him with a great sacrifice.”',
          ),
          reference: QalbeLocaleService.tr('সূরা আস-সাফফাত · ৩৭:১০২–১০৭', 'Surah As-Saffat · 37:102–107'),
          storyBody: QalbeLocaleService.tr(
            'হযরত ইবরাহীম (আ.) বৃদ্ধ বয়সে দোয়ার পর প্রিয় পুত্র ইসমাঈল (আ.)-কে লাভ করেন। মক্কার বিরান মরুভূমিতে তাঁকে রেখে আসার পর যখন বালক ইসমাঈল পিতার সাথে হাত লাগানোর বয়সে উপনীত হলেন, তখন ইবরাহীম (আ.) পরপর তিন রাত (৮, ৯ ও ১০ জিলহজ্জ) স্বপ্নে আদেশ পেলেন প্রাণপ্রিয় পুত্রকে আল্লাহর রাস্তায় কুরবানি করতে। পিতা-পুত্র উভয়ে আল্লাহর হুকুমে পূর্ণ আনুগত্যের শপথ নিলেন। মিনার প্রান্তরে যাওয়ার পথে শয়তান তিন জায়গায় (জামারাতে উলা, উস্তা ও আকাবা) প্ররোচনা দিলে প্রতিবারই তাঁরা ৭টি করে কঙ্কর মেরে শয়তানকে তাড়িয়ে দেন—যা আজও হজ্জের ওয়াজিব "রমি জামারাত" হিসেবে পালিত হয়। অবশেষে ইবরাহীম (আ.) চোখ বেঁধে ইসমাঈল (আ.)-এর গলায় ধারালো ছুরি চালালেন, কিন্তু আল্লাহর নির্দেশে ছুরি একটি পশমও কাটতে পারল না! আসমান থেকে হযরত জিবরাঈল (আ.) জান্নাতের একটি মহা দুম্বা নিয়ে এলেন এবং আল্লাহ তাআলা ইসমাঈল (আ.)-এর পরিবর্তে সেই দুম্বাটি কুরবানি হিসেবে কবুল করলেন।',
            'After decades of prayer, Prophet Ibrahim (AS) was tested through three consecutive dreams on 8–10 Dhul Hijjah to sacrifice his beloved teenage son Ismail (AS). Both submitted completely. Along the road to Mina, Shaytan tried thrice to tempt them, and they pelted him with pebbles—commemorated today during Hajj. When Ibrahim laid Ismail down and drew the blade, Allah stayed the knife and sent Jibril (AS) with a noble ram from Paradise.',
          ),
          lesson: QalbeLocaleService.tr(
            'শিক্ষা: নিজের প্রিয়তম প্রবৃত্তি ও অহংকারকে আল্লাহর হুকুমের সামনে জবেহ করে দেওয়ার নামই প্রকৃত কুরবানি।',
            'Lesson: True Qurbani means sacrificing our ego and desires in complete obedience to Allah.',
          ),
          color: QalbePalette.emerald,
        ),
        _historyStageCard(
          isDark: isDark,
          num: 3,
          eraBadge: QalbeLocaleService.tr('পর্ব ৩ · সুন্নাতে রাসূল ﷺ', 'Stage 3 · Sunnah of Prophet Muhammad ﷺ'),
          title: QalbeLocaleService.tr(
            'নবীজির ﷺ জীবনে কুরবানি ও বিদায় হজ্জে ১০০ উট জবেহ',
            'Prophetic Sunnah & 100 Camels at Farewell Hajj',
          ),
          arabic: 'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “অতএব আপনি আপনার প্রতিপালকের উদ্দেশ্যেই নামাজ পড়ুন এবং কুরবানি করুন।”',
            'Meaning: “So pray to your Lord and sacrifice [to Him alone].”',
          ),
          reference: QalbeLocaleService.tr('সূরা আল-কাওসার ১০৮:২ · সহীহ বুখারী ৫৫৫৮ · মুসলিম ১২১৮', 'Al-Kawthar 108:2 · Bukhari 5558 · Muslim 1218'),
          storyBody: QalbeLocaleService.tr(
            'হযরত আনাস ইবনে মালিক (রা.) বর্ণনা করেন: রাসূলুল্লাহ ﷺ মদীনায় অবস্থানকালে ১০ বছর ধরে প্রতি বছর নিয়মিত দুটি শিংযুক্ত সাদা-কালো রঙের সুন্দর দুম্বা নিজ পবিত্র হাতে কুরবানি করতেন—একটি নিজের ও পরিবারের পক্ষ থেকে এবং অপরটি তাঁর উম্মতের সেইসব গরিব মানুষের পক্ষ থেকে যারা কুরবানি করতে পারেননি। এ ছাড়া বিদায় হজ্জে নবীজি ﷺ মোট ১০০টি উট কুরবানি করেছিলেন—যার ৬৩টি তিনি নিজ হাতে জবেহ করেন এবং বাকি ৩৭টি হযরত আলী (রা.)-কে জবেহ করার দায়িত্ব দেন। অতঃপর গোশতের সামান্য অংশ একসাথে রান্না করে ভক্ষণ করেন এবং পুরো গোশত গরিবদের মাঝে বণ্টন করে দেন।',
            'Anas (RA) narrated that Prophet Muhammad ﷺ sacrificed two white-black horned rams every Eid with his own hands—one for his household and one for his Ummah who could not afford it. During his Farewell Hajj, he slaughtered 63 camels himself and instructed Ali (RA) to slaughter the remaining 37.',
          ),
          lesson: QalbeLocaleService.tr(
            'শিক্ষা: কুরবানি কেবল সামর্থ্যবানদের আনুষ্ঠানিকতা নয়—বরং অসহায় মানুষের মুখে হাসি ফোটানো ও আল্লাহর শুকরিয়া আদায়ের শ্রেষ্ঠ ইবাদত।',
            'Lesson: Qurbani brings joy to the needy and fulfills gratitude exclusively to Allah.',
          ),
          color: QalbePalette.cyan,
        ),
        _historyStageCard(
          isDark: isDark,
          num: 4,
          eraBadge: QalbeLocaleService.tr('পর্ব ৪ · ফজিলত ও জবেহের দোয়া', 'Stage 4 · Rewards & Zabah Dua'),
          title: QalbeLocaleService.tr(
            'প্রতিটি পশমে সওয়াব ও কুরবানি জবেহের সহীহ দোয়া',
            'Reward for Every Hair & Authentic Dua of Sacrifice',
          ),
          arabic: 'إِنِّي وَجَّهْتُ وَجْهِيَ لِلَّذِي فَطَرَ السَّمَاوَاتِ وَالْأَرْضَ حَنِيفًا وَمَا أَنَا مِنَ الْمُشْرِكِينَ ۝ بِسْمِ اللَّهِ اللَّهُ أَكْبَرُ، اللَّهُمَّ مِنْكَ وَلَكَ',
          meaning: QalbeLocaleService.tr(
            'উচ্চারণ: ইন্নী ওয়াজ্জাহতু ওয়াজহিয়া লিল্লাযী ফাতারাস সামাওয়াতি ওয়াল আরদা হানীফাও ওয়ামা আনা মিনাল মুশরিকীন। বিসমিল্লাহি আল্লাহু আকবার, আল্লাহুম্মা মিনকা ওয়ালাকা।\nঅর্থ: “আমি একনিষ্ঠ হয়ে সেই সত্তার দিকে মুখ ফেরালাম যিনি আকাশমণ্ডলী ও পৃথিবী সৃষ্টি করেছেন, আর আমি মুশরিকদের অন্তর্ভুক্ত নই। আল্লাহর নামে, আল্লাহ সর্বশ্রেষ্ঠ। হে আল্লাহ! এই পশু আপনারই দান এবং কেবল আপনারই সন্তুষ্টির জন্য।”',
            'Meaning: “Indeed, I turn my face toward Him who created the heavens and the earth, inclining toward truth, and I am not of the polytheists. In the name of Allah, Allah is Greatest. O Allah, from You and for You.”',
          ),
          reference: QalbeLocaleService.tr('সুনানে আবু দাউদ ২৭৯৫ · ইবনে মাজাহ ৩১২৭', 'Abu Dawud 2795 · Ibn Majah 3127'),
          storyBody: QalbeLocaleService.tr(
            'সাহাবায়ে কেরাম জিজ্ঞেস করলেন: ইয়া রাসূলাল্লাহ! এই কুরবানি কী? নবীজি ﷺ বললেন: "এটি তোমাদের পিতা ইবরাহীম (আ.)-এর সুন্নাহ।" সাহাবীরা জিজ্ঞেস করলেন: এতে আমাদের জন্য কী সওয়াব আছে? তিনি বললেন: "পশুর প্রতিটি পশমের বিনিময়ে একটি করে নেকি রয়েছে!" (মুসনাদে আহমদ ও ইবনে মাজাহ)। জবেহের সময় পশুকে কিবলামুখী করে বাম কাতে শোয়ানো, ছুরি ভালোভাবে ধার দেওয়া (পশুর সামনে নয়) এবং দ্রুত ও কোমলভাবে জবেহ সম্পন্ন করা সুন্নাহ।',
            'When the Companions asked what reward Qurbani carries, the Prophet ﷺ taught it is the Sunnah of Prophet Ibrahim (AS), carrying immense reward and gratitude. Always lay the animal facing Qiblah, sharpen the blade out of its sight, and invoke Allah’s Name cleanly.',
          ),
          lesson: QalbeLocaleService.tr(
            'দোয়া ও নিয়ত: “আল্লাহুম্মা তাকাব্বাল মিন্নী” (আমার পক্ষ থেকে) বা শরীকদের নাম মনে মনে/উচ্চারণে স্মরণ করে জবেহ করুন।',
            'Practice: Recite the dua calmly and ask Allah to accept the sacrifice from you and your family.',
          ),
          color: QalbePalette.violet,
        ),
      ],
    );
  }

  Widget _ruleCard(bool isDark, int num, String title, String body, Color color, {String? arabic, String? meaning}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: qalbeCardDecoration(isDark, accentBorder: color.withValues(alpha: 0.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: color,
                child: Text(QalbeLocaleService.formatDigits(num), style: qalbeBnStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 9),
              Expanded(child: Text(title, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: color))),
            ],
          ),
          if (arabic != null && arabic.isNotEmpty) ...[
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.14 : 0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    arabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: qalbeArabicStyle(fontSize: 18.5, height: 1.75, color: isDark ? Colors.white : QalbePalette.deepSapphire),
                  ),
                  if (meaning != null && meaning.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      meaning,
                      style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 1.5),
                    ),
                  ],
                ],
              ),
            ),
          ],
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
            'জিলহজ্জের চাঁদ ওঠা থেকে কুরবানি করা পর্যন্ত নিজের হাত-পায়ের নখ, চুল ও অবাঞ্ছিত লোম না কাটা মুস্তাহাব (সহীহ মুসলিম ১৯৭৭)। পরিবারের অন্যদের জন্য এটি বাধ্যতামূলক নয়, তবে কুরবানিদাতার জন্য অত্যন্ত ফজিলতপূর্ণ সুন্নাহ।',
            'It is Sunnah for the one offering Qurbani to refrain from cutting hair and nails from the 1st of Dhul Hijjah until sacrifice (Muslim 1977).',
          ),
          QalbePalette.royalBlue,
        ),
        _ruleCard(
          isDark,
          3,
          QalbeLocaleService.tr('তাকবীরে তাশরীকের সময় ও দোয়া', 'Takbeer al-Tashreeq'),
          QalbeLocaleService.tr(
            '৯ জিলহজ্জ ফজর থেকে ১৩ জিলহজ্জ আসর পর্যন্ত প্রতি ফরজ নামাজের পর (পুরুষরা মধ্যম উচ্চস্বরে ও নারীরা অনুচ্চস্বরে) কমপক্ষে একবার এই তাকবীর পাঠ করা ওয়াজিব।',
            'Recite aloud (men) or softly (women) after every obligatory prayer from 9th Dhul Hijjah Fajr to 13th Dhul Hijjah Asr.',
          ),
          QalbePalette.violet,
          arabic: 'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ لَا إِلَهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ وَلِلَّهِ الْحَمْدُ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “আল্লাহ সর্বশ্রেষ্ঠ, আল্লাহ সর্বশ্রেষ্ঠ; আল্লাহ ছাড়া কোনো ইলাহ নেই। আল্লাহ সর্বশ্রেষ্ঠ, আল্লাহ সর্বশ্রেষ্ঠ এবং সকল প্রশংসা আল্লাহরই জন্য।”',
            'Meaning: “Allah is the Greatest, Allah is the Greatest; there is no deity worthy of worship except Allah; Allah is the Greatest and all praise belongs to Him.”',
          ),
        ),
        _ruleCard(
          isDark,
          4,
          QalbeLocaleService.tr('শরীক নির্বাচন ও হালাল উপার্জনের শর্ত', 'Choosing Partners & Halal Wealth'),
          QalbeLocaleService.tr(
            'গরু, মহিষ বা উটে সর্বোচ্চ ৭ জন শরীক হওয়া যায় (আকিকার ভাগও কুরবানির সাথে নেওয়া যায়)। তবে শর্ত হলো—সকল শরীকের উপার্জন হালাল হতে হবে এবং সবার নিয়ত কেবল আল্লাহর সন্তুষ্টি হতে হবে। কোনো এক শরীকের নিয়ত শুধু গোশত খাওয়া হলে কারও কুরবানি সহীহ হবে না।',
            'Up to 7 people can share a cow/camel (including Aqeeqah shares). Every partner must intend worship solely for Allah with lawful earnings.',
          ),
          QalbePalette.deepSapphire,
        ),
        _ruleCard(
          isDark,
          5,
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
        _ruleCard(
          isDark,
          3,
          QalbeLocaleService.tr('উত্তম পশুর সুন্নাহ গুণাবলি', 'Recommended Sunnah Qualities'),
          QalbeLocaleService.tr(
            'হৃষ্টপুষ্ট, নিরোগ, শিংযুক্ত ও সুন্দর আকৃতির পশু কুরবানি করা সর্বোত্তম। জন্মগতভাবে শিং না থাকলে কুরবানি জায়েয, তবে শিং গোড়া থেকে ভেঙে মস্তিষ্কে ক্ষতি হলে তা জায়েয নয়।',
            'A healthy, well-fed, unblemished animal is most beloved in Qurbani.',
          ),
          QalbePalette.royalBlue,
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
          QalbeLocaleService.tr('সাদাকাতুল ফিতর ওয়াজিব হওয়ার দলীল', 'Hadith Proof of Sadaqatul Fitr'),
          QalbeLocaleService.tr(
            'অর্থবিত্তশালী প্রত্যেক স্বাধীন মুসলিম—ছোট-বড়, নারী-পুরুষ সবার ওপর ফিতরা ওয়াজিব, যাতে রোজার অনর্থক ত্রুটি পবিত্র হয় এবং ঈদের দিন গরিবরাও আনন্দে শরীক হতে পারে।',
            'Sadaqatul Fitr purifies the fasting person from idle mistakes and feeds the needy on Eid day.',
          ),
          QalbePalette.royalBlue,
          arabic: 'فَرَضَ رَسُولُ اللَّهِ ﷺ زَكَاةَ الْفِطْرِ طُهْرَةً لِلصَّائِمِ مِنَ اللَّغْوِ وَالرَّفَثِ وَطُعْمَةً لِلْمَسَاكِينِ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “রাসূলুল্লাহ ﷺ সাদাকাতুল ফিতর ফরয করেছেন রোজাদারের অনর্থক কথা ও অশ্লীলতার কাফফারা (পবিত্রতা) হিসেবে এবং মিসকিনদের আহারের ব্যবস্থা হিসেবে।” (আবু দাউদ ১৬০৯ · ইবনে মাজাহ ১৮২৭)',
            'Meaning: “The Messenger of Allah ﷺ enjoined Zakat al-Fitr as purification for the fasting person from idle and obscene talk, and as food for the poor.” (Abu Dawud 1609)',
          ),
        ),
        _ruleCard(
          isDark,
          2,
          QalbeLocaleService.tr('সাদাকাতুল ফিতর কার ওপর ওয়াজিব', 'Who Must Pay Fitrah'),
          QalbeLocaleService.tr(
            'ঈদুল ফিতরের দিন সুবহে সাদিকের সময় নেসাব পরিমাণ সম্পদের মালিক প্রত্যেক স্বাধীন মুসলিম নিজের এবং নিজের অধীনস্থ নাবালেগ সন্তানদের পক্ষ থেকে ফিতরা আদায় করবেন। ঈদের নামাজের আগেই আদায় করা উত্তম।',
            'Obligatory on every Muslim possessing Nisab at dawn of Eid al-Fitr for themselves and dependents, paid prior to Eid prayer.',
          ),
          QalbePalette.emerald,
        ),
        _ruleCard(
          isDark,
          3,
          QalbeLocaleService.tr('ফিতরার পরিমাণ (খাদ্য ও অর্থ)', 'Fitrah Quantity'),
          QalbeLocaleService.tr(
            '• গম বা আটা: অর্ধ সা‘ (প্রায় ১.৬৫ কেজি) বা সমমূল্য।\n• যব, খেজুর, কিশমিশ বা পনির: এক সা‘ (প্রায় ৩.৩০ কেজি) বা সমমূল্য।\nসামর্থ্য অনুযায়ী খেজুর বা কিশমিশের হারে দেওয়া অধিক সওয়াবের।',
            'Wheat: ~1.65 kg (half Sa‘); Dates, Barley, Raisins or Cheese: ~3.3 kg (1 full Sa‘) or equivalent market value.',
          ),
          QalbePalette.cyan,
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
                '${QalbeLocaleService.tr('শরীক সংখ্যা', 'Number of Shares')}: ${QalbeLocaleService.formatDigits(_shares)}',
                style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w800),
              ),
              Slider(
                min: 1,
                max: 7,
                divisions: 6,
                value: _shares.toDouble(),
                activeColor: QalbePalette.emerald,
                onChanged: (v) {
                  final next = v.round();
                  if (next != _shares) {
                    HapticFeedback.selectionClick();
                    setState(() => _shares = next);
                  }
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
                      '${QalbeLocaleService.tr('প্রতি শরীকের খরচ', 'Cost per Share')}: ${QalbeLocaleService.formatDigits(perShareCost.toStringAsFixed(0))} ৳',
                      style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${QalbeLocaleService.tr('প্রতি শরীকের গোশত', 'Meat per Share')}: ${QalbeLocaleService.formatDigits(perShareMeat.toStringAsFixed(1))} kg · ${QalbeLocaleService.tr('প্রতি ১/৩ ভাগ (নিজ / আত্মীয় / গরিব)', 'Each 1/3 portion')}: ${QalbeLocaleService.formatDigits(thirdShare.toStringAsFixed(1))} kg',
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
                      '${QalbeLocaleService.tr('পরিবারের সদস্য', 'Family Members')}: ${QalbeLocaleService.formatDigits(_familyMembers)}',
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
                  '${QalbeLocaleService.tr('মোট প্রদেয় ফিতরা', 'Total Fitrah Due')}: ${QalbeLocaleService.formatDigits(totalFitrah.toStringAsFixed(0))} ৳',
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
