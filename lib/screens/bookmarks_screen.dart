import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import 'package:flutter/services.dart';
import '../services/bookmark_service.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import '../widgets/qalbe_components.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(QalbeLocaleService.t('bookmarks'), style: qalbeBnStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                _chip(isDark, 'all', 'সব'),
                _chip(isDark, 'quran', 'কুরআন'),
                _chip(isDark, 'hadith', 'হাদিস'),
                _chip(isDark, 'dua', 'দোয়া'),
                _chip(isDark, 'science', 'বিজ্ঞান ও ইসলাম'),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<QalbeBookmark>>(
              valueListenable: QalbeBookmarkService.notifier,
              builder: (_, all, __) {
                final items = _filter == 'all'
                    ? all
                    : all.where((b) => b.type == _filter).toList();
                if (items.isEmpty) {
                  return const QalbeEmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: QalbeLocaleService.tr('এখনো কোনো বুকমার্ক নেই', 'No Bookmarks Yet'),
                    subtitle: QalbeLocaleService.tr('পছন্দের কুরআনের আয়াত, সহীহ হাদিস, দোয়া বা বিজ্ঞান নিবন্ধের বুকমার্ক আইকনে ট্যাপ করলে এখানে সংরক্ষিত হবে।', 'Tap the bookmark icon on any verse, hadith, dua, or article to save it here.'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final b = items[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: qalbeCardDecoration(isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  b.title,
                                  style: qalbeBnStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: QalbePalette.cyan,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: QalbeLocaleService.tr('কপি করুন', 'Copy'),
                                onPressed: () {
                                  QalbeNativeBridge.playSound('click');
                                  Clipboard.setData(
                                    ClipboardData(text: '${b.title}\n${b.arabic}\n${b.body}\n${b.subtitle}'),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(QalbeLocaleService.tr('কপি হয়েছে', 'Copied'), style: qalbeBnStyle())),
                                  );
                                },
                                icon: const Icon(Icons.copy_rounded, size: 19),
                              ),
                              IconButton(
                                tooltip: QalbeLocaleService.tr('সরান', 'Remove'),
                                onPressed: () {
                                  QalbeNativeBridge.playSound('click');
                                  QalbeBookmarkService.remove(b.id);
                                },
                                icon: const Icon(Icons.bookmark_remove_rounded, size: 20, color: Color(0xFFE11D48)),
                              ),
                            ],
                          ),
                          if (b.arabic.isNotEmpty) ...[
                            Text(
                              b.arabic,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: qalbeArabicStyle(fontSize: 20),
                            ),
                            const SizedBox(height: 8),
                          ],
                          Text(b.body, style: qalbeBnStyle(fontSize: 13.5, height: 1.55)),
                          if (b.subtitle.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              b.subtitle,
                              style: qalbeBnStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(bool isDark, String key, String label) {
    final active = _filter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          QalbeNativeBridge.playSound('click');
          setState(() => _filter = key);
        },
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: active ? QalbePalette.primaryBtnGradient : null,
            color: active ? null : (isDark ? QalbePalette.darkCard : Colors.white),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : (isDark ? QalbePalette.darkBorder : QalbePalette.lightBorder),
            ),
          ),
          child: Text(
            label,
            style: qalbeBnStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: active ? Colors.white : (isDark ? QalbePalette.darkInk : QalbePalette.lightInk),
            ),
          ),
        ),
      ),
    );
  }
}
