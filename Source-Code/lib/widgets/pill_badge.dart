import 'package:flutter/material.dart';

/// Soft rounded pill badge for category, part of speech, or status labels.
class PillBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;

  const PillBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
  });

  static Color categoryColor(BuildContext context, String category) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (category.toLowerCase()) {
      case 'communication':
        return isDark ? const Color(0xFF818CF8) : const Color(0xFF4338CA);
      case 'character':
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
      case 'growth':
        return isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
      case 'thinking':
        return isDark ? const Color(0xFF38BDF8) : const Color(0xFF0369A1);
      default:
        return Theme.of(context).colorScheme.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = foregroundColor ?? scheme.onPrimaryContainer;
    final bg = backgroundColor ?? scheme.primaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
