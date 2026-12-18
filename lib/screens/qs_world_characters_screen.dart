import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../theme/qalbe_theme.dart';

class _QSCharacterInfo {
  final String id;
  final String code;
  final String nameBn;
  final String nameEn;
  final String roleBn;
  final String roleEn;
  final String originBn;
  final String originEn;
  final String traitBn;
  final String traitEn;
  final String abilityBn;
  final String abilityEn;
  final String assetPath;
  final Color accent;

  const _QSCharacterInfo({
    required this.id,
    required this.code,
    required this.nameBn,
    required this.nameEn,
    required this.roleBn,
    required this.roleEn,
    required this.originBn,
    required this.originEn,
    required this.traitBn,
    required this.traitEn,
    required this.abilityBn,
    required this.abilityEn,
    required this.assetPath,
    required this.accent,
  });
}

class QSWorldCharactersScreen extends StatelessWidget {
  const QSWorldCharactersScreen({super.key});

  static const List<_QSCharacterInfo> _cast = [
    _QSCharacterInfo(
      id: 'rayan',
      code: 'CHARACTER 01 · LEADER',
      nameBn: 'রায়ান — দ্য অ্যাডভেঞ্চারার',
      nameEn: 'Rayan — The Adventurer',
      roleBn: 'অভিযাত্রী, নেভিগেটর ও পর্বতারোহী',
      roleEn: 'Main Adventurer & Pathfiner',
      originBn: 'আস্ত্রাভা প্রাচীর-নগরী',
      originEn: 'Astrava Ridge Citadel',
      traitBn: 'সাহসী, কৌতূহলী, স্থিরবুদ্ধি ও দলের দায়িত্বশীল পথপ্রদর্শক।',
      traitEn: 'Curious, brave, friendly, and a steady squad leader.',
      abilityBn: '+১ অতিরিক্ত শিল্ড হার্ট ও সুনির্দিষ্ট জাম্প-ব্যালেন্স',
      abilityEn: '+1 Extra Shield Heart & Precision Climbing',
      assetPath: 'assets/images/characters/rayan.png',
      accent: QalbePalette.royalBlue,
    ),
    _QSCharacterInfo(
      id: 'aira',
      code: 'CHARACTER 02 · SCHOLAR',
      nameBn: 'আইরা — দ্য এক্সপ্লোরার',
      nameEn: 'Aira — The Explorer',
      roleBn: 'প্রত্ন-গবেষক ও ক্রিস্টাল বিশারদ',
      roleEn: 'Main Explorer & Geometry Decoder',
      originBn: 'হিকমাহ ক্রিস্টাল আর্কাইভ',
      originEn: 'Hikmah Crystal Archive',
      traitBn: 'মেধাবী, সৃজনশীল, চিন্তাশীল ও ধীরস্থির বিশ্লেষক।',
      traitEn: 'Creative, thoughtful, calm, and confident.',
      abilityBn: '+১২% চলার গতি ও পাজল হিন্ট প্রদর্শনী',
      abilityEn: '+12% Agility & Clearer Puzzle Hints',
      assetPath: 'assets/images/characters/aira.png',
      accent: QalbePalette.emerald,
    ),
    _QSCharacterInfo(
      id: 'zayn',
      code: 'CHARACTER 03 · INVENTOR',
      nameBn: 'জায়েন — দ্য ইনভেন্টর',
      nameEn: 'Zayn — The Inventor',
      roleBn: 'প্রযুক্তি, উদ্ভাবন ও উইন্ড-লিফট ইঞ্জিনিয়ার',
      roleEn: 'Gadget Inventor & Tech Specialist',
      originBn: 'লুমিনা স্কাই ওয়ার্কশপ',
      originEn: 'Lumina Sky Workshop',
      traitBn: 'উদ্ভাবনী, বিশ্লেষণধর্মী, রসবোধসম্পন্ন ও উপস্থিতবুদ্ধি সম্পন্ন।',
      traitEn: 'Inventive, analytical, witty, and resourceful.',
      abilityBn: '+২৮% অরব ম্যাগনেট ও +০.৭ সে. টার্বো বুস্ট',
      abilityEn: '+28% Orb Magnet & +0.7s Turbo Boost',
      assetPath: 'assets/images/characters/zayn.png',
      accent: QalbePalette.violet,
    ),
    _QSCharacterInfo(
      id: 'mira',
      code: 'CHARACTER 04 · GUARDIAN',
      nameBn: 'মীরা — দ্য নেচার গার্ডিয়ান',
      nameEn: 'Mira — The Nature Guardian',
      roleBn: 'প্রকৃতিবিদ ও পরিবেশ সংরক্ষক',
      roleEn: 'Nature Guardian & Field Botanist',
      originBn: 'এমেরাল্ড ওয়াটারফল গ্রোভ',
      originEn: 'Emerald Waterfall Grove',
      traitBn: 'ধৈর্যশীল, সূক্ষ্ম পর্যবেক্ষক, সদয় ও প্রকৃতিপ্রেমী।',
      traitEn: 'Patient, observant, kind, and attuned to living realms.',
      abilityBn: '+২৫% রিলিক শনাক্তকরণ ক্ষমতা ও +৬% বন-গতি',
      abilityEn: '+25% Relic Discovery Range & +6% Speed',
      assetPath: 'assets/images/characters/mira.png',
      accent: QalbePalette.cyan,
    ),
    _QSCharacterInfo(
      id: 'nabil',
      code: 'CHARACTER 05 · ARCHITECT (BD)',
      nameBn: 'নাবিল — ক্রিয়েটিভ বিল্ডার (বাংলাদেশী)',
      nameEn: 'Nabil — Creative Builder (Bangladeshi)',
      roleBn: 'স্থপতি, নকশাকার ও সেতু-নির্মাতা',
      roleEn: 'Creative Architect & Structural Explorer',
      originBn: 'নদী-তীরবর্তী স্থাপত্য-গ্রাম, বাংলাদেশ',
      originEn: 'Riverine Craft Village, Bangladesh',
      traitBn: 'উদ্যমী, কল্পনাপ্রবণ, অতিথিপরায়ণ, বিনয়ী ও দলগত কাজে অনন্য।',
      traitEn: 'Imaginative, resilient, humble, and teamwork-driven.',
      abilityBn: '+১০% দৌড় গতি ও +২০% ক্রিয়েটিভ বিল্ডার বোনাস',
      abilityEn: '+10% Sprint Speed & +20% Creative Bonus',
      assetPath: 'assets/images/characters/samia.png',
      accent: Color(0xFF0E7490),
    ),
  ];

  Widget _buildPortrait(_QSCharacterInfo c) {
    if (c.id == 'nabil') {
      return Container(
        width: 96,
        height: 136,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B2545), Color(0xFF0E7490), Color(0xFF059669)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.accent.withValues(alpha: 0.55), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF67E8F9), width: 1.6),
              ),
              child: const Icon(Icons.architecture_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 8),
            const Text(
              'NABIL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'BD ARCHITECT',
              style: TextStyle(
                color: Color(0xFFA5F3FC),
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      width: 96,
      height: 136,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.accent.withValues(alpha: 0.3)),
      ),
      child: Image.asset(
        c.assetPath,
        fit: BoxFit.contain,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBn = QalbeLocaleService.isBengali;

    return Scaffold(
      backgroundColor: isDark ? QalbePalette.darkBg : QalbePalette.lightBg,
      appBar: AppBar(
        title: Text(
          isBn ? 'QS ASTRAVA · ৫ মূল চরিত্র' : 'QS ASTRAVA · 5 Heroes',
          style: qalbeBnStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        itemCount: _cast.length,
        itemBuilder: (context, index) {
          final c = _cast[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: qalbeCardDecoration(isDark, accentBorder: c.accent.withValues(alpha: 0.35)),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPortrait(c),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.code,
                        style: qalbeBnStyle(
                          fontSize: 10.2,
                          fontWeight: FontWeight.w900,
                          color: c.accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isBn ? c.nameBn : c.nameEn,
                        style: qalbeBnStyle(
                          fontSize: 14.5,
                          height: 1.25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isBn ? '${c.roleBn} · ${c.originBn}' : '${c.roleEn} · ${c.originEn}',
                        style: qalbeBnStyle(
                          fontSize: 11.4,
                          fontWeight: FontWeight.w700,
                          color: isDark ? QalbePalette.brightCyan : QalbePalette.royalBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isBn ? c.traitBn : c.traitEn,
                        style: qalbeBnStyle(
                          fontSize: 11.8,
                          height: 1.35,
                          color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: c.accent.withValues(alpha: isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isBn ? c.abilityBn : c.abilityEn,
                          style: qalbeBnStyle(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : c.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
