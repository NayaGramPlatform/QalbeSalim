import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class _RuqyahEntry {
  final String titleBn;
  final String titleEn;
  final String arabic;
  final String pronBn;
  final String pronEn;
  final String meaningBn;
  final String meaningEn;
  final String ref;

  const _RuqyahEntry({
    required this.titleBn,
    required this.titleEn,
    required this.arabic,
    required this.pronBn,
    required this.pronEn,
    required this.meaningBn,
    required this.meaningEn,
    required this.ref,
  });
}

class RuqyahShariyyahScreen extends StatefulWidget {
  const RuqyahShariyyahScreen({super.key});

  @override
  State<RuqyahShariyyahScreen> createState() => _RuqyahShariyyahScreenState();
}

class _RuqyahShariyyahScreenState extends State<RuqyahShariyyahScreen> {
  int _tab = 0; // 0: Method & Warnings, 1: Quranic Ayahs, 2: Masnoon Duas

  static const List<_RuqyahEntry> _quranAyahs = [
    _RuqyahEntry(
      titleBn: 'সূরা আল-ফাতিহা (শ্রেষ্ঠ রুকইয়াহ — সূরা শিফা)',
      titleEn: 'Surah Al-Fatiha (The Greatest Ruqyah)',
      arabic:
          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
      pronBn:
          'বিসমিল্লা-হির রাহমা-নির রাহীম। আলহামদু লিল্লা-হি রাব্বিল আ-লামীন। আররাহমা-নির রাহীম। মা-লিকি ইয়াওমিদ্দীন। ইয়্যা-কা না‘বুদু ওয়া ইয়্যা-কা নাস্তা‘ঈন। ইহদিনাস সিরা-ত্বাল মুস্তাক্বীম। সিরা-ত্বাল্লাযীনা আন‘আমতা আলাইহিম, গাইরিল মাগদূবি আলাইহিম ওয়ালাদ্দ-ল্লীন।',
      pronEn:
          'Bismillahir-Rahmanir-Rahim. Al-hamdu lillahi Rabbil-Alamin. Ar-Rahmanir-Rahim. Maliki Yawmid-Din. Iyyaka na‘budu wa iyyaka nasta‘in. Ihdinas-Siratal-Mustaqim. Siratal-ladhina an‘amta ‘alayhim ghayril-maghdubi ‘alayhim wa lad-dallin.',
      meaningBn:
          'সকল প্রশংসা বিশ্বজগতের প্রতিপালক আল্লাহর জন্য। আমরা কেবল আপনারই ইবাদত করি এবং কেবল আপনারই সাহায্য চাই। আমাদের সরল পথ দেখান।',
      meaningEn:
          'All praise belongs to Allah, Lord of the worlds. You alone we worship and You alone we ask for help. Guide us to the straight path.',
      ref: 'সূরা আল-ফাতিহা ১:১–৭ · সহীহ বুখারী ৫৭৩৬',
    ),
    _RuqyahEntry(
      titleBn: 'আয়াতুল কুরসী (জিন-শয়তান ও অনিষ্ট থেকে পূর্ণ সুরক্ষা)',
      titleEn: 'Ayatul Kursi (Complete Shield of Protection)',
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      pronBn:
          'আল্লা-হু লা ইলা-হা ইল্লা হুওয়াল হাইয়্যুল ক্বাইয়্যূম। লা তা’খুযুহু সিনাতুঁও ওয়ালা নাওম। লাহু মা ফিস সামা-ওয়া-তি ওয়ামা ফিল আর্দ... ওয়াসিআ কুরসিয়্যুহুস সামা-ওয়া-তি ওয়াল আর্দ, ওয়ালা ইয়াঊদুহু হিফযুহুমা ওয়াহুওয়াল আলিয়্যুল আযীম।',
      pronEn:
          'Allahu la ilaha illa Huwal-Hayyul-Qayyum. La ta’khudhuhu sinatun wa la nawm... Wasi‘a kursiyyuhus-samawati wal-ard, wa la ya’uduhu hifzuhuma wa Huwal-Aliyyul-Azim.',
      meaningBn:
          'আল্লাহ ছাড়া কোনো সত্য উপাস্য নেই, তিনি চিরঞ্জীব ও সর্বসত্তার ধারক। তাঁকে তন্দ্রা বা নিদ্রা স্পর্শ করে না। তাঁর কুরসী আসমান ও জমিন পরিব্যাপ্ত।',
      meaningEn:
          'Allah — there is no deity worthy of worship except Him, the Ever-Living, Sustainer of all existence. Neither drowsiness nor sleep overtakes Him.',
      ref: 'সূরা আল-বাকারা ২:২৫৫ · সহীহ বুখারী ২৩১১',
    ),
    _RuqyahEntry(
      titleBn: 'সূরা আল-বাকারার শেষ দুই আয়াত (রাতের পূর্ণ যথেষ্টতা)',
      titleEn: 'Last 2 Ayahs of Surah Al-Baqarah',
      arabic:
          'آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ... رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا... وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
      pronBn:
          'আ-মানার রাসূলু বিমা উনযিলা ইলাইহি মির রাব্বিহী ওয়াল মু’মিনূন... রাব্বানা লা তুআ-খিযনা ইন নাসীনা আও আখত্বা’না... ওয়া‘ফু আন্না ওয়াগফির লানা ওয়ারহামনা আনতা মাওলা-না ফানসুরনা আলাল ক্বাওমিল কা-ফিরীন।',
      pronEn:
          'Amanar-Rasulu bima unzila ilayhi min Rabbihi wal-mu’minun... Rabbana la tu’akhidhna in nasina aw akhta’na... Wa‘fu ‘anna waghfir lana warhamna, Anta Mawlana fansurna ‘alal-qawmil-kafirin.',
      meaningBn:
          'হে আমাদের রব! আমরা ভুলে গেলে বা ভুল করলে আমাদের পাকড়াও করবেন না। আমাদের ক্ষমা করুন, মার্জনা করুন ও দয়া করুন। যে ব্যক্তি রাতে এই দুই আয়াত পড়ে, তা তার জন্য যথেষ্ট হয়।',
      meaningEn:
          'Our Lord, do not impose blame upon us if we forget or err. Pardon us, forgive us, and have mercy upon us. Whoever recites these two verses at night, they will suffice him.',
      ref: 'সূরা আল-বাকারা ২:২৮৫–২৮৬ · সহীহ বুখারী ৫০০৯',
    ),
    _RuqyahEntry(
      titleBn: 'তিন কুল — সূরা ইখলাস, ফালাক ও নাস (প্রতিটি ৩ বার)',
      titleEn: 'The Three Quls (Al-Ikhlas, Al-Falaq, An-Nas — 3x Each)',
      arabic:
          'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
      pronBn:
          '১) ক্বুল হুওয়াল্লা-হু আহাদ (পূর্ণ সূরা ৩ বার) · ২) ক্বুল আ‘ঊযু বিরাব্বিল ফালাক্ব (পূর্ণ সূরা ৩ বার) · ৩) ক্বুল আ‘ঊযু বিরাব্বিন না-স (পূর্ণ সূরা ৩ বার) পড়ে দুই হাতে ফুঁ দিয়ে পুরো শরীরে বুলিয়ে নিন।',
      pronEn:
          'Recite Surah Al-Ikhlas (112), Al-Falaq (113), and An-Nas (114) three times each, blow gently into your cupped palms, and wipe over your head, face, and body.',
      meaningBn:
          'নবীজি ﷺ অসুস্থ হলে এবং প্রতি রাতে ঘুমানোর আগে তিন কুল পড়ে হাতে ফুঁ দিয়ে নিজের শরীরে বুলিয়ে নিতেন।',
      meaningEn:
          'Whenever the Prophet ﷺ felt unwell or before sleep, he recited the Mu‘awwidhat, blew into his palms, and wiped over himself.',
      ref: 'সূরা ১১২, ১১৩, ১১৪ · সহীহ বুখারী ৫০১৬',
    ),
    _RuqyahEntry(
      titleBn: 'কুরআনের শিফা ও আরোগ্যের আয়াতসমূহ',
      titleEn: 'Quranic Verses of Spiritual & Physical Healing',
      arabic:
          'وَنُنَزِّلُ مِنَ الْقُرْآنِ مَا هُوَ شِفَاءٌ وَرَحْمَةٌ لِلْمُؤْمِنِينَ ۝ وَإِذَا مَرِضْتُ فَهُوَ يَشْفِينِ ۝ قُلْ هُوَ لِلَّذِينَ آمَنُوا هُدًى وَشِفَاءٌ',
      pronBn:
          'ওয়া নুনাযযিলু মিনাল ক্বুরআ-নি মা হুওয়া শিফা-উঁও ওয়া রাহমাতুল লিল মু’মিনীন। ওয়া ইযা মারিদতু ফাহুওয়া ইয়াশফীন। ক্বুল হুওয়া লিল্লাযীনা আ-মানূ হুদাওঁ ওয়া শিফা-।',
      pronEn:
          'Wa nunazzilu minal-Qur’ani ma huwa shifa’un wa rahmatul-lil-mu’minin. Wa idha maridtu fahuwa yashfin. Qul huwa lilladhina amanu hudan wa shifa’.',
      meaningBn:
          'আর আমি কুরআনে এমন বিষয় নাযিল করি যা মুমিনদের জন্য আরোগ্য ও রহমত। আর যখন আমি অসুস্থ হই, তখন তিনিই (আল্লাহ) আমাকে সুস্থতা দান করেন।',
      meaningEn:
          'We send down in the Quran that which is healing and mercy for the believers. And when I am ill, it is He alone who cures me.',
      ref: 'সূরা ইসরা ১৭:৮২ · সূরা শুআরা ২৬:৮০ · সূরা ফুসসিলাত ৪১:৪৪',
    ),
  ];

  static const List<_RuqyahEntry> _masnoonDuas = [
    _RuqyahEntry(
      titleBn: '১. অসুস্থ ব্যক্তির ওপর হাত রেখে নবীজির ﷺ দোয়া',
      titleEn: '1. Prophetic Ruqyah for Any Illness',
      arabic:
          'أَذْهِبِ الْبَأْسَ رَبَّ النَّاسِ، اشْفِ وَأَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ، شِفَاءً لَا يُغَادِرُ سَقَمًا',
      pronBn:
          'আযহিবিল বা’সা রাব্বান না-স, ইশফি ওয়া আনতাশ শা-ফী, লা শিফা-আ ইল্লা শিফা-উকা, শিফা-আন লা ইউগা-দিরু সাক্বামা।',
      pronEn:
          'Adhhibil-ba’sa Rabban-nas, ishfi wa Antash-Shafi, la shifa’a illa shifa’uka, shifa’an la yughadiru saqama.',
      meaningBn:
          'হে মানুষের প্রতিপালক! কষ্ট দূর করে দিন, আরোগ্য দান করুন — আপনিই একমাত্র আরোগ্যদাতা। আপনার আরোগ্য ছাড়া কোনো আরোগ্য নেই; এমন আরোগ্য দিন যা কোনো রোগ অবশিষ্ট রাখবে না।',
      meaningEn:
          'Remove the hardship, O Lord of mankind, and grant healing — You are the Healer. There is no cure except Yours, a cure that leaves behind no illness.',
      ref: 'সহীহ বুখারী · ৫৭৪৩ · সহীহ মুসলিম · ২১৯১',
    ),
    _RuqyahEntry(
      titleBn: '২. জিবরীল (আ.)-এর রুকইয়াহ (বদনজর, হিংসা ও সকল রোগে)',
      titleEn: '2. Jibreel’s Ruqyah (Evil Eye, Envy & All Harm)',
      arabic:
          'بِسْمِ اللَّهِ أَرْقِيكَ، مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ، مِنْ شَرِّ كُلِّ نَفْسٍ أَوْ عَيْنِ حَاسِدٍ، اللَّهُ يَشْفِيكَ، بِسْمِ اللَّهِ أَرْقِيكَ',
      pronBn:
          'বিসমিল্লা-হি আরক্বীকা, মিন কুল্লি শাইইন ইউ’যীকা, মিন শার্রি কুল্লি নাফসিন আও আইনি হা-সিদ, আল্লা-হু ইয়াশফীকা, বিসমিল্লা-হি আরক্বীকা।',
      pronEn:
          'Bismillahi arqika, min kulli shay’in yu’dhika, min sharri kulli nafsin aw ‘ayni hasid, Allahu yashfika, bismillahi arqika.',
      meaningBn:
          'আল্লাহর নামে আপনাকে ঝাড়ফুঁক করছি — আপনাকে কষ্ট দেয় এমন প্রতিটি বিষয়, প্রতিটি আত্মা ও হিংসুকের বদনজরের অনিষ্ট থেকে। আল্লাহ আপনাকে সুস্থ করুন।',
      meaningEn:
          'In the Name of Allah I perform Ruqyah for you from everything that harms you, from the evil of every soul or envious eye. May Allah heal you.',
      ref: 'সহীহ মুসলিম · ২১৮৬',
    ),
    _RuqyahEntry(
      titleBn: '৩. শরীরের ব্যথার স্থানে হাত রেখে দোয়া (বিসমিল্লাহ ৩x + ৭x)',
      titleEn: '3. Placing Hand on Area of Pain (3x + 7x)',
      arabic:
          'بِسْمِ اللَّهِ (৩ বার) — أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ (৭ বার)',
      pronBn:
          'ব্যথার জায়গায় ডান হাত রেখে ৩ বার "বিসমিল্লাহ", এরপর ৭ বার পড়ুন: আ‘ঊযু বিল্লা-হি ওয়া ক্বুদরাতিহী মিন শার্রি মা আজিদু ওয়া উহা-যির।',
      pronEn:
          'Place your right hand over the painful spot, say "Bismillah" 3 times, then recite 7 times: A‘udhu billahi wa qudratihi min sharri ma ajidu wa uhadhir.',
      meaningBn:
          'আমি যে ব্যথা অনুভব করছি এবং যার আশঙ্কা করছি তার অনিষ্ট থেকে আল্লাহ ও তাঁর মহাশক্তির আশ্রয় প্রার্থনা করছি।',
      meaningEn:
          'I seek refuge in Allah and His Might from the evil of what I feel and what I fear.',
      ref: 'সহীহ মুসলিম · ২২০২',
    ),
    _RuqyahEntry(
      titleBn: '৪. শিশু ও সন্তানদের বদনজর ও অনিষ্ট থেকে সুরক্ষার দোয়া',
      titleEn: '4. Protection of Children from Evil Eye & Harm',
      arabic:
          'أُعِيذُكُمَا بِكَلِمَاتِ اللَّهِ التَّامَّةِ، مِنْ كُلِّ شَيْطَانٍ وَهَامَّةٍ، وَمِنْ كُلِّ عَيْنٍ لَامَّةٍ',
      pronBn:
          'উ‘ঈযুকুমা (এক শিশুর জন্য: উ‘ঈযুকা/উ‘ঈযুকি) বিকালিমা-তিল্লা-হিত তা-ম্মাতি, মিন কুল্লি শাইত্বা-নিন ওয়া হা-ম্মাতিন, ওয়া মিন কুল্লি আইনিন লা-ম্মাহ।',
      pronEn:
          'U‘idhukuma (single boy: U‘idhuka / girl: U‘idhuki) bi-kalimatillahit-tammah, min kulli shaytanin wa hammah, wa min kulli ‘aynin lammah.',
      meaningBn:
          'আমি তোমাদেরকে আল্লাহর পরিপূর্ণ বাণীসমূহের আশ্রয়ে দিচ্ছি — প্রতিটি শয়তান, বিষাক্ত প্রাণী ও ক্ষতিকর বদনজর থেকে। (নবীজি ﷺ হাসান-হুসাইন রা.-এর জন্য এটি পড়তেন।)',
      meaningEn:
          'I seek protection for you in the perfect words of Allah from every devil, poisonous creature, and every harmful evil eye.',
      ref: 'সহীহ বুখারী · ৩৩৭১',
    ),
    _RuqyahEntry(
      titleBn: '৫. সকল অনিষ্ট থেকে সর্বাত্মক সুরক্ষা (সকাল-সন্ধ্যা ৩x)',
      titleEn: '5. Universal Shield Against Sudden Harm (3x)',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      pronBn:
          'বিসমিল্লা-হিল্লাযী লা ইয়াদুররু মা‘আসমিহী শাইউন ফিল আরদি ওয়ালা ফিস সামা-ই ওয়া হুওয়াস সামী‘উল আলীম।',
      pronEn:
          'Bismillahil-ladhi la yadurru ma‘asmihi shay’un fil-ardi wa la fis-sama’i wa Huwas-Sami‘ul-Alim.',
      meaningBn:
          'সেই আল্লাহর নামে যার নামের বরকতে আসমান ও জমিনের কোনো কিছুই ক্ষতি করতে পারে না; তিনি সর্বশ্রোতা ও সর্বজ্ঞ।',
      meaningEn:
          'In the Name of Allah, with whose Name nothing on earth or in heaven can cause harm; He is All-Hearing, All-Knowing.',
      ref: 'সুনানে আবু দাউদ · ৫০৮৮ · জামে তিরমিযী · ৩৩৮৮',
    ),
    _RuqyahEntry(
      titleBn: '৬. নতুন স্থানে বা ভয়ের সময় সুরক্ষার দোয়া',
      titleEn: '6. Protection Against Created Harm Anywhere',
      arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      pronBn: 'আ‘ঊযু বিকালিমা-তিল্লা-হিত তা-ম্মা-তি মিন শার্রি মা খালাক্ব।',
      pronEn: 'A‘udhu bi-kalimatillahit-tammati min sharri ma khalaq.',
      meaningBn: 'আমি আল্লাহর পরিপূর্ণ বাণীসমূহের মাধ্যমে তাঁর সকল সৃষ্টির অনিষ্ট থেকে আশ্রয় চাই।',
      meaningEn: 'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      ref: 'সহীহ মুসলিম · ২৭০৮',
    ),
  ];

  void _copy(BuildContext context, _RuqyahEntry item) {
    QalbeNativeBridge.playSound('click');
    Clipboard.setData(ClipboardData(
      text: '${item.arabic}\n\n${QalbeLocaleService.isBengali ? item.meaningBn : item.meaningEn}\n(${item.ref})',
    ));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: QalbePalette.emerald,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          QalbeLocaleService.t('copied_to_clipboard'),
          style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, __, ___) => Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                QalbeLocaleService.t('ruqyah_title'),
                style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16.5),
              ),
              Text(
                QalbeLocaleService.t('ruqyah_sub'),
                style: qalbeBnStyle(
                  fontSize: 11,
                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                ),
              ),
            ],
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 14),
              child: Center(
                child: Text(
                  'الرُّقْيَةُ الشَّرْعِيَّةُ',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: QalbePalette.emerald,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            // Editorial Hero Banner
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF065F46), Color(0xFF0F766E), Color(0xFF0369A1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: QalbePalette.emerald.withValues(alpha: 0.24),
                      blurRadius: 16,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.34,
                        child: Image.asset(
                          'assets/images/ruqyah_shariyyah_hero.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF064E3B).withValues(alpha: 0.85),
                              const Color(0xFF0F766E).withValues(alpha: 0.70),
                              const Color(0xFF0A4D8C).withValues(alpha: 0.78),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '🛡️ ${QalbeLocaleService.t('ruqyah_badge')}',
                              style: qalbeBnStyle(
                                color: const Color(0xFFFEF08A),
                                fontSize: 11.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'وَنُنَزِّلُ مِنَ الْقُرْآنِ مَا هُوَ شِفَاءٌ وَرَحْمَةٌ لِّلْمُؤْمِنِينَ',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            QalbeLocaleService.t('ruqyah_verse_meaning'),
                            textAlign: TextAlign.center,
                            style: qalbeBnStyle(
                              color: const Color(0xFFCCFBF1),
                              fontSize: 12.2,
                              fontWeight: FontWeight.w700,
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

            // 3 High-Contrast Tabs
            Row(
              children: [
                _tabBtn(0, QalbeLocaleService.t('ruqyah_tab_rules'), isDark),
                const SizedBox(width: 8),
                _tabBtn(1, QalbeLocaleService.t('ruqyah_tab_ayahs'), isDark),
                const SizedBox(width: 8),
                _tabBtn(2, QalbeLocaleService.t('ruqyah_tab_duas'), isDark),
              ],
            ),

            const SizedBox(height: 14),

            if (_tab == 0) ..._buildMethodAndWarnings(isDark, isBn),
            if (_tab == 1) ..._quranAyahs.map((e) => _buildEntryCard(context, e, QalbePalette.royalBlue, isDark, isBn)),
            if (_tab == 2) ..._masnoonDuas.map((e) => _buildEntryCard(context, e, QalbePalette.emerald, isDark, isBn)),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(int idx, String label, bool isDark) {
    final active = _tab == idx;
    return Expanded(
      child: InkWell(
        onTap: () {
          QalbeNativeBridge.playSound('click');
          setState(() => _tab = idx);
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(colors: [Color(0xFF059669), Color(0xFF0D9488)])
                : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: active ? 1.5 : 1.2,
              color: active
                  ? QalbePalette.emerald
                  : (isDark ? QalbePalette.darkBorder : const Color(0xFFBBD3EB)),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: qalbeBnStyle(
                fontSize: 12.6,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.emerald),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMethodAndWarnings(bool isDark, bool isBn) {
    final steps = isBn
        ? [
            'ওযু করে পবিত্র অবস্থায়, একমাত্র আল্লাহর ওপর পূর্ণ তাওয়াক্কুল (ভরসা) নিয়ে শুরু করুন।',
            'সূরা আল-ফাতিহা, আয়াতুল কুরসী, সূরা বাকারার শেষ দুই আয়াত এবং তিন কুল (ইখলাস, ফালাক, নাস) পাঠ করুন।',
            'পড়ে দুই হাতের তালুতে হালকা ফুঁ দিয়ে পুরো শরীরে (মাথা, মুখ ও বুকে) বুলিয়ে নিন অথবা রোগীর ওপর ফুঁ দিন।',
            'পানিতে সূরা ফাতিহা ও তিন কুল পড়ে ফুঁ দিয়ে পান করা ও গোসল করা সালাফদের আমল দ্বারা প্রমাণিত।',
            'রুকইয়াহ আধুনিক চিকিৎসার বিকল্প নয় — বৈধ চিকিৎসা গ্রহণের পাশাপাশি রুকইয়াহ ও দোয়া চালিয়ে যান।',
            'প্রতিদিন পাঁচ ওয়াক্ত নামাজ, সকাল-সন্ধ্যার মাসনুন যিকির ও ঘরে সূরা বাকারা তেলাওয়াত সবচেয়ে বড় সুরক্ষা।',
          ]
        : [
            'Perform Wudu and begin with complete Tawakkul (reliance) in Allah alone as the True Healer.',
            'Recite Surah Al-Fatiha, Ayatul Kursi, the last two verses of Al-Baqarah, and the Three Quls.',
            'Blow gently into your cupped palms and wipe over the head, face, and body (or over the ill person).',
            'Reciting over clean drinking water and drinking/washing with it is reported from righteous predecessors.',
            'Ruqyah complements — never replaces — proper medical treatment; combine sound medicine with sincere Dua.',
            'Five daily prayers, morning/evening Adhkar, and reciting Surah Al-Baqarah at home form the strongest shield.',
          ];

    final avoid = isBn
        ? [
            'গণক, জ্যোতিষী, জাদুকর বা "জিন হাজিরকারী" ভণ্ড তান্ত্রিকের কাছে যাওয়া সম্পূর্ণ হারাম।',
            'শিরকি কথা, অর্থহীন মন্ত্র, অজানা ভাষার তাবিজ-নকশা বা কড়ি-তাগা ব্যবহার করা থেকে বিরত থাকুন।',
            'পশুর রক্ত, কবরের মাটি বা কুসংস্কারাচ্ছন্ন কোনো চিকিৎসা গ্রহণ করা জায়েয নয়।',
            'তাবিজ ঝুলানোর বদলে নিজে কুরআন ও সহীহ দোয়া পড়ে ফুঁ দেওয়াই সুন্নাহসম্মত ও সবচেয়ে নিরাপদ।',
          ]
        : [
            'Visiting fortune-tellers, magicians, or sorcerers is strictly forbidden in Islam.',
            'Avoid amulets (taweez) with unknown symbols, shirk invocations, or unintelligible spells.',
            'Avoid all superstitious rituals; healing belongs strictly to Allah through halal means.',
            'Direct Quranic recitation and authentic Prophetic Duas are the purest and safest Sunnah path.',
          ];

    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: qalbeCardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_rounded, color: QalbePalette.emerald, size: 21),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isBn ? 'সহীহ সুন্নাহ অনুযায়ী রুকইয়াহ করার পদ্ধতি' : 'Authentic Sunnah Method of Ruqyah',
                    style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: QalbePalette.emerald.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        toBnDigits(i + 1),
                        style: qalbeBnStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: QalbePalette.emerald),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(steps[i], style: qalbeBnStyle(fontSize: 13.1, height: 1.48)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B1418) : const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE11D48).withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.gpp_bad_rounded, color: Color(0xFFE11D48), size: 21),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isBn ? 'যা থেকে অবশ্যই বেঁচে থাকবেন' : 'Strictly Avoid (Shirk & Superstition)',
                    style: qalbeBnStyle(fontSize: 15, fontWeight: FontWeight.w900, color: const Color(0xFFE11D48)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final w in avoid)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(Icons.close_rounded, size: 15, color: Color(0xFFE11D48)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(w, style: qalbeBnStyle(fontSize: 12.8, height: 1.46)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _buildEntryCard(
    BuildContext context,
    _RuqyahEntry item,
    Color accent,
    bool isDark,
    bool isBn,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isBn ? item.titleBn : item.titleEn,
                  style: qalbeBnStyle(fontSize: 14.8, fontWeight: FontWeight.w900, color: accent),
                ),
              ),
              IconButton(
                onPressed: () => _copy(context, item),
                icon: Icon(Icons.copy_rounded, size: 18, color: accent),
                tooltip: QalbeLocaleService.t('copy'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.16 : 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.22)),
            ),
            child: Text(
              item.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.75,
                color: isDark ? Colors.white : const Color(0xFF0A3A66),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: QalbePalette.cyan.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isBn ? item.pronBn : item.pronEn,
              style: qalbeBnStyle(fontSize: 12.6, fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            isBn ? item.meaningBn : item.meaningEn,
            style: qalbeBnStyle(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: QalbePalette.emerald.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.ref,
                  style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: QalbePalette.emerald),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
