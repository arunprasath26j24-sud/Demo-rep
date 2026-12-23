import 'package:flutter/material.dart';

/// Displays an example sentence with the target vocabulary term highlighted.
class HighlightedExample extends StatelessWidget {
  final String example;
  final String term;
  final TextStyle? style;
  final Color? highlightColor;
  final Color? highlightBackground;

  const HighlightedExample({
    super.key,
    required this.example,
    required this.term,
    this.style,
    this.highlightColor,
    this.highlightBackground,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseStyle = style ?? Theme.of(context).textTheme.bodyMedium!;
    final accent = highlightColor ?? scheme.primary;
    final bg = highlightBackground ?? scheme.primaryContainer.withValues(alpha: 0.75);

    if (term.trim().isEmpty) {
      return Text(example, style: baseStyle);
    }

    final pattern = RegExp(RegExp.escape(term), caseSensitive: false);
    final match = pattern.firstMatch(example);
    if (match == null) {
      return Text(example, style: baseStyle);
    }

    final before = example.substring(0, match.start);
    final matched = example.substring(match.start, match.end);
    final after = example.substring(match.end);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: before),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                matched,
                style: baseStyle.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.normal,
                ),
              ),
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}
