class IslamicQuizQuestion {
  final String id;
  final String categoryBn;
  final String questionBn;
  final List<String> optionsBn;
  final int correctIndex;
  final String explanationBn;
  final String reference;

  const IslamicQuizQuestion({
    required this.id,
    required this.categoryBn,
    required this.questionBn,
    required this.optionsBn,
    required this.correctIndex,
    required this.explanationBn,
    required this.reference,
  });
}

const List<IslamicQuizQuestion> kIslamicQuizQuestions = [
  IslamicQuizQuestion(
    id: 'q1',
    categoryBn: 'কুরআনুল কারিম',
    questionBn: 'পবিত্র কুরআনে সর্বপ্রথম কোন সূরার আয়াত নাযিল হয়?',
    optionsBn: ['সূরা ফাতিহা', 'সূরা আলাক', 'সূরা বাকারা', 'সূরা মুদ্দাসসির'],
    correctIndex: 1,
    explanationBn: 'হেরা গুহায় সূরা আলাকের প্রথম ৫ আয়াত ("ইকরা বিসমি রাব্বিকাল্লাযী খালাক") সর্বপ্রথম নাযিল হয়।',
    reference: 'সূরা আলাক ৯৬:১-৫ · সহীহ বুখারী ৩',
  ),
  IslamicQuizQuestion(
    id: 'q2',
    categoryBn: 'কুরআনুল কারিম',
    questionBn: 'পবিত্র কুরআনে মোট কতটি সূরা রয়েছে?',
    optionsBn: ['১১০টি', '১১৪টি', '১২০টি', '১১২টি'],
    correctIndex: 1,
    explanationBn: 'পবিত্র কুরআনে মোট ১১৪টি সূরা এবং ৩০টি পারা (জুজ) রয়েছে।',
    reference: 'মুসহাফে উসমানী (সর্বসম্মত)',
  ),
  IslamicQuizQuestion(
    id: 'q3',
    categoryBn: 'আকীদা ও ঈমান',
    questionBn: '"ক্বালবে সালীম" (قلب سليم) বা প্রশান্ত-পবিত্র হৃদয়ের কথা কুরআনের কোন সূরায় এসেছে?',
    optionsBn: ['সূরা শুআরা', 'সূরা ইয়াসিন', 'সূরা মুলক', 'সূরা রহমান'],
    correctIndex: 0,
    explanationBn: 'কিয়ামতের দিন সম্পদ ও সন্তান কোনো কাজে আসবে না—কেবল সেই ব্যক্তি সফল হবে যে আল্লাহর কাছে "ক্বালবে সালীম" নিয়ে উপস্থিত হবে।',
    reference: 'সূরা আশ-শুআরা ২৬:৮৮-৮৯',
  ),
  IslamicQuizQuestion(
    id: 'q4',
    categoryBn: 'হাদিস ও সুন্নাহ',
    questionBn: 'সহীহ বুখারীর প্রথম হাদিসটির মূল বিষয় কী?',
    optionsBn: ['সদকা', 'সকল আমল নিয়তের উপর নির্ভরশীল', 'হজের ফরজ', 'রোজার নিয়ম'],
    correctIndex: 1,
    explanationBn: 'রাসূলুল্লাহ ﷺ বলেছেন: "ইন্নামাল আ\'মালু বিন্নিয়্যাত" — নিশ্চয়ই সকল কাজ নিয়তের উপর নির্ভরশীল।',
    reference: 'সহীহ বুখারী ১ · সহীহ মুসলিম ১৯০৭',
  ),
  IslamicQuizQuestion(
    id: 'q5',
    categoryBn: 'নামাজ ও ইবাদত',
    questionBn: 'কোন নামাজটি আদায় করলে অর্ধেক রাত এবং পরেরটি আদায় করলে পুরো রাত ইবাদতের সওয়াব পাওয়া যায়?',
    optionsBn: ['যোহর ও আসর', 'এশা ও ফজর (জামাতে)', 'মাগরিব ও এশা', 'চাশত ও তাহাজ্জুদ'],
    correctIndex: 1,
    explanationBn: 'জামাতে এশার নামাজ আদায় করলে অর্ধেক রাত এবং জামাতে ফজর আদায় করলে সারা রাত নামাজ পড়ার সওয়াব লেখা হয়।',
    reference: 'সহীহ মুসলিম ৬৫৬',
  ),
  IslamicQuizQuestion(
    id: 'q6',
    categoryBn: 'সীরাতুন নবী ﷺ',
    questionBn: 'হিজরি সন গণনা কোন ঐতিহাসিক ঘটনা থেকে শুরু হয়েছে?',
    optionsBn: ['বদর যুদ্ধ', 'মক্কা বিজয়', 'মক্কা থেকে মদিনায় হিজরত', 'বিদায় হজ'],
    correctIndex: 2,
    explanationBn: 'খলিফা হযরত উমর (রা.)-এর যুগে রাসূলুল্লাহ ﷺ-এর মদিনায় হিজরতকে ভিত্তি করে হিজরি সন গণনা শুরু হয়।',
    reference: 'সহীহ বুখারী ৩৯৩৪',
  ),
  IslamicQuizQuestion(
    id: 'q7',
    categoryBn: 'রমজান ও সিয়াম',
    questionBn: 'লাইলাতুল কদর কত মাসের চেয়ে উত্তম?',
    optionsBn: ['১০০ মাস', '৫০০ মাস', '১০০০ মাস', '১২ মাস'],
    correctIndex: 2,
    explanationBn: 'পবিত্র কুরআনে আল্লাহ ঘোষণা করেছেন: লাইলাতুল কদর এক হাজার মাসের (৮৩ বছর ৪ মাসেরও বেশি) চেয়ে উত্তম।',
    reference: 'সূরা আল-কদর ৯৭:৩',
  ),
  IslamicQuizQuestion(
    id: 'q8',
    categoryBn: 'কুরআন ও বিজ্ঞান',
    questionBn: 'সূরা আম্বিয়া (২১:৩০)-এ সকল জীবন্ত বস্তুর মূল উপাদান হিসেবে কোনটির উল্লেখ রয়েছে?',
    optionsBn: ['বাতাস', 'পানি', 'আগুন', 'পাথর'],
    correctIndex: 1,
    explanationBn: 'আয়াতে বলা হয়েছে: "আমি পানি থেকে প্রতিটি জীবন্ত বস্তু সৃষ্টি করেছি।" আধুনিক জীববিজ্ঞানেও কোষীয় জীবনের জন্য পানি অপরিহার্য।',
    reference: 'সূরা আল-আম্বিয়া ২১:৩০',
  ),
  IslamicQuizQuestion(
    id: 'q9',
    categoryBn: 'হাদিস ও চরিত্র',
    questionBn: 'হাদিস অনুযায়ী আল্লাহর কাছে সবচেয়ে প্রিয় আমল কোনটি?',
    optionsBn: ['একদিনে অনেক আমল করা', 'যা নিয়মিত করা হয়—যদিও তা অল্প হয়', 'শুধু শুক্রবারের আমল', 'অন্যকে দেখিয়ে আমল'],
    correctIndex: 1,
    explanationBn: 'রাসূলুল্লাহ ﷺ বলেন: আল্লাহর কাছে সর্বাধিক প্রিয় আমল হলো যা ধারাবাহিকভাবে করা হয়, যদিও তা পরিমাণে কম হয়।',
    reference: 'সহীহ বুখারী ৬৪৬৪ · সহীহ মুসলিম ৭৮৩',
  ),
  IslamicQuizQuestion(
    id: 'q10',
    categoryBn: 'যিকির ও দোয়া',
    questionBn: 'কোন দুটি বাক্য জিহ্বায় হালকা, মীযানের পাল্লায় ভারী এবং আল্লাহর কাছে অত্যন্ত প্রিয়?',
    optionsBn: [
      'সুবহানাল্লাহি ওয়া বিহামদিহি, সুবহানাল্লাহিল আযীম',
      'বিসমিল্লাহ ও আলহামদুলিল্লাহ',
      'আস্তাগফিরুল্লাহ ও আমীন',
      'আল্লাহু আকবার ও মাশাআল্লাহ',
    ],
    correctIndex: 0,
    explanationBn: 'এটি সহীহ বুখারীর একেবারে শেষ হাদিসে বর্ণিত অত্যন্ত ফজিলতপূর্ণ যিকির।',
    reference: 'সহীহ বুখারী ৭৫৬৩ · সহীহ মুসলিম ২৬৯৪',
  ),
  IslamicQuizQuestion(
    id: 'q11',
    categoryBn: 'কুরআনুল কারিম',
    questionBn: 'কোন সূরাটিকে রাসূলুল্লাহ ﷺ "কুরআনের এক-তৃতীয়াংশের সমতুল্য" বলেছেন?',
    optionsBn: ['সূরা নাস', 'সূরা ইখলাস', 'সূরা ফালাক', 'সূরা কাউসার'],
    correctIndex: 1,
    explanationBn: 'সূরা ইখলাসে তাওহীদের খাঁটি ঘোষণা থাকায় সওয়াবের দিক থেকে এটি কুরআনের এক-তৃতীয়াংশের সমতুল্য।',
    reference: 'সহীহ বুখারী ৫০১৩',
  ),
  IslamicQuizQuestion(
    id: 'q12',
    categoryBn: 'পরিবার ও সুন্নাহ',
    questionBn: 'সন্তান জন্মের কততম দিনে আকীকা ও সুন্দর ইসলামি নাম রাখা সুন্নাহ?',
    optionsBn: ['৩য় দিনে', '৭ম দিনে', '৩০তম দিনে', '৪০তম দিনে'],
    correctIndex: 1,
    explanationBn: 'জন্মের ৭ম দিনে আকীকা করা, সুন্দর অর্থবোধক নাম রাখা এবং মাথা মুণ্ডন করে রূপার সমপরিমাণ সদকা করা সুন্নাহ।',
    reference: 'সুনানে তিরমিযী ১৫২২ · সুনানে আবু দাউদ ২৮৩৮',
  ),
];
