import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

/// Compact Global Language Selector (28+ Languages)
/// Displays exactly 6 compact language cards in the primary scrollable viewport with
/// official flags, subtle active flag animation, search field, RTL indicators, and
/// full-engine instant switching.
class LanguageSelectorScreen extends StatefulWidget {
  const LanguageSelectorScreen({super.key});

  @override
  State<LanguageSelectorScreen> createState() => _LanguageSelectorScreenState();
}

class _LanguageSelectorScreenState extends State<LanguageSelectorScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, activeCode, __) {
        final activeMeta = QalbeLocaleService.activeMeta;
        final all = QalbeLocaleService.supportedLanguages;
        final q = _query.trim().toLowerCase();
        final langs = q.isEmpty
            ? all
            : all
                .where((m) =>
                    m.nativeName.toLowerCase().contains(q) ||
                    m.englishName.toLowerCase().contains(q) ||
                    m.code.toLowerCase().contains(q))
                .toList();

        // Compact 6-item viewport: each card is 64px + 8px gap = 72px -> exactly 6 visible cards (432px)
        const double itemHeight = 64.0;
        const double itemGap = 8.0;
        const double sixSlotViewportHeight = (itemHeight * 6) + (itemGap * 5) + 16;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              QalbeLocaleService.t('language_title'),
              style: qalbeBnStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Active Language Compact Banner with Subtle Flag Scale Animation
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: QalbePlatformPrefs.activeHeroGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      TweenAnimationBuilder<double>(
                        key: ValueKey(activeMeta.code),
                        tween: Tween(begin: QalbePlatformPrefs.reduceMotion ? 1.0 : 0.82, end: 1.0),
                        duration: const Duration(milliseconds: 360),
                        curve: Curves.easeOutBack,
                        builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(activeMeta.flag, style: const TextStyle(fontSize: 26)),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    activeMeta.nativeName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: qalbeBnStyle(
                                      color: Colors.white,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: QalbePalette.emerald,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    QalbeLocaleService.t('lang_active_badge'),
                                    style: qalbeBnStyle(
                                      color: Colors.white,
                                      fontSize: 9.8,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${activeMeta.englishName} · ${QalbeLocaleService.t('language_sub')}',
                              style: qalbeBnStyle(
                                color: const Color(0xFFE0F2FE),
                                fontSize: 11.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 2. Search Bar
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  style: qalbeBnStyle(fontSize: 13.5),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded, color: QalbePalette.royalBlue, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    hintText: QalbeLocaleService.t('search_language'),
                    hintStyle: qalbeBnStyle(
                      fontSize: 13,
                      color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                    ),
                    filled: true,
                    fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // 3. "6 Languages at a time" indicator header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.public_rounded, size: 15, color: QalbePalette.cyan),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          QalbeLocaleService.t('lang_showing_six'),
                          style: qalbeBnStyle(
                            fontSize: 11.4,
                            fontWeight: FontWeight.w700,
                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // 4. Exact 6-Language Compact Scrollable Card Box
                Container(
                  height: sixSlotViewportHeight,
                  decoration: qalbeCardDecoration(isDark),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: langs.isEmpty
                      ? Center(
                          child: Text(
                            QalbeLocaleService.t('no_results'),
                            style: qalbeBnStyle(
                              color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : Scrollbar(
                          controller: _scrollCtrl,
                          thumbVisibility: true,
                          radius: const Radius.circular(99),
                          child: ListView.separated(
                            controller: _scrollCtrl,
                            physics: const BouncingScrollPhysics(),
                            itemCount: langs.length,
                            separatorBuilder: (_, __) => const SizedBox(height: itemGap),
                            itemBuilder: (_, idx) {
                              final m = langs[idx];
                              final selected = m.code == activeCode;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () async {
                                  QalbeNativeBridge.playSound('toggle');
                                  await QalbeLocaleService.setLang(m.code);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 2),
                                      backgroundColor: QalbePalette.royalBlue,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      content: Text(
                                        '${m.flag} ${m.nativeName} · ${QalbeLocaleService.t('app_title')}',
                                        style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: QalbePlatformPrefs.reduceMotion ? 0 : 180),
                                  height: itemHeight,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.09)
                                        : (isDark ? const Color(0xFF0A1926) : const Color(0xFFF8FBFD)),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? QalbePalette.royalBlue
                                          : (isDark ? QalbePalette.darkBorder : const Color(0xFFE3EEF6)),
                                      width: selected ? 1.6 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      AnimatedScale(
                                        scale: selected ? 1.12 : 1.0,
                                        duration: Duration(milliseconds: QalbePlatformPrefs.reduceMotion ? 0 : 220),
                                        curve: Curves.easeOutBack,
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: (selected ? QalbePalette.royalBlue : QalbePalette.cyan)
                                                .withValues(alpha: isDark ? 0.20 : 0.10),
                                            borderRadius: BorderRadius.circular(11),
                                          ),
                                          child: Text(m.flag, style: const TextStyle(fontSize: 22)),
                                        ),
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              m.nativeName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: qalbeBnStyle(
                                                fontSize: 13.8,
                                                fontWeight: FontWeight.w800,
                                                height: 1.22,
                                              ),
                                            ),
                                            Text(
                                              m.englishName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: qalbeBnStyle(
                                                fontSize: 11.0,
                                                height: 1.2,
                                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (m.isRtl)
                                        Container(
                                          margin: const EdgeInsets.only(right: 6),
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'RTL',
                                            style: qalbeBnStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w900,
                                              color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                                            ),
                                          ),
                                        ),
                                      Icon(
                                        selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                        size: 21,
                                        color: selected
                                            ? QalbePalette.emerald
                                            : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
                const SizedBox(height: 12),

                // 5. Full Engine Localization Notice
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: QalbePalette.emerald.withValues(alpha: isDark ? 0.15 : 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: QalbePalette.emerald.withValues(alpha: 0.26)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_rounded, size: 18, color: QalbePalette.emerald),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          QalbeLocaleService.t('lang_engine_note'),
                          style: qalbeBnStyle(
                            fontSize: 11.6,
                            color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
