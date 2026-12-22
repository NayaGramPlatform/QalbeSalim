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
  String _masalaSearch = '';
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
    _RozaBreakItem(
      titleBn: 'গ্লুকোজ বা পুষ্টিকর স্যালাইন (IV Drip)',
      titleEn: 'Nutritional / Glucose IV Drip',
      status: 'qaza',
      detailBn: 'অসুস্থতা ছাড়া শক্তি বৃদ্ধির জন্য গ্লুকোজ স্যালাইন নিলে রোজা ভেঙে যায় (কাজা আদায় করতে হবে)। জরুরি চিকিৎসা স্যালাইনে পরে কাজা করবেন।',
      detailEn: 'Nutritional glucose IV drips intended for nourishment break the fast (1 Qaza required).',
    ),
    _RozaBreakItem(
      titleBn: 'দাঁত তোলা বা ডেন্টাল ফিলিং (রক্ত না গিলে)',
      titleEn: 'Dental Extraction or Filling (Without Swallowing)',
      status: 'safe',
      detailBn: 'জরুরি দাঁতের চিকিৎসা বা ফিলিং করালে এবং রক্ত বা ঔষধ গলায় না গেলে রোজা ভাঙে না। রক্ত গিলে ফেললে কাজা করতে হবে।',
      detailEn: 'Dental work does not break the fast as long as blood or medication is not swallowed.',
    ),
    _RozaBreakItem(
      titleBn: 'অনিচ্ছাকৃত ধুলা, ধোঁয়া বা মাছি গলায় যাওয়া',
      titleEn: 'Dust, Smoke or Fly Entering Unintentionally',
      status: 'safe',
      detailBn: 'পথে চলতে গিয়ে অনিচ্ছায় ধুলাবালি, গাড়ির ধোঁয়া বা মশা-মাছি গলায় ঢুকে গেলে রোজা ভাঙে না।',
      detailEn: 'Inhaling street dust, smoke, or a tiny insect unintentionally does not break the fast.',
    ),
    _RozaBreakItem(
      titleBn: 'রোগীর জন্য জিহ্বা দিয়ে খাবার চেখে সাথে সাথে ফেলা',
      titleEn: 'Tasting Food on Tip of Tongue & Spitting Out (For Need)',
      status: 'safe',
      detailBn: 'একান্ত প্রয়োজনে (যেমন রূঢ় স্বভাবের কারো বা শিশুর খাবারের লবণ ঠিক করতে) জিহ্বার আগায় স্বাদ দেখে কুলি করে ফেলে দিলে এবং ভেতরে কিছু না গেলে রোজা ভাঙে না; তবে বিনা প্রয়োজনে মাকরূহ।',
      detailEn: 'If genuinely needed, tasting food briefly on the tongue and spitting thoroughly without swallowing does not break the fast.',
    ),
    _RozaBreakItem(
      titleBn: 'ইচ্ছাকৃত মুখ ভরে বমি করা',
      titleEn: 'Intentionally Inducing Mouthful Vomit',
      status: 'qaza',
      detailBn: 'গলায় আঙুল দিয়ে বা গন্ধ শুঁকে ইচ্ছাকৃত মুখ ভরে বমি করলে রোজা ভেঙে যায় এবং একটি কাজা রোজা রাখতে হয়।',
      detailEn: 'Deliberately forcing a mouthful of vomit breaks the fast and requires 1 Qaza day.',
    ),
    _RozaBreakItem(
      titleBn: 'স্বামীর সাথে দিনের বেলা সহবাস করা',
      titleEn: 'Marital Intimacy During Fasting Hours',
      status: 'kaffarah',
      detailBn: 'রমজানের রোজা অবস্থায় দিনের বেলা ইচ্ছাকৃত স্ত্রী সহবাস করলে রোজা ভেঙে যায়; তওবা, কাজা ও ৬০ দিন একাধারে কাফফারা ওয়াজিব হয়।',
      detailEn: 'Intentional marital intercourse during Ramadan fasting hours breaks the fast and incurs both Qaza and full Kaffarah.',
    ),
    _RozaBreakItem(
      titleBn: 'সাঁতার কাটা বা মাথা ডুবিয়ে গোসল (পানি না গেলে)',
      titleEn: 'Swimming / Submerging Head (Without Swallowing Water)',
      status: 'safe',
      detailBn: 'নাক বা কান দিয়ে ভেতরে পানি না গেলে গোসল বা সাঁতারে রোজা ভাঙে না; তবে অনিচ্ছায় পানি ঢোকার ঝুঁকি থাকায় ডুব সাঁতার পরিহার করা উত্তম।',
      detailEn: 'Swimming or showering does not break the fast unless water enters the throat/stomach.',
    ),
    _RozaBreakItem(
      titleBn: 'অক্সিজেন গ্যাস গ্রহণ (সাধারণ)',
      titleEn: 'Plain Medical Oxygen',
      status: 'safe',
      detailBn: 'শ্বাসকষ্টে ওষুধমুক্ত বিশুদ্ধ মেডিকেল অক্সিজেন নিলে রোজা ভাঙে না; তবে নেবুলাইজার তরল ওষুধ সরাসরি ফুসফুসে যাওয়ায় সতর্কতা হিসেবে কাজা রাখা উত্তম।',
      detailEn: 'Plain oxygen gas does not invalidate fasting, though medicated nebulizers carry fluid mist.',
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
      'aBn': 'মনের দৃঢ় সংকল্পই নিয়ত। রমজানের ফরয রোজার নিয়ত সুবহে সাদিকের আগেই করা সুন্নত; সাহরি খাওয়াও নিয়তের অন্তর্ভুক্ত। মুখে আরবি পড়া ফরয নয়, তবে পড়া উত্তম।',
      'aEn': 'Intention is a firm resolve in the heart before Fajr; waking for Suhoor itself counts as Niyyah.',
    },
    {
      'qBn': 'সাহরি খাওয়ার হুকুম ও উত্তম সময়',
      'qEn': 'Ruling & Best Time for Suhoor',
      'aBn': 'সাহরি খাওয়া সুন্নত ও বরকতময় (সহীহ বুখারী ১৯২৩)। এক ঢোক পানি বা একটি খেজুর দিয়ে হলেও সাহরি খাওয়া উচিত; রাতের শেষ ভাগে সুবহে সাদিকের আগে আগে খাওয়া মুস্তাহাব।',
      'aEn': 'Suhoor is a blessed Sunnah even with a sip of water (Bukhari 1923), ideally taken late right before Fajr.',
    },
    {
      'qBn': 'ইফতার কখন ও কী দিয়ে করবেন?',
      'qEn': 'When & What to Break Fast With?',
      'aBn': 'সূর্য সম্পূর্ণ অস্ত যাওয়ার পরপরই দেরি না করে ইফতার করা সুন্নত। কাঁচা বা শুকনো খেজুর দিয়ে, তা না থাকলে পবিত্র পানি দিয়ে ইফতার শুরু করুন।',
      'aEn': 'Break fast promptly at sunset with dates, or pure water if dates are unavailable.',
    },
    {
      'qBn': 'মুসাফির ও অসুস্থ ব্যক্তির বিধান',
      'qEn': 'Travelers & Patients',
      'aBn': 'শরঈ সফর (প্রায় ৭৮ কিমি+) অথবা রোজা রাখলে রোগ বেড়ে যাওয়ার আশঙ্কা থাকলে রোজা না রেখে পরে সুস্থ বা মুকীম অবস্থায় কাজা আদায় করার অবকাশ আছে (সূরা বাকারা ২:১৮৫)।',
      'aEn': 'Travelers (48+ miles) and ill individuals may defer fasts and make them up (Qaza) later.',
    },
    {
      'qBn': 'অতিবৃদ্ধ বা চিররোগীর ফিদইয়া বিধান',
      'qEn': 'Fidyah for Chronic Illness / Elderly',
      'aBn': 'বার্ধক্য বা স্থায়ী রোগের কারণে জীবনে আর রোজা রাখার সম্ভাবনা না থাকলে প্রতিটি রোজার বদলে একজন দরিদ্রকে দুই বেলা তৃপ্তি সহকারে খাবার বা ১ ফিতরা সমপরিমাণ অর্থ (ফিদইয়া) দেবেন।',
      'aEn': 'Those permanently unable to fast due to old age or chronic illness pay Fidyah (feeding one needy person per missed day).',
    },
    {
      'qBn': 'সাহরি না খেয়েও কি রোজা হবে?',
      'qEn': 'Is Fast Valid Without Eating Suhoor?',
      'aBn': 'জি হ্যাঁ, রাতে বা সুবহে সাদিকের আগে রোজার নিয়ত থাকলে সাহরি না খেলেও রোজা সহীহ হবে; তবে সাহরির বরকত থেকে বঞ্চিত হতে হয় তাই সাহরি মিস করা উচিত নয়।',
      'aEn': 'Yes, if intention is present before Fajr, the fast is valid even if one oversleeps Suhoor.',
    },
    {
      'qBn': 'নাবালেগ শিশুর রোজার হুকুম কী?',
      'qEn': 'Ruling on Pre-Puberty Children',
      'aBn': 'নাবালেগ শিশুদের ওপর রোজা ফরয নয়। তবে ৭–১০ বছর থেকে অভ্যাস গড়ার জন্য সামর্থ্য অনুযায়ী হালকা রোজা রাখানো উত্তম ও সওয়াবের কাজ।',
      'aEn': 'Fasting is not obligatory on children before puberty, though gentle practice helps build devotion.',
    },
    {
      'qBn': 'অনিশ্চয়তা বা সন্দেহের দিনে (৩০ শাবান) রোজা',
      'qEn': 'Fasting on the Day of Doubt (Yawm ash-Shakk)',
      'aBn': 'চাঁদ দেখা নিশ্চিত না হয়ে সতর্কতা হিসেবে ৩০ শাবান রমজানের নিয়তে রোজা রাখা নিষেধ (সহীহ বুখারী ১৯১৪); তবে কারো নিয়মিত সোমবার/বৃহস্পতিবারের নফল রোজা মিলে গেলে তা জায়েজ।',
      'aEn': 'Fasting the Day of Doubt out of caution for Ramadan is prohibited unless it aligns with one\'s habitual voluntary fast.',
    },
    {
      'qBn': 'রাত থেকে নাপাক (জুনুবী) অবস্থায় সাহরি ও রোজা',
      'qEn': 'Suhoor & Fasting in State of Ritual Impurity (Janabah)',
      'aBn': 'রাতের কোনো কারণে ফরয গোসল বাকি থাকলে গোসল না করেও সাহরি খাওয়া যায় এবং রোজা সম্পূর্ণ সহীহ হয় (বুখারী ১৯২৫)। তবে ফজরের নামাজের জন্য দ্রুত গোসল করে নেওয়া জরুরি।',
      'aEn': 'Waking up in Janabah does not invalidate the fast (Bukhari 1925); perform Ghusl promptly for Fajr prayer.',
    },
    {
      'qBn': 'দিনের বেলা স্বপ্নদোষ হলে রোজার হুকুম',
      'qEn': 'Wet Dream During Daytime Fasting',
      'aBn': 'দিনের বেলা ঘুমিয়ে স্বপ্নদোষ হলে রোজা মোটেও ভাঙে না এবং কোনো কাজা-কাফফারা নেই; শুধু পবিত্রতার জন্য ফরয গোসল করতে হবে।',
      'aEn': 'A daytime wet dream during sleep does not break the fast; simply perform Ghusl for prayer.',
    },
    {
      'qBn': 'ঋতুস্রাব (হায়েয) ও নিফাসের সময় রোজা',
      'qEn': 'Menstruation (Hayd) & Postpartum (Nifas)',
      'aBn': 'হায়েয বা নিফাস চলাকালীন নারীর ওপর রোজা রাখা হারাম ও শুদ্ধ হয় না। পবিত্র হওয়ার পর ছুটে যাওয়া রোজাগুলো কেবল কাজা আদায় করতে হবে, নামাজ নয় (মুসলিম ৩৩৫)।',
      'aEn': 'Fasting is prohibited during menstruation/postpartum; missed fasts are made up (Qaza) later without making up prayers.',
    },
    {
      'qBn': 'ইফতারের ঠিক আগে হায়েয শুরু হলে',
      'qEn': 'Period Starts Right Before Maghrib',
      'aBn': 'সারাদিন রোজা রাখার পর সূর্যাস্তের ১ মিনিট আগেও যদি মাসিক শুরু হয়, তবে ওই দিনের রোজা ভেঙে যাবে এবং পরবর্তীতে একটি কাজা আদায় করতে হবে।',
      'aEn': 'If menstruation begins even moments before sunset, that day\'s fast is voided and must be made up later.',
    },
    {
      'qBn': 'দিনের বেলা মাসিক থেকে পবিত্র হলে করণীয়',
      'qEn': 'Becoming Pure From Menstruation During the Day',
      'aBn': 'রোজার দিন দুপুরে বা বিকালে মাসিক শেষ হলে সেদিন রোজাদারের মতো পানাহার থেকে বিরত থাকা আদব ও উত্তম, আর সেদিনের রোজাটি পরে কাজা করতে হবে।',
      'aEn': 'Out of respect for Ramadan, refrain from eating/drinking publicly for the remainder of the day and make up that day later.',
    },
    {
      'qBn': 'গর্ভবতী ও স্তন্যদানকারী মায়ের রোজা',
      'qEn': 'Pregnant & Breastfeeding Mothers',
      'aBn': 'মা বা গর্ভস্থ/দুধপোষ্য শিশুর মারাত্মক ক্ষতির আশঙ্কা থাকলে রোজা ভাঙার অবকাশ আছে; পরে সুস্থ ও সুবিধাজনক সময়ে ছুটে যাওয়া রোজাগুলোর কাজা আদায় করবেন।',
      'aEn': 'Pregnant or nursing mothers fearing harm to themselves or the baby may defer fasting and perform Qaza later.',
    },
    {
      'qBn': 'মুসাফির অবস্থায় রোজা রাখা নাকি ছাড়া উত্তম?',
      'qEn': 'Is Fasting or Deferring Better While Traveling?',
      'aBn': 'সফরে বিশেষ কষ্ট বা ক্ষতি না হলে রোজা রাখাই উত্তম; আর অতিরিক্ত কষ্ট, দুর্বলতা বা সঙ্গীদের সেবা ব্যাহত হলে ছাড় গ্রহণ করে পরে কাজা করা উত্তম (বুখারী ১৯৪৬)।',
      'aEn': 'If travel causes no hardship, fasting is meritorious; if hardship arises, taking Allah\'s concession to defer is better.',
    },
    {
      'qBn': 'মুসাফির রোজা অবস্থায় নিজ শহরে ফিরলে',
      'qEn': 'Traveler Returning Home Mid-Day',
      'aBn': 'সফর থেকে দিনের বেলা নিজ শহরে ফিরে এলে বাকি দিন পানাহার থেকে বিরত থাকবেন এবং সেই রোজার নিয়ত না থাকলে পরে কাজা করবেন।',
      'aEn': 'A traveler returning home mid-day avoids eating for the remainder of the day out of respect for the month.',
    },
    {
      'qBn': 'কত বছর বয়সে ফিদইয়া দেওয়া জায়েজ?',
      'qEn': 'When Is Paying Fidyah Permitted Instead of Fasting?',
      'aBn': 'শুধুমাত্র অশীতিপর বৃদ্ধ বা এমন দীর্ঘমেয়াদি অসুস্থ ব্যক্তি যার ভবিষ্যতে রোজা রাখার সক্ষমতা ফিরে আসার সম্ভাবনা নেই, তিনিই ফিদইয়া দেবেন; সাময়িক রোগী নন।',
      'aEn': 'Fidyah is strictly for those permanently unable to fast; temporary patients wait until recovery for Qaza.',
    },
    {
      'qBn': 'একজন ফকিরকে কি ৩০ দিনের ফিদইয়া একসাথে দেওয়া যাবে?',
      'qEn': 'Can All 30 Fidyahs Be Given to One Poor Person?',
      'aBn': 'জি হ্যাঁ, হানাফি ফিকহ অনুযায়ী ৩০টি রোজার ফিদইয়া ৩০ জন মিসকীনকে বা ১ জন অভাবী ব্যক্তিকে একত্রে বা ৩০ দিন খাবারের ব্যবস্থা করে দেওয়া জায়েজ।',
      'aEn': 'Yes, Fidyah for all missed days may feed 30 needy people or one needy household across 30 meals.',
    },
    {
      'qBn': 'মৃত ব্যক্তির ছুটে যাওয়া রোজার বিধান',
      'qEn': 'Missed Fasts of a Deceased Person',
      'aBn': 'কারো ইন্তেকালের পর সামর্থ্য থাকা সত্ত্বেও অসিয়ত থাকলে রেখে যাওয়া সম্পদের এক-তৃতীয়াংশ থেকে ফিদইয়া আদায় করা হবে, অথবা ওয়ারিশরা স্বেচ্ছায় রোজা/ফিদইয়া আদায় করতে পারেন।',
      'aEn': 'If a deceased person missed fasts without excuse and left a will, Fidyah is paid from up to 1/3 of their estate.',
    },
    {
      'qBn': 'রোজা অবস্থায় ডায়াবেটিস চেক ও ইনসুলিন',
      'qEn': 'Diabetes Blood Sugar Test & Insulin Injection',
      'aBn': 'আঙুলের মাথায় সুই ফুটিয়ে ব্লাড সুগার টেস্ট করলে এবং চামড়ার নিচে সাধারণ ইনসুলিন ইনজেকশন নিলে রোজা ভাঙে না। তবে হাইপো বা সুগার কমে জীবন ঝুঁকিতে পড়লে রোজা ভেঙে চিকিৎসা নেওয়া ফরয।',
      'aEn': 'Finger-prick glucose testing and standard subcutaneous insulin do not invalidate the fast unless severe hypoglycemia requires eating.',
    },
    {
      'qBn': 'রোজাদারের জন্য ডায়ালাইসিস ও রক্ত পরিবর্তন',
      'qEn': 'Kidney Dialysis & Blood Transfusion',
      'aBn': 'ডায়ালাইসিসে শরীরে অতিরিক্ত পুষ্টি বা তরল প্রবিষ্ট হওয়ার কারণে হানাফি ও জমহুর আলেমদের সতর্ক ফতোয়া অনুযায়ী কাজা ওয়াজিব হয়; জরুরি অবস্থায় চিকিৎসা নিয়ে পরে কাজা/ফিদইয়া আদায় করবেন।',
      'aEn': 'Due to fluids and minerals infused during dialysis, most scholars advise making up the fast or paying Fidyah if chronic.',
    },
    {
      'qBn': 'রোজায় অ্যান্টিবায়োটিক ও ভিটামিন ট্যাবলেট',
      'qEn': 'Swallowing Oral Tablets During Fasting',
      'aBn': 'পানি ছাড়াও কোনো ট্যাবলেট, ক্যাপসুল বা সিরাপ গিলে ফেললে রোজা ভেঙে যাবে ও কাজা ওয়াজিব হবে; প্রয়োজনে সাহরি ও ইফতারের মাঝে ডোজ সাজিয়ে নিন।',
      'aEn': 'Swallowing any oral pill breaks the fast even without water; adjust doses between Iftar and Suhoor with a doctor.',
    },
    {
      'qBn': 'চোখ, কান ও নাকে ওষুধ দেওয়ার পার্থক্য',
      'qEn': 'Difference Between Eye, Ear & Nasal Drops',
      'aBn': 'চোখে ড্রপ দিলে রোজা ভাঙে না। কানের পর্দা অক্ষত থাকলে কানের ড্রপে রোজা ভাঙে না। কিন্তু নাকে ড্রপ বা স্প্রে দিলে তা সরাসরি গলা-পাকস্থলীতে যায় বিধায় রোজা ভেঙে যায় (কাজা ওয়াজিব)।',
      'aEn': 'Eye drops and intact-eardrum ear drops do not break the fast; nasal drops reaching the throat do (Qaza).',
    },
    {
      'qBn': 'রোজায় ইনহেলার ও নেবুলাইজার ব্যবহার',
      'qEn': 'Asthma Inhaler & Nebulizer Rules',
      'aBn': 'অধিকাংশ আলেমের মতে ইনহেলারে ওষুধের কণা ও নেবুলাইজারে বাষ্পীয় তরল ফুসফুস-গলায় প্রবেশ করায় রোজা ভাঙে; শ্বাসকষ্টে ব্যবহার করা আবশ্যক, সুস্থ হলে কাজা করে নেবেন।',
      'aEn': 'Using medicated inhalers or nebulizers breaks the fast per majority scholars; never risk breathing safety—make up later.',
    },
    {
      'qBn': 'ভুলবশত বেশি খেয়ে ফেললে কি রোজা থাকবে?',
      'qEn': 'Does Eating a Full Meal Forgetfully Keep the Fast Valid?',
      'aBn': 'জি হ্যাঁ! রোজার কথা ভুলে থাকলে যতটুকুই পানাহার হোক—আল্লাহ তাআলা তাকে খাইয়েছেন ও পান করিয়েছেন; রোজা সম্পূর্ণ ঠিক আছে (বুখারী ১৯৩৩)।',
      'aEn': 'Yes, eating or drinking out of genuine forgetfulness does not break the fast—Allah Himself fed the servant (Bukhari 1933).',
    },
    {
      'qBn': 'অন্য কাউকে ভুলে খেতে দেখলে কী করবেন?',
      'qEn': 'Seeing Another Fasting Person Forgetfully Eating',
      'aBn': 'কেউ ভুলে খাচ্ছে দেখলে স্মরণ করিয়ে দেওয়া ওয়াজিব; তবে অতি দুর্বল বৃদ্ধ বা রোগী হলে কষ্ট লাঘবের জন্য তাৎক্ষণিক না বলার অবকাশ ফিকহে রয়েছে।',
      'aEn': 'Politely remind them immediately that they are fasting so they stop once they remember.',
    },
    {
      'qBn': 'রোজা অবস্থায় টুথপেস্ট বা মাউথওয়াশ ব্যবহার',
      'qEn': 'Toothpaste & Mouthwash While Fasting',
      'aBn': 'টুথপেস্ট বা ফ্লেভারযুক্ত মাউথওয়াশে তীব্র স্বাদ ও গলায় চলে যাওয়ার প্রবল ঝুঁকি থাকে, তাই দিনের বেলা মাকরূহ; ভেতরে চলে গেলে রোজা ভেঙে যাবে। সাহরি শেষে ও রাতে ব্রাশ করুন, দিনে মিসওয়াক করুন।',
      'aEn': 'Avoid toothpaste or mouthwash during fasting hours due to swallowing risk; use Miswak or dry brush instead.',
    },
    {
      'qBn': 'রোজাদারের মুখের দুর্গন্ধ ও মিসওয়াকের ফজিলত',
      'qEn': 'Virtue of Fasting Breath & Using Miswak',
      'aBn': 'রোজাদারের মুখের গন্ধ আল্লাহর কাছে মেশকের চেয়েও প্রিয় (বুখারী ১৯০৪)। কাঁচা বা শুকনো মিসওয়াক সারাদিনের যেকোনো সময় ব্যবহার করা সুন্নত।',
      'aEn': 'The breath of a fasting believer is dearer to Allah than musk (Bukhari 1904); Miswak is Sunnah all day.',
    },
    {
      'qBn': 'আযান শুরু হয়ে গেলে সাহরি খাওয়া যাবে কি?',
      'qEn': 'Can You Finish Eating When Fajr Adhan Starts?',
      'aBn': 'সুবহে সাদিক হয়ে গেলে এক মুহূর্তও খাওয়া যাবে না; ঠিক সময়মতো আযান হলে সাথে সাথে খাবার বন্ধ করে মুখের খাবার ফেলে দিতে হবে। সতর্কতা হিসেবে আযানের ৫–৬ মিনিট আগে সাহরি শেষ করা উত্তম।',
      'aEn': 'Stop eating immediately at true dawn (Subh Sadiq); it is best to finish Suhoor 5–6 minutes before Fajr time.',
    },
    {
      'qBn': 'ভুল ঘড়ি বা মেঘলা আকাশের কারণে অসময়ে ইফতার',
      'qEn': 'Breaking Fast Early Because of Cloudy Sky or Wrong Clock',
      'aBn': 'সূর্য ডোবার আগেই মাগরিব হয়ে গেছে মনে করে ইফতার করলে রোজা ভেঙে যাবে; তওবা করে পরে একটি কাজা আদায় করতে হবে, কাফফারা লাগবে না।',
      'aEn': 'If one breaks fast early assuming sunset due to clouds or an error, 1 Qaza day is required (no Kaffarah).',
    },
    {
      'qBn': 'প্লেনে ভ্রমণকালে ইফতার ও সাহরির নিয়ম',
      'qEn': 'Suhoor & Iftar Timing While Flying in an Airplane',
      'aBn': 'বিমানে থাকলে আপনি যে উচ্চতায় অবস্থান করছেন, সেখানকার দিগন্তে প্রকৃত সূর্যাস্ত ও সুবহে সাদিক দেখে সাহরি-ইফতার হিসাব করতে হবে—নিচের শহরের সময় দেখে নয়।',
      'aEn': 'In flight, fast according to visible sunset and dawn at your aircraft\'s actual altitude horizon, not cities below.',
    },
    {
      'qBn': 'গ্রীষ্মপ্রধান বা অতি দীর্ঘ দিনের দেশে রোজার সময়',
      'qEn': 'Fasting in High-Latitude Countries With Very Long Days',
      'aBn': 'যেসব দেশে দিন-রাত স্পষ্টভাবে আলাদা হয় (যেমন ১৮–২০ ঘণ্টা দিন), সেখানে রোজা রাখা সম্ভব হলে রাখতেই হবে; কেবল মেরু অঞ্চল যেখানে সূর্য ডোবেই না সেখানে মক্কা বা নিকটস্থ মধ্যম দেশের সময় অনুসরণীয়।',
      'aEn': 'Where day and night clearly alternate, observe full daylight fasting unless unable; extreme polar zones without sunset follow nearest moderate city.',
    },
    {
      'qBn': 'রোজা অবস্থায় স্ত্রীকে চুম্বন বা স্পর্শ করা',
      'qEn': 'Kissing or Embracing Spouse While Fasting',
      'aBn': 'যদি নিজের নফস ও কামনা পুরোপুরি নিয়ন্ত্রণে থাকে তবে হালকা স্পর্শ বা ভালোবাসায় রোজা ভাঙে না (বুখারী ১৯২৭); আর আত্মসংযম হারানোর ভয় থাকলে মাকরূহ।',
      'aEn': 'Light affection with full self-control does not break the fast (Bukhari 1927); avoid if it risks losing control.',
    },
    {
      'qBn': 'রোজা অবস্থায় রক্ত বা সিমেন (বীর্য) নির্গত হলে',
      'qEn': 'Ruling on Ejaculation vs Wet Dream',
      'aBn': 'ঘুমের মধ্যে স্বপ্নদোষ হলে রোজা ভাঙে না। কিন্তু জাগ্রত অবস্থায় হাত দ্বারা বা স্ত্রী স্পর্শে ইচ্ছাকৃত বীর্যপাত ঘটালে রোজা ভেঙে যায় ও কাজা আদায় করতে হয়।',
      'aEn': 'Involuntary wet dreams do not break fasting; intentional emission while awake invalidates the fast (Qaza).',
    },
    {
      'qBn': 'ইচ্ছাকৃত রোজা ভাঙার কাফফারা কী?',
      'qEn': 'What is the Kaffarah for Deliberately Breaking a Ramadan Fast?',
      'aBn': 'বিনা ওযরে ইচ্ছাকৃত পানাহার বা সহবাসে রোজা ভাঙলে ১টি কাজাসহ কাফফারা ওয়াজিব: ধারাবাহিক ৬০টি রোজা রাখা; অতি অক্ষম হলে ৬০ জন মিসকীনকে দুই বেলা পেট ভরে খাওয়ানো।',
      'aEn': 'Intentionally breaking a Ramadan fast without excuse requires 1 Qaza + Kaffarah: 60 consecutive days of fasting, or feeding 60 poor people if genuinely unable.',
    },
    {
      'qBn': 'নফল বা কাজা রোজা ভেঙে ফেললে কি কাফফারা লাগে?',
      'qEn': 'Does Breaking a Voluntary or Qaza Fast Incur Kaffarah?',
      'aBn': 'না, কাফফারা শুধু রমজানের ফরয রোজার জন্য; নফল বা কাজা রোজা ভেঙে ফেললে হানাফি মাজহাব অনুযায়ী কেবল ওই ১টি রোজার কাজা আদায় করতে হবে।',
      'aEn': 'No, 60-day Kaffarah applies strictly to Ramadan obligatory fasts; breaking a voluntary/Qaza fast requires only 1 Qaza.',
    },
    {
      'qBn': 'জমা হওয়া কাজা রোজা কি একনাগাড়ে রাখতে হয়?',
      'qEn': 'Must Missed Qaza Fasts Be Kept Consecutively?',
      'aBn': 'না, রমজানের কাজা রোজাগুলো পরবর্তী রমজান আসার আগেই সুবিধামতো সময়ে ভেঙে ভেঙে বা একসাথে রাখা যায়।',
      'aEn': 'No, Qaza fasts do not have to be consecutive—complete them comfortably before the next Ramadan arrives.',
    },
    {
      'qBn': 'গত রমজানের কাজা বাকি রেখে নতুন রমজান এলে',
      'qEn': 'Entering Next Ramadan With Pending Qaza',
      'aBn': 'কোনো ওযর ছাড়া পরবর্তী রমজান পর্যন্ত কাজা বিলম্ব করা ঠিক নয়; তবে এলেও আগে বর্তমান রমজানের ফরয রোজা রাখবে, এরপর ঈদের পরে বাকি কাজা আদায় করে তওবা করবে।',
      'aEn': 'Observe the current Ramadan fasts first, then promptly complete pending Qaza days after Eid alongside sincere repentance.',
    },
    {
      'qBn': 'তারাবিহ নামাজ কত রাকাত ও তার হুকুম',
      'qEn': 'Ruling & Rakats of Tarawih Prayer',
      'aBn': 'তারাবিহ সুন্নতে মুয়াক্কাদাহ। মসজিদে খতম তারাবিহ বা জামাতে আদায় করা অত্যন্ত ফজিলতপূর্ণ (বুখারী ২০০৯)। ৮ বা ২০ রাকাত—সালাফ ও জমহুর ইমামগণের প্রসিদ্ধ আমল; অযথা বিতর্ক পরিহার করে খুশুখুযুর সাথে আদায় করুন।',
      'aEn': 'Tarawih is an emphasized Sunnah; standing with the Imam brings full-night reward (Bukhari 2009). Both 8 and 20 rakats have authentic precedent—avoid disputes and focus on devotion.',
    },
    {
      'qBn': 'নারীরা কি ঘরে তারাবিহ পড়তে পারবেন?',
      'qEn': 'Can Women Pray Tarawih at Home?',
      'aBn': 'জি হ্যাঁ, নারীরা ঘরে একা বা পরিবারের মাহরাম পুরুষের পেছনে, অথবা নিজেরা সূরা তারাবিহ অত্যন্ত প্রশান্তির সাথে আদায় করতে পারবেন।',
      'aEn': 'Yes, women receive full reward praying Tarawih serenely at home, individually or led by a Mahram.',
    },
    {
      'qBn': 'রোজাদারের ওযু ও কুলি করার সতর্কতা',
      'qEn': 'Caution While Rinsing Mouth & Nose During Wudu',
      'aBn': 'সাধারণ সময় গড়গড়া করে কুলি ও নাকের নরম অংশ পর্যন্ত পানি নেওয়া সুন্নত, কিন্তু রোজা অবস্থায় হালকা কুলি ও নাকে সামান্য পানি নেওয়া সুন্নত যাতে পানি পেটে চলে না যায় (তিরমিযী ৭৮৮)।',
      'aEn': 'During fasting, avoid deep gargling or excessive nasal sniffing during wudu (Tirmidhi 788).',
    },
    {
      'qBn': 'মিথ্যা, গীবত ও ঝগড়ায় রোজার ক্ষতি',
      'qEn': 'Harm of Lying, Backbiting & Quarreling on Fasting',
      'aBn': 'যে ব্যক্তি মিথ্যা কথা ও মন্দ কাজ ত্যাগ করল না, তার পানাহার ত্যাগ করায় আল্লাহর কোনো প্রয়োজন নেই (বুখারী ১৯০৩)। গীবত ও ঝগড়া রোজার সওয়াব ধ্বংস করে দেয়।',
      'aEn': 'Allah has no need for the hunger of one who refuses to abandon falsehood and harmful speech (Bukhari 1903).',
    },
    {
      'qBn': 'কেউ গালি বা ঝগড়া করতে এলে রোজাদারের আচরণ',
      'qEn': 'How a Fasting Person Responds to Provocation',
      'aBn': 'কেউ ঝগড়া বা গালি দিলে রোজাদার উত্তেজিত না হয়ে বিনয়ের সাথে বলবে: \'আমি রোজাদার, আমি রোজাদার\' (বুখারী ১৯০৪)।',
      'aEn': 'If insulted or provoked, stay calm and say gently: \'I am fasting, I am fasting\' (Bukhari 1904).',
    },
    {
      'qBn': 'অপচয় নয়, সংযম ও দানশীলতার মাস রমজান',
      'qEn': 'Moderation in Iftar & Ramadan Charity',
      'aBn': 'রাসূল ﷺ রমজানে প্রবাহিত বাতাসের চেয়েও বেশি দানশীল হতেন (বুখারী ৬)। সাহরি-ইফতারে অপচয় কমিয়ে অভাবী, এতিম ও আত্মীয়দের মাঝে খাবার ও দান পৌঁছে দিন।',
      'aEn': 'The Prophet ﷺ was more generous than the blowing wind in Ramadan (Bukhari 6); avoid food waste and share meals generously.',
    },
    {
      'qBn': 'ইফতার করানোর অসীম সওয়াব',
      'qEn': 'Reward of Providing Iftar to Another Fasting Person',
      'aBn': 'যে ব্যক্তি কোনো রোজাদারকে ইফতার করাবে, সে রোজাদারের সমান সওয়াব পাবে—অথচ মূল রোজাদারের সওয়াব বিন্দুমাত্র কমবে না (তিরমিযী ৮০৭)।',
      'aEn': 'Whoever gives Iftar to a fasting person earns an equal reward without diminishing the faster\'s reward (Tirmidhi 807).',
    },
    {
      'qBn': 'ইতিকাফ কী ও কখন শুরু করতে হয়?',
      'qEn': 'What Is I\'tikaf & When Does It Begin?',
      'aBn': 'শেষ দশকের সুন্নত ইতিকাফ ২০ রমজান সূর্যাস্তের পূর্বেই মসজিদে প্রবেশের মাধ্যমে শুরু করতে হয় এবং শাওয়ালের ঈদের চাঁদ দেখা পর্যন্ত অবস্থান করতে হয় (বুখারী ২০২৬)।',
      'aEn': 'Sunnah I\'tikaf of the last 10 nights begins before sunset on 20 Ramadan and ends upon sighting the Shawwal crescent (Bukhari 2026).',
    },
    {
      'qBn': 'নারীদের ঘরে ইতিকাফ করার নিয়ম',
      'qEn': 'I\'tikaf Rules for Women at Home',
      'aBn': 'নারীরা নিজের ঘরের নামাজের জন্য নির্ধারিত শান্ত কোণায় (মসজিদুল বাইত) ইতিকাফের নিয়ত করে শেষ দশক কাটাতে পারবেন।',
      'aEn': 'Women may observe I\'tikaf in a designated quiet prayer space within their own home.',
    },
    {
      'qBn': 'ইতিকাফ অবস্থায় কি কী কারণে বাইরে যাওয়া যায়?',
      'qEn': 'Valid Reasons to Step Out During I\'tikaf',
      'aBn': 'প্রাকৃতিক প্রয়োজন (শৌচাগার), ফরয গোসল ও খাবার আনার লোক না থাকলে শুধু জরুরি প্রয়োজনে বাইরে যাওয়া বৈধ; জুমআ আদায়ের জন্য মসজিদে যাওয়া যাবে।',
      'aEn': 'Stepping out is valid only for essential human needs (restroom, obligatory Ghusl, or Friday prayer if not held inside).',
    },
    {
      'qBn': 'শবে কদর কবে এবং কীভাবে খুঁজব?',
      'qEn': 'When & How to Seek Laylatul Qadr?',
      'aBn': 'রমজানের শেষ দশকের বিজোড় রাতগুলোতে—বিশেষ করে ২১, ২৩, ২৫, ২৭ ও ২৯তম রাতে শবে কদর তালাশ করার নির্দেশ রয়েছে (বুখারী ২০১৭)।',
      'aEn': 'Seek Laylatul Qadr diligently in the odd nights of the last ten days: 21st, 23rd, 25th, 27th, and 29th (Bukhari 2017).',
    },
    {
      'qBn': 'শবে কদরের শ্রেষ্ঠ দোয়া',
      'qEn': 'Best Dua for Laylatul Qadr',
      'aBn': 'হযরত আয়েশা (রা.)-কে নবীজি ﷺ শিখিয়েছেন: اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي — \'হে আল্লাহ! আপনি ক্ষমাশীল, ক্ষমা পছন্দ করেন, তাই আমাকে ক্ষমা করুন\' (তিরমিযী ৩৫১৩)।',
      'aEn': 'Allahumma innaka Afuwwun tuhibbul-afwa fa\'fu \'anni — O Allah, You are Forgiving and love to forgive, so forgive me (Tirmidhi 3513).',
    },
    {
      'qBn': 'সদাকাতুল ফিতর কার ওপর ওয়াজিব?',
      'qEn': 'Who Must Pay Sadaqatul Fitr (Fitrana)?',
      'aBn': 'ঈদুল ফিতরের দিন সুবহে সাদিকের সময় যার নিকট মৌলিক প্রয়োজনের অতিরিক্ত নিসাব পরিমাণ সম্পদ (হানাফি ফিকহে) বা একদিনের খাবারের চেয়ে অতিরিক্ত সামর্থ্য (জমহুর) থাকে, তার ওপর ফিতরা ওয়াজিব; পরিবারের ছোট-বড় সবার পক্ষ থেকে অভিভাবক আদায় করবেন।',
      'aEn': 'Every financially able Muslim pays Fitrana before Eid prayer on behalf of themselves and their dependents.',
    },
    {
      'qBn': 'সদাকাতুল ফিতরের পরিমাণ কত?',
      'qEn': 'Amount of Sadaqatul Fitr',
      'aBn': 'রাসূলুল্লাহ ﷺ-এর যুগে খেজুর, যব, কিশমিশ বা পনির দিয়ে এক সাআ (প্রায় ৩ কেজি ৩০০ গ্রাম) এবং গম বা আটা দিয়ে অর্ধ সাআ (প্রায় ১ কেজি ৬৫০ গ্রাম) বা তার সমপরিমাণ বাজারমূল্য আদায় করার বিধান রয়েছে।',
      'aEn': 'Half a Sa\' (~1.65 kg) of wheat/flour or one full Sa\' (~3.3 kg) of dates, barley, or raisins, or its cash value per person.',
    },
    {
      'qBn': 'ফিতরা কখন আদায় করা উত্তম?',
      'qEn': 'Best Time to Pay Fitrana',
      'aBn': 'ঈদের নামাজের উদ্দেশ্যে বের হওয়ার আগেই সদাকাতুল ফিতর গরিবের হাতে পৌঁছে দেওয়া সুন্নত ও সর্বোত্তম, যাতে তারা ঈদের আনন্দে শরিক হতে পারে (বুখারী ১৫০৩); ঈদের কয়েকদিন আগেও দেওয়া জায়েজ।',
      'aEn': 'Pay Fitrana before going out for the Eid prayer so the needy can celebrate comfortably (Bukhari 1503); paying a few days early is also valid.',
    },
    {
      'qBn': 'রমজানে যাকাত দেওয়ার ফজিলত ও হিসাব',
      'qEn': 'Giving Zakat During Ramadan',
      'aBn': 'অনেক মুসলিম বার্ষিক যাকাত প্রদানের জন্য বরকতময় রমজান মাস বেছে নেন; নিসাব (৮৭.৪৮ গ্রাম স্বর্ণ বা ৬১২.৩৬ গ্রাম রৌপ্য সমমূল্য) পূর্ণ হয়ে ১ চান্দ্রবর্ষ অতিবাহিত হলে ২.৫% যাকাত ফরয হয়।',
      'aEn': 'While Zakat is due upon completing one lunar year over Nisab, many choose blessed Ramadan to distribute their 2.5% Zakat.',
    },
    {
      'qBn': 'রমজানে কি কোরআন খতম করা জরুরি?',
      'qEn': 'Should One Complete a Quran Khatam in Ramadan?',
      'aBn': 'রমজান কোরআন নাজিলের মাস; পুরো কোরআন তেলাওয়াত ও অর্থ বুঝে পড়া বিশাল সওয়াব। জিবরাঈল (আ.) প্রতি রমজানে নবীজি ﷺ-এর সাথে কোরআন দাওর করতেন (বুখারী ৬)।',
      'aEn': 'Ramadan is the month of the Quran; reading and reflecting upon its meanings multiplies rewards immensely.',
    },
    {
      'qBn': 'কাজা রোজা ও শাওয়ালের ৬ রোজা একসাথে নিয়ত করা যাবে কি?',
      'qEn': 'Can Qaza & 6 Shawwal Fasts Share One Intention?',
      'aBn': 'সর্বোত্তম পদ্ধতি হলো: ঈদের পরপর প্রথমে রমজানের ছুটে যাওয়া ফরয কাজা রোজাগুলো আলাদাভাবে পূর্ণ করে তারপর শাওয়ালের ৬টি সুন্নত রোজা রাখা—তাহলে পূর্ণ বছর রোজার সওয়াব মিলবে (মুসলিম ১১৬৪)।',
      'aEn': 'Best practice: first complete missed Ramadan Qaza fasts separately, then observe the 6 voluntary Shawwal fasts for a full year\'s reward.',
    },
    {
      'qBn': 'ইফতারে কোন দোয়াগুলো পড়া সুন্নত?',
      'qEn': 'Authentic Sunnah Duas at Iftar Time',
      'aBn': 'ইফতারের আগমুহূর্তে রোজাদারের দোয়া কবুল হয়; বিসমিল্লাহ বলে ইফতার করে বলুন: ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ (আবু দাউদ ২৩৫৭)।',
      'aEn': 'Make heartfelt personal dua right before Iftar, start with Bismillah, and recite Dhahaba az-zama\'u wabtallatil-\'uruq... (Abu Dawud 2357).',
    },
    {
      'qBn': 'তারাবিহ ছাড়াও কি রোজা কবুল হয়?',
      'qEn': 'Is Fasting Valid Even If Someone Misses Tarawih?',
      'aBn': 'রোজা একটি স্বতন্ত্র ফরয ইবাদত আর তারাবিহ সুন্নতে মুয়াক্কাদাহ; কেউ কোনো কারণে তারাবিহ পড়তে না পারলেও তার দিনের রোজা সহীহ হবে—তবে অলসতা করে তারাবিহ ত্যাগ করা উচিত নয়।',
      'aEn': 'Fasting and Tarawih are separate acts of worship; missing Tarawih does not invalidate the fast, though Tarawih should not be neglected.',
    },
    {
      'qBn': 'চাঁদ দেখে রমজান শুরু ও ঈদ উদযাপন',
      'qEn': 'Moon Sighting & Starting/Ending Ramadan',
      'aBn': 'হাদিসে আছে: \'তোমরা চাঁদ দেখে রোজা রাখো এবং চাঁদ দেখে ঈদ করো; আকাশ মেঘলা থাকলে শাবান ৩০ দিন পূর্ণ করো\' (বুখারী ১৯০৯)। আঞ্চলিক চাঁদ দেখার ভিত্তিতেই দেশভেদে ১ দিন পার্থক্য হতে পারে।',
      'aEn': 'Fast upon sighting the Ramadan crescent and break for Eid upon sighting Shawwal\'s crescent (Bukhari 1909)—regional sighting can differ by 1 day.',
    },
    {
      'qBn': 'ডায়াবেটিক রোগীদের জন্য ইনসুলিন ও সুগার টেস্ট',
      'qEn': 'Insulin Injection & Blood Sugar Testing for Diabetics',
      'aBn': 'রোজা অবস্থায় চামড়ার নিচে ইনসুলিন নিলে এবং আঙুলের মাথা থেকে এক ফোঁটা রক্ত নিয়ে ব্লাড সুগার পরীক্ষা করলে রোজা ভাঙে না। তবে চিকিৎসকের পরামর্শে রোজা রাখা প্রাণঘাতী হলে রোজা ছেড়ে পরে কাজা বা স্থায়ী অক্ষমতায় ফিদয়া দেবেন।',
      'aEn': 'Taking subcutaneous insulin or pricking a finger to check blood glucose does not break the fast; consult a doctor if fasting risks severe hypoglycemia.',
    },
    {
      'qBn': 'কন্টাক্ট লেন্স বা চোখের কৃত্রিম অশ্রু ড্রপ ব্যবহার',
      'qEn': 'Contact Lenses & Artificial Tears Eye Drops',
      'aBn': 'চোখে কন্টাক্ট লেন্স পরলে বা সাধারণ চোখের ড্রপ দিলে রোজা ভাঙে না—যদিও ড্রপ দেওয়ার পর গলায় তীব্র স্বাদ অনুভূত না হওয়া উচিত (তবে কুরআন-হাদিস ও অধিকাংশ ফকীহর মতে চোখ খাদ্যনালী নয়)।',
      'aEn': 'Wearing contact lenses or using plain lubricating eye drops does not break the fast.',
    },
    {
      'qBn': 'রোজাদার অবস্থায় কানে ড্রপ বা কানের ময়লা পরিষ্কার',
      'qEn': 'Ear Drops or Ear Wax Cleaning While Fasting',
      'aBn': 'কানের পর্দা অক্ষত থাকলে কানে ড্রপ দেওয়া বা ময়লা পরিষ্কারে রোজা ভাঙে না; তবে কানের পর্দা ছিদ্র হয়ে ভেতরে গলায় ওষুধ পৌঁছালে সতর্কতা হিসেবে কাজা করা উত্তম।',
      'aEn': 'If the eardrum is intact, ear drops or cleaning do not break the fast.',
    },
    {
      'qBn': 'রক্ত পরীক্ষা (CBC) বনাম শিরায় স্যালাইন ও ডায়ালাইসিস',
      'qEn': 'Blood Tests vs IV Nourishment & Kidney Dialysis',
      'aBn': 'ল্যাবে রক্ত পরীক্ষার জন্য অল্প রক্ত দিলে রোজা ভাঙে না। কিন্তু কিডনি ডায়ালাইসিসে (বিশেষত পেরিটোনিয়াল ডায়ালাইসিস বা রক্তের সাথে পুষ্টি-স্যালাইন মিশে শরীরে প্রবেশ করলে) রোজা ভেঙে যায়; তাই রোগী পরে কাজা বা ফিদয়া আদায় করবেন।',
      'aEn': 'Routine blood sampling does not break the fast, whereas dialysis involving nutrient/fluid infusion into the abdomen or bloodstream invalidates it.',
    },
    {
      'qBn': 'অস্ত্রোপচারে অবশ করার ইনজেকশন (Anesthesia)',
      'qEn': 'Local vs General Anesthesia During Surgery',
      'aBn': 'দাঁত বা ছোট অপারেশনের জন্য স্থানীয় (Local) অবশ করার ইনজেকশন নিলে রোজা ভাঙে না। কিন্তু পূর্ণ অজ্ঞান (General Anesthesia) হয়ে পুরো দিন বা অধিকাংশ সময় বেহুঁশ থাকলে রোজা ভেঙে যায় এবং পরে কাজা করতে হয়।',
      'aEn': 'Local anesthesia does not break the fast, whereas general anesthesia lasting throughout the day requires making up the fast.',
    },
    {
      'qBn': 'মুখের লিপ-বাম, ভ্যাসলিন বা ত্বকের ক্রিম-লোশন',
      'qEn': 'Lip Balm, Vaseline, Creams & Lotions',
      'aBn': 'ঠোঁট ফাটা রোধে ভ্যাসলিন বা শরীরে লোশন-তেল মাখলে রোজা ভাঙে না—তবে লক্ষ্য রাখবেন যেন জিহ্বা দিয়ে চেটে ঠোঁটের বাম গিলে ফেলা না হয়।',
      'aEn': 'Applying lip balm, oil, or skin cream does not break the fast as long as none is licked and swallowed.',
    },
    {
      'qBn': 'রোজায় কোমল পানীয়, মুখে গন্ধ হলে মাউথওয়াশ বা স্প্রে',
      'qEn': 'Mouthwash & Breath Sprays While Fasting',
      'aBn': 'মুখে তরল মাউথওয়াশ নিয়ে ভালো করে ফেলে দিলে এবং বিন্দুমাত্র ভেতরে না গেলে রোজা ভাঙে না, তবে গিলে ফেলার ঝুঁকি থাকায় দিনের বেলা মিসওয়াক ব্যবহারই সর্বোত্তম।',
      'aEn': 'Rinsing and spitting out mouthwash completely without swallowing does not break the fast, though dry Miswak is far safer.',
    },
    {
      'qBn': 'রোজাদার অবস্থায় রান্নার ধোঁয়া বা ভাপ নাকে গেলে',
      'qEn': 'Cooking Steam or Smoke Entering Nose/Throat',
      'aBn': 'স্বাভাবিক রান্নার ঘ্রাণ বা ভাপ অনিচ্ছায় নাকে গেলে রোজা ভাঙে না; তবে ইচ্ছা করে গরম ভাপ বা আগরবাতি-সিগারেটের ঘন ধোঁয়া মুখ ভরে টেনে গলায় নিলে রোজা ভেঙে যাবে।',
      'aEn': 'Accidental cooking aroma or steam does not break the fast, but intentionally inhaling thick smoke or vapor invalidates it.',
    },
    {
      'qBn': 'হাতেপায়ের নখ বা চুল কাটা ও অবাঞ্ছিত লোম পরিষ্কার',
      'qEn': 'Trimming Nails, Haircut or Grooming While Fasting',
      'aBn': 'রোজা অবস্থায় চুল কাটা, নখ কাটা, গোঁফ ছাঁটা বা শরীর পরিচ্ছন্ন রাখায় কোনো বাধা নেই এবং এতে রোজার সামান্যও ক্ষতি হয় না।',
      'aEn': 'Cutting nails, getting a haircut, and personal grooming are completely permissible and do not affect fasting.',
    },
    {
      'qBn': 'রোজা রেখে স্ত্রীর সাথে স্বাভাবিক আদর ও ভালোবাসা',
      'qEn': 'Normal Affection & Kissing Spouse While Fasting',
      'aBn': 'আয়েশা (রা.) বর্ণনা করেন, রাসূল ﷺ রোজা অবস্থায় স্ত্রীকে চুম্বন করতেন, তবে তিনি নিজের প্রবৃত্তি সম্পূর্ণ নিয়ন্ত্রণে রাখতেন (বুখারী ১৯২৭)। তাই আত্মনিয়ন্ত্রণ থাকলে জায়েজ, আর উত্তেজনার ভয় থাকলে দিনের বেলা বিরত থাকাই ওয়াজিব।',
      'aEn': 'Permissible if one has full self-control (Bukhari 1927); otherwise, it should be avoided during fasting hours out of caution.',
    },
    {
      'qBn': 'খাবারের কণা দাঁতের ফাঁকে আটকে থাকলে ও গিলে ফেললে',
      'qEn': 'Food Particle Stuck Between Teeth',
      'aBn': 'সাহরির পর ভালো করে কুলি করা সুন্নত; ছোলার দানার চেয়ে ছোট অতি সামান্য কণা অনিচ্ছায় গলায় গেলে রোজা ভাঙে না। কিন্তু ছোলা-পরিমাণ বা বড় কণা ইচ্ছা করে চিবিয়ে গিললে রোজা ভেঙে যায়।',
      'aEn': 'Tiny sub-chickpea residue swallowed unintentionally does not break the fast, whereas deliberately swallowing a noticeable food bit breaks it.',
    },
    {
      'qBn': 'অল্প বয়সী শিশুদের রোজা রাখার প্রশিক্ষণ',
      'qEn': 'Training Young Children to Fast in Ramadan',
      'aBn': 'বালেগ হওয়ার আগে রোজা ফরয নয়; তবে ৭–১০ বছর বয়স থেকেই সাহাবীগণ শিশুদের সক্ষমতা অনুযায়ী আধা বেলা বা পূর্ণ দিনের রোজার অভ্যাস করাতেন (বুখারী ১৯৬০)।',
      'aEn': 'Fasting is not obligatory before puberty, though Companions gently trained capable children to fast as tolerated (Bukhari 1960).',
    },
    {
      'qBn': 'তারাবিহ ২০ রাকাত না ৮ রাকাত—বিতর্ক নয়, ইবাদতে মনোযোগ',
      'qEn': 'Tarawih Rakaats & Avoiding Sectarian Arguments',
      'aBn': 'খুলাফায়ে রাশেদীনের সুন্নত অনুযায়ী অধিকাংশ মসজিদে ও চার মাযহাবে ২০ রাকাত তারাবিহ এবং হাদিসের আলোকে কেউ ৮ রাকাত পড়েন; উভয়ই কল্যাণকর নফল ইবাদত—ঝগড়া না করে একাগ্রতা ও কুরআন তেলাওয়াতে মনোনিবেশ করুন।',
      'aEn': 'Both 20 rakaats (practice of Umar RA & 4 Madhhabs) and 8 rakaats are rooted in Sunnah; focus on humility and Quran rather than disputes.',
    },
    {
      'qBn': 'কাজের চাপ বা কঠিন পরীক্ষার অজুহাতে রোজা ছাড়া যাবে কি?',
      'qEn': 'Can Fasting Be Skipped Due to Exams or Daily Work?',
      'aBn': 'সাধারণ পরীক্ষা বা নিয়মিত কর্মব্যস্ততা শরঈ ওযর নয়; বরং সাহরি পুষ্টিকর করে সময়ের সঠিক পরিকল্পনা করলে আল্লাহর সাহায্যে রোজা রেখেই উত্তম কাজ ও পরীক্ষা দেওয়া সম্ভব। কেবল প্রাণহানির আশঙ্কায় তীব্র অসুস্থতায় ছাড় প্রযোজ্য।',
      'aEn': 'Normal work or school exams are not valid excuses to skip fasting; manage energy with nutritious Suhoor and seek Allahs ease.',
    },
    {
      'qBn': 'অন্য শহরে বা বিমানে ভ্রমণ করলে ইফতার কখন হবে?',
      'qEn': 'Iftar Timing While Traveling or Flying by Airplane',
      'aBn': 'রোজাদার যে স্থানেই অবস্থান করুন না কেন, তাঁর নিজের চোখের সামনে সূর্য সম্পূর্ণ অস্ত যাওয়া বা স্থানীয় আসল সূর্যাস্তের সময় অনুযায়ীই ইফতার ও সাহরি নির্ধারিত হবে—পুরনো শহরের সময় অনুযায়ী নয়।',
      'aEn': 'Suhoor and Iftar always follow the actual sunrise and sunset of the location or altitude where the fasting person currently is.',
    },
    {
      'qBn': 'রোজার মাসে মিথ্যা কথা, গীবত ও ঝগড়া করার পরিণাম',
      'qEn': 'Impact of Lying, Backbiting & Quarreling on Fasting',
      'aBn': 'নবীজি ﷺ বলেছেন: "যে ব্যক্তি মিথ্যা কথা ও মন্দ কাজ ত্যাগ করল না, তার পানাহার বর্জনে আল্লাহর কোনো প্রয়োজন নেই" (বুখারী ১৯০৩)। এতে রোজা ফরয আদায় হলেও সওয়াব নষ্ট হয়ে যায়।',
      'aEn': 'Although hunger avoids Qaza, lying and backbiting strip away the spiritual reward of the fast (Bukhari 1903).',
    },
    {
      'qBn': 'মহিলাদের রমজানের ছুটে যাওয়া রোজা কখন কাজা করতে হবে?',
      'qEn': 'Making Up Missed Fasts Due to Menstruation',
      'aBn': 'হায়েয বা নেফাসের কারণে যত দিন রোজা ছুটেছে, পরবর্তী রমজান আসার আগেই বছরের যেকোনো সুবিধাজনক সময়ে (নিষিদ্ধ দিন ছাড়া) তা ধারাবাহিক বা বিরতি দিয়ে কাজা আদায় করা ফরয।',
      'aEn': 'Missed Ramadan days due to menstruation or postnatal bleeding must be made up before the next Ramadan arrives.',
    },
    {
      'qBn': 'রমজানের পবিত্রতায় গরিব প্রতিবেশী ও ইফতার দানের সওয়াব',
      'qEn': 'Reward of Feeding Poor Neighbors & Sharing Iftar',
      'aBn': 'রাসূল ﷺ বলেছেন: "যে ব্যক্তি কোনো রোজাদারকে ইফতার করাবে, সে তার সমপরিমাণ সওয়াব পাবে, এতে রোজাদারের সওয়াব বিন্দুমাত্র কমবে না" (তিরমিযী ৮০৭)।',
      'aEn': 'Whoever provides Iftar for a fasting person earns an equal reward without diminishing the fasting persons reward (Tirmidhi 807).',
    },
    {
      'qBn': 'শেষ দশকের বেজোড় রাতে নফল নামাজ ও ইস্তিগফারের আমল',
      'qEn': 'Worship Schedule for the Last 10 Odd Nights',
      'aBn': 'নবীজি ﷺ রমজানের শেষ দশকে নিজে কোমর বেঁধে ইবাদতে মগ্ন হতেন, পরিবারকে জাগিয়ে দিতেন এবং রাত্রি জাগরণ করতেন (বুখারী ২০২৪)। প্রতি রাতে অন্তত ২ রাকাত তাহাজ্জুদ, কুরআন ও শবে কদরের দোয়া করুন।',
      'aEn': 'Following the Prophetic Sunnah (Bukhari 2024), tighten your belt in the last ten nights with Tahajjud, Quran, and seeking pardon.',
    },
    {
      'qBn': 'শাওয়ালের ৬টি সুন্নত রোজার ফজিলত ও নিয়ম',
      'qEn': 'Virtue & Ruling of Fasting 6 Days of Shawwal',
      'aBn': 'ঈদুল ফিতরের দিন বাদ দিয়ে শাওয়াল মাসে (একটানা বা বিরতি দিয়ে) ৬টি রোজা রাখলে পূর্ণ ১ বছর রোজা রাখার সওয়াব পাওয়া যায় (সহীহ মুসলিম ১১৬৪)।',
      'aEn': 'Fasting Ramadan followed by any six days in Shawwal (after Eid day) brings the reward of fasting a full lifetime (Muslim 1164).',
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
      body: NestedScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        headerSliverBuilder: (ctx, innerScrolled) => [
          SliverToBoxAdapter(
            child: Column(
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
                            child: CustomPaint(painter: IslamicGeometricPainter(color: Color(0x2CFFFFFF))),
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
                                  _heroStat(QalbeLocaleService.formatDigits(safeCount), QalbeLocaleService.tr('ভাঙে না', 'Valid')),
                                  const SizedBox(width: 8),
                                  _heroStat(QalbeLocaleService.formatDigits(breakCount), QalbeLocaleService.tr('ভেঙে যায়', 'Breaks Fast')),
                                  const SizedBox(width: 8),
                                  _heroStat(QalbeLocaleService.formatDigits(_masalas.length), QalbeLocaleService.tr('মাসআলা', 'Q&A Rules')),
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
              ],
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _RozaTabBarDelegate(
              isDark: isDark,
              tabBar: TabBar(
                controller: _tabCtrl,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                indicator: BoxDecoration(
                  gradient: QalbePalette.primaryBtnGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                tabs: [
                  Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text(QalbeLocaleService.tr('ভাঙে কি?', 'Breaks?'), style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
                  Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text(QalbeLocaleService.tr('মাসআলা', 'Rules'), style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
                  Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text(QalbeLocaleService.tr('নিয়ত ও দোয়া', 'Duas'), style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
                  Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text(QalbeLocaleService.tr('ফজিলত', 'Virtues'), style: qalbeBnStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildBreaksTab(isDark),
            _buildMasalaTab(isDark),
            _buildNiyyahTab(isDark),
            _buildFazilatTab(isDark),
          ],
        ),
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
    final q = _masalaSearch.trim().toLowerCase();
    final filtered = _masalas.asMap().entries.where((entry) {
      if (q.isEmpty) return true;
      final m = entry.value;
      return m['qBn']!.toLowerCase().contains(q) ||
          m['qEn']!.toLowerCase().contains(q) ||
          m['aBn']!.toLowerCase().contains(q) ||
          m['aEn']!.toLowerCase().contains(q);
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: filtered.length + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              onChanged: (v) => setState(() => _masalaSearch = v),
              decoration: InputDecoration(
                isDense: true,
                hintText: QalbeLocaleService.tr(
                  '${QalbeLocaleService.formatDigits(_masalas.length)}টি মাসআলার মধ্যে খুঁজুন (যেমন: তারাবিহ, ইনসুলিন, শবে কদর, ফিতরা)...',
                  'Search ${_masalas.length} Ramadan rules (Tarawih, Insulin, Qadr, Fitrana)...',
                ),
                hintStyle: qalbeBnStyle(fontSize: 12.2),
                prefixIcon: const Icon(Icons.search_rounded, color: QalbePalette.royalBlue, size: 20),
                filled: true,
                fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          );
        }
        final entry = filtered[i - 1];
        final idx = entry.key;
        final m = entry.value;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: qalbeCardDecoration(isDark),
          child: ExpansionTile(
            initiallyExpanded: idx == 0,
            leading: CircleAvatar(
              radius: 15,
              backgroundColor: QalbePalette.royalBlue.withValues(alpha: 0.14),
              child: Text(QalbeLocaleService.formatDigits(idx + 1), style: qalbeBnStyle(color: QalbePalette.royalBlue, fontWeight: FontWeight.w900, fontSize: 12)),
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


class _RozaTabBarDelegate extends SliverPersistentHeaderDelegate {
  final bool isDark;
  final TabBar tabBar;

  const _RozaTabBarDelegate({required this.isDark, required this.tabBar});

  @override
  double get minExtent => 58;

  @override
  double get maxExtent => 58;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? QalbePalette.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
        ),
        child: tabBar,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _RozaTabBarDelegate oldDelegate) => oldDelegate.isDark != isDark;
}
