import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/asmaul_husna.dart';
import '../data/offline_library.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _tab = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _query.trim().toLowerCase();

    final ayats = kQuranAyats.where((a) {
      if (q.isEmpty) return true;
      return a.surah.toLowerCase().contains(q) || a.meaningBn.toLowerCase().contains(q) || a.pronunciation.toLowerCase().contains(q);
    }).toList();

    final hadiths = kSahihHadiths.where((h) {
      if (q.isEmpty) return true;
      return h.titleBn.toLowerCase().contains(q) || h.textBn.toLowerCase().contains(q) || h.source.toLowerCase().contains(q);
    }).toList();

    final names = kAsmaulHusna.where((n) {
      if (q.isEmpty) return true;
      return n.bnName.toLowerCase().contains(q) || n.meaningBn.toLowerCase().contains(q) || n.arabic.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  _segBtn('৪১ আয়াত', 0, isDark),
                  const SizedBox(width: 6),
                  _segBtn('২৪ হাদিস', 1, isDark),
                  const SizedBox(width: 6),
                  _segBtn('মুজিযা', 2, isDark),
                  const SizedBox(width: 6),
                  _segBtn('৯৯ নাম', 3, isDark),
                ],
              ),
              if (_tab != 2) ...[
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: _tab == 3 ? 'আল্লাহর নাম বা অর্থ খুঁজুন...' : 'সূরা, হাদিস বা অর্থ খুঁজুন...',
                    prefixIcon: const Icon(Icons.search_rounded, color: QalbePalette.cyan),
                    filled: true,
                    fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: _tab == 3
              ? GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.98,
                  ),
                  itemCount: names.length,
                  itemBuilder: (_, idx) {
                    final n = names[idx];
                    return GestureDetector(
                      onTap: () {
                        QalbeNativeBridge.vibrate('tasbih_tick');
                        Clipboard.setData(ClipboardData(text: '${n.arabic} — ${n.bnName} (${n.meaningBn})'));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${n.bnName} কপি হয়েছে')),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: qalbeCardDecoration(isDark),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    gradient: QalbePalette.primaryBtnGradient,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    toBnDigits(n.number),
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                                  ),
                                ),
                                Icon(Icons.copy_rounded, size: 15, color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                              ],
                            ),
                            Text(
                              n.arabic,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: qalbeArabicStyle(
                                fontSize: 26,
                                color: isDark ? const Color(0xFF67E8F9) : QalbePalette.deepSapphire,
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  n.bnName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                ),
                                Text(
                                  n.meaningBn,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: _tab == 0 ? ayats.length : (_tab == 1 ? hadiths.length : kQuranMiracles.length),
                  itemBuilder: (_, idx) {
                    if (_tab == 0) {
                      final a = ayats[idx];
                      return _card(
                        isDark: isDark,
                        header: '${toBnDigits(a.id)}. ${a.surah}',
                        arabic: a.arabic,
                        sub: a.pronunciation,
                        body: '${a.meaningBn}\n\nসহজ শিক্ষা: ${a.lessonBn}',
                        copyText: '${a.arabic}\n${a.meaningBn} (${a.surah})',
                      );
                    }
                    if (_tab == 1) {
                      final h = hadiths[idx];
                      return _card(
                        isDark: isDark,
                        header: 'হাদিস ${toBnDigits(h.id)} · ${h.source}',
                        title: h.titleBn,
                        arabic: h.arabic,
                        body: h.textBn,
                        copyText: '${h.titleBn}\n${h.textBn} (${h.source})',
                      );
                    }
                    final m = kQuranMiracles[idx];
                    return _card(
                      isDark: isDark,
                      header: 'মুজিযা ${toBnDigits(idx + 1)} · ${m.surahRef}',
                      title: m.titleBn,
                      arabic: m.arabic,
                      sub: m.pronunciation,
                      body: '${m.meaningBn}\n\nবিজ্ঞান ও নিদর্শন: ${m.scienceNoteBn}\n\nহৃদয়ের শিক্ষা: ${m.reflectionBn}',
                      copyText: '${m.titleBn}\n${m.arabic}\n${m.meaningBn}',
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
      child: GestureDetector(
        onTap: () {
          QalbeNativeBridge.playSound('click');
          setState(() => _tab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.primaryBtnGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? Colors.transparent : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : (isDark ? QalbePalette.darkMuted : QalbePalette.lightInk),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({
    required bool isDark,
    required String header,
    String? title,
    required String arabic,
    String? sub,
    required String body,
    required String copyText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: qalbeCardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(header, style: const TextStyle(color: QalbePalette.cyan, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: copyText));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ক্লিপবোর্ডে কপি হয়েছে')));
                },
                child: const Icon(Icons.copy_rounded, size: 17, color: QalbePalette.royalBlue),
              ),
            ],
          ),
          if (title != null) ...[
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
          const SizedBox(height: 10),
          Text(
            arabic,
            textAlign: TextAlign.right,
            style: qalbeArabicStyle(
              fontSize: 24,
              height: 2.0,
              color: isDark ? const Color(0xFFBAE6FD) : QalbePalette.deepEmerald,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 6),
            Text(sub, style: const TextStyle(color: QalbePalette.royalBlue, fontWeight: FontWeight.w700, fontSize: 13)),
          ],
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(fontSize: 13.5, height: 1.55)),
        ],
      ),
    );
  }
}
