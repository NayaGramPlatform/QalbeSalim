import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/offline_library.dart';
import '../theme/qalbe_theme.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _tab = 0; // 0 = 41 Ayats, 1 = 24 Hadiths, 2 = 8 Miracles
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? QalbePalette.darkCard : QalbePalette.lightCard;
    final borderColor = isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder;
    final q = _query.trim().toLowerCase();

    final ayats = kQuranAyats.where((a) {
      if (q.isEmpty) return true;
      return a.surah.toLowerCase().contains(q) ||
          a.meaningBn.toLowerCase().contains(q) ||
          a.lessonBn.toLowerCase().contains(q);
    }).toList();

    final hadiths = kSahihHadiths.where((h) {
      if (q.isEmpty) return true;
      return h.titleBn.toLowerCase().contains(q) ||
          h.textBn.toLowerCase().contains(q) ||
          h.source.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              _segBtn('৪১ আয়াত', 0, isDark),
              const SizedBox(width: 8),
              _segBtn('২৪ হাদিস', 1, isDark),
              const SizedBox(width: 8),
              _segBtn('৮ মুজিযা', 2, isDark),
            ],
          ),
        ),
        if (_tab != 2)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: _tab == 0 ? 'সূরা বা অর্থ খুঁজুন...' : 'সহিহ হাদিস খুঁজুন...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: borderColor),
                ),
              ),
            ),
          ),
        Expanded(
          child: _tab == 0
              ? ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: ayats.length,
                  itemBuilder: (_, i) {
                    final a = ayats[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${toBnDigits(a.id)}. ${a.surah}',
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: QalbePalette.royalBlue,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            a.arabic,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.amiriQuran(
                              fontSize: 23,
                              height: 2.0,
                              color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0A5C48),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            a.pronunciation,
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: QalbePalette.cyan,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(a.meaningBn, style: GoogleFonts.hindSiliguri(fontSize: 15)),
                          const Divider(height: 20),
                          Text(
                            'সহজ শিক্ষা: ${a.lessonBn}',
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 13,
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              : _tab == 1
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: hadiths.length,
                      itemBuilder: (_, i) {
                        final h = hadiths[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'হাদিস ${toBnDigits(h.id)} · ${h.source}',
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: QalbePalette.cyan,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                h.titleBn,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                h.arabic,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.amiriQuran(
                                  fontSize: 20,
                                  height: 1.9,
                                  color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0A5C48),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(h.textBn, style: GoogleFonts.hindSiliguri(fontSize: 14)),
                            ],
                          ),
                        );
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      itemCount: kQuranMiracles.length,
                      itemBuilder: (_, i) {
                        final m = kQuranMiracles[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'মুজিযা ${toBnDigits(i + 1)} · ${m.surahRef}',
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: QalbePalette.violet,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                m.titleBn,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                m.arabic,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.amiriQuran(
                                  fontSize: 22,
                                  height: 2.0,
                                  color: isDark ? const Color(0xFFCCFBF1) : const Color(0xFF0A5C48),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(m.meaningBn, style: GoogleFonts.hindSiliguri(fontSize: 14)),
                              const Divider(height: 20),
                              Text(
                                'বিজ্ঞান: ${m.scienceNoteBn}',
                                style: GoogleFonts.hindSiliguri(fontSize: 13),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'শিক্ষা: ${m.reflectionBn}',
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 13,
                                  color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _segBtn(String label, int index, bool isDark) {
    final active = _tab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.primaryBtnGradient : null,
            color: active
                ? null
                : (isDark ? QalbePalette.darkCard : QalbePalette.lightCard),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.hindSiliguri(
              color: active
                  ? Colors.white
                  : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
