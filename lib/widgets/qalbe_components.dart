import 'package:flutter/material.dart';
import '../services/native_bridge.dart';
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
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: isDark ? color.withValues(alpha: 0.20) : color.withValues(alpha: 0.11),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: color.withValues(alpha: isDark ? 0.36 : 0.24)),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: qalbeBnStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
            ),
          ),
        ),
        if (trailingLabel != null)
          GestureDetector(
            onTap: onTrailingTap == null
                ? null
                : () {
                    QalbeNativeBridge.playSound('click');
                    onTrailingTap!();
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? color.withValues(alpha: 0.18) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: isDark ? 0.40 : 0.30)),
                boxShadow: isDark
                    ? const []
                    : [
                        BoxShadow(
                          color: color.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Text(
                trailingLabel!,
                style: qalbeBnStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Handcrafted 3D Tactile Primary Button with realistic bevel lip & press physics
class QalbePrimaryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Gradient? gradient;

  const QalbePrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.gradient,
  });

  @override
  State<QalbePrimaryButton> createState() => _QalbePrimaryButtonState();
}

class _QalbePrimaryButtonState extends State<QalbePrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        QalbeNativeBridge.playSound('click');
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.968 : 1.0,
        duration: const Duration(milliseconds: 95),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 95),
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: _pressed ? 13 : 12,
            bottom: _pressed ? 11 : 12,
          ),
          decoration: BoxDecoration(
            gradient: widget.gradient ?? QalbePalette.primaryBtnGradient,
            borderRadius: BorderRadius.circular(15),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.28), width: 1.0),
              left: BorderSide(color: Colors.white.withValues(alpha: 0.14), width: 0.8),
              right: BorderSide(color: Colors.white.withValues(alpha: 0.14), width: 0.8),
              bottom: BorderSide(
                color: Colors.black.withValues(alpha: _pressed ? 0.16 : 0.28),
                width: _pressed ? 1.2 : 3.2,
              ),
            ),
            boxShadow: _pressed
                ? const []
                : const [
                    BoxShadow(
                      color: Color(0x2A0A3B66),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Color(0x140A3B66),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 19),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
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

/// Handcrafted Tactile Secondary Button with realistic physical rim & subtle shadow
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
        scale: _pressed ? 0.968 : 1.0,
        duration: const Duration(milliseconds: 95),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF102436) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border(
              top: BorderSide(color: widget.color.withValues(alpha: isDark ? 0.35 : 0.28), width: 1),
              left: BorderSide(color: widget.color.withValues(alpha: isDark ? 0.35 : 0.28), width: 1),
              right: BorderSide(color: widget.color.withValues(alpha: isDark ? 0.35 : 0.28), width: 1),
              bottom: BorderSide(
                color: widget.color.withValues(alpha: isDark ? 0.65 : 0.50),
                width: _pressed ? 1.2 : 2.8,
              ),
            ),
            boxShadow: isDark || _pressed
                ? const []
                : [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.color, size: 18),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: qalbeBnStyle(
                    color: isDark ? Colors.white : widget.color,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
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

/// Editorial Handcrafted Feature Tile — Physical depth, crisp medallion icon & press bounce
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
        scale: _pressed ? 0.965 : 1.0,
        duration: const Duration(milliseconds: 95),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F2233) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border(
              top: BorderSide(
                color: isDark ? QalbePalette.darkBorder : const Color(0xFFE3ECF3),
                width: 1.0,
              ),
              left: BorderSide(
                color: isDark ? QalbePalette.darkBorder : const Color(0xFFE3ECF3),
                width: 1.0,
              ),
              right: BorderSide(
                color: isDark ? QalbePalette.darkBorder : const Color(0xFFE3ECF3),
                width: 1.0,
              ),
              bottom: BorderSide(
                color: c.withValues(alpha: isDark ? 0.55 : 0.42),
                width: _pressed ? 1.2 : 2.8,
              ),
            ),
            boxShadow: isDark || _pressed
                ? const []
                : const [
                    BoxShadow(
                      color: Color(0x0D0A2E4D),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Color(0x080A2E4D),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
          ),
          child: Row(
            children: [
              // Sculpted physical icon medallion with subtle inner specular rim
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c,
                  borderRadius: BorderRadius.circular(12),
                  border: Border(
                    top: BorderSide(color: Colors.white.withValues(alpha: 0.35), width: 1.0),
                    bottom: BorderSide(color: Colors.black.withValues(alpha: 0.24), width: 2.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: c.withValues(alpha: 0.24),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(widget.icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: qalbeBnStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w800,
                        color: isDark ? QalbePalette.darkInk : QalbePalette.lightInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: qalbeBnStyle(
                        fontSize: 10.6,
                        fontWeight: FontWeight.w500,
                        color: isDark ? QalbePalette.darkMuted : QalbePalette.lightMuted,
                      ),
                    ),
                  ],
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
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: QalbePalette.cyan.withValues(alpha: isDark ? 0.20 : 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34, color: QalbePalette.cyan),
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
