import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/highlighted_example.dart';
import '../widgets/pill_badge.dart';

class WordDetailScreen extends StatelessWidget {
  final AppState state;
  final String wordId;
  final ValueChanged<String>? onPracticeWord;

  const WordDetailScreen({
    super.key,
    required this.state,
    required this.wordId,
    this.onPracticeWord,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final word = state.byId(wordId);
        if (word == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Word not found')),
          );
        }

        final scheme = Theme.of(context).colorScheme;
        final success = AppTheme.successColor(context);
        final tipColor = AppTheme.tipColor(context);
        final catColor = PillBadge.categoryColor(context, word.category);

        return Scaffold(
          appBar: AppBar(
            title: Text(word.category),
            actions: [
              IconButton(
                icon: Icon(word.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
                tooltip: word.isSaved ? 'Remove from saved' : 'Save word',
                color: word.isSaved ? scheme.primary : null,
                onPressed: () => state.toggleSaved(word.id),
              ),
              const SizedBox(width: 6),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: scheme.outlineVariant),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  // Hero word header
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          catColor.withValues(alpha: 0.14),
                          scheme.primaryContainer.withValues(alpha: 0.6),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: catColor.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            PillBadge(
                              label: word.category,
                              backgroundColor: catColor.withValues(alpha: 0.16),
                              foregroundColor: catColor,
                            ),
                            PillBadge(
                              label: word.partOfSpeech,
                              backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.85),
                              foregroundColor: scheme.onSurfaceVariant,
                            ),
                            if (word.isPracticed)
                              PillBadge(
                                label: 'Practiced',
                                icon: Icons.check_circle_rounded,
                                backgroundColor: success.withValues(alpha: 0.16),
                                foregroundColor: success,
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          word.term,
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                fontSize: 36,
                                color: scheme.onSurface,
                              ),
                        ),
                        if (word.pronunciation.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            word.pronunciation,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Meaning card
                  _DetailSection(
                    icon: Icons.menu_book_rounded,
                    iconColor: scheme.primary,
                    title: 'Meaning',
                    child: Text(
                      word.definition,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Example card
                  _DetailSection(
                    icon: Icons.format_quote_rounded,
                    iconColor: scheme.secondary,
                    title: 'Example in context',
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border(left: BorderSide(color: scheme.secondary, width: 3.5)),
                      ),
                      child: HighlightedExample(
                        example: word.example,
                        term: word.term,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurface,
                            ),
                      ),
                    ),
                  ),

                  // Usage tip card
                  if (word.tip.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _DetailSection(
                      icon: Icons.lightbulb_rounded,
                      iconColor: tipColor,
                      title: 'Usage guidance',
                      child: Text(
                        word.tip,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                      ),
                    ),
                  ],

                  // Synonyms card
                  if (word.synonyms.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _DetailSection(
                      icon: Icons.hub_outlined,
                      iconColor: scheme.primary,
                      title: 'Similar words',
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: word.synonyms
                            .map(
                              (s) => PillBadge(
                                label: s,
                                backgroundColor: scheme.primaryContainer,
                                foregroundColor: scheme.primary,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // Primary & secondary actions
                  if (onPracticeWord != null) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onPracticeWord!(word.id);
                        },
                        icon: const Icon(Icons.psychology_rounded),
                        label: const Text('Practice this word'),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: word.isPracticed
                            ? OutlinedButton.icon(
                                onPressed: null,
                                icon: Icon(Icons.check_circle_rounded, color: success),
                                label: Text('Practiced', style: TextStyle(color: success)),
                              )
                            : FilledButton.tonalIcon(
                                onPressed: () => state.markPracticed(word.id),
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Mark practiced'),
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => state.toggleSaved(word.id),
                          icon: Icon(
                            word.isSaved
                                ? Icons.bookmark_remove_outlined
                                : Icons.bookmark_add_outlined,
                          ),
                          label: Text(word.isSaved ? 'Unsave' : 'Save word'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  const _DetailSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 19, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
