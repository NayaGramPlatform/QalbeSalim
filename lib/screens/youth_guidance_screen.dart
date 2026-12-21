import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'family_sunnah_screen.dart';
import 'taqwa_shield_screen.dart';

class _YouthQAItem {
  final String id;
  final String category; // 'chastity' | 'mental' | 'social'
  final String badgeBn;
  final String badgeEn;
  final String qBn;
  final String qEn;
  final String arabic;
  final String meaningBn;
  final String meaningEn;
  final String ref;
  final String answerBn;
  final String answerEn;
  final String actionBn;
  final String actionEn;

  const _YouthQAItem({
    required this.id,
    required this.category,
    required this.badgeBn,
    required this.badgeEn,
    required this.qBn,
    required this.qEn,
    required this.arabic,
    required this.meaningBn,
    required this.meaningEn,
    required this.ref,
    required this.answerBn,
    required this.answerEn,
    required this.actionBn,
    required this.actionEn,
  });
}

class YouthGuidanceScreen extends StatefulWidget {
  final int initialTab;
  const YouthGuidanceScreen({super.key, this.initialTab = 0});

  @override
  State<YouthGuidanceScreen> createState() => _YouthGuidanceScreenState();
}

class _YouthGuidanceScreenState extends State<YouthGuidanceScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final TextEditingController _searchCtrl = TextEditingController();
  String _cat = 'all';
  String _query = '';
  int _victories = 0;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this, initialIndex: widget.initialTab.clamp(0, 3));
    _loadVictories();
  }

  Future<void> _loadVictories() async {
    final p = await QalbeNativeBridge.getPrefs();
    if (!mounted) return;
    setState(() => _victories = p.getInt('qalbe_victories') ?? 0);
  }

  Future<void> _recordVictory() async {
    final p = await QalbeNativeBridge.getPrefs();
    final next = _victories + 1;
    await p.setInt('qalbe_victories', next);
    if (mounted) setState(() => _victories = next);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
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

  static const List<_YouthQAItem> _qaItems = [
    _YouthQAItem(
      id: 'yq_1',
      category: 'chastity',
      badgeBn: 'দৃষ্টি ও চরিত্র',
      badgeEn: 'Gaze & Chastity',
      qBn: 'যৌবনের প্রবল কামনা ও দৃষ্টি সংযত রাখার বাস্তব ইসলামিক উপায় কী?',
      qEn: 'How can a youth practically guard their gaze and intense desires?',
      arabic: 'قُل لِّلْمُؤْمِنِينَ يَغُضُّوا مِنْ أَبْصَارِهِمْ وَيَحْفَظُوا فُرُوجَهُمْ ۚ ذَٰلِكَ أَزْكَىٰ لَهُمْ',
      meaningBn: 'অর্থ: “মুমিন পুরুষদের বলুন, তারা যেন তাদের দৃষ্টি নত রাখে এবং তাদের লজ্জাস্থানের হেফাজত করে; এটি তাদের জন্য অধিক পবিত্রতার পথ।”',
      meaningEn: 'Meaning: “Tell the believing men to lower their gaze and guard their chastity; that is purer for them.”',
      ref: 'সূরা আন-নূর ২৪:৩০',
      answerBn: 'দৃষ্টিই হলো অন্তরের দরজা। প্রথম অনিচ্ছাকৃত দৃষ্টি মাফ, কিন্তু দ্বিতীয়বার তাকানো ও স্ক্রিনে জুম করে দেখা হারাম। অশ্লীল কনটেন্ট ও রিলস/শর্টস অ্যালগরিদম রিসেট করুন, খালি ঘরে একা মোবাইল ব্যবহার বন্ধ করুন এবং নিজেকে হালাল শারীরিক ব্যায়াম, পড়াশোনা ও দ্বীনি ব্যস্ততায় ডুবিয়ে রাখুন।',
      answerEn: 'The eyes are the gateway to the heart. Avoid endless short-video feeds, never use your phone isolated behind locked doors late at night, and channel youth energy into physical fitness, learning, and beneficial goals.',
      actionBn: 'আমল: ফোনে ক্ষতিকর অ্যাপ/অ্যাকাউন্ট আনফলো করুন এবং ঘুমানোর ৩০ মিনিট আগে ফোন বিছানা থেকে দূরে রাখুন।',
      actionEn: 'Action: Clean your social feeds today and keep your phone away from bed 30 mins before sleep.',
    ),
    _YouthQAItem(
      id: 'yq_2',
      category: 'chastity',
      badgeBn: 'আসক্তি মুক্তি',
      badgeEn: 'Overcoming Addiction',
      qBn: 'গোপন পাপ (হস্তমৈথুন বা পর্নোগ্রাফি) থেকে স্থায়ীভাবে মুক্তির রোডম্যাপ কী?',
      qEn: 'What is the Islamic & practical roadmap to break free from secret sins?',
      arabic: 'وَالَّذِينَ هُمْ لِفُرُوجِهِمْ حَافِظُونَ ۝ إِلَّا عَلَىٰ أَزْوَاجِهِمْ أَوْ مَا مَلَكَتْ أَيْمَانُهُمْ فَإِنَّهُمْ غَيْرُ مَلُومِينَ ۝ فَمَنِ ابْتَغَىٰ وَرَاءَ ذَٰلِكَ فَأُولَٰئِكَ هُمُ الْعَادُونَ',
      meaningBn: 'অর্থ: “এবং যারা নিজেদের যৌনাঙ্গকে সংযত রাখে—নিজ স্ত্রী বা অধিকারভুক্ত দাসী ছাড়া; আর যারা এর বাইরে অন্য পন্থা অনুসন্ধান করে, তারাই সীমালঙ্ঘনকারী।”',
      meaningEn: 'Meaning: “And those who guard their chastity—except with their spouses... whoever seeks beyond that are the transgressors.”',
      ref: 'সূরা আল-মুমিনূন ২৩:৫–৭',
      answerBn: 'আধিপত্য বিস্তারকারী এই অভ্যাসের চিকিৎসা কেবল "ইচ্ছাশক্তি" নয়, বরং "ট্রিগার বদলানো"। যে একাকীত্ব, রাত জাগা, ক্ষুধা বা মানসিক চাপের মুহূর্তে পাপে জড়ান, সেই মুহূর্ত আসার আগেই অজু করুন, তাকওয়া ঢালের ১০ মিনিটের টাইমার চালু করুন এবং ঘর থেকে বের হয়ে পরিবারের মাঝে বা মসজিদে যান।',
      answerEn: 'Recovery requires changing triggers, not willpower alone. Identify loneliness, late nights, or stress cues; perform Wudu immediately, open the 10-min Taqwa Shield timer, and leave isolation.',
      actionBn: 'আমল: তাড়না এলেই সাথে সাথে এই স্ক্রিনের “তাকওয়া ঢাল (SOS)” বাটনে চাপ দিন ও ঠান্ডা পানিতে অজু করুন।',
      actionEn: 'Action: Hit the Taqwa Shield SOS button the moment an urge strikes and step into Wudu.',
    ),
    _YouthQAItem(
      id: 'yq_3',
      category: 'chastity',
      badgeBn: 'পবিত্রতার ফিকহ',
      badgeEn: 'Fiqh of Purity',
      qBn: 'মযী (স্বচ্ছ আঠালো তরল) ও মনী (বীর্যপাত)-এর পার্থক্য: কোনটিতে শুধু অজু আর কোনটিতে গোসল ফরজ?',
      qEn: 'Difference between Madhi (pre-seminal fluid) and Mani (semen): Wudu vs Ghusl?',
      arabic: 'يَغْسِلُ ذَكَرَهُ وَيَتَوَضَّأُ',
      meaningBn: 'অর্থ: “(মযী নির্গত হলে) সে তার লজ্জাস্থান ধুয়ে নেবে এবং (নামাজের জন্য শুধু) অজু করবে (গোসল ফরজ নয়)।”',
      meaningEn: 'Meaning: “(For Madhi) let him wash his private part and perform Wudu (Ghusl is not required).”',
      ref: 'সহীহ বুখারী ২৬৯ · সহীহ মুসলিম ৩০৩',
      answerBn: '• মযী (Madhi): উত্তেজনার শুরুতে বের হওয়া পাতলা, স্বচ্ছ ও আঠালো তরল—যা বের হলে শরীর নিস্তেজ হয় না। এতে গোসল ফরজ হয় না! শুধু কাপড়ের লাগা অংশ ধুয়ে, লজ্জাস্থান ধুয়ে নামাজের অজু করলেই নামাজ সহীহ হবে।\n• মনী (Mani / বীর্য): তীব্র উত্তেজনাসহ ধাক্কা দিয়ে বের হওয়া ঘন সাদা তরল—যার পর শরীর নিস্তেজ হয়ে যায়। এটি নির্গত হলে পূর্ণ ফরজ গোসল (কুলি, নাকে পানি ও সারা শরীর ধোয়া) আবশ্যক।\n• ওদী (Wadi): প্রস্রাবের পর বের হওয়া ঘন ফোঁটা—এতেও শুধু ধুয়ে অজু করতে হয়।',
      answerEn: '• Madhi: Thin clear sticky fluid released during arousal without climax/exhaustion—only wash the stained area/private part and make Wudu (no Ghusl needed!).\n• Mani (Semen): Thick fluid emitted with peak climax followed by exhaustion—requires full Ghusl (mouth rinse, nose rinse, washing entire body).',
      actionBn: 'সতর্কতা: অনেক যুবক সামান্য মযী বের হলেই ভুল করে প্রতিদিন ফরজ গোসল মনে করে নামাজ ছেড়ে দেন—এটি শয়তানের ধোঁকা! সহীহ বিধান জানুন ও ওয়াক্তমতো নামাজ পড়ুন।',
      actionEn: 'Note: Never skip Salah thinking Madhi requires Ghusl—simply wash and make Wudu!',
    ),
    _YouthQAItem(
      id: 'yq_4',
      category: 'chastity',
      badgeBn: 'স্বপ্নদোষ ও রোজা',
      badgeEn: 'Wet Dream & Fasting',
      qBn: 'ঘুমের মধ্যে স্বপ্নদোষ হলে রোজা, নামাজ ও ফরজ গোসলের সঠিক নিয়ম কী?',
      qEn: 'What is the ruling on wet dreams during fasting and Salah?',
      arabic: 'إِذَا رَأَى أَحَدُكُمُ الْمَاءَ فَلْيَغْتَسِلْ',
      meaningBn: 'অর্থ: “তোমাদের কেউ ঘুম থেকে উঠে (কাপড়ে) বীর্যের ভেজা চিহ্ন দেখলে সে যেন ফরজ গোসল করে।”',
      meaningEn: 'Meaning: “If one of you wakes up and sees wetness (emission), let him perform Ghusl.”',
      ref: 'সহীহ বুখারী ২৮২ · মুসলিম ৩১৩',
      answerBn: 'স্বপ্নদোষ অনিচ্ছাকৃত প্রাকৃতিক প্রক্রিয়া, এতে কোনো গুনাহ নেই। দিনে বা রাতে রমজানের রোজা অবস্থায় স্বপ্নদোষ হলে রোজা ভাঙে না! তবে ঘুম থেকে জেগে ভেজা অনুভব করলে নামাজের আগে ফরজ গোসল (কুলি ও নাকে আলতো করে পানি দিয়ে—রোজাদারের ক্ষেত্রে গড়গড়া ছাড়া) করে পবিত্র হতে হবে।',
      answerEn: 'A wet dream is involuntary and carries zero sin, nor does it break a fast. Upon waking with wetness, perform Ghusl before praying (gently rinsing mouth/nose if fasting).',
      actionBn: 'আমল: ঘুমানোর আগে অজু করে, আয়াতুল কুরসী ও সূরা ইখলাস-ফালাক-নাস পড়ে ডান কাতে ঘুমান।',
      actionEn: 'Action: Sleep with Wudu after reciting Ayat al-Kursi and the 3 Quls.',
    ),
    _YouthQAItem(
      id: 'yq_5',
      category: 'mental',
      badgeBn: 'তাওবা ও প্রত্যাবর্তন',
      badgeEn: 'Repentance & Hope',
      qBn: 'বারবার ওয়াদা করেও পাপে পড়ে গেলে হতাশা কাটিয়ে কীভাবে আল্লাহর কাছে ফিরব?',
      qEn: 'How do I overcome despair and sincerely repent after repeated relapses?',
      arabic: 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا',
      meaningBn: 'অর্থ: “বলুন, হে আমার বান্দারা যারা নিজেদের ওপর অবিচার করেছ—তোমরা আল্লাহর রহমত থেকে নিরাশ হয়ো না। নিশ্চয় আল্লাহ সকল গুনাহ ক্ষমা করে দেন।”',
      meaningEn: 'Meaning: “Say: O My servants who have transgressed against themselves, do not despair of Allah’s mercy; indeed Allah forgives all sins.”',
      ref: 'সূরা আয-যুমার ৩৯:৫৩ · সহীহ মুসলিম ২৭৫৮',
      answerBn: 'শয়তানের সবচেয়ে বড় ফাঁদ হলো আপনাকে ভাবানো: "তুই তো বারবার পাপ করিস, তোর আর মাফ হবে না—নামাজ পড়ে কী হবে!" মনে রাখবেন, শতবার পাপ করেও লজ্জিত হয়ে ফিরে এলে আল্লাহ শতবারই ক্ষমা করেন। তবে প্রতিটি পতনের পর নিজেকে একটি নেক জরিমানা দিন—যেমন সাথে সাথে ২ রাকাত তাওবার নামাজ, ১ পৃষ্ঠা কুরআন তিলাওয়াত ও সামান্য সদকা।',
      answerEn: 'Shaytan’s deadliest trap is making you think your repentance is rejected. Never stop returning to Allah! Immediately after any slip, make Wudu, pray 2 Raka‘at Salat al-Tawbah, give charity, and strengthen your routine.',
      actionBn: 'আমল: নবীজি ﷺ বলেছেন—গুনাহের পরপরই নেক আমল করলে তা পাপকে মুছে দেয় (তিরমিযী ১৯৮৭)।',
      actionEn: 'Action: Follow every slip immediately with a good deed to wipe it out (Tirmidhi 1987).',
    ),
    _YouthQAItem(
      id: 'yq_6',
      category: 'chastity',
      badgeBn: 'অবিবাহিতদের বিধান',
      badgeEn: 'Unmarried Youth',
      qBn: 'বিয়ের বয়স বা সামর্থ্য এখনো না হলে যুবক-যুবতী নিজেদের চরিত্র বাঁচাবেন কীভাবে?',
      qEn: 'What should unmarried youth do if they cannot afford marriage yet?',
      arabic: 'يَا مَعْشَرَ الشَّبَابِ مَنِ اسْتَطَاعَ مِنْكُمُ الْبَاءَةَ فَلْيَتَزَوَّجْ ... وَمَنْ لَمْ يَسْتَطِعْ فَعَلَيْهِ بِالصَّوْمِ فَإِنَّهُ لَهُ وِجَاءٌ',
      meaningBn: 'অর্থ: “হে যুবসমাজ! তোমাদের মধ্যে যে বিয়ের সামর্থ্য রাখে সে যেন বিয়ে করে... আর যে সামর্থ্য রাখে না, সে যেন রোজা রাখে; কেননা রোজা তার যৌন উত্তেজনা দমনকারী।”',
      meaningEn: 'Meaning: “O young people! Whoever among you can afford marriage, let him marry... and whoever cannot, let him fast, for it is a shield for him.”',
      ref: 'সহীহ বুখারী ৫০৬৬ · সহীহ মুসলিম ১৪০০',
      answerBn: 'নবীজি ﷺ-এর প্রদত্ত প্রাকৃতিক ওষুধ হলো রোজা (প্রতি সোম ও বৃহস্পতিবার বা মাসে আইয়ামে বীযের ৩ রোজা)। রোজা শরীরের বাড়তি প্রবৃত্তি নিয়ন্ত্রণ করে এবং মনের তাকওয়া বাড়ায়। পাশাপাশি অতিরিক্ত উত্তেজক খাবার ও রাত জেগে একা থাকা কমিয়ে সুন্নাহসম্মত শৃঙ্খলায় ফিরতে হবে।',
      answerEn: 'Prophetic medicine for unmarried youth is voluntary fasting (Mondays & Thursdays, or 13–15 Hijri), paired with disciplined diet, sports, and building real-life skills toward Halal marriage.',
      actionBn: 'আমল: আগামী সোমবার ও বৃহস্পতিবার নফল রোজার নিয়ত করুন এবং দ্রুত হালাল উপার্জনের দক্ষতা গড়ে তুলুন।',
      actionEn: 'Action: Plan to fast this Monday & Thursday while investing daily in your career skills.',
    ),
    _YouthQAItem(
      id: 'yq_7',
      category: 'social',
      badgeBn: 'হারাম সম্পর্ক',
      badgeEn: 'Haram Relationships',
      qBn: 'প্রেম, ফ্রি-মিক্সিং ও "বিয়ের আগে চেনাজানা"-র নামে হারাম সম্পর্ক কেন ধ্বংসাত্মক?',
      qEn: 'Why are secret dating and pre-marital relationships harmful in Islam?',
      arabic: 'وَلَا تَقْرَبُوا الزِّنَا ۖ إِنَّهُ كَانَ فَاحِشَةً وَسَاءَ سَبِيلًا',
      meaningBn: 'অর্থ: “আর তোমরা ব্যভিচারের ধারেকাছেও যেয়ো না; নিশ্চয় এটি অত্যন্ত অশ্লীল ও নিকৃষ্ট পথ।”',
      meaningEn: 'Meaning: “And do not approach unlawful intimacy; indeed, it is ever an immorality and an evil way.”',
      ref: 'সূরা বনি ইসরাঈল ১৭:৩২',
      answerBn: 'আল্লাহ বলেননি "জিনা করো না", বলেছেন "জিনার কাছেও যেয়ো না"। অপ্রয়োজনীয় চ্যাটিং, নির্জন সাক্ষাৎ ও আবেগীয় সম্পর্ক বরকত কেড়ে নেয় এবং হৃদয় ভেঙে ফেলে। কাউকে বিয়ে করতে চাইলে গোপনে হারাম প্রেম নয়—সোজা উভয় পরিবারের অভিভাবকদের মাধ্যমে ইসলামিক পদ্ধতিতে প্রস্তাব দিন।',
      answerEn: 'Allah commands us not even to approach unlawful intimacy. Private chatting and emotional attachment erode peace and often ruin future marriages. If interested in someone, involve guardians honorably without secret dating.',
      actionBn: 'আমল: অপ্রয়োজনীয় বেগানা চ্যাট ও সম্পর্ক আজই আল্লাহর সন্তুষ্টির জন্য বিচ্ছিন্ন করুন—আল্লাহ উত্তম জীবনসঙ্গী দেবেন।',
      actionEn: 'Action: Cut off non-halal private chats for Allah’s sake; He will replace it with true Barakah.',
    ),
    _YouthQAItem(
      id: 'yq_8',
      category: 'social',
      badgeBn: 'ডিজিটাল সুরক্ষা',
      badgeEn: 'Digital Protection',
      qBn: 'সোশ্যাল মিডিয়া, শর্ট ভিডিও ও পপ-আপ বিজ্ঞাপনের ফিতনা থেকে চোখ বাঁচানোর টেকনিক্যাল উপায় কী?',
      qEn: 'How to protect your eyes on social media and smartphones?',
      arabic: 'إِنَّ السَّمْعَ وَالْبَصَرَ وَالْفُؤَادَ كُلُّ أُولَٰئِكَ كَانَ عَنْهُ مَسْئُولًا',
      meaningBn: 'অর্থ: “নিশ্চয় কান, চোখ ও অন্তর—এদের প্রত্যেকটি সম্পর্কেই (কিয়ামতের দিন) জিজ্ঞাসাবাদ করা হবে।”',
      meaningEn: 'Meaning: “Indeed, the hearing, the sight and the heart—about all those [one] will be questioned.”',
      ref: 'সূরা বনি ইসরাঈল ১৭:৩৬',
      answerBn: '১. ফোনের Private DNS-এ "family.adguard-dns.com" অথবা "cleanbrowsing.org" সেট করলে অ্যাডাল্ট সাইট ও বাজে বিজ্ঞাপন সিস্টেম-লেভেল থেকে বন্ধ হয়।\n২. যে পেজ, রিলস বা গ্রুপ থেকে খারাপ দৃশ্য আসে সেগুলোতে "Not Interested" / Unfollow দিন।\n৩. রুমের দরজা কখনো ভেতর থেকে লক করে একা মোবাইল দেখবেন না।',
      answerEn: '1. Configure Private DNS (e.g., family.adguard-dns.com) to block adult domains automatically.\n2. Unfollow triggering pages and disable autoplay.\n3. Never browse isolated behind locked doors.',
      actionBn: 'আমল: এখনই আপনার ফোনের সেটিংস থেকে ফ্যামিলি ফিল্টার DNS সক্রিয় করুন।',
      actionEn: 'Action: Enable Family Safe DNS in your phone settings right away.',
    ),
    _YouthQAItem(
      id: 'yq_9',
      category: 'mental',
      badgeBn: 'ক্যারিয়ার ও রিযিক',
      badgeEn: 'Career & Sustenance',
      qBn: 'পড়াশোনা, বেকারত্ব ও ভবিষ্যৎ রিযিকের দুশ্চিন্তা কীভাবে দূর করে সফল হব?',
      qEn: 'How should youth handle study stress, unemployment, and anxiety about Rizq?',
      arabic: 'وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا ۝ وَيَرْزُقْهُ مِنْ حَيْثُ لَا يَحْتَسِبُ',
      meaningBn: 'অর্থ: “আর যে আল্লাহকে ভয় করে, আল্লাহ তার জন্য উত্তরণের পথ তৈরি করে দেন এবং এমন উৎস থেকে রিযিক দান করেন যা সে কল্পনাও করেনি।”',
      meaningEn: 'Meaning: “And whoever fears Allah—He will make for him a way out and provide for him from where he does not expect.”',
      ref: 'সূরা আত-তালাক ৬৫:২–৩',
      answerBn: 'মুসলিম যুবকের সাফল্যের সূত্র দুটি: সর্বোচ্চ হালাল প্রচেষ্টা + আল্লাহর ওপর পূর্ণ তাওয়াক্কুল। ফজরের পর বরকতময় সময়ে পড়াশোনা ও দক্ষতা (কোডিং, ভাষা, ব্যবসা, কারিগরি কাজ) শেখায় সময় দিন। কখনোই হারাম চাকরি, ঘুষ, জুয়া বা সুদের দিকে ঝুঁকবেন না; হালালে অল্প হলেও বরকত অসীম।',
      answerEn: 'Prophetic formula for success: peak lawful effort + complete Tawakkul. Utilize early post-Fajr hours for focused study and real skills, and never compromise with haram income.',
      actionBn: 'আমল: ফজরের পর না ঘুমিয়ে প্রতিদিন অন্তত ১ ঘণ্টা স্কিল ডেভেলপমেন্ট ও কুরআন পাঠ করুন।',
      actionEn: 'Action: Stay awake after Fajr for 1 hour of focused learning and Quran.',
    ),
    _YouthQAItem(
      id: 'yq_10',
      category: 'mental',
      badgeBn: 'মানসিক প্রশান্তি',
      badgeEn: 'Peace & Depression',
      qBn: 'একাকীত্ব, বিষণ্ণতা ও অর্থহীন হতাশা দূর করার কুরআনিক চিকিৎসা কী?',
      qEn: 'What is the Quranic remedy for loneliness, anxiety, and depression?',
      arabic: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      meaningBn: 'অর্থ: “জেনে রাখো, একমাত্র আল্লাহর জিকিরের মাধ্যমেই অন্তরসমূহ প্রশান্তি লাভ করে।”',
      meaningEn: 'Meaning: “Unquestionably, by the remembrance of Allah do hearts find rest.”',
      ref: 'সূরা আর-রা‘দ ১৩:২৮',
      answerBn: 'আত্মা তৈরি হয়েছে আল্লাহর স্মরণের জন্য—অন্তরের শূন্যতা কোনো বিনোদন বা ফলোয়ারে ভরে না। দৈনিক ৫ ওয়াক্ত নামাজ জামাতে/শান্তভাবে আদায়, মা-বাবার খেদমত, সূরা দুহা ও ইনশিরাহ অর্থসহ পড়া এবং সৎ বন্ধুদের হালাকায় যুক্ত হলে ইনশাআল্লাহ গভীর বিষণ্ণতা কেটে যায়। (চিকিৎসাগত প্রয়োজনে বিশেষজ্ঞ ডাক্তারের পরামর্শও সুন্নাহ)।',
      answerEn: 'The soul rests in Allah’s remembrance. Establish calm unhurried Salah, reflect on Surah Ad-Duha, connect with righteous friends, serve your parents, and seek medical care when clinically needed.',
      actionBn: 'আমল: মন ভারী লাগলেই সূরা আদ-দুহা (৯৩) অর্থসহ পড়ুন এবং মা-বাবা বা সৎ কোনো ভাইয়ের সাথে কথা বলুন।',
      actionEn: 'Action: Read Surah Ad-Duha with translation whenever heavy-hearted.',
    ),
    _YouthQAItem(
      id: 'yq_11',
      category: 'social',
      badgeBn: 'মা-বাবা ও আদব',
      badgeEn: 'Parents & Respect',
      qBn: 'মা-বাবার সাথে মতের অমিল ও কঠোর আচরণের সময় একজন যুবকের আচরণ কেমন হবে?',
      qEn: 'How should youth handle generational disagreements with parents respectfully?',
      arabic: 'فَلَا تَقُل لَّهُمَا أُفٍّ وَلَا تَنْهَرْهُمَا وَقُل لَّهُمَا قَوْلًا كَرِيمًا',
      meaningBn: 'অর্থ: “সুতরাং তাদের উভয়কে “উফ” পর্যন্ত বলো না, তাদের ধমক দিও না এবং তাদের সাথে সম্মানজনক কোমল কথা বলো।”',
      meaningEn: 'Meaning: “Say not to them a word of disrespect (‘uff’), nor repel them, but speak to them a noble word.”',
      ref: 'সূরা বনি ইসরাঈল ১৭:২৩',
      answerBn: 'ক্যারিয়ার বা বিয়ের মতো বিষয়ে মা-বাবার সাথে দ্বিমত থাকতেই পারে, কিন্তু গলার স্বর উঁচু করা বা বিরক্তি প্রকাশ করা জায়েয নয়। শান্ত সময়ে বিনয়ের সাথে নিজের যুক্তি তুলে ধরুন, তাঁদের জন্য হাত তুলে দোয়া করুন এবং মনে রাখবেন—মা-বাবার সন্তুষ্টির মাঝেই আল্লাহর সন্তুষ্টি নিহিত।',
      answerEn: 'Even when respectfully disagreeing on career or personal choices, never raise your voice. Wait for calm moments, speak with humility, and pray for them daily.',
      actionBn: 'আমল: আজ কোনো কারণ ছাড়াই মা-বাবাকে সালাম দিয়ে তাঁদের খোঁজখবর নিন ও দোয়া চান।',
      actionEn: 'Action: Greet your parents warmly today and ask for their duas.',
    ),
    _YouthQAItem(
      id: 'yq_12',
      category: 'mental',
      badgeBn: 'সময় ও প্রোডাক্টিভিটি',
      badgeEn: 'Time & Productivity',
      qBn: 'নেশা, অতিরিক্ত গেমিং ও সময় অপচয় ছেড়ে প্রোডাক্টিভ মুসলিম যুবক হওয়ার রুটিন কী?',
      qEn: 'How to break gaming/substance habits and become a productive Muslim youth?',
      arabic: 'مِنْ حُسْنِ إِسْلَامِ الْمَرْءِ تَرْكُهُ مَا لَا يَعْنِيهِ',
      meaningBn: 'অর্থ: “ব্যক্তির ইসলামের সৌন্দর্য হলো—সে অনর্থক (অপ্রয়োজনীয়) কথা ও কাজ পরিহার করবে।”',
      meaningEn: 'Meaning: “Part of the perfection of a person’s Islam is leaving that which does not concern him.”',
      ref: 'জামে আত-তিরমিযী ২৩১৭',
      answerBn: 'একবারে সব ছাড়ার বদলে রাত ১১টার পর ডিভাইস অফ রাখা, ডোপামিন ডিটক্স (অপ্রয়োজনীয় রিলস/গেম অ্যাপের টাইম লিমিট), আসরের পর মাঠে খেলাধুলা এবং সৎ বন্ধু নির্বাচন করলে মাত্র ২১ দিনে মস্তিষ্কের ডোপামিন রিসেট হয়ে কাজে মন বসতে শুরু করে।',
      answerEn: 'Shut down screens by 11 PM, set strict app limits, engage in physical sports after Asr, and choose righteous friends—your focus rebounds dramatically in 21 days.',
      actionBn: 'আমল: আগামী ৭ দিন রাত ১১টার পর মোবাইল অন্য ঘরে চার্জে রেখে ঘুমাবেন বলে সিদ্ধান্ত নিন।',
      actionEn: 'Action: Commit to charging your phone outside your bedroom after 11 PM for 7 days.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          QalbeLocaleService.tr('যৌবন, চরিত্র ও প্রশ্নোত্তর', 'Youth Guidance & Q&A'),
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                QalbeLocaleService.tr('ইসলামিক যুব গাইড ও সমাধান', 'Authentic Youth Solutions'),
                                style: qalbeBnStyle(color: const Color(0xFFA5F3FC), fontSize: 11, fontWeight: FontWeight.w800),
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                QalbeNativeBridge.playSound('click');
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TaqwaShieldScreen(
                                      totalVictories: _victories,
                                      onVictory: _recordVictory,
                                    ),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(99),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: QalbePalette.emerald,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.shield_rounded, color: Colors.white, size: 13),
                                    const SizedBox(width: 4),
                                    Text(
                                      QalbeLocaleService.tr('তাকওয়া ঢাল', 'SOS Shield'),
                                      style: qalbeBnStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'إِنَّهُمْ فِتْيَةٌ آمَنُوا بِرَبِّهِمْ وَزِدْنَاهُمْ هُدًى',
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: qalbeArabicStyle(fontSize: 20, color: Colors.white, height: 1.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          QalbeLocaleService.tr(
                            'অর্থ: “নিশ্চয় তারা ছিল কয়েকজন যুবক যারা তাদের রবের প্রতি ঈমান এনেছিল এবং আমি তাদের সৎপথে চলার শক্তি বাড়িয়ে দিয়েছিলাম।” · সূরা কাহাফ ১৮:১৩',
                            'Meaning: “Indeed, they were youths who believed in their Lord, and We increased them in guidance.” · Al-Kahf 18:13',
                          ),
                          textAlign: TextAlign.center,
                          style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.4, fontWeight: FontWeight.w700),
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
                Tab(text: QalbeLocaleService.tr('প্রশ্ন ও উত্তর', 'Q&A')),
                Tab(text: QalbeLocaleService.tr('আলোচনা', 'Discussions')),
                Tab(text: QalbeLocaleService.tr('দোয়া ও সুরক্ষা', 'Duas & Shield')),
                Tab(text: QalbeLocaleService.tr('বিবাহ প্রস্তুতি', 'Marriage Prep')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildQaTab(isDark, isBn),
                _buildDiscussionsTab(isDark, isBn),
                _buildDuasTab(isDark, isBn),
                _buildMarriagePrepTab(isDark, isBn),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQaTab(bool isDark, bool isBn) {
    final q = _query.trim().toLowerCase();
    final filtered = _qaItems.where((item) {
      if (_cat != 'all' && item.category != _cat) return false;
      if (q.isEmpty) return true;
      return item.qBn.toLowerCase().contains(q) ||
          item.qEn.toLowerCase().contains(q) ||
          item.answerBn.toLowerCase().contains(q) ||
          item.answerEn.toLowerCase().contains(q) ||
          item.badgeBn.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _query = v),
          style: qalbeBnStyle(fontSize: 13.5),
          decoration: InputDecoration(
            hintText: QalbeLocaleService.tr(
              'যৌবন, দৃষ্টি, মযী-মনী, তাওবা বা ক্যারিয়ার লিখুন...',
              'Search gaze, purity fiqh, repentance, career...',
            ),
            hintStyle: qalbeBnStyle(color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted, fontSize: 13),
            prefixIcon: const Icon(Icons.search_rounded, color: QalbePalette.royalBlue),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
            filled: true,
            fillColor: isDark ? QalbePalette.darkCard : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _catChip('all', QalbeLocaleService.tr('সব প্রশ্ন (${QalbeLocaleService.formatDigits(_qaItems.length)})', 'All (${_qaItems.length})'), isDark),
              const SizedBox(width: 8),
              _catChip('chastity', QalbeLocaleService.tr('চরিত্র ও পবিত্রতা', 'Chastity & Fiqh'), isDark),
              const SizedBox(width: 8),
              _catChip('mental', QalbeLocaleService.tr('তাওবা ও মানসিকতা', 'Mindset & Repentance'), isDark),
              const SizedBox(width: 8),
              _catChip('social', QalbeLocaleService.tr('সোশ্যাল ও পরিবার', 'Social & Family'), isDark),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: qalbeCardDecoration(isDark),
            child: Center(
              child: Text(
                QalbeLocaleService.tr('কোনো প্রশ্ন পাওয়া যায়নি।', 'No matching questions found.'),
                style: qalbeBnStyle(color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
              ),
            ),
          )
        else
          for (final item in filtered) _qaCard(item, isDark, isBn),
      ],
    );
  }

  Widget _catChip(String value, String label, bool isDark) {
    final active = _cat == value;
    return GestureDetector(
      onTap: () {
        QalbeNativeBridge.playSound('toggle');
        setState(() => _cat = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: active ? QalbePalette.royalBlue : (isDark ? QalbePalette.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? QalbePalette.royalBlue : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder)),
        ),
        child: Text(
          label,
          style: qalbeBnStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : (isDark ? Colors.white : QalbePalette.deepSapphire),
          ),
        ),
      ),
    );
  }

  Widget _qaCard(_YouthQAItem item, bool isDark, bool isBn) {
    final accent = item.category == 'chastity'
        ? QalbePalette.emerald
        : (item.category == 'mental' ? QalbePalette.violet : QalbePalette.royalBlue);
    final qText = isBn ? item.qBn : item.qEn;
    final mText = isBn ? item.meaningBn : item.meaningEn;
    final aText = isBn ? item.answerBn : item.answerEn;
    final actText = isBn ? item.actionBn : item.actionEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark, accentBorder: accent.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.11),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  isBn ? item.badgeBn : item.badgeEn,
                  style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w900, color: accent),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy_rounded, size: 17),
                onPressed: () => _copy('$qText\n\n${item.arabic}\n$mText (${item.ref})\n\n$aText\n\n$actText', qText),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            qText,
            style: qalbeBnStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : QalbePalette.deepSapphire,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.14 : 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: qalbeArabicStyle(fontSize: 18.5, height: 1.75, color: isDark ? Colors.white : QalbePalette.deepSapphire),
                ),
                const SizedBox(height: 6),
                Text(
                  mText,
                  style: qalbeBnStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepSapphire,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(item.ref, textAlign: TextAlign.right, style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: accent)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(aText, style: qalbeBnStyle(fontSize: 13.2, height: 1.6)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: QalbePalette.emerald.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified_rounded, size: 16, color: QalbePalette.emerald),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    actText,
                    style: qalbeBnStyle(
                      fontSize: 12.2,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
                      height: 1.48,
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

  Widget _discussionCard({
    required bool isDark,
    required String badge,
    required String title,
    required String arabic,
    required String meaning,
    required String ref,
    required String body,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: qalbeCardDecoration(isDark, accentBorder: color.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: isDark ? 0.22 : 0.10), borderRadius: BorderRadius.circular(99)),
              child: Text(badge, style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w900, color: color)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: qalbeBnStyle(fontSize: 15.2, fontWeight: FontWeight.w900, color: isDark ? Colors.white : QalbePalette.deepSapphire, height: 1.35),
          ),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withValues(alpha: isDark ? 0.14 : 0.06), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(arabic, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: qalbeArabicStyle(fontSize: 18.5, height: 1.75)),
                const SizedBox(height: 6),
                Text(meaning, style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700, height: 1.5)),
                const SizedBox(height: 3),
                Text(ref, textAlign: TextAlign.right, style: qalbeBnStyle(fontSize: 10.8, fontWeight: FontWeight.w800, color: color)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(body, style: qalbeBnStyle(fontSize: 13.2, height: 1.62)),
        ],
      ),
    );
  }

  Widget _buildDiscussionsTab(bool isDark, bool isBn) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
      children: [
        _discussionCard(
          isDark: isDark,
          badge: QalbeLocaleService.tr('আলোচনা ১ · হিসাব ও দায়বদ্ধতা', 'Topic 1 · Accountability'),
          title: QalbeLocaleService.tr('কিয়ামতের দিন যৌবনের বিশেষ হিসাব', 'The Special Question About Youth on Judgment Day'),
          arabic: 'لَا تَزُولُ قَدَمَا ابْنِ آدَمَ يَوْمَ الْقِيَامَةِ مِنْ عِنْدِ رَبِّهِ حَتَّى يُسْأَلَ عَنْ خَمْسٍ: عَنْ عُمُرِهِ فِيمَ أَفْنَاهُ، وَعَنْ شَبَابِهِ فِيمَ أَبْلَاهُ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “কিয়ামতের দিন পাঁচটি বিষয়ে জিজ্ঞাসিত না হওয়া পর্যন্ত কোনো আদম সন্তানের পা এক কদমও নড়তে পারবে না: তার জীবনকাল কোন কাজে ব্যয় করেছে, এবং তার যৌবনকাল কোন কাজে ক্ষয় করেছে...”',
            'Meaning: “The feet of the son of Adam will not move on Judgment Day until asked about five things: his life and how he spent it, and his youth and how he used it...”',
          ),
          ref: QalbeLocaleService.tr('সুনানে আত-তিরমিযী ২৪১৬ (হাসান)', 'Jami at-Tirmidhi 2416'),
          body: QalbeLocaleService.tr(
            'লক্ষ্য করুন—পুরো জীবনকাল সম্পর্কে জিজ্ঞাসার পর আল্লাহ তাআলা বিশেষভাবে আবার আলাদা করে "যৌবনকাল"-এর হিসাব নেবেন! কারণ যৌবনে রক্ত গরম থাকে, শারীরিক শক্তি ও স্বপ্ন থাকে তুঙ্গে। এ সময়ের এক ওয়াক্ত নামাজ, এক ফোঁটা চোখের পানি ও একবার হারাম থেকে দৃষ্টি ফিরিয়ে নেওয়া বৃদ্ধ বয়সের হাজার ইবাদতের চেয়েও আল্লাহর কাছে বেশি দামি।',
            'Even after asking about one’s entire lifetime, Allah specifically asks about youth separately—because desires and energy peak then. Guarding yourself during these golden years holds immense weight.',
          ),
          color: QalbePalette.royalBlue,
        ),
        _discussionCard(
          isDark: isDark,
          badge: QalbeLocaleService.tr('আলোচনা ২ · ইউসুফ (আ.)-এর আদর্শ', 'Topic 2 · Prophet Yusuf (AS)'),
          title: QalbeLocaleService.tr('নির্জন ঘরের কঠিন পরীক্ষায় যুবকের "মা‘আযাল্লাহ!"', 'Saying "Ma‘azAllah" When Alone With Temptation'),
          arabic: 'وَرَاوَدَتْهُ الَّتِي هُوَ فِي بَيْتِهَا عَن نَّفْسِهِ وَغَلَّقَتِ الْأَبْوَابَ وَقَالَتْ هَيْتَ لَكَ ۚ قَالَ مَعَاذَ اللَّهِ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “আর যে নারীর ঘরে সে ছিল, সে তাকে ফুসলাতে লাগল এবং সব দরজা বন্ধ করে দিয়ে বলল: চলে এসো! ইউসুফ বললেন: আমি আল্লাহর আশ্রয় চাই!”',
            'Meaning: “She in whose house he was sought to seduce him, locked the doors and said: Come! He said: I seek refuge in Allah!”',
          ),
          ref: QalbeLocaleService.tr('সূরা ইউসুফ ১২:২৩', 'Surah Yusuf 12:23'),
          body: QalbeLocaleService.tr(
            'হযরত ইউসুফ (আ.) ছিলেন এক অচেনা দেশে, পূর্ণ যৌবনের অধিকারী, কেউ দেখার ছিল না এবং দরজাও বন্ধ ছিল। তবুও তিনি যুক্তিতর্কে না গিয়ে তাৎক্ষণিক "মা‘আযাল্লাহ" বলে দরজার দিকে দৌড় দিলেন! আজ আমাদের হাতের ফোনেও সেই বন্ধ দরজার ফিতনা। আসুন ইউসুফ (আ.)-এর মতো পালিয়ে আসি এবং আল্লাহর কাছে নৈতিক দৃঢ়তা চাই।',
            'Yusuf (AS) had every worldly excuse—youth, secrecy, locked doors—yet he didn’t negotiate with temptation; he cried "I seek refuge in Allah" and ran toward the door. Our locked doors today are smartphone screens.',
          ),
          color: QalbePalette.emerald,
        ),
        _discussionCard(
          isDark: isDark,
          badge: QalbeLocaleService.tr('আলোচনা ৩ · আরশের ছায়া', 'Topic 3 · Shade of the Throne'),
          title: QalbeLocaleService.tr('যে যুবকের ঠিকানা কিয়ামতের দিন আল্লাহর আরশের ছায়া', 'Youth Sheltered Under the Throne of Allah'),
          arabic: 'سَبْعَةٌ يُظِلُّهُمُ اللَّهُ فِي ظِلِّهِ يَوْمَ لَا ظِلَّ إِلَّا ظِلُّهُ ... وَشَابٌّ نَشَأَ فِي عِبَادَةِ رَبِّهِ',
          meaning: QalbeLocaleService.tr(
            'অর্থ: “যেদিন আল্লাহর (আরশের) ছায়া ছাড়া আর কোনো ছায়া থাকবে না, সেদিন আল্লাহ সাত শ্রেণির মানুষকে তাঁর ছায়ায় আশ্রয় দেবেন... তাদের একজন হলো: সেই যুবক যে তার রবের ইবাদতের মধ্য দিয়ে বেড়ে উঠেছে।”',
            'Meaning: “Seven whom Allah will shade in His shade on the Day when there is no shade but His... including a youth who grew up in the worship of his Lord.”',
          ),
          ref: QalbeLocaleService.tr('সহীহ বুখারী ৬৬০ · মুসলিম ১০৩১', 'Sahih Bukhari 660 · Muslim 1031'),
          body: QalbeLocaleService.tr(
            'হাদিসে "বৃদ্ধ" নয়, বরং "শাব্বুন" বা "যুবক"-কে বিশেষভাবে বলা হয়েছে। সমাজ যখন পাপাচারে ডুবে থাকে, তখনো যে যুবক ফজরে মসজিদে যায়, সৎপথে আয় করে ও চরিত্র রক্ষা করে—আল্লাহ ফেরেশতাদের সামনে সেই যুবককে নিয়ে গর্ব করেন!',
            'Notice the Hadith specifically honors a youth who grows up worshipping Allah despite modern distractions.',
          ),
          color: QalbePalette.violet,
        ),
      ],
    );
  }

  Widget _buildDuasTab(bool isDark, bool isBn) {
    final duas = [
      (
        QalbeLocaleService.tr('১. হিদায়াত, তাকওয়া, পবিত্রতা ও স্বাবলম্বিতার দোয়া', '1. Dua for Guidance, Taqwa, Chastity & Self-Sufficiency'),
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى',
        QalbeLocaleService.tr('আল্লাহুম্মা ইন্নী আসআলুকাল হুদা ওয়াত্তুক্বা ওয়াল আফাফা ওয়াল গিনা।', 'Allahumma inni as’alukal-huda wat-tuqa wal-‘afafa wal-ghina.'),
        QalbeLocaleService.tr('অর্থ: “হে আল্লাহ! আমি আপনার কাছে হিদায়াত, তাকওয়া (আল্লাহভীতি), চারিত্রিক পবিত্রতা এবং অমুখাপেক্ষী সচ্ছলতা প্রার্থনা করছি।”', 'Meaning: “O Allah, I ask You for guidance, piety, chastity, and self-sufficiency.”'),
        'সহীহ মুসলিম ২৭২১',
      ),
      (
        QalbeLocaleService.tr('২. অন্তর ও চরিত্র পবিত্র রাখার নবীজির ﷺ দোয়া', '2. Prophetic Dua to Purify the Heart & Guard Chastity'),
        'اللَّهُمَّ اغْفِرْ ذَنْبِي وَطَهِّرْ قَلْبِي وَحَصِّنْ فَرْجِي',
        QalbeLocaleService.tr('আল্লাহুম্মাগফির যাম্বী ওয়া ত্বাহহির ক্বালবী ওয়া হাসসিন ফারজী।', 'Allahumma-ghfir dhanbi wa tahhir qalbi wa hassin farji.'),
        QalbeLocaleService.tr('অর্থ: “হে আল্লাহ! আমার গুনাহ ক্ষমা করুন, আমার অন্তরকে পবিত্র করুন এবং আমার লজ্জাস্থানকে (পাপ থেকে) সুরক্ষিত রাখুন।” (এক যুবক জিনার অনুমতি চাইতে এলে নবীজি ﷺ তার বুকে হাত রেখে এই দোয়া করেছিলেন)', 'Meaning: “O Allah, forgive my sin, purify my heart, and guard my chastity.” (Taught to a young man seeking help)'),
        'মুসনাদে আহমদ ২২২১১ (সহীহ)',
      ),
      (
        QalbeLocaleService.tr('৩. ফিতনার সময় ইউসুফ (আ.)-এর আশ্রয় প্রার্থনা', '3. Prophet Yusuf’s Dua Against Temptation'),
        'رَبِّ السِّجْنُ أَحَبُّ إِلَيَّ مِمَّا يَدْعُونَنِي إِلَيْهِ ۖ وَإِلَّا تَصْرِفْ عَنِّي كَيْدَهُنَّ أَصْبُ إِلَيْهِنَّ وَأَكُن مِّنَ الْجَاهِلِينَ',
        QalbeLocaleService.tr('রাব্বিস সিজনু আহাব্বু ইলাইয়্যা মিম্মা ইয়াদঊনানী ইলাইহ, ওয়া ইল্লা তাসরিফ আন্নী কাইদাহুন্না আসবু ইলাইহিন্না ওয়া আকুম মিনাল জাহিলীন।', 'Rabbis-sijnu ahabbu ilayya mimma yad‘unani ilayh...'),
        QalbeLocaleService.tr('অর্থ: “হে আমার রব! তারা আমাকে যে পাপের দিকে ডাকছে তার চেয়ে কারাগারই আমার কাছে অধিক প্রিয়। আপনি যদি তাদের চক্রান্ত আমার থেকে প্রতিহত না করেন, তবে আমি তাদের প্রতি আকৃষ্ট হয়ে পড়ব এবং অজ্ঞদের অন্তর্ভুক্ত হয়ে যাব।”', 'Meaning: “My Lord, prison is dearer to me than what they invite me to. Unless You turn away their plot from me, I might incline toward them.”'),
        'সূরা ইউসুফ ১২:৩৩',
      ),
      (
        QalbeLocaleService.tr('৪. কান, চোখ ও অন্তরের অনিষ্ট থেকে পানাহ', '4. Refuge From Evil of Hearing, Sight & Desires'),
        'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ شَرِّ سَمْعِي، وَمِنْ شَرِّ بَصَرِي، وَمِنْ شَرِّ لِسَانِي، وَمِنْ شَرِّ قَلْبِي، وَمِنْ شَرِّ مَنِيِّي',
        QalbeLocaleService.tr('আল্লাহুম্মা ইন্নী আঊযু বিকা মিন শাররি সামঈ, ওয়া মিন শাররি বাসারী, ওয়া মিন শাররি লিসানী, ওয়া মিন শাররি ক্বালবী, ওয়া মিন শাররি মানিয়্যী।', 'Allahumma inni a‘udhu bika min sharri sam‘i, wa basari, wa lisani, wa qalbi, wa maniyyi.'),
        QalbeLocaleService.tr('অর্থ: “হে আল্লাহ! আমি আপনার কাছে আশ্রয় চাই আমার কানের, চোখের, জিহ্বার, অন্তরের এবং যৌন তাড়নার অনিষ্ট থেকে।”', 'Meaning: “O Allah, I seek refuge in You from the evil of my hearing, my sight, my tongue, my heart, and my carnal desires.”'),
        'সুনানে আবু দাউদ ১৫৫১ (সহীহ)',
      ),
      (
        QalbeLocaleService.tr('৫. দ্বীনের ওপর অন্তর অটল রাখার দোয়া', '5. Dua for Steadfastness of Heart'),
        'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
        QalbeLocaleService.tr('ইয়া মুক্বাল্লিবাল ক্বুলূব ছাব্বিত ক্বালবী আলা দীনিক।', 'Ya Muqallibal-qulubi thabbit qalbi ‘ala dinik.'),
        QalbeLocaleService.tr('অর্থ: “হে অন্তরসমূহের পরিবর্তনকারী! আমার অন্তরকে আপনার দ্বীনের ওপর দৃঢ় ও অবিচল রাখুন।”', 'Meaning: “O Turner of hearts, keep my heart firm upon Your religion.”'),
        'জামে আত-তিরমিযী ৩৫২২',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            QalbeNativeBridge.playSound('click');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TaqwaShieldScreen(totalVictories: _victories, onVictory: _recordVictory),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: QalbePalette.emeraldGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.tr('জরুরি ফিতনা থেকে বাঁচতে তাকওয়া ঢাল চালু করুন', 'Launch Taqwa Shield (10-Min SOS)'),
                        style: qalbeBnStyle(color: Colors.white, fontSize: 13.8, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        QalbeLocaleService.tr('ব্রিদিং টাইমার, আয়াত, হাদিস ও তাৎক্ষণিক আমল (${QalbeLocaleService.formatDigits(_victories)} বার বিজয়)', 'Breathing timer, Quran, Hadith & steps'),
                        style: qalbeBnStyle(color: const Color(0xFFCCFBF1), fontSize: 11.2, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 15),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (final d in duas)
          Container(
            margin: const EdgeInsets.only(bottom: 13),
            padding: const EdgeInsets.all(15),
            decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.royalBlue.withValues(alpha: 0.28)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(d.$1, style: qalbeBnStyle(fontSize: 14, fontWeight: FontWeight.w900, color: QalbePalette.royalBlue)),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      onPressed: () => _copy('${d.$1}\n${d.$2}\n${d.$3}\n${d.$4} (${d.$5})', d.$1),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: QalbePalette.royalBlue.withValues(alpha: isDark ? 0.14 : 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    d.$2,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: qalbeArabicStyle(fontSize: 19.5, height: 1.8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(d.$3, style: qalbeBnStyle(fontSize: 12.2, fontWeight: FontWeight.w700, color: QalbePalette.emerald)),
                const SizedBox(height: 5),
                Text(d.$4, style: qalbeBnStyle(fontSize: 12.8, height: 1.55)),
                const SizedBox(height: 4),
                Text(d.$5, textAlign: TextAlign.right, style: qalbeBnStyle(fontSize: 11, fontWeight: FontWeight.w800, color: QalbePalette.cyan)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMarriagePrepTab(bool isDark, bool isBn) {
    final steps = [
      (
        '১',
        QalbeLocaleService.tr('হালাল বিয়ের জন্য দ্বীনদার জীবনসঙ্গী নির্বাচন', 'Choosing a Righteous Spouse'),
        'تُنْكَحُ الْمَرْأَةُ لِأَرْبَعٍ ... فَاظْفَرْ بِذَاتِ الدِّينِ تَرِبَتْ يَدَاكَ',
        QalbeLocaleService.tr(
          'অর্থ: “নারীকে চারটি গুণ দেখে বিয়ে করা হয়: সম্পদ, বংশ, সৌন্দর্য ও দ্বীনদারি; তবে তুমি দ্বীনদারিকেই প্রাধান্য দাও—নতুবা ক্ষতিগ্রস্ত হবে।” (সহীহ বুখারী ৫০৯০)',
          'Meaning: “A spouse is sought for four traits: wealth, lineage, beauty, and religion; choose the religious one and prosper.” (Bukhari 5090)',
        ),
        QalbeLocaleService.tr(
          'যৌবনের অহেতুক সম্পর্কের বদলে এমন সঙ্গী খুঁজুন যিনি নামাজি, চরিত্রবান এবং আপনার আখিরাতের যাত্রায় সঙ্গী হবেন।',
          'Look beyond temporary looks to character, Salah commitment, and kindness.',
        ),
      ),
      (
        '২',
        QalbeLocaleService.tr('আর্থিক, মানসিক ও দায়িত্বশীলতার প্রস্তুতি', 'Financial & Emotional Readiness'),
        'وَأَنكِحُوا الْأَيَامَىٰ مِنكُمْ وَالصَّالِحِينَ ... إِن يَكُونُوا فُقَرَاءَ يُغْنِهِمُ اللَّهُ مِن فَضْلِهِ',
        QalbeLocaleService.tr(
          'অর্থ: “তোমাদের মধ্যকার অবিবাহিতদের বিয়ে দাও... তারা যদি অভাবী হয়, তবে আল্লাহ নিজ অনুগ্রহে তাদেরকে সচ্ছল করে দেবেন।” (সূরা নূর ২৪:৩২)',
          'Meaning: “Marry off the single among you... if they are poor, Allah will enrich them from His bounty.” (Al-Nur 24:32)',
        ),
        QalbeLocaleService.tr(
          'বিয়ের আগে কোটিপতি হওয়া শর্ত নয়, তবে নিজ ও স্ত্রীর ন্যূনতম ভরণপোষণের সক্ষমতা, রাগ নিয়ন্ত্রণ ও মা-বাবা এবং স্ত্রীর মাঝে ভারসাম্য রক্ষার মানসিক পরিপক্বতা তৈরি করুন।',
          'You don’t need a fortune before marriage—develop steady lawful income, emotional maturity, and anger control.',
        ),
      ),
      (
        '৩',
        QalbeLocaleService.tr('সহজ মহর ও অনাড়ম্বর সুন্নাহ বিবাহ', 'Simple Mahr & Barakah in Marriage'),
        'أَعْظَمُ النِّكَاحِ بَرَكَةً أَيْسَرُهُ مَؤُونَةً',
        QalbeLocaleService.tr(
          'অর্থ: “সবচেয়ে বরকতময় বিবাহ হলো সেটি, যার খরচ ও মহর সবচেয়ে সহজ ও সহনীয়।” (মুসনাদে আহমদ ২৪৫৯৫)',
          'Meaning: “The marriage most blessed is the one easiest in expense and burden.” (Musnad Ahmad 24595)',
        ),
        QalbeLocaleService.tr(
          'অযথা যৌতুক, অপচয় ও শো-অফ বর্জন করে দুই পরিবার মিলে সহজ সুন্নাহর বিবাহে উৎসাহিত হলে সমাজ থেকে অনেক হারাম সম্পর্ক ও ফিতনা দূর হয়ে যাবে।',
          'Reject dowry and lavish waste; simple Sunnah marriages protect society’s youth.',
        ),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
      children: [
        for (final s in steps)
          Container(
            margin: const EdgeInsets.only(bottom: 13),
            padding: const EdgeInsets.all(15),
            decoration: qalbeCardDecoration(isDark, accentBorder: QalbePalette.violet.withValues(alpha: 0.3)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: QalbePalette.violet,
                      child: Text(QalbeLocaleService.formatDigits(s.$1), style: qalbeBnStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 9),
                    Expanded(child: Text(s.$2, style: qalbeBnStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: QalbePalette.violet))),
                  ],
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(color: QalbePalette.violet.withValues(alpha: isDark ? 0.14 : 0.06), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(s.$3, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: qalbeArabicStyle(fontSize: 18.5, height: 1.75)),
                      const SizedBox(height: 5),
                      Text(s.$4, style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 1.5)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(s.$5, style: qalbeBnStyle(fontSize: 13, height: 1.58)),
              ],
            ),
          ),
        const SizedBox(height: 4),
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            QalbeNativeBridge.playSound('click');
            Navigator.push(context, MaterialPageRoute(builder: (_) => const FamilySunnahScreen()));
          },
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(gradient: QalbePalette.primaryBtnGradient, borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                const Icon(Icons.family_restroom_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        QalbeLocaleService.tr('দাম্পত্য ও পারিবারিক সুন্নাহ গাইড পড়ুন', 'Open Marriage & Family Sunnah Guide'),
                        style: qalbeBnStyle(color: Colors.white, fontSize: 13.8, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        QalbeLocaleService.tr('বাসর রাত, হালাল ভালোবাসা, দাম্পত্য দোয়া ও সন্তান লালন-পালন', 'Wedding night sunnah, halal love & parenting'),
                        style: qalbeBnStyle(color: const Color(0xFFE0F2FE), fontSize: 11.2, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
