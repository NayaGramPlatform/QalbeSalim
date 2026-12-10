import 'package:flutter/material.dart';
import '../screens/qibla_compass_screen.dart';
import '../screens/taqwa_shield_screen.dart';
import '../services/native_bridge.dart';
import '../theme/qalbe_theme.dart';
import 'notification_center_sheet.dart';

class QalbeDrawer extends StatelessWidget {
  final int currentTab;
  final bool isDark;
  final bool soundEnabled;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleSound;

  const QalbeDrawer({
    super.key,
    required this.currentTab,
    required this.isDark,
    required this.soundEnabled,
    required this.onSelectTab,
    required this.onToggleTheme,
    required this.onToggleSound,
  });

  @override
  Widget build(BuildContext context) {
    final hijri = computeHijriDateBn(DateTime.now());
    return Drawer(
      backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 20),
            decoration: const BoxDecoration(
              gradient: QalbePalette.heroGradient,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/qalbe_salim_logo.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onToggleTheme,
                      icon: Icon(
                        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        color: Colors.white,
                      ),
                      tooltip: isDark ? 'লাইট মোড' : 'ডার্ক মোড',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'ক্বালবে সালীম',
                  style: qalbeBnStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  hijri,
                  style: qalbeBnStyle(
                    color: const Color(0xFFCCFBF1),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'v3.5.0 QS · ১০০% অফলাইন ও বিজ্ঞাপনমুক্ত',
                    style: qalbeBnStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              children: [
                _item(
                  context,
                  icon: Icons.home_rounded,
                  color: QalbePalette.emerald,
                  title: 'হোম ড্যাশবোর্ড',
                  selected: currentTab == 0,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(0);
                  },
                ),
                _item(
                  context,
                  icon: Icons.menu_book_rounded,
                  color: QalbePalette.royalBlue,
                  title: 'কোরআন, হাদিস ও ৯৯ নাম',
                  selected: currentTab == 1,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(1);
                  },
                ),
                _item(
                  context,
                  icon: Icons.nights_stay_rounded,
                  color: QalbePalette.cyan,
                  title: 'নামাজ, তাসবিহ ও মাসনূন যিকির',
                  selected: currentTab == 2,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(2);
                  },
                ),
                _item(
                  context,
                  icon: Icons.explore_rounded,
                  color: QalbePalette.gold,
                  title: 'ক্বিবলা কম্পাস (অটো সেন্সর)',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QiblaCompassScreen()),
                    );
                  },
                ),
                _item(
                  context,
                  icon: Icons.shield_rounded,
                  color: QalbePalette.violet,
                  title: 'তাকওয়া ঢাল (জরুরি সুরক্ষা)',
                  selected: false,
                  onTap: () {
                    QalbeNativeBridge.playSound('click');
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaqwaShieldScreen(totalVictories: 0, onVictory: () {}),
                      ),
                    );
                  },
                ),
                _item(
                  context,
                  icon: Icons.favorite_rounded,
                  color: const Color(0xFFE11D48),
                  title: 'পরিবার, শিশুর নাম ও সুন্নাহ',
                  selected: currentTab == 3,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(3);
                  },
                ),
                _item(
                  context,
                  icon: Icons.lock_rounded,
                  color: QalbePalette.sapphire,
                  title: 'গোপন ডায়েরি ও অ্যাপ লক',
                  selected: currentTab == 4,
                  onTap: () {
                    Navigator.pop(context);
                    onSelectTab(4);
                  },
                ),
                const Divider(height: 22),
                _item(
                  context,
                  icon: Icons.notifications_active_rounded,
                  color: QalbePalette.emerald,
                  title: 'নামাজ ও যিকির নোটিফিকেশন',
                  selected: false,
                  onTap: () {
                    Navigator.pop(context);
                    showNotificationCenterSheet(context);
                  },
                ),
                SwitchListTile(
                  dense: true,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  secondary: Icon(
                    soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                    color: soundEnabled ? QalbePalette.emerald : QalbePalette.lightMuted,
                  ),
                  title: Text('বাটন ক্লিক সাউন্ড', style: qalbeBnStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  value: soundEnabled,
                  onChanged: (_) => onToggleSound(),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, MediaQuery.of(context).padding.bottom + 14),
            child: Text(
              'NayaGram Labs · শূন্য ট্র্যাকিং · আপনার ডেটা শুধুই আপনার ফোনে',
              textAlign: TextAlign.center,
              style: qalbeBnStyle(
                fontSize: 11,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        dense: true,
        selected: selected,
        selectedTileColor: color.withValues(alpha: isDark ? 0.20 : 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: color),
        ),
        title: Text(
          title,
          style: qalbeBnStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
