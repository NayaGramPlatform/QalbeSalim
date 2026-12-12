import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';

class NamazGuideScreen extends StatefulWidget {
  const NamazGuideScreen({super.key});

  @override
  State<NamazGuideScreen> createState() => _NamazGuideScreenState();
}

class _NamazGuideScreenState extends State<NamazGuideScreen> {
  int _section = 0; // 0=Wudu, 1=Rakat Table, 2=Namaz Duas

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'নামাজ ও ওযু শিক্ষা',
          style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 17),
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
                decoration: const BoxDecoration(gradient: QalbePalette.emeraldGradient),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(
                        painter: IslamicGeometricPainter(color: Color(0x18FFFFFF)),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 25),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'সহীহ নামাজ, ওযু ও রাকাত গাইড',
                                style: qalbeBnStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ধাপে ধাপে ওযুর নিয়ম, রাকাত সংখ্যা এবং নামাজের তাসবীহ ও দোয়া',
                                style: qalbeBnStyle(
                                  color: const Color(0xFFCCFBF1),
                                  fontSize: 11.5,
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
                ButtonSegment(value: 0, label: Text('ওযু ও গোসল', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                ButtonSegment(value: 1, label: Text('রাকাত তালিকা', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                ButtonSegment(value: 2, label: Text('নামাজের দোয়া', style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700))),
              ],
              selected: {_section},
              onSelectionChanged: (s) {
                QalbeNativeBridge.playSound('click');
                setState(() => _section = s.first);
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: _section == 0
                  ? _buildWuduGuide(isDark)
                  : _section == 1
                      ? _buildRakatTable(isDark)
                      : _buildNamazDuas(context, isDark),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildWuduGuide(bool isDark) {
    const fardWudu = [
      '১. সম্পূর্ণ মুখমণ্ডল ধৌত করা (কপালের চুলের গোড়া থেকে থুতনির নিচ ও এক কানের লতি থেকে অপর কানের লতি পর্যন্ত)।',
      '২. উভয় হাত কনুইসহ ভালোভাবে ধৌত করা।',
      '৩. মাথার এক-চতুর্থাংশ মাসেহ করা।',
      '৪. উভয় পা টাকনুসহ ভালোভাবে ধৌত করা।',
    ];
    const wuduSteps = [
      ('বিসমিল্লাহ বলে নিয়ত করা', 'অন্তরে পবিত্রতার নিয়ত করে "বিসমিল্লাহ" বলে শুরু করা।'),
      ('দুই হাত কবজি পর্যন্ত ৩ বার ধোয়া', 'আঙুলের ফাঁকগুলো খেলাল করে পরিষ্কার করা।'),
      ('৩ বার কুলি করা ও মিসওয়াক', 'রোজাদার না হলে গড়গড়াসহ ভালোভাবে কুলি করা।'),
      ('৩ বার নাকে পানি দেওয়া', 'ডান হাতে পানি নিয়ে বাম হাতের কনিষ্ঠা আঙুল দিয়ে নাক পরিষ্কার করা।'),
      ('৩ বার মুখমণ্ডল ধোয়া', 'দাড়ি ঘন হলে আঙুল দিয়ে খেলাল করা।'),
      ('ডান ও বাম হাত কনুইসহ ৩ বার ধোয়া', 'প্রথমে ডান হাত, তারপর বাম হাত কনুইসহ ধৌত করা।'),
      ('মাথা ও কান মাসেহ করা', 'ভেজা হাতে একবার মাথা ও উভয় কানের ভেতর-বাহির মাসেহ করা।'),
      ('উভয় পা টাকনুসহ ৩ বার ধোয়া', 'প্রথমে ডান পা, পরে বাম পা এবং পায়ের আঙুল খেলাল করা।'),
    ];
    const breaksWudu = [
      'পায়খানা বা প্রস্রাবের রাস্তা দিয়ে কোনো কিছু বের হওয়া (বায়ুসহ)।',
      'শরীরের কোনো স্থান থেকে রক্ত, পুঁজ বা পানি বের হয়ে গড়িয়ে পড়া।',
      'মুখ ভরে বমি হওয়া।',
      'চিত, কাত বা কোনো কিছুতে হেলান দিয়ে ঘুমিয়ে পড়া।',
      'নামাজের ভেতর উচ্চস্বরে হাসা।',
      'অজ্ঞান বা মস্তিষ্কবিকৃত হয়ে যাওয়া।',
    ];

    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ওযুর ৪টি ফরজ (একটিও বাদ পড়লে ওযু হবে না)', style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: QalbePalette.emerald)),
            const SizedBox(height: 10),
            ...fardWudu.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text(e, style: qalbeBnStyle(fontSize: 13.3, height: 1.55)),
                )),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('সুন্নত তরিকায় ওযুর ধাপসমূহ', style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            ...wuduSteps.asMap().entries.map((entry) {
              final i = entry.key + 1;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: QalbePalette.cyan.withValues(alpha: isDark ? 0.24 : 0.14),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(toBnDigits(i), style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w900, color: QalbePalette.cyan)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.$1, style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                          Text(item.$2, style: qalbeBnStyle(fontSize: 12.3, height: 1.45, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('ওযু শেষের দোয়া (জান্নাতের ৮ দরজা খুলে দেওয়া হয়)', style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue)),
            const SizedBox(height: 10),
            Text(
              'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ، اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: qalbeArabicStyle(fontSize: 21, height: 1.85),
            ),
            const SizedBox(height: 8),
            Text(
              'অর্থ: আমি সাক্ষ্য দিচ্ছি যে আল্লাহ ছাড়া কোনো উপাস্য নেই, তিনি এক ও শরিকবিহীন এবং মুহাম্মদ (সা.) তাঁর বান্দা ও রাসূল। হে আল্লাহ! আমাকে তওবাকারীদের এবং পবিত্রতা অর্জনকারীদের অন্তর্ভুক্ত করুন। (মুসলিম ও তিরমিযী)',
              style: qalbeBnStyle(fontSize: 13, height: 1.55),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ওযু ভঙ্গের কারণসমূহ', style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: const Color(0xFFE11D48))),
            const SizedBox(height: 8),
            ...breaksWudu.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text('• $b', style: qalbeBnStyle(fontSize: 13, height: 1.5)),
                )),
            const Divider(height: 22),
            Text('গোসলের ৩টি ফরজ', style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.violet)),
            const SizedBox(height: 6),
            Text('১. ভালোভাবে গড়গড়াসহ কুলি করা  ২. নাকের নরম স্থান পর্যন্ত পানি পৌঁছানো  ৩. সমস্ত শরীর এমনভাবে ধোয়া যেন একটি লোমকূপও শুকনো না থাকে।', style: qalbeBnStyle(fontSize: 13, height: 1.55)),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildRakatTable(bool isDark) {
    const rows = [
      ('ফজর', '২ সুন্নত (মুয়াক্কাদা) · ২ ফরজ', 'মোট ৪ রাকাত', QalbePalette.cyan),
      ('যোহর', '৪ সুন্নত · ৪ ফরজ · ২ সুন্নত · ২ নফল', 'মোট ১২ রাকাত', QalbePalette.royalBlue),
      ('আসর', '৪ সুন্নত (গাইরে মুয়াক্কাদা) · ৪ ফরজ', 'মোট ৮ রাকাত', QalbePalette.gold),
      ('মাগরিব', '৩ ফরজ · ২ সুন্নত · ২ নফল', 'মোট ৭ রাকাত', QalbePalette.violet),
      ('এশা', '৪ সুন্নত · ৪ ফরজ · ২ সুন্নত · ২ নফল · ৩ বিতর · ২ নফল', 'মোট ১৭ রাকাত', QalbePalette.sapphire),
      ('জুম্মা (শুক্রবার)', '৪ কাবলাল জুম্মা · ২ ফরজ (খুতবাসহ) · ৪ বাদাল জুম্মা · ২ সুন্নত', 'মোট ১২ রাকাত', QalbePalette.emerald),
      ('তাহাজ্জুদ', 'রাতের শেষ তৃতীয়াংশে ২ রাকাত করে (২ থেকে ৮ বা ১২ রাকাত)', 'সর্বোত্তম নফল', Color(0xFF0F766E)),
      ('তারাবীহ (রমজান)', 'এশার ফরজ ও সুন্নতের পর ২ রাকাত করে ২০ রাকাত (বা ৮ রাকাত)', 'সুন্নতে মুয়াক্কাদা', QalbePalette.violet),
    ];

    return rows.map((r) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: qalbeCardDecoration(isDark),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: r.$4.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.access_time_filled_rounded, color: r.$4, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(r.$1, style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: r.$4.withValues(alpha: isDark ? 0.24 : 0.12),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(r.$3, style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: r.$4)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(r.$2, style: qalbeBnStyle(fontSize: 12.8, height: 1.45, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildNamazDuas(BuildContext context, bool isDark) {
    const duas = [
      (
        '১. সানা (তাকবীরে তাহরীমার পর)',
        'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَىٰ جَدُّكَ وَلَا إِلَٰهَ غَيْرُكَ',
        'সুবহানাকাল্লাহুম্মা ওয়া বিহামদিকা ওয়া তাবারাকাসমুকা ওয়া তা‘আলা জাদ্দুকা ওয়া লা ইলাহা গাইরুক।',
        'হে আল্লাহ! আমি তোমার পবিত্রতা ও প্রশংসা ঘোষণা করছি। তোমার নাম বরকতময়, তোমার মর্যাদা অতি উচ্চ এবং তুমি ছাড়া কোনো উপাস্য নেই।',
      ),
      (
        '২. রুকুর তাসবীহ (কমপক্ষে ৩ বার)',
        'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
        'সুবহানা রাব্বিয়াল আযীম।',
        'আমার মহান প্রতিপালকের পবিত্রতা ঘোষণা করছি।',
      ),
      (
        '৩. রুকু থেকে উঠে দাঁড়ানো (তাসমী ও তাহমীদ)',
        'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ — رَبَّنَا وَلَكَ الْحَمْدُ',
        'সামি‘আল্লাহু লিমান হামিদাহ — রাব্বানা ওয়া লাকাল হামদ।',
        'আল্লাহ তাঁর প্রশংসাকারীর কথা শোনেন — হে আমাদের প্রতিপালক! সমস্ত প্রশংসা কেবল তোমারই জন্য।',
      ),
      (
        '৪. সিজদার তাসবীহ (কমপক্ষে ৩ বার)',
        'سُبْحَانَ رَبِّيَ الْأَعْلَىٰ',
        'সুবহানা রাব্বিয়াল আ‘লা।',
        'আমার সর্বোচ্চ প্রতিপালকের পবিত্রতা ঘোষণা করছি।',
      ),
      (
        '৫. দুই সিজদার মাঝখানের দোয়া',
        'رَبِّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي وَعَافِنِي وَارْزُقْنِي',
        'রাব্বিগফিরলী ওয়ারহামনী ওয়াহদিনী ওয়া আফিনী ওয়ারযুকনী।',
        'হে আমার রব! আমাকে ক্ষমা করুন, রহম করুন, হেদায়েত দিন, নিরাপত্তা দিন এবং রিজিক দান করুন।',
      ),
      (
        '৬. তাশাহহুদ (আত্তাহিয়্যাতু)',
        'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَىٰ عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
        'আত্তাহিয়্যাতু লিল্লাহি ওয়াস সালাওয়াতু ওয়াত তায়্যিবাত। আসসালামু আলাইকা আইয়্যুহান নাবিয়্যু ওয়া রাহমাতুল্লাহি ওয়া বারাকাতুহ। আসসালামু আলাইনা ওয়া আলা ইবাদিল্লাহিস সালিহীন। আশহাদু আল লা ইলাহা ইল্লাল্লাহু ওয়া আশহাদু আন্না মুহাম্মাদান আবদুহু ওয়া রাসূলুহ।',
        'সমস্ত মৌখিক, শারীরিক ও আর্থিক ইবাদত আল্লাহর জন্য। হে নবী! আপনার ওপর শান্তি, আল্লাহর রহমত ও বরকত বর্ষিত হোক। আমাদের ওপর এবং আল্লাহর নেক বান্দাদের ওপর শান্তি বর্ষিত হোক। আমি সাক্ষ্য দিচ্ছি আল্লাহ ছাড়া কোনো উপাস্য নেই এবং মুহাম্মদ (সা.) তাঁর বান্দা ও রাসূল।',
      ),
      (
        '৭. দরুদ শরীফ (দরুদে ইব্রাহীম)',
        'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَىٰ مُحَمَّدٍ وَعَلَىٰ آلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلَىٰ إِبْرَاهِيمَ وَعَلَىٰ آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
        'আল্লাহুম্মা সাল্লি আলা মুহাম্মাদিওঁ ওয়া আলা আলি মুহাম্মাদ, কামা সাল্লাইতা আলা ইব্রাহীমা ওয়া আলা আলি ইব্রাহীম, ইন্নাকা হামীদুম মাজীদ। আল্লাহুম্মা বারিক আলা মুহাম্মাদিওঁ ওয়া আলা আলি মুহাম্মাদ, কামা বারাকতা আলা ইব্রাহীমা ওয়া আলা আলি ইব্রাহীম, ইন্নাকা হামীদুম মাজীদ।',
        'হে আল্লাহ! মুহাম্মদ (সা.) ও তাঁর পরিবারবর্গের ওপর রহমত বর্ষণ করুন যেমন ইব্রাহীম (আ.) ও তাঁর পরিবারবর্গের ওপর করেছেন। এবং বরকত দান করুন যেমন ইব্রাহীম (আ.) ও তাঁর পরিবারবর্গকে করেছেন। নিশ্চয়ই আপনি প্রশংসিত ও মহিমান্বিত।',
      ),
      (
        '৮. দোয়ায়ে মাসূরা (সালাম ফেরানোর আগে)',
        'اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ وَارْحَمْنِي إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ',
        'আল্লাহুম্মা ইন্নী যলামতু নাফসী যুলমান কাসীরা, ওয়ালা ইয়াগফিরুয যুনূবা ইল্লা আনতা, ফাগফিরলী মাগফিরাতাম মিন ইনদিকা ওয়ারহামনী, ইন্নাকা আনতাল গাফূরুর রাহীম।',
        'হে আল্লাহ! আমি নিজের ওপর অনেক জুলুম করেছি, আর তুমি ছাড়া গুনাহ ক্ষমা করার কেউ নেই। অতএব তোমার পক্ষ থেকে আমাকে ক্ষমা করে দাও এবং আমার প্রতি দয়া করো। নিশ্চয়ই তুমি পরম ক্ষমাশীল ও অসীম দয়ালু।',
      ),
    ];

    return duas.map((d) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: qalbeCardDecoration(isDark),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(d.$1, style: qalbeBnStyle(fontSize: 14.2, fontWeight: FontWeight.w900, color: QalbePalette.emerald)),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      QalbeNativeBridge.playSound('click');
                      Clipboard.setData(ClipboardData(text: '${d.$1}\n${d.$2}\nউচ্চারণ: ${d.$3}\nঅর্থ: ${d.$4}'));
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
              const SizedBox(height: 8),
              Text(
                d.$2,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: qalbeArabicStyle(fontSize: 22, height: 1.85),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: isDark ? 0.14 : 0.07),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'উচ্চারণ: ${d.$3}',
                  style: qalbeBnStyle(fontSize: 12.8, height: 1.5, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 8),
              Text('অর্থ: ${d.$4}', style: qalbeBnStyle(fontSize: 13.2, height: 1.55)),
            ],
          ),
        ),
      );
    }).toList();
  }
}
