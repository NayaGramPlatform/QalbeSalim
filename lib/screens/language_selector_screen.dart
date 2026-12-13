import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';

class LanguageSelectorScreen extends StatefulWidget {
  const LanguageSelectorScreen({super.key});

  @override
  State<LanguageSelectorScreen> createState() => _LanguageSelectorScreenState();
}

class _LanguageSelectorScreenState extends State<LanguageSelectorScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<String>(
      valueListenable: QalbeLocaleService.langNotifier,
      builder: (_, activeCode, __) {
        final q = _query.trim().toLowerCase();
        final langs = QalbeLocaleService.supportedLanguages.where((m) {
          if (q.isEmpty) return true;
          return m.nativeName.toLowerCase().contains(q) ||
              m.englishName.toLowerCase().contains(q) ||
              m.code.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              QalbeLocaleService.t('language_title'),
              style: qalbeBnStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: QalbePalette.heroGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.translate_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              QalbeLocaleService.currentMeta.nativeName,
                              style: qalbeBnStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${QalbeLocaleService.supportedLanguages.length} ${QalbeLocaleService.t('language_sub')}',
                              style: qalbeBnStyle(
                                color: const Color(0xFFCCFBF1),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (QalbeLocaleService.isRtl)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'RTL',
                            style: qalbeBnStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: QalbeLocaleService.t('search_language'),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: isDark ? QalbePalette.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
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
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: langs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final m = langs[idx];
                          final selected = m.code == activeCode;
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              QalbeNativeBridge.playSound('toggle');
                              await QalbeLocaleService.setLang(m.code);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 2),
                                  backgroundColor: QalbePalette.deepEmerald,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  content: Text(
                                    '${m.nativeName} · ${QalbeLocaleService.t('app_title')}',
                                    style: qalbeBnStyle(color: Colors.white, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? QalbePalette.royalBlue.withValues(alpha: isDark ? 0.24 : 0.10)
                                    : (isDark ? QalbePalette.darkCard : Colors.white),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? QalbePalette.royalBlue
                                      : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
                                  width: selected ? 1.6 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: (selected ? QalbePalette.royalBlue : QalbePalette.cyan)
                                          .withValues(alpha: isDark ? 0.24 : 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      m.code.split('_').first.toUpperCase(),
                                      style: qalbeBnStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: selected ? QalbePalette.royalBlue : QalbePalette.cyan,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.nativeName,
                                          style: qalbeBnStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          m.englishName,
                                          style: qalbeBnStyle(
                                            fontSize: 11.5,
                                            color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (m.isRtl)
                                    Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: QalbePalette.violet.withValues(alpha: isDark ? 0.24 : 0.12),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        'RTL',
                                        style: qalbeBnStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: isDark ? QalbePalette.brightViolet : QalbePalette.violet,
                                        ),
                                      ),
                                    ),
                                  Icon(
                                    selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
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
            ],
          ),
        );
      },
    );
  }
}
