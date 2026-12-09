import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/offline_library.dart';
import '../theme/qalbe_theme.dart';

class NamazZikrScreen extends StatefulWidget {
  const NamazZikrScreen({super.key});

  @override
  State<NamazZikrScreen> createState() => _NamazZikrScreenState();
}

class _NamazZikrScreenState extends State<NamazZikrScreen> {
  static const _keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  static const _names = ['ফজর', 'যোহর', 'আসর', 'মাগরিব', 'এশা'];
  static const _presets = [
    ('সুবহানাল্লাহ', 'سُبْحَانَ اللَّهِ', 33),
    ('আলহামদুলিল্লাহ', 'الْحَمْدُ لِلَّهِ', 33),
    ('আল্লাহু আকবার', 'اللَّهُ أَكْبَرُ', 34),
    ('আস্তাগফিরুল্লাহ', 'أَسْتَغْفِرُ اللَّهَ', 100),
  ];

  Map<String, bool> _namaz = {for (final k in _keys) k: false};
  int _tasbih = 0;
  int _presetIdx = 0;

  String get _today {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _namaz = {for (final k in _keys) k: p.getBool('namaz_${_today}_$k') ?? false};
      _tasbih = p.getInt('tasbih_count') ?? 0;
      _presetIdx = p.getInt('tasbih_preset') ?? 0;
    });
  }

  Future<void> _toggleNamaz(String k) async {
    HapticFeedback.selectionClick();
    final p = await SharedPreferences.getInstance();
    final next = !(_namaz[k] ?? false);
    await p.setBool('namaz_${_today}_$k', next);
    setState(() => _namaz[k] = next);
  }

  Future<void> _tapTasbih() async {
    final target = _presets[_presetIdx % _presets.length].$3;
    final next = _tasbih + 1;
    if (next == target) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    final p = await SharedPreferences.getInstance();
    await p.setInt('tasbih_count', next);
    setState(() => _tasbih = next);
  }

  Future<void> _resetTasbih() async {
    HapticFeedback.selectionClick();
    final p = await SharedPreferences.getInstance();
    await p.setInt('tasbih_count', 0);
    setState(() => _tasbih = 0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? QalbePalette.darkCard : QalbePalette.lightCard;
    final borderColor = isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder;
    final preset = _presets[_presetIdx % _presets.length];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Digital Tasbih Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ডিজিটাল তাসবিহ কাউন্টার',
                    style: GoogleFonts.hindSiliguri(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  TextButton.icon(
                    onPressed: _resetTasbih,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('রিসেট'),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(_presets.length, (i) {
                  final active = i == _presetIdx % _presets.length;
                  return ChoiceChip(
                    selected: active,
                    label: Text(_presets[i].$1),
                    selectedColor: QalbePalette.royalBlue,
                    labelStyle: GoogleFonts.hindSiliguri(
                      color: active ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) async {
                      final p = await SharedPreferences.getInstance();
                      await p.setInt('tasbih_preset', i);
                      await p.setInt('tasbih_count', 0);
                      setState(() {
                        _presetIdx = i;
                        _tasbih = 0;
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 14),
              Text(
                preset.$2,
                style: GoogleFonts.amiriQuran(
                  fontSize: 30,
                  color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0A5C48),
                ),
              ),
              Text(
                '${preset.$1} · লক্ষ্য ${toBnDigits(preset.$3)} বার',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: QalbePalette.cyan,
                ),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: _tapTasbih,
                child: Container(
                  width: 164,
                  height: 164,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: QalbePalette.heroGradient,
                    border: Border.all(color: const Color(0xFF67E8F9), width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x350891B2),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        toBnDigits(_tasbih),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'ট্যাপ করে গুনুন',
                        style: GoogleFonts.hindSiliguri(
                          color: const Color(0xFF67E8F9),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 5-Waqt Namaz Checklist
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '৫ ওয়াক্ত নামাজ চেকলিস্ট',
                style: GoogleFonts.hindSiliguri(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...List.generate(_keys.length, (i) {
                final k = _keys[i];
                final done = _namaz[k] ?? false;
                return CheckboxListTile(
                  value: done,
                  activeColor: QalbePalette.emerald,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _names[i],
                    style: GoogleFonts.hindSiliguri(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(done ? 'আলহামদুলিল্লাহ, আদায় হয়েছে' : 'আদায়ের পর টিক দিন'),
                  onChanged: (_) => _toggleNamaz(k),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Morning & Evening Masnoon Zikr
        Text(
          'সকাল-সন্ধ্যার মাসনুন জিকির',
          style: GoogleFonts.hindSiliguri(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ...kMasnoonZikrs.map(
          (z) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        z.titleBn,
                        style: GoogleFonts.hindSiliguri(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${toBnDigits(z.targetCount)} বার',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: QalbePalette.royalBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  z.arabic,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.amiriQuran(
                    fontSize: 20,
                    height: 1.9,
                    color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0A5C48),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  z.meaningBn,
                  style: GoogleFonts.hindSiliguri(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
