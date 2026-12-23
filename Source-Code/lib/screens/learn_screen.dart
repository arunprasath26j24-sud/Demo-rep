import 'package:flutter/material.dart';

import '../models/word.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/highlighted_example.dart';
import '../widgets/pill_badge.dart';
import 'word_detail_screen.dart';

class LearnScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback? onOpenPractice;
  final ValueChanged<String>? onPracticeWord;

  const LearnScreen({
    super.key,
    required this.state,
    this.onOpenPractice,
    this.onPracticeWord,
  });

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  int _index = 0;
  bool _hideMeaning = false;

  void _openDetail(Word word) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WordDetailScreen(
          state: widget.state,
          wordId: word.id,
          onPracticeWord: widget.onPracticeWord,
        ),
      ),
    );
  }

  void _jumpTo(int newIndex) {
    setState(() {
      _index = newIndex;
      _hideMeaning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.state.words;
    if (words.isEmpty) {
      return const EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'No words yet',
        message: 'Words will appear here once loaded.',
      );
    }
    if (_index >= words.length) _index = 0;
    final word = words[_index];
    final scheme = Theme.of(context).colorScheme;
    final success = AppTheme.successColor(context);
    final tipColor = AppTheme.tipColor(context);
    final practicedCount = widget.state.practicedWords.length;
    final savedCount = widget.state.savedWords.length;
    final progress = widget.state.masteryProgress;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Guided progress banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                scheme.primary,
                Color.lerp(scheme.primary, scheme.secondary, 0.55) ?? scheme.secondary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Build your vocabulary',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Study examples, read usage tips, and test yourself.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'ready',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.24),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _BannerStat(icon: Icons.check_circle_outline, label: '$practicedCount practiced'),
                  const SizedBox(width: 10),
                  _BannerStat(icon: Icons.bookmark_outline, label: '$savedCount saved'),
                  const Spacer(),
                  if (widget.onOpenPractice != null)
                    TextButton.icon(
                      onPressed: widget.onOpenPractice,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: scheme.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: const Text('Quiz', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Spotlight section header
        Row(
          children: [
            Text(
              'Guided study card',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              'Word ${_index + 1} of ${words.length}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Spotlight card
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Card(
            key: ValueKey('${word.id}_$_hideMeaning'),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _openDetail(word),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              PillBadge(
                                label: word.category,
                                backgroundColor: PillBadge.categoryColor(context, word.category)
                                    .withValues(alpha: 0.13),
                                foregroundColor: PillBadge.categoryColor(context, word.category),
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
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => widget.state.toggleSaved(word.id),
                          tooltip: word.isSaved ? 'Remove from saved' : 'Save word',
                          style: IconButton.styleFrom(
                            backgroundColor: word.isSaved
                                ? scheme.primaryContainer
                                : scheme.surfaceContainer,
                            foregroundColor:
                                word.isSaved ? scheme.primary : scheme.onSurfaceVariant,
                          ),
                          icon: Icon(
                            word.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      word.term,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontSize: 32,
                            color: scheme.onSurface,
                          ),
                    ),
                    if (word.pronunciation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        word.pronunciation,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Self-check recall toggle
                    Row(
                      children: [
                        Text(
                          'MEANING',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                        ),
                        const Spacer(),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => setState(() => _hideMeaning = !_hideMeaning),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _hideMeaning
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_outlined,
                                  size: 15,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _hideMeaning ? 'Reveal to check' : 'Hide to recall',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (_hideMeaning)
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _hideMeaning = false),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: scheme.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.touch_app_rounded, size: 18, color: scheme.primary),
                              const SizedBox(width: 8),
                              Text(
                                'Tap to reveal the meaning & example',
                                style: TextStyle(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      Text(
                        word.definition,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurface,
                            ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(14),
                          border: Border(
                            left: BorderSide(color: scheme.primary, width: 3.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EXAMPLE IN CONTEXT',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            HighlightedExample(
                              example: word.example,
                              term: word.term,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurface,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      if (word.tip.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: tipColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.lightbulb_rounded, size: 17, color: tipColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  word.tip,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurface,
                                        fontWeight: FontWeight.w500,
                                        height: 1.35,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Navigation controls for spotlight card
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _index == 0 ? null : () => _jumpTo(_index - 1),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Prev'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: widget.onPracticeWord == null
                    ? () => _openDetail(word)
                    : () => widget.onPracticeWord!(word.id),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                ),
                icon: const Icon(Icons.quiz_outlined, size: 18),
                label: const Text('Quiz', overflow: TextOverflow.ellipsis),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _jumpTo((_index + 1) % words.length),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Next'),
            ),
          ],
        ),
        const SizedBox(height: 26),

        // Compact word bank header
        Row(
          children: [
            Text(
              'Word bank',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 8),
            PillBadge(
              label: '${words.length}',
              backgroundColor: scheme.surfaceContainerHigh,
              foregroundColor: scheme.onSurfaceVariant,
            ),
            const Spacer(),
            Text(
              'Tap any word to study',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Compact scannable word list (distinct from the spotlight card)
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: List.generate(words.length, (i) {
              final w = words[i];
              final isCurrent = i == _index;
              final catColor = PillBadge.categoryColor(context, w.category);
              return Column(
                children: [
                  if (i > 0) Divider(height: 1, indent: 68, color: scheme.outlineVariant),
                  InkWell(
                    onTap: () => _jumpTo(i),
                    child: Container(
                      color: isCurrent ? scheme.primaryContainer.withValues(alpha: 0.45) : null,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: w.isPracticed
                                  ? success.withValues(alpha: 0.14)
                                  : catColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: w.isPracticed
                                ? Icon(Icons.check_rounded, size: 20, color: success)
                                : Text(
                                    w.term[0].toUpperCase(),
                                    style: TextStyle(
                                      color: catColor,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        w.term,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: isCurrent ? scheme.primary : scheme.onSurface,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      w.partOfSpeech,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  w.definition,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _openDetail(w),
                            tooltip: 'Open details',
                            icon: Icon(
                              Icons.chevron_right_rounded,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _BannerStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BannerStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.white.withValues(alpha: 0.9)),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
