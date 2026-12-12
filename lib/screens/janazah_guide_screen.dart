import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class JanazahGuideScreen extends StatefulWidget {
  const JanazahGuideScreen({super.key});

  @override
  State<JanazahGuideScreen> createState() => _JanazahGuideScreenState();
}

class _JanazahGuideScreenState extends State<JanazahGuideScreen> {
  int _tab = 0; // 0=4 Takbeer Steps, 1=Janazah Duas, 2=Grave & Burial Sunnah

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'জানাজার নামাজ ও পরকাল গাইড',
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0A2A43), Color(0xFF103F5C), Color(0xFF0B5D51)],
                  ),
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(color: Color(0x16FFFFFF)),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0x66FDE68A)),
                          ),
                          child: const Icon(Icons.mosque_rounded, color: Color(0xFFFDE68A), size: 25),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'সহীহ জানাজার নামাজ ও কবর যিয়ারত',
                                style: qalbeBnStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'ফরজে কিফায়া · ৪ তাকবীর, প্রাপ্তবয়স্ক ও শিশুর দোয়া এবং দাফনের সুন্নত',
                                style: qalbeBnStyle(
                                  color: const Color(0xFFCCFBF1),
                                  fontSize: 11.4,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text('৪ তাকবীর ও নিয়ম', style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800))),
                ButtonSegment(value: 1, label: Text('জানাজার দোয়া', style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800))),
                ButtonSegment(value: 2, label: Text('কবর যিয়ারত', style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w800))),
              ],
              selected: {_tab},
              onSelectionChanged: (s) {
                QalbeNativeBridge.playSound('toggle');
                setState(() => _tab = s.first);
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: _tab == 0
                  ? _buildSteps(isDark)
                  : _tab == 1
                      ? _buildDuas(context, isDark)
                      : _buildGraveSunnah(context, isDark),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSteps(bool isDark) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.42)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'জানাজার নামাজের ২টি ফরজ ও জরুরি মাসআলা',
              style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
            ),
            const SizedBox(height: 10),
            Text(
              '১. ৪টি তাকবীর বলা ("আল্লাহু আকবার")।\n'
              '২. দাঁড়িয়ে নামাজ আদায় করা (ওজর ছাড়া বসে পড়া জায়েয নয়)।\n\n'
              '• জানাজার নামাজে কোনো রুকু বা সিজদা নেই।\n'
              '• কাতার বেজোড় (৩, ৫ বা ৭ কাতার) করা মুস্তাহাব।\n'
              '• ইমামের দাঁড়ানোর স্থান: মাইয়্যিত পুরুষ হলে মাথা ও বুকের মাঝামাঝি বরাবর, আর নারী হলে শরীরের মধ্যভাগ বরাবর দাঁড়াবেন।',
              style: qalbeBnStyle(fontSize: 13.2, height: 1.6),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _takbeerCard(
        isDark,
        stepNum: '১ম তাকবীর',
        badgeColor: QalbePalette.royalBlue,
        title: 'নিয়ত করে "আল্লাহু আকবার" বলে হাত বাঁধা ও সানা পাঠ',
        arabic: 'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَىٰ جَدُّكَ وَجَلَّ ثَنَاؤُكَ وَلَا إِلَٰهَ غَيْرُكَ',
        pronunciation: 'সুবহানাকাল্লাহুম্মা ওয়া বিহামদিকা ওয়া তাবারাকাসমুকা ওয়া তা‘আলা জাদ্দুকা ওয়া জাল্লা সানাউকা ওয়া লা ইলাহা গাইরুক।',
        note: 'বিশেষ দ্রষ্টব্য: জানাজার সানায় "ওয়া জাল্লা সানাউকা" (وَجَلَّ ثَنَاؤُكَ) যুক্ত করে পড়া সুন্নত। কেবল ১ম তাকবীরেই কান পর্যন্ত হাত তুলতে হয়।',
      ),
      _takbeerCard(
        isDark,
        stepNum: '২য় তাকবীর',
        badgeColor: QalbePalette.emerald,
        title: 'হাত না তুলে "আল্লাহু আকবার" বলে দরুদে ইব্রাহীম পাঠ',
        arabic: 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
        pronunciation: 'আল্লাহুম্মা সাল্লি আলা মুহাম্মাদিওঁ ওয়া আলা আলি মুহাম্মাদ... (নামাজের পূর্ণ দরুদ শরীফ)।',
        note: 'দ্বিতীয় তাকবীরের পর পূর্ণ দরুদে ইব্রাহীম নীরবে পাঠ করতে হবে।',
      ),
      _takbeerCard(
        isDark,
        stepNum: '৩য় তাকবীর',
        badgeColor: QalbePalette.gold,
        title: 'হাত না তুলে "আল্লাহু আকবার" বলে মাইয়্যিতের জন্য দোয়া',
        arabic: 'اللَّهُمَّ اغْفِرْ لِحَيِّنَا وَمَيِّتِنَا وَشَاهِدِنَا وَغَائِبِنَا وَصَغِيرِنَا وَكَبِيرِنَا وَذَكَرِنَا وَأُنْثَانَا',
        pronunciation: 'প্রাপ্তবয়স্ক পুরুষ/নারী বা নাবালক শিশুর নির্ধারিত জানাজার দোয়া (পরের "জানাজার দোয়া" ট্যাবে পূর্ণ দোয়া দেওয়া আছে)।',
        note: 'এটিই জানাজার নামাজের মূল প্রাণ — মৃত ব্যক্তির মাগফিরাতের জন্য আন্তরিকভাবে দোয়া করা।',
      ),
      _takbeerCard(
        isDark,
        stepNum: '৪র্থ তাকবীর',
        badgeColor: QalbePalette.violet,
        title: '"আল্লাহু আকবার" বলে দুই হাত ছেড়ে দিয়ে ডানে ও বামে সালাম',
        arabic: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
        pronunciation: 'আসসালামু আলাইকুম ওয়া রাহমাতুল্লাহ (প্রথমে ডানে, এরপর বামে)।',
        note: 'চতুর্থ তাকবীরের পর কোনো দোয়া নেই; সরাসরি ডানে ও বামে সালাম ফিরিয়ে জানাজার নামাজ শেষ করতে হয়।',
      ),
    ];
  }

  Widget _takbeerCard(
    bool isDark, {
    required String stepNum,
    required Color badgeColor,
    required String title,
    required String arabic,
    required String pronunciation,
    required String note,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  stepNum,
                  style: qalbeBnStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(title, style: qalbeBnStyle(fontSize: 13.8, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            arabic,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: qalbeArabicStyle(fontSize: 21, height: 1.85),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: isDark ? 0.14 : 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              pronunciation,
              style: qalbeBnStyle(fontSize: 12.6, height: 1.5, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            note,
            style: qalbeBnStyle(
              fontSize: 12.2,
              height: 1.5,
              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDuas(BuildContext context, bool isDark) {
    const duas = [
      (
        'প্রাপ্তবয়স্ক পুরুষ ও নারীর জানাজার দোয়া',
        'সুনানে আবু দাউদ ৩২০১ · জামে আত-তিরমিযী ১০২৪',
        'اللَّهُمَّ اغْفِرْ لِحَيِّنَا وَمَيِّتِنَا وَشَاهِدِنَا وَغَائِبِنَا وَصَغِيرِنَا وَكَبِيرِنَا وَذَكَرِنَا وَأُنْثَانَا، اللَّهُمَّ مَنْ أَحْيَيْتَهُ مِنَّا فَأَحْيِهِ عَلَى الْإِسْلَامِ وَمَنْ تَوَفَّيْتَهُ مِنَّا فَتَوَفَّهُ عَلَى الْإِيمَانِ',
        'আল্লাহুম্মাগফির লিহাইয়্যিনা ওয়া মাইয়্যিতিনা ওয়া শাহিদিনা ওয়া গায়িবিনা ওয়া সাগীরিনা ওয়া কাবীরিনা ওয়া যাকারিনা ওয়া উনসানা। আল্লাহুম্মা মান আহইয়াইতাহু মিন্না ফা-আহয়িহি আলাল ইসলাম, ওয়া মান তাওয়াফফাইতাহু মিন্না ফাতাওয়াফফাহু আলাল ঈমান।',
        'হে আল্লাহ! আমাদের জীবিত ও মৃত, উপস্থিত ও অনুপস্থিত, ছোট ও বড়, পুরুষ ও নারী সকলকে ক্ষমা করে দিন। হে আল্লাহ! আমাদের মধ্য থেকে যাকে আপনি জীবিত রাখেন তাকে ইসলামের ওপর জীবিত রাখুন, আর যাকে মৃত্যু দান করেন তাকে ঈমানের ওপর মৃত্যু দান করুন।',
      ),
      (
        'নাবালক ছেলের জানাজার দোয়া',
        'সহীহ বুখারী ও ফিকহে হানাফি',
        'اللَّهُمَّ اجْعَلْهُ لَنَا فَرَطًا وَاجْعَلْهُ لَنَا أَجْرًا وَذُخْرًا وَاجْعَلْهُ لَنَا شَافِعًا وَمُشَفَّعًا',
        'আল্লাহুম্মাজ‘আলহু লানা ফারাতাওঁ ওয়াজ‘আলহু লানা আজরাওঁ ওয়া যুখরাওঁ ওয়াজ‘আলহু লানা শাফি‘আওঁ ওয়া মুশাফফা‘আ।',
        'হে আল্লাহ! এই শিশুকে আমাদের জন্য অগ্রগামী পথপ্রদর্শক, সওয়াব ও পরকালের সঞ্চয় বানিয়ে দিন এবং তাকে আমাদের জন্য এমন সুপারিশকারী বানান যার সুপারিশ কবুল করা হয়।',
      ),
      (
        'নাবালিকা মেয়ের জানাজার দোয়া',
        'সহীহ বুখারী ও ফিকহে হানাফি',
        'اللَّهُمَّ اجْعَلْهَا لَنَا فَرَطًا وَاجْعَلْهَا لَنَا أَجْرًا وَذُخْرًا وَاجْعَلْهَا لَنَا شَافِعَةً وَمُشَفَّعَةً',
        'আল্লাহুম্মাজ‘আলহা লানা ফারাতাওঁ ওয়াজ‘আলহা লানা আজরাওঁ ওয়া যুখরাওঁ ওয়াজ‘আলহা লানা শাফি‘আতাওঁ ওয়া মুশাফফা‘আহ।',
        'হে আল্লাহ! এই কন্যাশিশুকে আমাদের জন্য অগ্রগামী, সওয়াব ও পরকালের সঞ্চয় বানিয়ে দিন এবং তাকে আমাদের জন্য কবুলকৃত সুপারিশকারী বানান।',
      ),
    ];

    return duas.map((d) => _duaCard(context, isDark, d.$1, d.$2, d.$3, d.$4, d.$5)).toList();
  }

  List<Widget> _buildGraveSunnah(BuildContext context, bool isDark) {
    const list = [
      (
        'কবর যিয়ারতের মাসনূন দোয়া',
        'সহীহ মুসলিম ৯৭৫ · সুনানে ইবনে মাজাহ',
        'السَّلَامُ عَلَيْكُمْ أَهْلَ الدِّيَارِ مِنَ الْمُؤْمِنِينَ وَالْمُسْلِمِينَ، وَإِنَّا إِنْ شَاءَ اللَّهُ بِكُمْ لَاحِقُونَ، نَسْأَلُ اللَّهَ لَنَا وَلَكُمُ الْعَافِيَةَ',
        'আসসালামু আলাইকুম আহলাদ দিয়ারি মিনাল মু’মিনীনা ওয়াল মুসলিমীন, ওয়া ইন্না ইনশাআল্লাহু বিকুম লাহিকূন, নাসআলুল্লাহা লানা ওয়া লাকুমুল আফিয়াহ।',
        'হে মুমিন ও মুসলিম কবরবাসীগণ! আপনাদের ওপর শান্তি বর্ষিত হোক। নিশ্চয়ই আল্লাহ চাহে তো আমরাও আপনাদের সাথে মিলিত হব। আমরা আল্লাহর কাছে আমাদের ও আপনাদের জন্য নিরাপত্তা ও ক্ষমা প্রার্থনা করছি।',
      ),
      (
        'কবরে মাটি দেওয়ার দোয়া (৩ মুঠো মাটি)',
        'সূরা ত্বহা ২০:৫৫ · মুসনাদে আহমদ',
        'مِنْهَا خَلَقْنَاكُمْ وَفِيهَا نُعِيدُكُمْ وَمِنْهَا نُخْرِجُكُمْ تَارَةً أُخْرَىٰ',
        '১ম মুঠো: মিনহা খালাকনাকুম — ২য় মুঠো: ওয়া ফীহা নু‘ঈদুকুম — ৩য় মুঠো: ওয়া মিনহা নুখরিজুকুম তারাতান উখরা।',
        'এই মাটি থেকেই আমি তোমাদের সৃষ্টি করেছি, এতেই তোমাদের ফিরিয়ে নেব এবং এখান থেকেই তোমাদের পুনরায় বের করে আনব।',
      ),
      (
        'কারো মৃত্যুর সংবাদ শুনে ও সান্ত্বনার দোয়া',
        'সূরা বাকারা ২:১৫৬ · সহীহ বুখারী ১২৮৪',
        'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ — إِنَّ لِلَّهِ مَا أَخَذَ وَلَهُ مَا أَعْطَىٰ وَكُلٌّ عِندَهُ بِأَجَلٍ مُّسَمًّى فَلْتَصْبِرْ وَلْتَحْتَسِبْ',
        'ইন্না লিল্লাহি ওয়া ইন্না ইলাইহি রাজি‘ঊন। ইন্না লিল্লাহি মা আখাযা ওয়া লাহু মা আ‘তা, ওয়া কুল্লুন ইনদাহু বি-আজালিম মুসাম্মা, ফালতাসবির ওয়ালতাহতাসিব।',
        'নিশ্চয়ই আমরা আল্লাহর জন্য এবং তাঁর কাছেই ফিরে যাব। আল্লাহ যা নিয়ে গেছেন তা তাঁরই, আর যা দিয়েছেন তাও তাঁরই। তাঁর কাছে প্রতিটি বিষয়ের নির্ধারিত সময় রয়েছে। অতএব ধৈর্য ধারণ করো এবং সওয়াবের আশা রাখো।',
      ),
    ];

    return list.map((d) => _duaCard(context, isDark, d.$1, d.$2, d.$3, d.$4, d.$5)).toList();
  }

  Widget _duaCard(
    BuildContext context,
    bool isDark,
    String title,
    String source,
    String arabic,
    String pron,
    String meaning,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: qalbeBnStyle(fontSize: 14.8, fontWeight: FontWeight.w900, color: QalbePalette.emerald)),
                    const SizedBox(height: 2),
                    Text(source, style: qalbeBnStyle(fontSize: 11.2, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy_rounded, size: 18),
                onPressed: () {
                  QalbeNativeBridge.playSound('click');
                  Clipboard.setData(ClipboardData(text: '$title\n\n$arabic\n\nউচ্চারণ: $pron\nঅর্থ: $meaning\nসূত্র: $source'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 1),
                      content: Text('দোয়া কপি হয়েছে', style: qalbeBnStyle(color: Colors.white)),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            arabic,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: qalbeArabicStyle(fontSize: 22, height: 1.9),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: QalbePalette.cyan.withValues(alpha: isDark ? 0.14 : 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('উচ্চারণ: $pron', style: qalbeBnStyle(fontSize: 12.8, height: 1.55, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
          Text('অর্থ: $meaning', style: qalbeBnStyle(fontSize: 13.3, height: 1.6)),
        ],
      ),
    );
  }
}
