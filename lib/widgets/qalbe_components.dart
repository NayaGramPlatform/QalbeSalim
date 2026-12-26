import 'package:flutter/material.dart';
import '../services/locale_service.dart';
import '../services/native_bridge.dart';
import '../services/tajweed_engine.dart';
import '../theme/qalbe_theme.dart';

class QalbeSectionHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;

  const QalbeSectionHeader({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.trailingLabel,
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.26 : 0.14),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              width: 1.2,
              color: color.withValues(alpha: isDark ? 0.42 : 0.28),
            ),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            maxLines: 2,
            softWrap: true,
            style: qalbeBnStyle(
              fontSize: 15.2,
              fontWeight: FontWeight.w800,
              height: 1.32,
              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
            ),
          ),
        ),
        if (trailingLabel != null) ...[
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 148),
            child: GestureDetector(
              onTap: onTrailingTap == null
                  ? null
                  : () {
                      QalbeNativeBridge.playSound('click');
                      onTrailingTap!();
                    },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark ? color.withValues(alpha: 0.16) : color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: isDark ? 0.36 : 0.24)),
                ),
                child: Text(
                  trailingLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Clean, overflow-proof custom Segmented Tab Bar (no squeezed checkmarks, zero awkward line wrapping)
class QalbeSegmentedBar extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color activeColor;

  const QalbeSegmentedBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.activeColor = QalbePalette.royalBlue,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B1C2B) : const Color(0xFFEDF3F8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? QalbePalette.darkBorder : const Color(0xFFDCE7F0),
        ),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (active) return;
                QalbeNativeBridge.playSound('toggle');
                onChanged(i);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                decoration: BoxDecoration(
                  color: active ? (isDark ? activeColor : Colors.white) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: active && !isDark
                      ? const [
                          BoxShadow(
                            color: Color(0x140A2E4D),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : const [],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: qalbeBnStyle(
                      fontSize: 12.2,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      color: active
                          ? (isDark ? Colors.white : activeColor)
                          : (isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Thin sleek live Reading Progress Indicator bar for articles, Quran & learning screens
class QalbeReadingProgressBar extends StatelessWidget {
  final double progress;
  final Color color;

  const QalbeReadingProgressBar({
    super.key,
    required this.progress,
    this.color = QalbePalette.emerald,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 3.5,
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        backgroundColor: isDark ? const Color(0xFF13283B) : const Color(0xFFE4EEF5),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

/// Dynamic Typography & Reading Preferences Bottom Sheet (Font Size + Line Spacing + Tajweed + Reading Mode)
void showQalbeReadingSettingsSheet(BuildContext context, {bool showTajweedToggle = true}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    backgroundColor: isDark ? QalbePalette.darkCard : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return ValueListenableBuilder<int>(
        valueListenable: QalbeReadingPrefs.notifier,
        builder: (_, __, ___) => Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).padding.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? QalbePalette.darkBorder : const Color(0xFFD0DCE6),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'রিডিং ও ফন্ট সেটিংস',
                style: qalbeBnStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(QalbeLocaleService.tr('আরবি ফন্ট সাইজ', 'Arabic Font Size'), style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${QalbeLocaleService.formatDigits(QalbeReadingPrefs.arabicSize.round())} pt', style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: QalbePalette.royalBlue)),
                ],
              ),
              Slider(
                min: 18,
                max: 36,
                divisions: 9,
                value: QalbeReadingPrefs.arabicSize,
                onChanged: (v) => QalbeReadingPrefs.setArabicSize(v),
              ),
              Row(
                children: [
                  Text(QalbeLocaleService.tr('অনুবাদ ফন্ট সাইজ', 'Translation Font Size'), style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${QalbeLocaleService.formatDigits(QalbeReadingPrefs.bodySize.round())} pt', style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: QalbePalette.emerald)),
                ],
              ),
              Slider(
                min: 12,
                max: 19,
                divisions: 7,
                value: QalbeReadingPrefs.bodySize,
                onChanged: (v) => QalbeReadingPrefs.setBodySize(v),
              ),
              Row(
                children: [
                  Text(QalbeLocaleService.tr('লাইন স্পেসিং', 'Line Spacing'), style: qalbeBnStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(QalbeReadingPrefs.lineSpacing.toStringAsFixed(2), style: qalbeBnStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: QalbePalette.violet)),
                ],
              ),
              Slider(
                min: 1.35,
                max: 2.15,
                divisions: 8,
                value: QalbeReadingPrefs.lineSpacing,
                onChanged: (v) => QalbeReadingPrefs.setLineSpacing(v),
              ),
              if (showTajweedToggle)
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(QalbeLocaleService.tr('তাজবীদ কালার হাইলাইট', 'Tajweed Color Highlight'), style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                  subtitle: Text(QalbeLocaleService.tr('গুন্নাহ, কলকলাহ ও মাদ্দ রঙিন করে দেখাবে', 'Highlights Ghunnah, Qalqalah & Madd rules'), style: qalbeBnStyle(fontSize: 11.5)),
                  value: QalbeReadingPrefs.tajweedEnabled,
                  onChanged: (v) {
                    QalbeNativeBridge.playSound('toggle');
                    QalbeReadingPrefs.setTajweed(v);
                  },
                ),
              SwitchListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(QalbeLocaleService.tr('ফোকাসড রিডিং মোড', 'Focused Reading Mode'), style: qalbeBnStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                subtitle: Text(QalbeLocaleService.tr('অপ্রয়োজনীয় ব্যানার লুকিয়ে নিরিবিলি পড়ার পরিবেশ', 'Hides extra banners for distraction-free reading'), style: qalbeBnStyle(fontSize: 11.5)),
                value: QalbeReadingPrefs.readingMode,
                onChanged: (v) {
                  QalbeNativeBridge.playSound('toggle');
                  QalbeReadingPrefs.setReadingMode(v);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Handcrafted Tactile Primary Button with subtle physical depth & press feedback
class QalbePrimaryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Gradient? gradient;
  final bool isLoading;

  const QalbePrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.gradient,
    this.isLoading = false,
  });

  @override
  State<QalbePrimaryButton> createState() => _QalbePrimaryButtonState();
}

class _QalbePrimaryButtonState extends State<QalbePrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.isLoading ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.isLoading
          ? null
          : (_) {
              setState(() => _pressed = false);
              QalbeNativeBridge.playSound('click');
              widget.onTap();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.972 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            gradient: widget.gradient ?? QalbePalette.primaryBtnGradient,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.25), width: 1.0),
              bottom: BorderSide(
                color: Colors.black.withValues(alpha: _pressed ? 0.14 : 0.26),
                width: _pressed ? 1.0 : 2.8,
              ),
            ),
            boxShadow: _pressed
                ? const []
                : const [
                    BoxShadow(
                      color: Color(0x220A3B66),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              else
                Icon(widget.icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    style: qalbeBnStyle(
                      color: Colors.white,
                      fontSize: 13.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Handcrafted Tactile Secondary Button with clean hairline border & press feedback
class QalbeSecondaryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const QalbeSecondaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color = QalbePalette.emerald,
  });

  @override
  State<QalbeSecondaryButton> createState() => _QalbeSecondaryButtonState();
}

class _QalbeSecondaryButtonState extends State<QalbeSecondaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        QalbeNativeBridge.playSound('click');
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.972 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF102436) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              top: BorderSide(color: widget.color.withValues(alpha: isDark ? 0.34 : 0.28)),
              left: BorderSide(color: widget.color.withValues(alpha: isDark ? 0.34 : 0.28)),
              right: BorderSide(color: widget.color.withValues(alpha: isDark ? 0.34 : 0.28)),
              bottom: BorderSide(
                color: widget.color.withValues(alpha: isDark ? 0.62 : 0.46),
                width: _pressed ? 1.0 : 2.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.color, size: 17),
              const SizedBox(width: 7),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    style: qalbeBnStyle(
                      color: isDark ? Colors.white : widget.color,
                      fontSize: 12.8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Editorial Zero-Crop Feature Tile — Top medallion + crisp full Bengali title (NEVER cuts off!)
class QalbeFeatureTile extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const QalbeFeatureTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<QalbeFeatureTile> createState() => _QalbeFeatureTileState();
}

class _QalbeFeatureTileState extends State<QalbeFeatureTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = widget.color;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.968 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0E2030) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border(
              top: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFD6E6F2)),
              left: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFD6E6F2)),
              right: BorderSide(color: isDark ? QalbePalette.darkBorder : const Color(0xFFD6E6F2)),
              bottom: BorderSide(
                color: c.withValues(alpha: isDark ? 0.60 : 0.45),
                width: _pressed ? 1.0 : 2.8,
              ),
            ),
            boxShadow: isDark || _pressed
                ? const []
                : [
                    BoxShadow(
                      color: c.withValues(alpha: 0.10),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [c, c.withValues(alpha: 0.82)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border(
                        top: BorderSide(color: Colors.white.withValues(alpha: 0.36)),
                        bottom: BorderSide(color: Colors.black.withValues(alpha: 0.18), width: 2.0),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: c.withValues(alpha: isDark ? 0.34 : 0.26),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 25),
                  ),
                  const Spacer(),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: isDark ? 0.18 : 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: c,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.title,
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: qalbeBnStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w800,
                  height: 1.32,
                  color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  widget.subtitle,
                  maxLines: 3,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(
                    fontSize: 10.8,
                    fontWeight: FontWeight.w600,
                    height: 1.32,
                    color: isDark ? QalbePalette.darkMuted : const Color(0xFF476278),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QalbeEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const QalbeEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: QalbePalette.cyan.withValues(alpha: isDark ? 0.20 : 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: QalbePalette.cyan),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: qalbeBnStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: qalbeBnStyle(
                fontSize: 13,
                height: 1.5,
                color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


void showReadingControlsSheet(BuildContext context) => showQalbeReadingSettingsSheet(context);
