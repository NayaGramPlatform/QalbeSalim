import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/salah_knowledge_data.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import '../widgets/qalbe_components.dart';
import 'janazah_guide_screen.dart';
import 'namaz_zikr_screen.dart';
import 'qibla_compass_screen.dart';
import 'smart_reminder_center_screen.dart';

class NamazGuideScreen extends StatefulWidget {
  const NamazGuideScreen({super.key});

  @override
  State<NamazGuideScreen> createState() => _NamazGuideScreenState();
}

class _NamazGuideScreenState extends State<NamazGuideScreen> {
  int _section = 0; // 0=Wudu, 1=Rakat, 2=Duas, 3=Course, 4=Masala, 5=Science
  static const String _kCoursePrefsKey = 'qalbe_salah_course_done';
  final Set<String> _completedLessons = <String>{};
  int _expandedLesson = 0;
  final TextEditingController _masalaSearchCtrl = TextEditingController();
  String _masalaQuery = '';
  String _masalaCategory = '';

  @override
  void initState() {
    super.initState();
    _loadCourseProgress();
  }

  @override
  void dispose() {
    _masalaSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCourseProgress() async {
    final prefs = await QalbeNativeBridge.getPrefs();
    final saved = prefs.getStringList(_kCoursePrefsKey) ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _completedLessons..clear()..addAll(saved);
    });
  }

  Future<void> _toggleLessonDone(String id) async {
    QalbeNativeBridge.playSound('toggle');
    setState(() {
      if (_completedLessons.contains(id)) {
        _completedLessons.remove(id);
      } else {
        _completedLessons.add(id);
      }
    });
    final prefs = await QalbeNativeBridge.getPrefs();
    await prefs.setStringList(_kCoursePrefsKey, _completedLessons.toList());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.t('namaz_guide_title'),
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
                      child: AnimatedIslamicPatternOverlay(color: Color(0x48FFFFFF), duration: Duration(seconds: 24)),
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
                                QalbeLocaleService.tr('ওযু, রাকাত, দোয়া, ১৬ পাঠের কোর্স, মাসআলা ও বিজ্ঞান', 'Wudu, Rakats, Duas, 16-Lesson Course, Masala & Science'),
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
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildTabChip(isDark, 0, QalbeLocaleService.tr('ওযু ও গোসল', 'Wudu & Ghusl'), Icons.water_drop_rounded),
                _buildTabChip(isDark, 1, QalbeLocaleService.tr('রাকাত তালিকা', 'Rakat Table'), Icons.view_list_rounded),
                _buildTabChip(isDark, 2, QalbeLocaleService.tr('নামাজের দোয়া', 'Namaz Duas'), Icons.menu_book_rounded),
                _buildTabChip(isDark, 3, QalbeLocaleService.tr('পূর্ণ কোর্স (১৬)', 'Course (16)'), Icons.school_rounded),
                _buildTabChip(isDark, 4, QalbeLocaleService.tr('মাসআলা লাইব্রেরি', 'Masala'), Icons.balance_rounded),
                _buildTabChip(isDark, 5, QalbeLocaleService.tr('বিজ্ঞান ও শিক্ষা', 'Science'), Icons.psychology_rounded),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: _buildActiveSection(context, isDark),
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
                      child: Text(QalbeLocaleService.formatDigits(i), style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w900, color: QalbePalette.cyan)),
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

  Widget _buildTabChip(bool isDark, int idx, String label, IconData icon) {
    final active = _section == idx;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (active) return;
          QalbeNativeBridge.playSound('toggle');
          setState(() => _section = idx);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active ? QalbePalette.emerald : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? QalbePalette.emerald : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: active ? Colors.white : (isDark ? QalbePalette.darkMuted : QalbePalette.emerald)),
              const SizedBox(width: 6),
              Text(
                label,
                style: qalbeBnStyle(
                  fontSize: 12.2,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w700,
                  color: active ? Colors.white : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActiveSection(BuildContext context, bool isDark) {
    switch (_section) {
      case 0: return _buildWuduGuide(isDark);
      case 1: return _buildRakatTable(isDark);
      case 2: return _buildNamazDuas(context, isDark);
      case 3: return _buildSalahCourse(context, isDark);
      case 4: return _buildMasalaLibrary(isDark);
      case 5: return _buildSalahScience(context, isDark);
      default: return _buildWuduGuide(isDark);
    }
  }

  Widget _buildCompanionQuickLinks(BuildContext context, bool isDark) {
    final links = [
      (QalbeLocaleService.tr('কিবলা', 'Qibla'), Icons.explore_rounded, QalbePalette.cyan, const QiblaCompassScreen()),
      (QalbeLocaleService.tr('যিকির', 'Dhikr'), Icons.auto_awesome_rounded, QalbePalette.emerald, const NamazZikrScreen()),
      (QalbeLocaleService.tr('জানাজা', 'Janazah'), Icons.volunteer_activism_rounded, QalbePalette.violet, const JanazahGuideScreen()),
      (QalbeLocaleService.tr('রিমাইন্ডার', 'Alerts'), Icons.notifications_active_rounded, QalbePalette.royalBlue, const SmartReminderCenterScreen()),
    ];
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(13),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(QalbeLocaleService.tr('সালাত সহায়ক টুলসমূহ', 'Related Prayer Tools'), style: qalbeBnStyle(fontSize: 13.2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 9),
          Row(
            children: links.map((l) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.push(context, MaterialPageRoute(builder: (_) => l.$4));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    decoration: BoxDecoration(color: l.$3.withValues(alpha: isDark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(12)),
                    child: Column(children: [
                      Icon(l.$2, size: 19, color: l.$3),
                      const SizedBox(height: 4),
                      FittedBox(fit: BoxFit.scaleDown, child: Text(l.$1, maxLines: 1, style: qalbeBnStyle(fontSize: 10.6, fontWeight: FontWeight.w800))),
                    ]),
                  ),
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSalahCourse(BuildContext context, bool isDark) {
    final isBn = QalbeLocaleService.isBengali;
    final total = kSalahCourseLessons.length;
    final done = _completedLessons.length;
    final progress = total > 0 ? (done / total).clamp(0.0, 1.0) : 0.0;
    return [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.35)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.school_rounded, color: QalbePalette.emerald, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(QalbeLocaleService.tr('সম্পূর্ণ সালাত কোর্স (${QalbeLocaleService.formatDigits(done)}/${QalbeLocaleService.formatDigits(total)})', 'Complete Salah Course ($done/$total)'), style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900))),
          ]),
          const SizedBox(height: 7),
          QalbeReadingProgressBar(progress: progress, color: QalbePalette.emerald),
          const SizedBox(height: 5),
          Text(QalbeLocaleService.tr('১৬টি ধারাবাহিক পাঠ। অগ্রগতি ১০০% অফলাইনে ফোনে সংরক্ষিত থাকে।', '16 structured lessons. Progress is saved 100% offline.'), style: qalbeBnStyle(fontSize: 11.4, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
        ]),
      ),
      const SizedBox(height: 10),
      ...kSalahCourseLessons.asMap().entries.map((entry) {
        final idx = entry.key;
        final lesson = entry.value;
        final isExpanded = _expandedLesson == idx;
        final isDone = _completedLessons.contains(lesson.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: qalbeCardDecoration(isDark, accentBorder: isDone ? QalbePalette.emerald.withValues(alpha: 0.48) : null),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            InkWell(
              onTap: () { QalbeNativeBridge.playSound('click'); setState(() => _expandedLesson = isExpanded ? -1 : idx); },
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(color: (isDone ? QalbePalette.emerald : QalbePalette.royalBlue).withValues(alpha: isDark ? 0.25 : 0.14), borderRadius: BorderRadius.circular(10)),
                    alignment: Alignment.center,
                    child: isDone ? const Icon(Icons.check_rounded, size: 18, color: QalbePalette.emerald) : Text(QalbeLocaleService.formatDigits(lesson.number), style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(isBn ? lesson.titleBn : lesson.titleEn, style: qalbeBnStyle(fontSize: 13.8, fontWeight: FontWeight.w900)),
                    Text(isBn ? lesson.summaryBn : lesson.summaryEn, maxLines: isExpanded ? 4 : 1, overflow: TextOverflow.ellipsis, style: qalbeBnStyle(fontSize: 11.4, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
                  ])),
                  Icon(isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                ]),
              ),
            ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 0, 13, 13),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Divider(height: 12),
                  ...lesson.keyPointsBn.map((pt) => Padding(padding: const EdgeInsets.only(bottom: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Padding(padding: EdgeInsets.only(top: 7), child: Icon(Icons.circle, size: 6, color: QalbePalette.emerald)), const SizedBox(width: 8), Expanded(child: Text(pt, style: qalbeBnStyle(fontSize: 12.6, height: 1.48)))]))),
                  const SizedBox(height: 4),
                  Container(width: double.infinity, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: isDark ? const Color(0xFF102438) : const Color(0xFFF0F9FF), borderRadius: BorderRadius.circular(10)), child: Text('${QalbeLocaleService.tr("দলিল", "Reference")}: ${lesson.evidenceRef}', style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w800, color: QalbePalette.royalBlue))),
                  if (lesson.madhhabNoteBn != null) ...[
                    const SizedBox(height: 7),
                    Container(width: double.infinity, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: isDark ? const Color(0xFF1F223D) : const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(10)), child: Text('মাযহাবগত নোট: ${lesson.madhhabNoteBn}', style: qalbeBnStyle(fontSize: 11.2, height: 1.4, color: isDark ? QalbePalette.brightViolet : QalbePalette.violet))),
                  ],
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: QalbeSecondaryButton(label: isDone ? QalbeLocaleService.tr('সম্পন্ন হয়েছে ✓', 'Completed ✓') : QalbeLocaleService.tr('পাঠ সম্পন্ন চিহ্নিত করুন', 'Mark Complete'), icon: isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: QalbePalette.emerald, onTap: () => _toggleLessonDone(lesson.id))),
                ]),
              ),
          ]),
        );
      }),
      _buildCompanionQuickLinks(context, isDark),
    ];
  }

  List<Widget> _buildMasalaLibrary(bool isDark) {
    final isBn = QalbeLocaleService.isBengali;
    final categories = salahMasalaCategories;
    final results = searchSalahMasala(_masalaQuery, categoryBn: _masalaCategory.isEmpty ? null : _masalaCategory);
    return [
      Container(
        padding: const EdgeInsets.all(13),
        decoration: qalbeCardDecoration(isDark),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(QalbeLocaleService.tr('সার্চযোগ্য সালাত মাসআলা লাইব্রেরি', 'Searchable Salah Masala Library'), style: qalbeBnStyle(fontSize: 14.2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(QalbeLocaleService.tr('সকল স্বীকৃত মাযহাবের প্রতি সম্মান রেখে ভারসাম্যপূর্ণ উত্তর। এটি ফতোয়ার বিকল্প নয়।', 'Balanced answers across recognized madhhabs. Not a formal fatwa.'), style: qalbeBnStyle(fontSize: 11.4, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
          const SizedBox(height: 10),
          TextField(
            controller: _masalaSearchCtrl,
            onChanged: (v) => setState(() => _masalaQuery = v),
            decoration: InputDecoration(
              hintText: QalbeLocaleService.tr('প্রশ্ন, দলিল বা বিষয় খুঁজুন...', 'Search topic, ruling, or ref...'),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _masalaQuery.isNotEmpty ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: () { _masalaSearchCtrl.clear(); setState(() => _masalaQuery = ''); }) : null,
              filled: true, fillColor: isDark ? const Color(0xFF0A1926) : const Color(0xFFF1F5F9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(height: 34, child: ListView(scrollDirection: Axis.horizontal, children: [_buildMasalaCatChip(isDark, '', QalbeLocaleService.tr('সব', 'All')), ...categories.map((c) => _buildMasalaCatChip(isDark, c, c))])),
        ]),
      ),
      const SizedBox(height: 10),
      if (results.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(vertical: 28), child: Center(child: Text(QalbeLocaleService.tr('কোনো মিল পাওয়া যায়নি।', 'No matching masala found.'), style: qalbeBnStyle(fontSize: 13, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted))))
      else
        ...results.map((m) => Container(
          margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.all(14), decoration: qalbeCardDecoration(isDark),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isBn ? m.categoryBn : m.categoryEn, style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: QalbePalette.cyan)),
            const SizedBox(height: 3),
            Text(isBn ? m.questionBn : m.questionEn, style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900, height: 1.38)),
            const SizedBox(height: 7),
            Container(width: double.infinity, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08), borderRadius: BorderRadius.circular(11)), child: Text('${QalbeLocaleService.tr("সংক্ষিপ্ত উত্তর", "Short Answer")}: ${isBn ? m.shortAnswerBn : m.shortAnswerEn}', style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.44))),
            const SizedBox(height: 8),
            Text(m.detailedBn, style: qalbeBnStyle(fontSize: 12.4, height: 1.5)),
            const SizedBox(height: 7),
            Text('${QalbeLocaleService.tr("দলিল", "Evidence")}: ${m.evidenceRef} (${m.evidenceGradeBn})', style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w800, color: QalbePalette.royalBlue)),
            const SizedBox(height: 6),
            Container(width: double.infinity, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: isDark ? const Color(0xFF1F223D) : const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(10)), child: Text('মাযহাবগত ভারসাম্য: ${m.madhhabBalanceBn}', style: qalbeBnStyle(fontSize: 11.3, height: 1.42, color: isDark ? QalbePalette.brightViolet : QalbePalette.violet))),
          ]),
        )),
    ];
  }

  Widget _buildMasalaCatChip(bool isDark, String value, String label) {
    final active = _masalaCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () { QalbeNativeBridge.playSound('toggle'); setState(() => _masalaCategory = value); },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(color: active ? QalbePalette.royalBlue : (isDark ? const Color(0xFF112639) : const Color(0xFFEFF6FF)), borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.center,
          child: Text(label, style: qalbeBnStyle(fontSize: 11.4, fontWeight: FontWeight.w800, color: active ? Colors.white : (isDark ? QalbePalette.darkInk : QalbePalette.royalBlue))),
        ),
      ),
    );
  }

  List<Widget> _buildSalahScience(BuildContext context, bool isDark) {
    final isBn = QalbeLocaleService.isBengali;
    return [
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: isDark ? const Color(0xFF102438) : const Color(0xFFF0F9FF), borderRadius: BorderRadius.circular(14), border: Border.all(color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.4 : 0.22))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline_rounded, size: 19, color: isDark ? const Color(0xFF7DD3FC) : QalbePalette.royalBlue),
          const SizedBox(width: 9),
          Expanded(child: Text(QalbeLocaleService.tr(kSalahScienceDisclaimerBn, kSalahScienceDisclaimerEn), style: qalbeBnStyle(fontSize: 11.5, height: 1.44, fontWeight: FontWeight.w600, color: isDark ? const Color(0xFFE0F2FE) : const Color(0xFF0C4A6E)))),
        ]),
      ),
      const SizedBox(height: 12),
      ...kSalahScienceItems.map((s) => Container(
        margin: const EdgeInsets.only(bottom: 11), padding: const EdgeInsets.all(14), decoration: qalbeCardDecoration(isDark),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.aspectBn, style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: QalbePalette.emerald)),
          const SizedBox(height: 3),
          Text(isBn ? s.titleBn : s.titleEn, style: qalbeBnStyle(fontSize: 14.2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(isBn ? s.summaryBn : s.summaryEn, style: qalbeBnStyle(fontSize: 12.6, height: 1.5)),
          const SizedBox(height: 6),
          Text(s.sourceNote, style: qalbeBnStyle(fontSize: 11, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted)),
        ]),
      )),
      _buildCompanionQuickLinks(context, isDark),
    ];
  }
}
