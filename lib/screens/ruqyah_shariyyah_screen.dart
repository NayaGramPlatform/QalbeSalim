import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class _RuqyahEntry {
  final String id;
  final String titleBn;
  final String titleEn;
  final String arabic;
  final String pronBn;
  final String pronEn;
  final String meaningBn;
  final String meaningEn;
  final String ref;
  final int targetCount;
  final String benefitBn;
  final String benefitEn;

  const _RuqyahEntry({
    required this.id,
    required this.titleBn,
    required this.titleEn,
    required this.arabic,
    required this.pronBn,
    required this.pronEn,
    required this.meaningBn,
    required this.meaningEn,
    required this.ref,
    this.targetCount = 3,
    this.benefitBn = '',
    this.benefitEn = '',
  });
}

class RuqyahShariyyahScreen extends StatefulWidget {
  const RuqyahShariyyahScreen({super.key});

  @override
  State<RuqyahShariyyahScreen> createState() => _RuqyahShariyyahScreenState();
}

class _RuqyahShariyyahScreenState extends State<RuqyahShariyyahScreen> {
  int _tab = 0; // 0 = Method & Rules, 1 = 16 Quranic Ruqyah Ayahs, 2 = 15 Masnoon Ruqyah Duas
  final Map<String, int> _counts = <String, int>{};

  static const List<_RuqyahEntry> _quranAyahs = [
    _RuqyahEntry(
      id: 'ra_01',
      titleBn: '১. সূরা আল-ফাতিহা (আশ-শিফা — শ্রেষ্ঠ রুকইয়াহ)',
      titleEn: '1. Surah Al-Fatihah (Ash-Shifa — Greatest Ruqyah)',
      arabic:
          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
      pronBn:
          'বিসমিল্লাহির রাহমানির রাহীম। আলহামদু লিল্লাহি রাব্বিল আলামীন। আর-রাহমানির রাহীম। মালিকি ইয়াওমিদ্দীন। ইয়্যাকা না‘বুদু ওয়া ইয়্যাকা নাস্তা‘ঈন। ইহদিনাস সিরাতাল মুস্তাক্বীম। সিরাতাল্লাযীনা আন‘আমতা আলাইহিম, গাইরিল মাগদূবি আলাইহিম ওয়ালাদ দোয়াল্লীন।',
      pronEn:
          'Bismillahir-Rahmanir-Rahim. Al-hamdu lillahi Rabbil-alamin. Ar-Rahmanir-Rahim. Maliki yawmid-din. Iyyaka na‘budu wa iyyaka nasta‘in. Ihdinas-siratal-mustaqim. Siratal-ladhina an‘amta alayhim ghayril-maghdubi alayhim wa lad-dallin.',
      meaningBn:
          'পরম করুণাময় অসীম দয়ালু আল্লাহর নামে। সমস্ত প্রশংসা জগতসমূহের প্রতিপালক আল্লাহর জন্য... একমাত্র তোমারই ইবাদত করি ও তোমারই কাছে সাহায্য চাই। আমাদের সরল পথ দেখাও।',
      meaningEn:
          'In the Name of Allah, the Most Compassionate, Most Merciful. All praise belongs to Allah, Lord of all worlds... You alone we worship and You alone we ask for help.',
      ref: 'সহীহ বুখারী · ২২৭৬ (৭ বার পাঠ উত্তম)',
      targetCount: 7,
      benefitBn: 'সর্বপ্রকার শারীরিক ও মানসিক রোগের শ্রেষ্ঠ কুরআনি রুকইয়াহ।',
      benefitEn: 'The greatest Quranic Ruqyah for physical and spiritual healing.',
    ),
    _RuqyahEntry(
      id: 'ra_02',
      titleBn: '২. সূরা আল-বাকারাহ (প্রথম ৫ আয়াত)',
      titleEn: '2. Surah Al-Baqarah (Verses 1–5)',
      arabic:
          'الم ۝ ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ ۝ الَّذِينَ يُؤْمِنُونَ بِالْغَيْبِ وَيُقِيمُونَ الصَّلَاةَ وَمِمَّا رَزَقْنَاهُمْ يُنفِقُونَ ۝ وَالَّذِينَ يُؤْمِنُونَ بِمَا أُنزِلَ إِلَيْكَ وَمَا أُنزِلَ مِن قَبْلِكَ وَبِالْآخِرَةِ هُمْ يُوقِنُونَ ۝ أُولَٰئِكَ عَلَىٰ هُدًى مِّن رَّبِّهِمْ ۖ وَأُولَٰئِكَ هُمُ الْمُفْلِحُونَ',
      pronBn:
          'আলিফ-লাম-মীম। যালিকাল কিতাবু লা রাইবা ফীহ, হুদাল লিলমুত্তাক্বীন। আল্লাযীনা ইউ’মিনূনা বিল-গাইবি ওয়া ইউক্বীমূনাস সালাতা ওয়া মিম্মা রাযাক্বনাহুম ইউনফিক্বূন...',
      pronEn:
          'Alif-Lam-Mim. Dhalikal-kitabu la rayba fih, hudal-lil-muttaqin. Alladhina yu’minuna bil-ghaybi wa yuqimunas-salata wa mimma razaqnahum yunfiqun...',
      meaningBn:
          'আলিফ-লাম-মীম। এ সেই কিতাব যাতে কোনো সন্দেহ নেই; এটি মুত্তাকীদের জন্য পথনির্দেশ—যারা অদৃশ্যে বিশ্বাস করে, নামাজ কায়েম করে ও আখিরাতে দৃঢ় বিশ্বাস রাখে; তারাই সফলকাম।',
      meaningEn:
          'This is the Book about which there is no doubt, a guidance for the God-conscious who believe in the unseen, establish prayer, and are certain of the Hereafter.',
      ref: 'সূরা আল-বাকারাহ · ২:১–৫',
      targetCount: 3,
      benefitBn: 'ঘরে বরকত ও শয়তানের কুমন্ত্রণা দূরীকরণে কার্যকর।',
      benefitEn: 'Brings guidance, tranquility, and protection from whispers.',
    ),
    _RuqyahEntry(
      id: 'ra_03',
      titleBn: '৩. আয়াতুল কুরসী (সর্বশ্রেষ্ঠ সুরক্ষা দুর্গ)',
      titleEn: '3. Ayatul Kursi (Ultimate Divine Shield)',
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
      pronBn:
          'আল্লাহু লা ইলাহা ইল্লা হুয়াল হাইয়্যুল ক্বাইয়্যূম, লা তা’খুযুহূ সিনাতুওঁ ওয়ালা নাউম। লাহূ মা ফিস সামাওয়াতি ওয়া মা ফিল আরদ... ওয়া হুয়াল আলিয়্যুল আযীম।',
      pronEn:
          'Allahu la ilaha illa Huwal-Hayyul-Qayyum, la ta’khudhuhu sinatun wa la nawm... wa Huwal-Aliyyul-Azim.',
      meaningBn:
          'আল্লাহ—তিনি ছাড়া কোনো সত্য উপাস্য নেই, তিনি চিরঞ্জীব ও সর্বসত্তার ধারক। তন্দ্রা বা নিদ্রা তাঁকে স্পর্শ করে না। তাঁর কুরসী আসমান ও জমিনকে পরিবেষ্টন করে আছে।',
      meaningEn:
          'Allah—there is no deity except Him, the Ever-Living, Sustainer of all existence. Neither drowsiness overtakes Him nor sleep.',
      ref: 'সূরা আল-বাকারাহ · ২:২৫৫ · সহীহ বুখারী · ২৩১১',
      targetCount: 3,
      benefitBn: 'ঘুমানোর আগে ও সকাল-সন্ধ্যায় পড়লে শয়তান কাছে ভিড়তে পারে না।',
      benefitEn: 'Reciting at bedtime appoints a guardian angel until dawn.',
    ),
    _RuqyahEntry(
      id: 'ra_04',
      titleBn: '৪. সূরা আল-বাকারার শেষ ২ আয়াত (আমানার-রাসূল)',
      titleEn: '4. Last Two Verses of Surah Al-Baqarah',
      arabic:
          'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِّن رُّسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِن نَّسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِن قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنتَ مَوْلَانَا فَانصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
      pronBn:
          'আমানার রাসূলু বিমা উনযিলা ইলাইহি মির রাব্বিহী ওয়াল মু’মিনূন... লা ইউকাল্লিফুল্লাহু নাফসান ইল্লা উস‘আহা... ওয়া‘ফু আন্না ওয়াগফির লানা ওয়ারহামনা, আনতা মাওলানা ফানসুরনা আলাল ক্বাওমিল কাফিরীন।',
      pronEn:
          'Amanar-Rasulu bima unzila ilayhi mir-Rabbihi wal-mu’minun... La yukallifullahu nafsan illa wus‘aha... wa‘fu ‘anna waghfir lana warhamna.',
      meaningBn:
          'আল্লাহ কোনো ব্যক্তিকে তার সাধ্যের বাইরে দায়িত্ব চাপিয়ে দেন না। হে আমাদের রব! আমাদের মার্জনা করুন, ক্ষমা করুন ও দয়া করুন; আপনিই আমাদের অভিভাবক।',
      meaningEn:
          'Allah does not burden a soul beyond what it can bear. Pardon us, forgive us, and have mercy upon us; You are our Protector.',
      ref: 'সূরা আল-বাকারাহ · ২:২৮৫–২৮৬ · সহীহ বুখারী · ৫০০৯',
      targetCount: 3,
      benefitBn: 'রাতে পড়লে সারা রাতের সকল বিপদ-আপদ থেকে যথেষ্ট হয়।',
      benefitEn: 'Sufficient protection for the believer throughout the entire night.',
    ),
    _RuqyahEntry(
      id: 'ra_05',
      titleBn: '৫. জাদু নষ্ট করার আয়াত (সূরা আল-আ‘রাফ)',
      titleEn: '5. Verses Nullifying Magic (Surah Al-A‘raf 7:117–122)',
      arabic:
          'وَأَوْحَيْنَا إِلَىٰ مُوسَىٰ أَنْ أَلْقِ عَصَاكَ ۖ فَإِذَا هِيَ تَلْقَفُ مَا يَأْفِكُونَ ۝ فَوَقَعَ الْحَقُّ وَبَطَلَ مَا كَانُوا يَعْمَلُونَ ۝ فَغُلِبُوا هُنَالِكَ وَانقَلَبُوا صَاغِرِينَ ۝ وَأُلْقِيَ السَّحَرَةُ سَاجِدِينَ ۝ قَالُوا آمَنَّا بِرَبِّ الْعَالَمِينَ ۝ رَبِّ مُوسَىٰ وَهَارُونَ',
      pronBn:
          'ওয়া আওহাইনা ইলা মূসা আন আলক্বি আসাক, ফাইযা হিয়া তালক্বাফু মা ইয়া’ফিকূন। ফাওয়াক্বা‘আল হাক্কু ওয়া বাত্বালা মা কানূ ইয়া‘মালূন। ফাগুলিবূ হুনালিকা ওয়ানক্বালাবূ সগিরীন।',
      pronEn:
          'Wa awhayna ila Musa an alqi ‘asak, fa-idha hiya talqafu ma ya’fikun. Fa-waqa‘al-haqqu wa batala ma kanu ya‘malun.',
      meaningBn:
          'অতঃপর সত্য প্রতিষ্ঠিত হলো এবং তারা (জাদুকরেরা) যা করছিল তা সম্পূর্ণ ব্যর্থ ও বাতিল হয়ে গেল; তারা সেখানে পরাজিত ও লাঞ্ছিত হলো।',
      meaningEn:
          'So the truth was established, and abolished was what they were doing. They were defeated right there and returned humbled.',
      ref: 'সূরা আল-আ‘রাফ · ৭:১১৭–১২২',
      targetCount: 3,
      benefitBn: 'কালো জাদু ও ষড়যন্ত্রের প্রভাব নস্যাৎ করার প্রমাণিত কুরআনি আয়াত।',
      benefitEn: 'Recited with reliance on Allah to nullify dark magic and deception.',
    ),
    _RuqyahEntry(
      id: 'ra_06',
      titleBn: '৬. “আল্লাহ নিশ্চয়ই জাদু বাতিল করবেন” (সূরা ইউনুস)',
      titleEn: '6. “Allah Will Surely Make It Worthless” (Yunus 10:81–82)',
      arabic:
          'فَلَمَّا أَلْقَوْا قَالَ مُوسَىٰ مَا جِئْتُم بِهِ السِّحْرُ ۖ إِنَّ اللَّهَ سَيُبْطِلُهُ ۖ إِنَّ اللَّهَ لَا يُصْلِحُ عَمَلَ الْمُفْسِدِينَ ۝ وَيُحِقُّ اللَّهُ الْحَقَّ بِكَلِمَاتِهِ وَلَوْ كَرِهَ الْمُجْرِمُونَ',
      pronBn:
          'ফালাম্মা আলক্বাও ক্বালা মূসা মা জি’তুম বিহিস সিহর, ইন্নাল্লাহা সাইউবতিলুহ, ইন্নাল্লাহা লা ইউসলিহু আমালাল মুফসিদীন। ওয়া ইউহিক্কুল্লাহুল হাক্ক্বা বিকালিমাতিহী ওয়ালাও কারিহাল মুজরিমূন।',
      pronEn:
          'Qala Musa ma ji’tum bihis-sihr, innallaha sayubtiluh, innallaha la yuslihu ‘amalal-mufsidin.',
      meaningBn:
          'মূসা বললেন: তোমরা যা এনেছ তা জাদু; নিশ্চয়ই আল্লাহ একে অচিরেই বাতিল করে দেবেন! নিশ্চয়ই আল্লাহ বিপর্যয় সৃষ্টিকারীদের কাজ সফল হতে দেন না।',
      meaningEn:
          'Musa said: What you have brought is magic. Indeed, Allah will expose its worthlessness. Allah does not amend the work of corrupters.',
      ref: 'সূরা ইউনুস · ১০:৮১–৮২',
      targetCount: 7,
      benefitBn: 'জাদু ও হিংসার ক্ষতি থেকে মুক্তির জন্য ৭ বার পাঠ করা অত্যন্ত উপকারী।',
      benefitEn: 'Repeating 7 times strengthens certainty that evil plots fail by Allah’s will.',
    ),
    _RuqyahEntry(
      id: 'ra_07',
      titleBn: '৭. জাদুকর কখনো সফল হয় না (সূরা ত্বহা)',
      titleEn: '7. The Magician Will Never Succeed (Surah Taha 20:69)',
      arabic:
          'وَأَلْقِ مَا فِي يَمِينِكَ تَلْقَفْ مَا صَنَعُوا ۖ إِنَّمَا صَنَعُوا كَيْدُ سَاحِرٍ ۖ وَلَا يُفْلِحُ السَّاحِرُ حَيْثُ أَتَىٰ',
      pronBn:
          'ওয়া আলক্বি মা ফী ইয়ামীনিকা তালক্বাফ মা সানা‘ঊ, ইন্নামা সানা‘ঊ কাইদু সাহির, ওয়ালা ইউফলিহুস সাহিরু হাইছু আতা।',
      pronEn:
          'Wa alqi ma fi yaminika talqaf ma sana‘u, innama sana‘u kaydu sahir, wa la yuflihus-sahiru haythu ata.',
      meaningBn:
          'তারা যা তৈরি করেছে তা কেবল জাদুকরের ছলনা মাত্র; আর জাদুকর যেখানেই আসুক কখনোই সফল হয় না।',
      meaningEn:
          'What they have crafted is only the trick of a magician, and the magician will not succeed wherever he is.',
      ref: 'সূরা ত্বহা · ২০:৬৯',
      targetCount: 3,
      benefitBn: 'জাদু ও কুচক্রের ভয় দূর করে অন্তরে সাহস জোগায়।',
      benefitEn: 'Removes fear of sorcery and anchors trust in Allah’s absolute power.',
    ),
    _RuqyahEntry(
      id: 'ra_08',
      titleBn: '৮. শিফা ও রহমতের আয়াত (সূরা আল-ইসরা)',
      titleEn: '8. Verse of Healing & Mercy (Al-Isra 17:82)',
      arabic:
          'وَنُنَزِّلُ مِنَ الْقُرْآنِ مَا هُوَ شِفَاءٌ وَرَحْمَةٌ لِّلْمُؤْمِنِينَ ۙ وَلَا يَزِيدُ الظَّالِمِينَ إِلَّا خَسَارًا',
      pronBn:
          'ওয়া নুনাযযিলু মিনাল কুরআনি মা হুয়া শিফা-উওঁ ওয়া রাহমাতুল লিলমু’মিনীন, ওয়ালা ইয়াযীদুয যালিমীনা ইল্লা খাসারা।',
      pronEn:
          'Wa nunazzilu minal-Qur’ani ma huwa shifa’un wa rahmatul-lil-mu’minin.',
      meaningBn:
          'আমি কুরআনে এমন বিষয় নাযিল করি যা মুমিনদের জন্য পূর্ণাঙ্গ শিফা (আরোগ্য) এবং রহমত।',
      meaningEn:
          'And We send down of the Quran that which is healing and mercy for the believers.',
      ref: 'সূরা বনী ইসরাঈল · ১৭:৮২',
      targetCount: 3,
      benefitBn: 'অন্তর ও দেহের রোগমুক্তির জন্য শিফার আয়াত।',
      benefitEn: 'Core verse of Shifa (spiritual & physical healing).',
    ),
    _RuqyahEntry(
      id: 'ra_09',
      titleBn: '৯. ইবরাহীম (আ.)-এর আরোগ্যের বিশ্বাস (সূরা আশ-শু‘আরা)',
      titleEn: '9. When I Am Ill, He Alone Heals Me (Ash-Shu‘ara 26:80)',
      arabic: 'وَإِذَا مَرِضْتُ فَهُوَ يَشْفِينِ',
      pronBn: 'ওয়া ইযা মারিদতু ফাহুয়া ইয়াশফীন।',
      pronEn: 'Wa idha maridtu fa-Huwa yashfin.',
      meaningBn: 'আর যখন আমি অসুস্থ হই, তখন একমাত্র তিনিই (আল্লাহ) আমাকে আরোগ্য দান করেন।',
      meaningEn: 'And when I am ill, it is He alone who cures me.',
      ref: 'সূরা আশ-শু‘আরা · ২৬:৮০',
      targetCount: 7,
      benefitBn: 'অসুস্থতায় আল্লাহর ওপর পূর্ণ তাওয়াক্কুল ও আশা জাগায়।',
      benefitEn: 'Revives deep hope and certainty in Allah the Ultimate Healer.',
    ),
    _RuqyahEntry(
      id: 'ra_10',
      titleBn: '১০. কুরআন মুমিনদের জন্য হিদায়াত ও শিফা (সূরা ফুসসিলাত)',
      titleEn: '10. Guidance & Healing for Believers (Fussilat 41:44)',
      arabic: 'قُلْ هُوَ لِلَّذِينَ آمَنُوا هُدًى وَشِفَاءٌ',
      pronBn: 'ক্বুল হুয়া লিল্লাযীনা আমানূ হুদাওঁ ওয়া শিফা।',
      pronEn: 'Qul huwa lilladhina amanu hudan wa shifa.',
      meaningBn: 'বলুন: মুমিনদের জন্য এই কুরআন হলো পথনির্দেশ ও আরোগ্য (শিফা)।',
      meaningEn: 'Say: It is, for those who believe, a guidance and cure.',
      ref: 'সূরা হা-মীম সাজদাহ · ৪১:৪৪',
      targetCount: 3,
      benefitBn: 'মানসিক অস্থিরতা ও রোগে প্রশান্তিদায়ক আয়াত।',
      benefitEn: 'Calms emotional distress and invites Quranic healing.',
    ),
    _RuqyahEntry(
      id: 'ra_11',
      titleBn: '১১. সূরা আল-মু’মিনুন (শেষ ৪ আয়াত)',
      titleEn: '11. Surah Al-Mu’minun (Verses 115–118)',
      arabic:
          'أَفَحَسِبْتُمْ أَنَّمَا خَلَقْنَاكُمْ عَبَثًا وَأَنَّكُمْ إِلَيْنَا لَا تُرْجَعُونَ ۝ فَتَعَالَى اللَّهُ الْمَلِكُ الْحَقُّ ۖ لَا إِلَٰهَ إِلَّا هُوَ رَبُّ الْعَرْشِ الْكَرِيمِ ۝ وَمَن يَدْعُ مَعَ اللَّهِ إِلَٰهًا آخَرَ لَا بُرْهَانَ لَهُ بِهِ فَإِنَّمَا حِسَابُهُ عِندَ رَبِّهِ ۚ إِنَّهُ لَا يُفْلِحُ الْكَافِرُونَ ۝ وَقُل رَّبِّ اغْفِرْ وَارْحَمْ وَأَنتَ خَيْرُ الرَّاحِمِينَ',
      pronBn:
          'আফাহাসিবতুম আন্নামা খালাক্বনাকুম আবাছাওঁ ওয়া আন্নাকুম ইলাইনা লা তুরজা‘ঊন... ওয়া ক্বুর রাব্বিগফির ওয়ারহাম ওয়া আনতা খাইরুর রাহিমীন।',
      pronEn:
          'Afa-hasibtum annama khalaqnakum ‘abathan... Wa qur-Rabbighfir warham wa Anta Khayrur-Rahimin.',
      meaningBn:
          'তোমরা কি ভেবেছ আমি তোমাদের অনর্থক সৃষ্টি করেছি? মহিমান্বিত আল্লাহ প্রকৃত অধিপতি। বলুন: হে আমার রব! ক্ষমা করুন ও দয়া করুন; আপনি শ্রেষ্ঠ দয়ালু।',
      meaningEn:
          'Did you think We created you in vain? Exalted is Allah, the True Sovereign! Say: My Lord, forgive and have mercy, for You are the best of the merciful.',
      ref: 'সূরা আল-মু’মিনুন · ২৩:১১৫–১১৮',
      targetCount: 3,
      benefitBn: 'সাহাবী ইবনে মাসউদ (রা.) অসুস্থ ব্যক্তির কানে এই আয়াতগুলো পড়ে রুকইয়াহ করতেন।',
      benefitEn: 'Narrated that Ibn Mas‘ud (RA) recited these verses for relief and recovery.',
    ),
    _RuqyahEntry(
      id: 'ra_12',
      titleBn: '১২. সূরা আল-হাশর (শেষ ৪ আয়াত — পাহাড় বিদীর্ণকারী মহিমা)',
      titleEn: '12. Last Four Verses of Surah Al-Hashr (59:21–24)',
      arabic:
          'لَوْ أَنزَلْنَا هَٰذَا الْقُرْآنَ عَلَىٰ جَبَلٍ لَّرَأَيْتَهُ خَاشِعًا مُّتَصَدِّعًا مِّنْ خَشْيَةِ اللَّهِ ۚ وَتِلْكَ الْأَمْثَالُ نَضْرِبُهَا لِلنَّاسِ لَعَلَّهُمْ يَتَفَكَّرُونَ ۝ هُوَ اللَّهُ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ ۖ عَالِمُ الْغَيْبِ وَالشَّهَادَةِ ۖ هُوَ الرَّحْمَٰنُ الرَّحِيمُ ۝ هُوَ اللَّهُ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْمَلِكُ الْقُدُّوسُ السَّلَامُ الْمُؤْمِنُ الْمُهَيْمِنُ الْعَزِيزُ الْجَبَّارُ الْمُتَكَبِّرُ ۚ سُبْحَانَ اللَّهِ عَمَّا يُشْرِكُونَ ۝ هُوَ اللَّهُ الْخَالِقُ الْبَارِئُ الْمُصَوِّرُ ۖ لَهُ الْأَسْمَاءُ الْحُسْنَىٰ',
      pronBn:
          'লাও আনযালনা হাযাল কুরআনা আলা জাবালিল লারাআইতাহূ খাশি‘আম মুতাসাদ্দি‘আম মিন খাশইয়াতিল্লাহ... হুয়াল্লাহুল খালিক্বুল বারিউল মুসাউইরু লাহুল আসমাউল হুসনা।',
      pronEn:
          'Law anzalna hadhal-Qur’ana ‘ala jabalin la-ra’aytahu khashi‘am-mutasaddi‘am-min khashyatillah... Lahul-Asma’ul-Husna.',
      meaningBn:
          'আমি যদি এই কুরআন কোনো পাহাড়ের ওপর নাযিল করতাম, তবে তা আল্লাহর ভয়ে বিনীত ও বিদীর্ণ হয়ে যেত। তিনিই আল্লাহ—তাঁরই রয়েছে সকল সুন্দর নাম।',
      meaningEn:
          'Had We sent down this Quran upon a mountain, you would have seen it humbled and split asunder from fear of Allah. To Him belong the Best Names.',
      ref: 'সূরা আল-হাশর · ৫৯:২১–২৪',
      targetCount: 3,
      benefitBn: 'অদৃশ্য ক্ষতি, ভয় ও দুশ্চিন্তা দূর করতে আল্লাহর মহিমাময় নামসহ পাঠ করুন।',
      benefitEn: 'Powerful verses glorifying Allah’s Names for spiritual strength.',
    ),
    _RuqyahEntry(
      id: 'ra_13',
      titleBn: '১৩. বদনজর থেকে সুরক্ষার আয়াত (সূরা আল-ক্বালাম)',
      titleEn: '13. Protection Against the Evil Eye (Al-Qalam 68:51–52)',
      arabic:
          'وَإِن يَكَادُ الَّذِينَ كَفَرُوا لَيُزْلِقُونَكَ بِأَبْصَارِهِمْ لَمَّا سَمِعُوا الذِّكْرَ وَيَقُولُونَ إِنَّهُ لَمَجْنُونٌ ۝ وَمَا هُوَ إِلَّا ذِكْرٌ لِّلْعَالَمِينَ',
      pronBn:
          'ওয়া ইঁইয়াকাদুল্লাযীনা কাফারূ লাইউযলিক্বূনাকা বিআবসারিহিম লাম্মা সামি‘উয যিকরা ওয়া ইয়াক্বূলূনা ইন্নাহূ লামাজনূন। ওয়া মা হুয়া ইল্লা যিকরুল লিল-আলামীন।',
      pronEn:
          'Wa in yakadul-ladhina kafaru la-yuzliqunaka bi-absarihim lamma sami‘udh-dhikra... Wa ma huwa illa dhikrul-lil-‘alamin.',
      meaningBn:
          'কাফিরেরা যখন কুরআন শোনে তখন তাদের হিংসাপূর্ণ দৃষ্টি দিয়ে যেন তোমাকে আছাড় মেরে ফেলবে! অথচ এ তো বিশ্ববাসীর জন্য উপদেশ ছাড়া কিছুই নয়।',
      meaningEn:
          'And indeed, those who disbelieve would almost make you slip with their eyes when they hear the Reminder, yet it is nothing but a reminder to the worlds.',
      ref: 'সূরা আল-ক্বালাম · ৬৮:৫১–৫২',
      targetCount: 3,
      benefitBn: 'বদনজর ও হিংসাপূর্ণ দৃষ্টির প্রভাব কাটাতে উপকারী।',
      benefitEn: 'Recited specifically for protection from envy and the evil eye.',
    ),
    _RuqyahEntry(
      id: 'ra_14',
      titleBn: '১৪. সূরা আল-কাফিরুন (শিরক থেকে বিমুক্তি)',
      titleEn: '14. Surah Al-Kafirun (Freedom From Shirk)',
      arabic:
          'قُلْ يَا أَيُّهَا الْكَافِرُونَ ۝ لَا أَعْبُدُ مَا تَعْبُدُونَ ۝ وَلَا أَنتُمْ عَابِدُونَ مَا أَعْبُدُ ۝ وَلَا أَنَا عَابِدٌ مَّا عَبَدتُّمْ ۝ وَلَا أَنتُمْ عَابِدُونَ مَا أَعْبُدُ ۝ لَكُمْ دِينُكُمْ وَلِيَ دِينِ',
      pronBn:
          'ক্বুল ইয়া আইয়্যুহাল কাফিরূন। লা আ‘বুদু মা তা‘বুদূন। ওয়ালা আনতুম আবিদুনা মা আ‘বুদ... লাকুম দীনুকুম ওয়ালিয়া দীন।',
      pronEn:
          'Qul ya ayyuhal-kafirun. La a‘budu ma ta‘budun... Lakum dinukum wa liya din.',
      meaningBn:
          'বলুন: হে কাফিরেরা! তোমরা যার ইবাদত করো আমি তার ইবাদত করি না। তোমাদের দ্বীন তোমাদের জন্য আর আমার দ্বীন আমার জন্য।',
      meaningEn:
          'Say: O disbelievers, I do not worship what you worship... For you is your religion, and for me is my religion.',
      ref: 'সূরা আল-কাফিরুন · ১০৯ · সুনানে আবু দাউদ · ৫০৫৫',
      targetCount: 3,
      benefitBn: 'ঘুমানোর আগে পড়লে শিরক ও কুফরি কুমন্ত্রণা থেকে নিরাপদ রাখে।',
      benefitEn: 'Reciting at sleep safeguards pure Tawheed and repels whispers.',
    ),
    _RuqyahEntry(
      id: 'ra_15',
      titleBn: '১৫. সূরা আল-ইখলাস (খাঁটি তাওহীদ — কুরআনের এক-তৃতীয়াংশ)',
      titleEn: '15. Surah Al-Ikhlas (Pure Monotheism)',
      arabic:
          'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      pronBn:
          'ক্বুল হুয়াল্লাহু আহাদ। আল্লাহুস সামাদ। লাম ইয়ালিদ ওয়ালাম ইউলাদ। ওয়ালাম ইয়াকুল লাহূ কুফুওয়ান আহাদ।',
      pronEn:
          'Qul Huwallahu Ahad. Allahus-Samad. Lam yalid wa lam yulad. Wa lam yakul-lahu kufuwan ahad.',
      meaningBn:
          'বলুন: তিনিই আল্লাহ, একক। আল্লাহ অমুখাপেক্ষী। তিনি কাউকে জন্ম দেননি এবং তাঁকেও জন্ম দেওয়া হয়নি। আর তাঁর সমতুল্য কেউ নেই।',
      meaningEn:
          'Say: He is Allah, the One. Allah, the Eternal Refuge. He neither begets nor is born, nor is there to Him any equivalent.',
      ref: 'সূরা আল-ইখলাস · ১১২ · সহীহ বুখারী · ৫০১৭',
      targetCount: 3,
      benefitBn: 'সকাল-সন্ধ্যায় ও ঘুমানোর আগে ৩ বার পড়ে শরীরে ফুঁ দেওয়া সুন্নাহ।',
      benefitEn: 'Part of the Prophet’s ﷺ daily 3-Quls bedtime and morning shield.',
    ),
    _RuqyahEntry(
      id: 'ra_16',
      titleBn: '১৬. সূরা আল-ফালাক ও সূরা আন-নাস (মুআউবিযাতাইন)',
      titleEn: '16. Surah Al-Falaq & Surah An-Nas (Al-Mu‘awwidhatayn)',
      arabic:
          'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ ۝ قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ',
      pronBn:
          'ক্বুল আ‘ঊযু বিরাব্বিল ফালাক্ব, মিন শার্রি মা খালাক্ব, ওয়া মিন শার্রি গাসিক্বিন ইযা ওয়াক্বাব, ওয়া মিন শার্রিন নাফফাসাতি ফিল উক্বাদ, ওয়া মিন শার্রি হাসিদিন ইযা হাসাদ। ক্বুল আ‘ঊযু বিরাব্বিন্নাস, মালিকিন্নাস, ইলাহিন্নাস, মিন শার্রিল ওয়াসওয়াসিল খান্নাস...',
      pronEn:
          'Qul a‘udhu bi-Rabbil-falaq, min sharri ma khalaq... Qul a‘udhu bi-Rabbin-nas, Malikin-nas, Ilahin-nas...',
      meaningBn:
          'আমি ভোরের প্রতিপালকের আশ্রয় চাই সকল সৃষ্টির অনিষ্ট, জাদুকর ও হিংসুকের হিংসা থেকে। আমি মানুষের প্রতিপালকের আশ্রয় চাই জিন ও মানুষের কুমন্ত্রণা থেকে।',
      meaningEn:
          'I seek refuge in the Lord of daybreak from the evil of creation, sorcerers, and the envier—and in the Lord of mankind from every whisperer among jinn and men.',
      ref: 'সূরা ১১৩ ও ১১৪ · সহীহ বুখারী · ৫০১৭ · সহীহ মুসলিম · ২১৯২',
      targetCount: 3,
      benefitBn: 'রাসূল ﷺ অসুস্থ হলে এই দুটি সূরা পড়ে নিজের দুই হাতে ফুঁ দিয়ে পুরো শরীরে বুলিয়ে নিতেন।',
      benefitEn: 'The Prophet ﷺ recited both Surahs into his hands and wiped over his body whenever ill.',
    ),
    _RuqyahEntry(
      id: 'ra_17',
      titleBn: '১৭. তাওহীদ ও আরোগ্যের শ্রেষ্ঠ আয়াতসমূহ (সূরা বাকারা · ২:১৬৩-১৬৪)',
      titleEn: '17. Signs of One Sovereign Lord (Al-Baqarah 2:163–164)',
      arabic:
          'وَإِلَٰهُكُمْ إِلَٰهٌ وَاحِدٌ ۖ لَّا إِلَٰهَ إِلَّا هُوَ الرَّحْمَٰنُ الرَّحِيمُ',
      pronBn: 'ওয়া ইলাহুকুম ইলাহুওঁ ওয়াহিদুন লা ইলাহা ইল্লা হুয়ার রাহমানুর রাহীম।',
      pronEn: 'Wa ilahukum ilahun wahidun la ilaha illa Huwar-Rahmanur-Rahim.',
      meaningBn: 'আর তোমাদের ইলাহ একমাত্র ইলাহ; তিনি ছাড়া কোনো সত্য উপাস্য নেই, তিনি পরম করুণাময়, অতি দয়ালু।',
      meaningEn: 'And your deity is One Deity. There is no true deity except Him, the Entirely Merciful, the Especially Merciful.',
      ref: 'সূরা আল-বাকারা · ২:১৬৩',
      targetCount: 3,
      benefitBn: 'অন্তরে প্রশান্তি আনা ও জিন-শয়তানের ভয় দূর করতে রুকইয়াহয় পাঠ করা হয়।',
      benefitEn: 'Recited in Ruqyah to anchor pure Tawheed and calm fearful hearts.',
    ),
    _RuqyahEntry(
      id: 'ra_18',
      titleBn: '১৮. বদরের ফেরেশতাদের সাহায্য ও বিজয়ের আয়াত (সূরা আল-ইমরান · ৩:১২৬)',
      titleEn: '18. Victory & Tranquility Only From Allah (Al-Imran 3:126)',
      arabic:
          'وَمَا النَّصْرُ إِلَّا مِنْ عِندِ اللَّهِ الْعَزِيزِ الْحَكِيمِ',
      pronBn: 'ওয়া মান নাসরু ইল্লা মিন ইনদিল্লাহিল আযীযিল হাকীম।',
      pronEn: 'Wa man-nasru illa min ‘indillahil-‘Azizil-Hakim.',
      meaningBn: 'আর সাহায্য কেবল পরাক্রমশালী প্রজ্ঞাময় আল্লাহর পক্ষ থেকেই আসে।',
      meaningEn: 'And victory comes only from Allah, the Exalted in Might, the Wise.',
      ref: 'সূরা আলে-ইমরান · ৩:১২৬',
      targetCount: 3,
      benefitBn: 'হতাশা, অসহায়ত্ব ও মানসিক দুর্বলতা কাটিয়ে আল্লাহর ওপর ভরসা দৃঢ় করে।',
      benefitEn: 'Strengthens resolve and reliance when feeling overwhelmed or weak.',
    ),
    _RuqyahEntry(
      id: 'ra_19',
      titleBn: '১৯. আসমান-জমিনের পালনকর্তার প্রশ্রয় (সূরা আল-আ‘রাফ · ৭:৫৪-৫৬)',
      titleEn: '19. Sovereign Creator & Sustainer Shield (Al-A‘raf 7:54)',
      arabic:
          'أَلَا لَهُ الْخَلْقُ وَالْأَمْرُ ۗ تَبَارَكَ اللَّهُ رَبُّ الْعَالَمِينَ',
      pronBn: 'আলা লাহুল খালক্বু ওয়াল আমরু, তাবারাকাল্লাহু রাব্বুল আলামীন।',
      pronEn: 'Ala lahul-khalqu wal-amru, tabarakAllahu Rabbul-‘Alamin.',
      meaningBn: 'জেনে রাখো, সৃষ্টি তাঁরই এবং নির্দেশও তাঁরই। বিশ্বজগতের প্রতিপালক আল্লাহ বরকতময়।',
      meaningEn: 'Unquestionably, His is the creation and the command; blessed is Allah, Lord of the worlds.',
      ref: 'সূরা আল-আ‘রাফ · ৭:৫৪ · ইমাম আহমদ ও ইবনে তাইমিয়াহ বর্ণিত',
      targetCount: 3,
      benefitBn: 'অস্থিরতা ও জাদুজনিত মানসিক অশান্তি উপশমে সালাফগণ এই আয়াত পাঠ করতেন।',
      benefitEn: 'Classic Ruqyah ayah affirming Allah’s absolute sovereignty over every force.',
    ),
    _RuqyahEntry(
      id: 'ra_20',
      titleBn: '২০. ঈমানদারদের জন্য প্রশান্তি নাযিলের আয়াত (সূরা আত-তাওবাহ · ৯:২৬)',
      titleEn: '20. Descent of Tranquility (At-Tawbah 9:26)',
      arabic:
          'ثُمَّ أَنزَلَ اللَّهُ سَكِينَتَهُ عَلَىٰ رَسُولِهِ وَعَلَى الْمُؤْمِنِينَ',
      pronBn: 'ছুম্মা আনযালাল্লাহু সাকীনাতাহূ আলা রাসূলিহী ওয়া আলাল মু’মিনীন।',
      pronEn: 'Thumma anzalAllahu sakinatahu ‘ala Rasulihi wa ‘alal-mu’minin.',
      meaningBn: 'অতঃপর আল্লাহ তাঁর রাসূল ও মুমিনদের ওপর নিজের প্রশান্তি (সাকীনাহ) নাযিল করলেন।',
      meaningEn: 'Then Allah sent down His tranquility upon His Messenger and upon the believers.',
      ref: 'সূরা আত-তাওবাহ · ৯:২৬ · সূরা আল-ফাতহ ৪৮:৪',
      targetCount: 3,
      benefitBn: 'অহেতুক ভয়, আতঙ্ক (প্যানিক অ্যাটাক) ও হৃদকম্পনের সময় শান্তিদায়ক।',
      benefitEn: 'Soothing Quranic verse during acute panic, fear, and inner restlessness.',
    ),
    _RuqyahEntry(
      id: 'ra_21',
      titleBn: '২১. জাদুর বিরুদ্ধে মুমিনদের অটল অবস্থান (সূরা ফুসসিলাত · ৪১:৩৬)',
      titleEn: '21. Instant Refuge From Shaytan’s Provocation (Fussilat 41:36)',
      arabic:
          'وَإِمَّا يَنزَغَنَّكَ مِنَ الشَّيْطَانِ نَزْغٌ فَاسْتَعِذْ بِاللَّهِ ۖ إِنَّهُ هُوَ السَّمِيعُ الْعَلِيمُ',
      pronBn: 'ওয়া ইম্মা ইয়ানযাগান্নাকা মিনাশ শায়ত্বানি নাযগুন ফাসতা‘ইয বিল্লাহি, ইন্নাহূ হুয়াস সামী‘উল আলীম।',
      pronEn: 'Wa imma yanzaghannaka minash-Shaytani nazghun fasta‘idh billahi, innahu Huwas-Sami‘ul-‘Alim.',
      meaningBn: 'আর যদি শয়তানের পক্ষ থেকে কোনো কুমন্ত্রণা আপনাকে প্ররোচিত করে, তবে আল্লাহর আশ্রয় চান; নিশ্চয়ই তিনি সর্বশ্রোতা, সর্বজ্ঞ।',
      meaningEn: 'If an evil suggestion comes to you from Satan, seek refuge in Allah; indeed, He is All-Hearing and Knowing.',
      ref: 'সূরা ফুসসিলাত · ৪১:৩৬',
      targetCount: 3,
      benefitBn: 'রাগ, বাজে সন্দেহ ও ওয়াসওয়াসা এলেই সাথে সাথে পাঠ করার নির্দেশনা।',
      benefitEn: 'Immediate remedy against sudden anger, obsessive doubts, and whispers.',
    ),
    _RuqyahEntry(
      id: 'ra_22',
      titleBn: '২২. জিনের কুরআন শ্রবণ ও ভয় দূর করার আয়াত (সূরা আহক্বাফ · ৪৬:২৯-৩১)',
      titleEn: '22. Reminder of Truth to All Creation (Al-Ahqaf 46:31)',
      arabic:
          'يَا قَوْمَنَا أَجِيبُوا دَاعِيَ اللَّهِ وَآمِنُوا بِهِ يَغْفِرْ لَكُم مِّن ذُنُوبِكُمْ',
      pronBn: 'ইয়া ক্বাওমানা আজীবূ দা‘ইয়াল্লাহি ওয়া আমিনূ বিহী ইয়াগফির লাকুম মিন যুনূবিকুম।',
      pronEn: 'Ya qawmana ajibu da‘iyAllahi wa aminu bihi yaghfir lakum min dhunubikum.',
      meaningBn: 'হে আমাদের সম্প্রদায়! আল্লাহর দিকে আহ্বানকারীর ডাকে সাড়া দাও এবং তাঁর প্রতি ঈমান আনো; তিনি তোমাদের গুনাহ ক্ষমা করবেন।',
      meaningEn: 'O our people, respond to the Caller of Allah and believe in Him; He will forgive your sins.',
      ref: 'সূরা আল-আহক্বাফ · ৪৬:৩১',
      targetCount: 3,
      benefitBn: 'বাড়িতে বা রোগীর ওপর পূর্ণাঙ্গ রুকইয়াহ তিলাওয়াতের অন্তর্ভুক্ত একটি বিশেষ আয়াত।',
      benefitEn: 'Included in full home-purification and comprehensive Ruqyah recitation.',
    ),
    _RuqyahEntry(
      id: 'ra_23',
      titleBn: '২৩. শত্রু ও জাদুকরের সব চক্রান্ত ব্যর্থ হওয়ার আয়াত (সূরা আল-আনফাল · ৮:১৭)',
      titleEn: '23. Repelling Harmful Plots (Al-Anfal 8:17)',
      arabic:
          'وَلَٰكِنَّ اللَّهَ رَمَىٰ ۚ وَلِيُبْلِيَ الْمُؤْمِنِينَ مِنْهُ بَلَاءً حَسَنًا',
      pronBn: 'ওয়া লাকিন্নাল্লাহা রামা, ওয়া লিইউবলিয়াল মু’মিনীনা মিনহু বালাআন হাসানা।',
      pronEn: 'Wa lakinnAllaha rama, wa liyubliyal-mu’minina minhu bala’an hasana.',
      meaningBn: 'বরং আল্লাহই নিক্ষেপ করেছিলেন—যাতে তিনি মুমিনদের উত্তম পরীক্ষার মাধ্যমে অনুগ্রহ দান করেন।',
      meaningEn: 'Rather it was Allah who threw, that He might test the believers with a good test from Him.',
      ref: 'সূরা আল-আনফাল · ৮:১৭',
      targetCount: 3,
      benefitBn: 'মানসিক শক্তি সঞ্চার ও আল্লাহর অদৃশ্য সাহায্যে দৃঢ় বিশ্বাস আনে।',
      benefitEn: 'Builds unshakeable inner conviction in Allah’s unseen protection.',
    ),
    _RuqyahEntry(
      id: 'ra_24',
      titleBn: '২৪. জান্নাতের শান্তি ও কল্যাণের আয়াত (সূরা ইয়াসীন · ৩৬:৫৮ ও ৯)',
      titleEn: '24. Shield Around You & Word of Peace (Ya-Sin 36:9, 58)',
      arabic:
          'سَلَامٌ قَوْلًا مِّن رَّبٍّ رَّحِيمٍ ۝ وَجَعَلْنَا مِن بَيْنِ أَيْدِيهِمْ سَدًّا وَمِنْ خَلْفِهِمْ سَدًّا',
      pronBn: 'সালামুন ক্বাওলাম মির রাব্বির রাহীম। ওয়া জা‘আলনা মিম বাইনি আইদীহিম সাদ্দাওঁ ওয়া মিন খালফিহিম সাদ্দা।',
      pronEn: 'Salamun qawlam-mir-Rabbir-Rahim. Wa ja‘alna mim bayni aydihim saddaw-wa min khalfihim sadda.',
      meaningBn: 'পরম দয়ালু প্রতিপালকের পক্ষ থেকে শান্তি (সালাম)। আর আমি তাদের সামনে ও পেছনে প্রাচীর স্থাপন করেছি।',
      meaningEn: 'Peace—a word from a Merciful Lord. And We have placed before them and behind them a barrier.',
      ref: 'সূরা ইয়াসীন · ৩৬:৯, ৫৮',
      targetCount: 3,
      benefitBn: 'নিরাপদ যাত্রা ও ক্ষতিকর দৃষ্টি থেকে সুরক্ষার নিয়তে তিলাওয়াত করা উত্তম।',
      benefitEn: 'Uplifting verse for peace of mind and protection from hostile intentions.',
    ),
    _RuqyahEntry(
      id: 'ra_25',
      titleBn: '২৫. কঠিনতম সংকট থেকে মুক্তির ইউনুসী আয়াত (সূরা আল-আম্বিয়া · ২১:৮৭-৮৮)',
      titleEn: '25. Dua of Yunus (AS) for Immediate Relief (Al-Anbiya 21:87)',
      arabic:
          'لَّا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ',
      pronBn: 'লা ইলাহা ইল্লা আনতা সুবহানাকা ইন্নী কুনতু মিনায যালিমীন।',
      pronEn: 'La ilaha illa Anta Subhanaka inni kuntu minaz-zalimin.',
      meaningBn: 'আপনি ছাড়া কোনো সত্য উপাস্য নেই, আপনি পবিত্র মহান! নিশ্চয়ই আমি নিজের প্রতি জুলুমকারীদের অন্তর্ভুক্ত ছিলাম।',
      meaningEn: 'There is no deity except You; exalted are You. Indeed, I have been among the wrongdoers.',
      ref: 'সূরা আল-আম্বিয়া · ২১:৮৭-৮৮ · সুনানে তিরমিযী · ৩৫০৫ (সহীহ)',
      targetCount: 7,
      benefitBn: 'রাসূল ﷺ বলেছেন: কোনো মুসলিম বিপদে এই দোয়া পড়লে আল্লাহ অবশ্যই তার ডাকে সাড়া দেন।',
      benefitEn: 'The Prophet ﷺ promised Allah answers any distressed believer who calls out with this prayer.',
    ),
  ];

  static const List<_RuqyahEntry> _masnoonDuas = [
    _RuqyahEntry(
      id: 'rd_01',
      titleBn: '১. জিবরীল (আ.)-এর শেখানো শ্রেষ্ঠ রুকইয়াহ দোয়া',
      titleEn: '1. Angel Jibril’s Complete Ruqyah Dua',
      arabic:
          'بِسْمِ اللَّهِ أَرْقِيكَ، مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ، مِنْ شَرِّ كُلِّ نَفْسٍ أَوْ عَيْنِ حَاسِدٍ، اللَّهُ يَشْفِيكَ، بِسْمِ اللَّهِ أَرْقِيكَ',
      pronBn:
          'বিসমিল্লাহি আরক্বীকা, মিন কুল্লি শাইয়িন ইউ’যীকা, মিন শার্রি কুল্লি নাফসিন আও আইনি হাসিদিন, আল্লাহু ইয়াশফীকা, বিসমিল্লাহি আরক্বীকা।',
      pronEn:
          'Bismillahi arqika, min kulli shay’in yu’dhika, min sharri kulli nafsin aw ‘ayni hasidin, Allahu yashfika, bismillahi arqika.',
      meaningBn:
          'আল্লাহর নামে তোমাকে ঝাড়ফুঁক করছি প্রতিটি কষ্টদায়ক জিনিস থেকে, প্রতিটি প্রাণ ও হিংসুকের বদনজর থেকে। আল্লাহ তোমাকে আরোগ্য দিন; আল্লাহর নামে তোমাকে রুকইয়াহ করছি।',
      meaningEn:
          'In the Name of Allah I perform Ruqyah for you from everything that harms you, from the evil of every soul or envious eye. May Allah heal you.',
      ref: 'সহীহ মুসলিম · ২১৮৬',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_02',
      titleBn: '২. হাসান ও হুসাইন (রা.)-এর জন্য নবীজির ﷺ বদনজর থেকে সুরক্ষার দোয়া',
      titleEn: '2. Prophet’s ﷺ Protection Dua for Children',
      arabic:
          'أُعِيذُكُمَا بِكَلِمَاتِ اللَّهِ التَّامَّةِ، مِنْ كُلِّ شَيْطَانٍ وَهَامَّةٍ، وَمِنْ كُلِّ عَيْنٍ لَامَّةٍ',
      pronBn:
          'উ‘ঈযুকুমা বিকালিমাতিল্লাহিত তাম্মাতি, মিন কুল্লি শাইত্বানিওঁ ওয়া হাম্মাতিন, ওয়া মিন কুল্লি আইনিন লাম্মাহ। (একজনের জন্য: উ‘ঈযুকা / উ‘ঈযুকি)',
      pronEn:
          'U‘idhukuma bi-kalimatillahit-tammati, min kulli shaytanin wa hammatin, wa min kulli ‘aynin lammah.',
      meaningBn:
          'আমি তোমাদের আল্লাহর পরিপূর্ণ কালামের আশ্রয়ে সোপর্দ করছি—প্রত্যেক শয়তান, বিষাক্ত প্রাণী এবং প্রত্যেক ক্ষতিকর বদনজর থেকে।',
      meaningEn:
          'I place you under the protection of Allah’s perfect words from every devil, poisonous creature, and every harmful evil eye.',
      ref: 'সহীহ বুখারী · ৩৩৭১',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_03',
      titleBn: '৩. রোগীর ওপর হাত রেখে শিফার দোয়া',
      titleEn: '3. Prophetic Healing Supplication (Ash-Shafi)',
      arabic:
          'أَذْهِبِ الْبَاسَ رَبَّ النَّاسِ، وَاشْفِ أَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ، شِفَاءً لَا يُغَادِرُ سَقَمًا',
      pronBn:
          'আযহিবিল বা’সা রাব্বান নাস, ওয়াশফি আনতাশ শাফী, লা শিফা-আ ইল্লা শিফাউকা, শিফা-আন লা ইউগাদিরু সাক্বামা।',
      pronEn:
          'Adhhibil-ba’sa Rabban-nas, washfi Antash-Shafi, la shifa’a illa shifa’uka, shifa’an la yughadiru saqama.',
      meaningBn:
          'হে মানুষের প্রতিপালক! কষ্ট দূর করে দিন এবং আরোগ্য দান করুন। আপনিই একমাত্র আরোগ্যদাতা; আপনার আরোগ্য ছাড়া কোনো আরোগ্য নেই—এমন আরোগ্য দিন যা কোনো রোগ অবশিষ্ট রাখে না।',
      meaningEn:
          'Remove the affliction, O Lord of mankind, and heal, for You are the Healer. There is no cure except Your cure—a cure that leaves behind no illness.',
      ref: 'সহীহ বুখারী · ৫৭৪৩ · সহীহ মুসলিম · ২১৯১',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_04',
      titleBn: '৪. শরীরের ব্যথার স্থানে ডান হাত রেখে পড়ার দোয়া',
      titleEn: '4. Placing Right Hand on Physical Pain (3x + 7x)',
      arabic: 'بِسْمِ اللَّهِ (٣×) — أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ (٧×)',
      pronBn:
          'ব্যথার জায়গায় ডান হাত রেখে ৩ বার “বিসমিল্লাহ”, এরপর ৭ বার: আ‘ঊযু বিল্লাহি ওয়া ক্বুদরাতিহী মিন শার্রি মা আজিদু ওয়া উহাযির।',
      pronEn:
          'Place right hand on pain: “Bismillah” (3x), then 7x: “A‘udhu billahi wa qudratihi min sharri ma ajidu wa uhadhir.”',
      meaningBn:
          'আমি যে ব্যথা অনুভব করছি এবং যার আশঙ্কা করছি তার অনিষ্ট থেকে মহান আল্লাহ ও তাঁর অসীম কুদরতের আশ্রয় চাচ্ছি।',
      meaningEn:
          'I seek refuge in Allah and His Almighty Power from the evil of what I feel and what I fear.',
      ref: 'সহীহ মুসলিম · ২২০২',
      targetCount: 7,
    ),
    _RuqyahEntry(
      id: 'rd_05',
      titleBn: '৫. রোগী দেখতে গিয়ে ৭ বার পড়ার মুজিযাপূর্ণ দোয়া',
      titleEn: '5. Visiting the Sick — 7x Healing Dua',
      arabic: 'أَسْأَلُ اللَّهَ الْعَظِيمَ رَبَّ الْعَرْشِ الْعَظِيمِ أَنْ يَشْفِيَكَ',
      pronBn: 'আসআলুল্লাহাল আযীমা রাব্বাল আরশিল আযীমি আইঁ ইয়াশফিয়াকা।',
      pronEn: 'As’alullahal-‘Azima Rabbal-‘Arshil-‘Azimi an yashfiyak.',
      meaningBn:
          'আমি মহান আরশের অধিপতি সুমহান আল্লাহর কাছে প্রার্থনা করছি—তিনি যেন তোমাকে সম্পূর্ণ সুস্থতা দান করেন।',
      meaningEn:
          'I ask Allah the Almighty, Lord of the Magnificent Throne, to heal you completely.',
      ref: 'জামে তিরমিযী · ২০৮৩ · সুনানে আবু দাউদ · ৩১০৬ (সহীহ)',
      targetCount: 7,
    ),
    _RuqyahEntry(
      id: 'rd_06',
      titleBn: '৬. সকাল-সন্ধ্যায় সকল অনিষ্ট থেকে ৩ বারের সুরক্ষা বর্ম',
      titleEn: '6. Morning & Evening 3x Invincible Shield',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      pronBn:
          'বিসমিল্লাহিল্লাযী লা ইয়াদুররু মা‘আসমিহী শাইউন ফিল আরদি ওয়ালা ফিস সামা-ই ওয়া হুয়াস সামী‘উল আলীম।',
      pronEn:
          'Bismillahil-ladhi la yadurru ma‘asmihi shay’un fil-ardi wa la fis-sama’i wa Huwas-Sami‘ul-‘Alim.',
      meaningBn:
          'সেই আল্লাহর নামে যার নামের বরকতে আসমান ও জমিনের কোনো কিছুই ক্ষতি করতে পারে না; তিনি সর্বশ্রোতা ও সর্বজ্ঞ।',
      meaningEn:
          'In the Name of Allah, with whose Name nothing on earth or in heaven can cause harm; He is All-Hearing, All-Knowing.',
      ref: 'সুনানে আবু দাউদ · ৫০৮৮ · জামে তিরমিযী · ৩৩৮৮',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_07',
      titleBn: '৭. নতুন স্থানে বা ভয়ের সময় সুরক্ষার দোয়া',
      titleEn: '7. Protection Against Created Harm Anywhere',
      arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      pronBn: 'আ‘ঊযু বিকালিমাতিল্লাহিত তাম্মাতি মিন শার্রি মা খালাক্ব।',
      pronEn: 'A‘udhu bi-kalimatillahit-tammati min sharri ma khalaq.',
      meaningBn: 'আমি আল্লাহর পরিপূর্ণ বাণীসমূহের মাধ্যমে তাঁর সকল সৃষ্টির অনিষ্ট থেকে আশ্রয় চাই।',
      meaningEn: 'I seek refuge in the perfect words of Allah from the evil of what He has created.',
      ref: 'সহীহ মুসলিম · ২৭০৮',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_08',
      titleBn: '৮. জাদু, জিন ও অবাধ্য শয়তান থেকে পূর্ণাঙ্গ আশ্রয়',
      titleEn: '8. Complete Refuge Against Devils & Magic',
      arabic:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ الَّتِي لَا يُجَاوِزُهُنَّ بَرٌّ وَلَا فَاجِرٌ مِنْ شَرِّ مَا خَلَقَ وَذَرَأَ وَبَرَأَ',
      pronBn:
          'আ‘ঊযু বিকালিমাতিল্লাহিত তাম্মাতিল্লাতী লা ইউজাউইযুহুন্না বাররুওঁ ওয়ালা ফাজিরুম মিন শার্রি মা খালাক্বা ওয়া যারাআ ওয়া বারাআ।',
      pronEn:
          'A‘udhu bi-kalimatillahit-tammatil-lati la yujawizuhunna barrun wa la fajirun min sharri ma khalaqa wa dhara’a wa bara’a.',
      meaningBn:
          'আমি আল্লাহর সেই পরিপূর্ণ বাণীসমূহের আশ্রয় চাই যা কোনো নেককার বা পাপাচারী অতিক্রম করতে পারে না—তাঁর সমস্ত সৃষ্টির অনিষ্ট থেকে।',
      meaningEn:
          'I seek refuge in the perfect words of Allah which neither the righteous nor the wicked can surpass, from the evil of everything He created.',
      ref: 'মুসনাদে আহমাদ · ১৫৪৬১ (সহীহ)',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_09',
      titleBn: '৯. দুঃস্বপ্ন, ঘুমের ভয় ও অস্থিরতা দূর করার দোয়া',
      titleEn: '9. Against Nightmares, Panic & Insomnia',
      arabic:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ غَضَبِهِ وَعِقَابِهِ وَشَرِّ عِبَادِهِ، وَمِنْ هَمَزَاتِ الشَّيَاطِينِ وَأَنْ يَحْضُرُونِ',
      pronBn:
          'আ‘ঊযু বিকালিমাতিল্লাহিত তাম্মাতি মিন গাদাবিহী ওয়া ইক্বাবিহী ওয়া শার্রি ইবাদিহী, ওয়া মিন হামাযাতিশ শায়াত্বীনি ওয়া আইঁ ইয়াহদুরূন।',
      pronEn:
          'A‘udhu bi-kalimatillahit-tammati min ghadabihi wa ‘iqabihi wa sharri ‘ibadihi, wa min hamazatish-shayatini wa an yahdurun.',
      meaningBn:
          'আমি আল্লাহর পরিপূর্ণ বাণীর আশ্রয় চাই তাঁর ক্রোধ, শাস্তি, বান্দাদের অনিষ্ট ও শয়তানদের কুমন্ত্রণা ও উপস্থিতি থেকে।',
      meaningEn:
          'I seek refuge in Allah’s perfect words from His anger, punishment, the evil of His servants, and from the whisperings and presence of devils.',
      ref: 'সুনানে আবু দাউদ · ৩৮৯৩ · জামে তিরমিযী · ৩৫২৮',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_10',
      titleBn: '১০. দুশ্চিন্তা, বিষণ্ণতা ও মানসিক চাপ মুক্তির দোয়া',
      titleEn: '10. Relief From Deep Anxiety, Sadness & Stress',
      arabic:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْجُبْنِ وَالْبُخْلِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
      pronBn:
          'আল্লাহুম্মা ইন্নী আ‘ঊযু বিকা মিনাল হাম্মি ওয়াল হাযানি, ওয়াল আজযি ওয়াল কাসালি, ওয়াল জুবনি ওয়াল বুখলি, ওয়া দালা‘ইদ দাইনি ওয়া গালাবাতির রিজাল।',
      pronEn:
          'Allahumma inni a‘udhu bika minal-hammi wal-hazan, wal-‘ajzi wal-kasal, wal-jubni wal-bukhl, wa dala‘id-dayni wa ghalabatir-rijal.',
      meaningBn:
          'হে আল্লাহ! আমি আপনার কাছে আশ্রয় চাই দুশ্চিন্তা, দুঃখ-কষ্ট, অক্ষমতা, অলসতা, কাপুরুষতা, কৃপণতা, ঋণের বোঝা ও মানুষের আধিপত্য থেকে।',
      meaningEn:
          'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, cowardice and miserliness, heavy debt and oppression.',
      ref: 'সহীহ বুখারী · ৬৩৬৯',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_11',
      titleBn: '১১. কঠিন বিপদ ও অস্থিরতার মুহূর্তে পড়ার দোয়া',
      titleEn: '11. Prophetic Dua in Severe Distress',
      arabic:
          'لَا إِلَٰهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَٰهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ، لَا إِلَٰهَ إِلَّا اللَّهُ رَبُّ السَّمَاوَاتِ وَرَبُّ الْأَرْضِ وَرَبُّ الْعَرْشِ الْكَرِيمِ',
      pronBn:
          'লা ইলাহা ইল্লাল্লাহুল আযীমুল হালীম, লা ইলাহা ইল্লাল্লাহু রাব্বুল আরশিল আযীম, লা ইলাহা ইল্লাল্লাহু রাব্বুস সামাওয়াতি ওয়া রাব্বুল আরদি ওয়া রাব্বুল আরশিল কারীম।',
      pronEn:
          'La ilaha illallahul-‘Azimul-Halim, la ilaha illallahu Rabbul-‘Arshil-‘Azim, la ilaha illallahu Rabbus-samawati wa Rabbul-ardi wa Rabbul-‘Arshil-Karim.',
      meaningBn:
          'সুমহান ও সহনশীল আল্লাহ ছাড়া কোনো সত্য উপাস্য নেই; মহান আরশের অধিপতি, আসমান-জমিন ও সম্মানিত আরশের প্রতিপালক আল্লাহ ছাড়া কোনো উপাস্য নেই।',
      meaningEn:
          'None has the right to be worshipped except Allah the Mighty, the Forbearing, Lord of the Magnificent Throne, Lord of the heavens and the earth.',
      ref: 'সহীহ বুখারী · ৬৩৪৬ · সহীহ মুসলিম · ২৭৩০',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_12',
      titleBn: '১২. বদনজর লাগা ঠেকাতে সুন্দর কিছু দেখলে বরকতের দোয়া',
      titleEn: '12. Preventing Evil Eye When Admiring Something',
      arabic: 'مَا شَاءَ اللَّهُ لَا قُوَّةَ إِلَّا بِاللَّهِ — اللَّهُمَّ بَارِكْ لَهُ فِيهِ',
      pronBn:
          'মাশা-আল্লাহু লা ক্বুউওয়াতা ইল্লা বিল্লাহ — আল্লাহুম্মা বারিক লাহূ ফীহি (নিজের সন্তান/সম্পদ বা অন্যের ভালো কিছু দেখলে বলবেন)।',
      pronEn:
          'Masha’Allahu la quwwata illa billah — Allahumma barik lahu fih (Say when admiring anyone’s child, beauty, or blessing).',
      meaningBn:
          'আল্লাহ যা চেয়েছেন তাই হয়েছে, আল্লাহর সাহায্য ছাড়া কোনো শক্তি নেই। হে আল্লাহ! এতে বরকত দান করুন।',
      meaningEn:
          'What Allah wills happens; there is no power except through Allah. O Allah, bless it for them!',
      ref: 'সূরা আল-কাহফ · ১৮:৩৯ · সুনানে ইবনে মাজাহ · ৩৫০৯ (সহীহ)',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_13',
      titleBn: '১৩. ওয়াসওয়াসা (মনের বাজে কুমন্ত্রণা) দূর করার দোয়া',
      titleEn: '13. Removing Intrusive Whispers (Waswasa)',
      arabic: 'آمَنْتُ بِاللَّهِ وَرُسُلِهِ — أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
      pronBn:
          'বাম দিকে হালকা ৩ বার শুকনো থুথু নিক্ষেপ করে পড়ুন: “আ‘ঊযু বিল্লাহি মিনাশ শাইত্বানির রাজীম” এবং “আমানতু বিল্লাহি ওয়া রুসুলিহী”।',
      pronEn:
          'Dry-spit lightly to the left 3 times and say: “A‘udhu billahi minash-shaytanir-rajim” & “Amantu billahi wa rusulih.”',
      meaningBn:
          'আমি বিতাড়িত শয়তান থেকে আল্লাহর আশ্রয় চাই—আমি আল্লাহ ও তাঁর রাসূলগণের প্রতি ঈমান এনেছি।',
      meaningEn:
          'I seek refuge in Allah from the accursed devil—I believe in Allah and His Messengers.',
      ref: 'সহীহ মুসলিম · ১৩৪ ও ২২০৩',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_14',
      titleBn: '১৪. ঘর-বাড়ি ও পরিবারের পূর্ণ নিরাপত্তার দোয়া',
      titleEn: '14. Daily Family, Body & Home Protection Dua',
      arabic:
          'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ',
      pronBn:
          'আল্লাহুম্মা আফিনী ফী বাদানী, আল্লাহুম্মা আফিনী ফী সাম‘ঈ, আল্লাহুম্মা আফিনী ফী বাসারী, লা ইলাহা ইল্লা আনতা।',
      pronEn:
          'Allahumma ‘afini fi badani, Allahumma ‘afini fi sam‘i, Allahumma ‘afini fi basari, la ilaha illa Anta.',
      meaningBn:
          'হে আল্লাহ! আমার শরীরে সুস্থতা দিন, আমার শ্রবণশক্তিতে সুস্থতা দিন, আমার দৃষ্টিশক্তিতে সুস্থতা দিন—আপনি ছাড়া কোনো সত্য উপাস্য নেই।',
      meaningEn:
          'O Allah, grant health to my body, grant health to my hearing, grant health to my sight; none has the right to be worshipped except You.',
      ref: 'সুনানে আবু দাউদ · ৫০৯০ (হাসান)',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_15',
      titleBn: '১৫. শত্রু, হিংসুক ও জাদুকরের অনিষ্ট থেকে আল্লাহর ওপর ভরসা',
      titleEn: '15. Ultimate Tawakkul Shield (Hasbunallah)',
      arabic: 'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ ۖ عَلَيْهِ تَوَكَّلْتُ ۖ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      pronBn:
          'হাসবিয়াল্লাহু লা ইলাহা ইল্লা হুয়া, আলাইহি তাওয়াক্কালতু ওয়া হুয়া রাব্বুল আরশিল আযীম (সকাল-সন্ধ্যায় ৭ বার)।',
      pronEn:
          'Hasbiyallahu la ilaha illa Huwa, ‘alayhi tawakkaltu wa Huwa Rabbul-‘Arshil-‘Azim (7x morning & evening).',
      meaningBn:
          'আমার জন্য আল্লাহই যথেষ্ট; তিনি ছাড়া কোনো সত্য উপাস্য নেই। আমি তাঁরই ওপর ভরসা করেছি, আর তিনি মহান আরশের অধিপতি।',
      meaningEn:
          'Allah is sufficient for me; there is no deity except Him. Upon Him I rely, and He is the Lord of the Great Throne.',
      ref: 'সূরা আত-তাওবাহ · ৯:১২৯ · সুনানে আবু দাউদ · ৫০৮১',
      targetCount: 7,
    ),
    _RuqyahEntry(
      id: 'rd_16',
      titleBn: '১৬. কঠিন রোগ ও দুরারোগ্য ব্যাধির সময় নবীজির ﷺ দোয়া',
      titleEn: '16. Dua of Prophet Ayyub (AS) for Recovery From Illness',
      arabic: 'أَنِّي مَسَّنِيَ الضُّرُّ وَأَنتَ أَرْحَمُ الرَّاحِمِينَ',
      pronBn: 'রাব্বি আন্নী মাসসানিয়াদ দুররু ওয়া আনতা আরহামুর রাহিমীন।',
      pronEn: 'Rabbi anni massaniyad-durru wa Anta Arhamur-Rahimin.',
      meaningBn: 'হে আমার রব! নিশ্চয়ই আমাকে দুঃখ-কষ্ট ও রোগ স্পর্শ করেছে, আর আপনিই সর্বশ্রেষ্ঠ দয়ালু।',
      meaningEn: 'My Lord, indeed adversity has touched me, and You are the Most Merciful of the merciful.',
      ref: 'সূরা আল-আম্বিয়া · ২১:৮৩',
      targetCount: 7,
    ),
    _RuqyahEntry(
      id: 'rd_17',
      titleBn: '১৭. মৃত্যু-ভয় বা প্রাণঘাতী ব্যথার মুহূর্তে পড়ার দোয়া',
      titleEn: '17. Prayer for Life-Giving Healing & Mercy',
      arabic: 'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَعَافِنِي وَارْزُقْنِي',
      pronBn: 'আল্লাহুম্মাগফির লী, ওয়ারহামনী, ওয়া আফিনী, ওয়ারযুক্বনী।',
      pronEn: 'Allahummaghfir li, warhamni, wa ‘afini, warzuqni.',
      meaningBn: 'হে আল্লাহ! আমাকে ক্ষমা করুন, রহম করুন, সুস্থতা দান করুন এবং উত্তম রিজিক দিন।',
      meaningEn: 'O Allah, forgive me, have mercy on me, grant me well-being, and provide for me.',
      ref: 'সহীহ মুসলিম · ২৬৯৭',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_18',
      titleBn: '১৮. বদনজর লাগা ব্যক্তির ওপর অজুর পানি ঢালার সুন্নাহ চিকিৎসা ও দোয়া',
      titleEn: '18. Blessing Water & Sunnah Ablution Cure for Evil Eye',
      arabic: 'اللَّهُمَّ بَارِكْ عَلَيْهِ وَلَا تَضُرَّهُ',
      pronBn: 'বিসমিল্লাহি আল্লাহুম্মা আজহিব হাররাহা ওয়া বারদাহা ওয়া ওয়াসাবাহা।',
      pronEn: 'Bismillahi Allahumma adhhib harraha wa bardaha wa wasabaha.',
      meaningBn: 'হে আল্লাহ! এর উত্তাপ, শীতলতা ও সমস্ত কষ্ট দূর করে দিন এবং কল্যাণ ও বরকত দান করুন।',
      meaningEn: 'O Allah, remove its heat, its cold, and its affliction, and bless them.',
      ref: 'সুনানে নাসাঈ কুবরা · মুসনাদে আহমদ · ১৫৯৮০ (হাসান)',
      targetCount: 3,
      benefitBn: 'যার নজর লেগেছে বলে ধারণা হয়, তার অজু/মুখ-হাত ধোয়া পানি আক্রান্ত ব্যক্তির পেছন থেকে মাথায় ঢালা সহীহ হাদিসসম্মত।',
      benefitEn: 'If the person whose envious gaze harmed someone is known, washing over the affected person with their ablution water is an authentic prophetic remedy.',
    ),
    _RuqyahEntry(
      id: 'rd_19',
      titleBn: '১৯. শত্রুর অনিষ্ট থেকে বাঁচতে বুক থেকে ফুঁ দেওয়ার দোয়া',
      titleEn: '19. Asking Allah to Protect & Turn Harm Away',
      arabic: 'اللَّهُمَّ إِنَّا نَجْعَلُكَ فِي نُحُورِهِمْ وَنَعُوذُ بِكَ مِنْ شُرُورِهِمْ',
      pronBn: 'আল্লাহুম্মা ইন্না নাজ‘আলুকা ফী নুহূরিহিম ওয়া না‘ঊযু বিকা মিন শুরূরিহিম।',
      pronEn: 'Allahumma inna naj‘aluka fi nuhurihim wa na‘udhu bika min shururihim.',
      meaningBn: 'হে আল্লাহ! আমরা আপনাকেই তাদের মোকাবেলায় সামনে রাখছি এবং তাদের সকল অনিষ্ট থেকে আপনার আশ্রয় চাইছি।',
      meaningEn: 'O Allah, we place You before them and seek refuge in You from their evils.',
      ref: 'সুনানে আবু দাউদ · ১৫৩৭ (সহীহ)',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_20',
      titleBn: '২০. সকাল-সন্ধ্যার পরিপূর্ণ সুস্থতার দোয়া (দেহ, কান, চোখ)',
      titleEn: '20. Morning & Evening Protection for Body, Hearing & Sight',
      arabic: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَٰهَ إِلَّا أَنْتَ',
      pronBn: 'আল্লাহুম্মা আফিনী ফী বাদানী, আল্লাহুম্মা আফিনী ফী সাম‘ঈ, আল্লাহুম্মা আফিনী ফী বাসারী, লা ইলাহা ইল্লা আনতা।',
      pronEn: 'Allahumma ‘afini fi badani, Allahumma ‘afini fi sam‘i, Allahumma ‘afini fi basari, la ilaha illa Anta.',
      meaningBn: 'হে আল্লাহ! আমার দেহে সুস্থতা দিন, আমার শ্রবণশক্তিতে সুস্থতা দিন, আমার দৃষ্টিশক্তিতে সুস্থতা দিন—আপনি ছাড়া কোনো ইলাহ নেই।',
      meaningEn: 'O Allah, grant health in my body, my hearing, and my sight. There is no deity except You.',
      ref: 'সুনানে আবু দাউদ · ৫০৯০ · মুসনাদে আহমদ (৩ বার)',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_21',
      titleBn: '২১. ঋণ, অলসতা ও শত্রুর আধিপত্য থেকে মুক্তির দোয়া',
      titleEn: '21. Seeking Refuge From Grief, Helplessness & Debt',
      arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَأَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ، وَأَعُوذُ بِكَ مِنَ الْجُبْنِ وَالْبُخْلِ، وَأَعُوذُ بِكَ مِنْ غَلَبَةِ الدَّيْنِ وَقَهْرِ الرِّجَالِ',
      pronBn: 'আল্লাহুম্মা ইন্নী আ‘ঊযু বিকা মিনাল হাম্মি ওয়াল হাযানি, ওয়াল আজযি ওয়াল কাসালি, ওয়াল জুবনি ওয়াল বুখলি, ওয়া গালাবাতিদ দাইনি ওয়া ক্বাহরির রিজাল।',
      pronEn: 'Allahumma inni a‘udhu bika minal-hammi wal-hazan, wal-‘ajzi wal-kasal, wal-jubni wal-bukhl, wa ghalabatid-dayni wa qahrir-rijal.',
      meaningBn: 'হে আল্লাহ! আমি আপনার আশ্রয় চাই দুশ্চিন্তা ও দুঃখ, অক্ষমতা ও অলসতা, ভীরুতা ও কৃপণতা এবং ঋণের বোঝা ও মানুষের জুলুম থেকে।',
      meaningEn: 'O Allah, I seek refuge in You from anxiety and sorrow, weakness and laziness, cowardice and stinginess, heavy debt and oppression.',
      ref: 'সহীহ বুখারী · ৬৩৬৯ · সুনানে আবু দাউদ · ১৫৫৫',
      targetCount: 3,
    ),
    _RuqyahEntry(
      id: 'rd_22',
      titleBn: '২২. ঘর থেকে বের হওয়ার ও ঘরে ফেরার পরিপূর্ণ নিরাপত্তা দোয়া',
      titleEn: '22. Complete Shield When Leaving & Entering Home',
      arabic: 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      pronBn: 'বিসমিল্লাহি তাওয়াক্কালতু আলাল্লাহি ওয়া লা হাওলা ওয়া লা ক্বুওয়াতা ইল্লা বিল্লাহ।',
      pronEn: 'Bismillahi tawakkaltu ‘alAllahi wa la hawla wa la quwwata illa billah.',
      meaningBn: 'আল্লাহর নামে (বের হলাম), আল্লাহর ওপরই ভরসা করলাম; আল্লাহর সাহায্য ছাড়া কোনো ক্ষমতা ও শক্তি নেই।',
      meaningEn: 'In the Name of Allah, I trust in Allah; there is no power nor strength except through Allah.',
      ref: 'সুনানে আবু দাউদ · ৫০৯৫ · সুনানে তিরমিযী · ৩৪২৬ (সহীহ)',
      targetCount: 3,
      benefitBn: 'এই দোয়া পড়লে ফেরেশতারা ঘোষণা দেন: তোমাকে পথ দেখানো হয়েছে, রক্ষা করা হয়েছে এবং শয়তান দূর হয়ে গেছে।',
      benefitEn: 'Angels proclaim that whoever says this leaving home is guided, defended, and protected from Shaytan.',
    ),
  ];

  void _copy(BuildContext context, _RuqyahEntry item) {
    QalbeNativeBridge.playSound('click');
    Clipboard.setData(ClipboardData(
      text:
          '${item.arabic}\n\n${QalbeLocaleService.isBengali ? item.meaningBn : item.meaningEn}\n(${item.ref})',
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

  void _share(_RuqyahEntry item) {
    QalbeNativeBridge.playSound('click');
    final isBn = QalbeLocaleService.isBengali;
    QalbeNativeBridge.sharePlainText(
      '✨ ${isBn ? item.titleBn : item.titleEn}\n\n${item.arabic}\n\n${isBn ? item.meaningBn : item.meaningEn}\n(${item.ref})\n— Qalbe Salim',
      subject: isBn ? item.titleBn : item.titleEn,
    );
  }

  void _tapCount(_RuqyahEntry item) {
    final cur = _counts[item.id] ?? 0;
    final next = cur >= item.targetCount ? 0 : cur + 1;
    QalbeNativeBridge.vibrate(next == item.targetCount ? 'tasbih_milestone' : 'tasbih_tick');
    setState(() => _counts[item.id] = next);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;
    final doneAyahs = _quranAyahs.where((e) => (_counts[e.id] ?? 0) >= e.targetCount).length;
    final doneDuas = _masnoonDuas.where((e) => (_counts[e.id] ?? 0) >= e.targetCount).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.t('ruqyah_title'),
          style: qalbeBnStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        actions: [
          if (_counts.isNotEmpty)
            IconButton(
              tooltip: QalbeLocaleService.t('reset'),
              onPressed: () {
                QalbeNativeBridge.playSound('click');
                setState(() => _counts.clear());
              },
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        children: [
          // Editorial Hero Banner
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    'assets/images/ruqyah_shariyyah_hero.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(gradient: QalbePalette.emeraldGradient),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF042F2E).withValues(alpha: 0.88),
                          const Color(0xFF065F46).withValues(alpha: 0.68),
                          const Color(0xFF0284C7).withValues(alpha: 0.35),
                        ],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                        ),
                        child: Text(
                          '✦ ${QalbeLocaleService.t('ruqyah_badge')}',
                          style: qalbeBnStyle(
                            color: const Color(0xFFA7F3D0),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'وَنُنَزِّلُ مِنَ الْقُرْآنِ مَا هُوَ شِفَاءٌ وَرَحْمَةٌ لِّلْمُؤْمِنِينَ',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFFFFFFF),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        QalbeLocaleService.t('ruqyah_verse_meaning'),
                        style: qalbeBnStyle(
                          color: Colors.white,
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
          const SizedBox(height: 12),

          // Live Ruqyah Session Progress Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.emerald.withValues(alpha: 0.35)),
            child: Row(
              children: [
                const Icon(Icons.verified_user_rounded, color: QalbePalette.emerald, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isBn
                        ? 'আয়াত: ${QalbeLocaleService.formatDigits(doneAyahs)}/${QalbeLocaleService.formatDigits(_quranAyahs.length)} · দোয়া: ${QalbeLocaleService.formatDigits(doneDuas)}/${QalbeLocaleService.formatDigits(_masnoonDuas.length)} সম্পন্ন'
                        : 'Ayahs: $doneAyahs/${_quranAyahs.length} · Duas: $doneDuas/${_masnoonDuas.length} completed',
                    style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  isBn ? 'ট্যাপ করে গুনুন' : 'Tap to count',
                  style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w700, color: QalbePalette.royalBlue),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3 Crisp Tabs
          Row(
            children: [
              _tabPill(0, QalbeLocaleService.t('ruqyah_tab_rules'), Icons.shield_rounded, isDark),
              const SizedBox(width: 7),
              _tabPill(
                1,
                '${QalbeLocaleService.t('ruqyah_tab_ayahs')} (${QalbeLocaleService.formatDigits(_quranAyahs.length)})',
                Icons.menu_book_rounded,
                isDark,
              ),
              const SizedBox(width: 7),
              _tabPill(
                2,
                '${QalbeLocaleService.t('ruqyah_tab_duas')} (${QalbeLocaleService.formatDigits(_masnoonDuas.length)})',
                Icons.volunteer_activism_rounded,
                isDark,
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_tab == 0) ..._buildRulesTab(isDark, isBn),
          if (_tab == 1)
            ..._quranAyahs.map((e) => _buildEntryCard(context, e, QalbePalette.royalBlue, isDark, isBn)),
          if (_tab == 2)
            ..._masnoonDuas.map((e) => _buildEntryCard(context, e, QalbePalette.emerald, isDark, isBn)),
        ],
      ),
    );
  }

  Widget _tabPill(int idx, String label, IconData icon, bool isDark) {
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
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.emeraldGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : (isDark ? QalbePalette.darkBorder : const Color(0xFFCBD5E1)),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: active ? Colors.white : QalbePalette.emerald),
              const SizedBox(width: 5),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: qalbeBnStyle(
                      fontSize: 11.8,
                      fontWeight: FontWeight.w800,
                      color: active ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRulesTab(bool isDark, bool isBn) {
    final conditions = isBn
        ? [
            '১) রুকইয়াহ কেবল আল্লাহর কালাম (কুরআন), আল্লাহর সুন্দর নাম ও সহীহ হাদিসের দোয়া দ্বারা হতে হবে।',
            '২) স্পষ্ট ও বোধগম্য আরবি ভাষায় (অথবা শিরকমুক্ত বোধগম্য ভাষায়) হতে হবে—কোনো অস্পষ্ট মন্ত্র বা দুর্বোধ্য শব্দ চলবে না।',
            '৩) অন্তরে দৃঢ় বিশ্বাস রাখতে হবে যে, আরোগ্য ও সুরক্ষার মালিক একমাত্র মহান আল্লাহ; রুকইয়াহ কেবল একটি সুন্নাহসম্মত উসিলা।',
          ]
        : [
            '1) Must strictly use the Holy Quran, Names of Allah, and authentic Prophetic Duas.',
            '2) Must be in clear, understandable words—never cryptic chants or unknown symbols.',
            '3) Firm conviction that Allah alone is Ash-Shafi (The Healer); Ruqyah is only a blessed means.',
          ];

    final steps = isBn
        ? [
            'পবিত্র অবস্থায় (অজু করে) কিবলামুখী হয়ে শান্ত মনে বসুন এবং আল্লাহর ওপর পূর্ণ ভরসা রাখুন।',
            'সূরা ফাতিহা (৭ বার), আয়াতুল কুরসী (৩ বার), সূরা বাকারার শেষ ২ আয়াত ও ৩ কুল (ইখলাস, ফালাক, নাস ৩ বার করে) তিলাওয়াত করুন।',
            'তিলাওয়াতের পর দুই হাতের তালুতে হালকা ফুঁ (হালকা বাতাস) দিয়ে মাথা থেকে পা পর্যন্ত পুরো শরীরে ৩ বার বুলিয়ে নিন।',
            'শরীরের নির্দিষ্ট স্থানে ব্যথা থাকলে ডান হাত সেখানে রেখে ৩ বার “বিসমিল্লাহ” ও ৭ বার “আ‘ঊযু বিল্লাহি ওয়া ক্বুদরাতিহী...” পাঠ করুন।',
            'বিশুদ্ধ পানি বা জাইতুনের তেলে (অলিভ অয়েল) সূরা ফাতিহা, আয়াতুল কুরসী ও ৩ কুল পড়ে ফুঁ দিয়ে পান করা ও ব্যথার স্থানে মালিশ করা সালাফদের অনুমোদিত সুন্নাহ পদ্ধতি।',
            'নিজের রুকইয়াহ নিজেই করা সর্বোত্তম—কোনো প্রতারক বা ভণ্ড কবিরাজের কাছে যাওয়ার কোনো প্রয়োজন নেই।',
          ]
        : [
            'Perform Wudu, face the Qiblah calmly, and place complete trust in Allah alone.',
            'Recite Surah Al-Fatihah (7x), Ayatul Kursi (3x), last 2 verses of Al-Baqarah, and the 3 Quls (3x each).',
            'Gently blow into cupped hands and wipe over your head, face, and entire body 3 times.',
            'For localized pain, place your right hand on the spot, say Bismillah (3x), then A‘udhu billahi wa qudratihi (7x).',
            'Reciting Quranic Ruqyah over clean drinking water or pure olive oil to drink or gently apply is permitted by scholars.',
            'Self-Ruqyah is always the strongest and most blessed method—never rely on superstitions or fake healers.',
          ];

    final homeShield = isBn
        ? [
            'প্রতি ৩ দিনে অন্তত একবার ঘরে সূরা আল-বাকারাহ তিলাওয়াত বা চালু রাখুন (সহীহ মুসলিম ৭৮০)।',
            'সন্ধ্যার সময় “বিসমিল্লাহ” বলে ঘরের দরজা-জানালা বন্ধ করুন ও খাবারের পাত্র ঢেকে রাখুন।',
            'ছোট শিশুদের মাথায় হাত রেখে প্রতিদিন নবীজির ﷺ “উ‘ঈযুকুমা বিকালিমাতিল্লাহিত তাম্মাহ...” দোয়াটি পড়ে ফুঁ দিন।',
            'সৌন্দর্য, সন্তান বা সাফল্য দেখে সবসময় “মাশাআল্লাহ, আল্লাহুম্মা বারিক” বলার অভ্যাস করুন।',
          ]
        : [
            'Recite or play Surah Al-Baqarah inside your home regularly (Sahih Muslim 780).',
            'Close doors and cover food at Maghrib while saying “Bismillah.”',
            'Recite the Prophet’s ﷺ protection dua over children morning and evening.',
            'Always say “Masha’Allah, Allahumma Barik” whenever admiring blessings or loved ones.',
          ];

    final avoid = isBn
        ? [
            'তাবিজ-কবজ, কালো সুতা, তামার আংটি, ঝিনুক বা নকশা-যন্ত্র ঝোলানো সম্পূর্ণ বর্জন করুন।',
            'জাদু কাটাতে কখনো জাদুকর, গণক, জ্যোতিষী বা মাজারে মানত করার কাছে যাবেন না।',
            'প্রতিটি সাধারণ শারীরিক বা মানসিক রোগকে কালো জাদু ভেবে আতঙ্কিত হবেন না—সুন্নাহ অনুযায়ী হালাল ডাক্তারি চিকিৎসার পাশাপাশি শান্ত মনে রুকইয়াহ করুন।',
          ]
        : [
            'Strictly avoid amulets (taweez), black threads, talismanic rings, and superstitious charms.',
            'Never consult fortune-tellers, magicians, or make vows at shrines to cure magic.',
            'Do not panic or attribute every normal medical illness to magic—combine sound medical care with calm Quranic Ruqyah.',
          ];

    return [
      _infoCard(
        title: isBn ? 'সহীহ রুকইয়াহর ৩টি অত্যাবশ্যক শর্ত' : '3 Essential Conditions of Valid Ruqyah',
        icon: Icons.verified_rounded,
        accent: QalbePalette.royalBlue,
        items: conditions,
        isDark: isDark,
      ),
      const SizedBox(height: 12),
      _infoCard(
        title: isBn ? 'নিজের ও পরিবারের রুকইয়াহ করার সঠিক সুন্নাহ পদ্ধতি' : 'Step-by-Step Self, Water & Olive Oil Ruqyah',
        icon: Icons.healing_rounded,
        accent: QalbePalette.emerald,
        items: steps,
        isDark: isDark,
      ),
      const SizedBox(height: 12),
      _infoCard(
        title: isBn ? 'ঘর ও শিশুদের দৈনিক সুরক্ষা রুটিন' : 'Daily Home & Children Protection Routine',
        icon: Icons.home_rounded,
        accent: QalbePalette.cyan,
        items: homeShield,
        isDark: isDark,
      ),
      const SizedBox(height: 12),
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
                    isBn ? 'যা থেকে অবশ্যই বেঁচে থাকবেন' : 'Strictly Avoid (Shirk & Fear-Mongering)',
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
                      child: Text(w, style: qalbeBnStyle(fontSize: 12.8, height: 1.48)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _infoCard({
    required String title,
    required IconData icon,
    required Color accent,
    required List<String> items,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark, accentBorder: accent.withValues(alpha: 0.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: qalbeBnStyle(fontSize: 14.8, fontWeight: FontWeight.w900, color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      QalbeLocaleService.formatDigits(i + 1),
                      style: qalbeBnStyle(fontSize: 11.2, fontWeight: FontWeight.w900, color: accent),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(items[i], style: qalbeBnStyle(fontSize: 13, height: 1.48)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(
    BuildContext context,
    _RuqyahEntry item,
    Color accent,
    bool isDark,
    bool isBn,
  ) {
    final cur = _counts[item.id] ?? 0;
    final done = cur >= item.targetCount;
    final benefit = isBn ? item.benefitBn : item.benefitEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(
        isDark,
        accentBorder: (done ? QalbePalette.emerald : accent).withValues(alpha: done ? 0.55 : 0.25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  isBn ? item.titleBn : item.titleEn,
                  style: qalbeBnStyle(
                    fontSize: 14.8,
                    fontWeight: FontWeight.w900,
                    color: done ? QalbePalette.emerald : accent,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _copy(context, item),
                icon: Icon(Icons.copy_rounded, size: 18, color: accent),
                tooltip: QalbeLocaleService.t('copy'),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _share(item),
                icon: const Icon(Icons.share_rounded, size: 18, color: QalbePalette.cyan),
                tooltip: QalbeLocaleService.t('share_app_btn'),
              ),
            ],
          ),
          if (benefit.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              '✦ $benefit',
              style: qalbeBnStyle(
                fontSize: 11.8,
                fontWeight: FontWeight.w700,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
          ],
          const SizedBox(height: 9),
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
                fontSize: 20.5,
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
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: QalbePalette.emerald.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.ref,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: qalbeBnStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: QalbePalette.emerald,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _tapCount(item),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: done ? QalbePalette.emeraldGradient : QalbePalette.primaryBtnGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        done ? Icons.check_circle_rounded : Icons.touch_app_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${QalbeLocaleService.formatDigits(cur)}/${QalbeLocaleService.formatDigits(item.targetCount)} ${isBn ? 'বার' : 'x'}',
                        style: qalbeBnStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
