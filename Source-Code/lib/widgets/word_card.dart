import 'package:flutter/material.dart';

import '../models/word.dart';
import '../theme/app_theme.dart';
import 'highlighted_example.dart';
import 'pill_badge.dart';

class WordCard extends StatelessWidget {
  final Word word;
  final VoidCallback? onTap;
  final VoidCallback? onSave;
  final bool showSave;

  const WordCard({
    super.key,
    required this.word,
    this.onTap,
    this.onSave,
    this.showSave = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final success = AppTheme.successColor(context);
    final catColor = PillBadge.categoryColor(context, word.category);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            PillBadge(
                              label: word.category,
                              backgroundColor: catColor.withValues(alpha: 0.12),
                              foregroundColor: catColor,
                            ),
                            PillBadge(
                              label: word.partOfSpeech,
                              backgroundColor: scheme.surfaceContainer,
                              foregroundColor: scheme.onSurfaceVariant,
                            ),
                            if (word.isPracticed)
                              PillBadge(
                                label: 'Practiced',
                                icon: Icons.check_circle_rounded,
                                backgroundColor: success.withValues(alpha: 0.14),
                                foregroundColor: success,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                word.term,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                              ),
                            ),
                            if (word.pronunciation.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  word.pronunciation,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (showSave)
                    IconButton(
                      onPressed: onSave,
                      tooltip: word.isSaved ? 'Remove from saved' : 'Save word',
                      style: IconButton.styleFrom(
                        backgroundColor: word.isSaved
                            ? scheme.primaryContainer
                            : scheme.surfaceContainer.withValues(alpha: 0.7),
                        foregroundColor: word.isSaved ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                      icon: Icon(
                        word.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        size: 20,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                word.definition,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border(
                    left: BorderSide(color: scheme.primary.withValues(alpha: 0.6), width: 3),
                  ),
                ),
                child: HighlightedExample(
                  example: word.example,
                  term: word.term,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                        height: 1.4,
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
