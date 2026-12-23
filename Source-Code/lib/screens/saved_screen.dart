import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

enum _SavedFilter { all, needsReview, practiced }

class SavedScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback? onExploreLearn;
  final VoidCallback? onPracticeSaved;
  final ValueChanged<String>? onPracticeWord;

  const SavedScreen({
    super.key,
    required this.state,
    this.onExploreLearn,
    this.onPracticeSaved,
    this.onPracticeWord,
  });

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  _SavedFilter _filter = _SavedFilter.all;

  @override
  Widget build(BuildContext context) {
    final saved = widget.state.savedWords;
    if (saved.isEmpty) {
      return EmptyState(
        icon: Icons.bookmark_border_rounded,
        title: 'No saved words yet',
        message: 'Bookmark tricky or useful words while studying so you can revisit and quiz them here.',
        actionLabel: widget.onExploreLearn != null ? 'Explore words' : null,
        onAction: widget.onExploreLearn,
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final success = AppTheme.successColor(context);
    final practicedSaved = saved.where((w) => w.isPracticed).length;
    final needsReview = saved.length - practicedSaved;
    final filtered = saved.where((w) {
      if (_filter == _SavedFilter.needsReview) return !w.isPracticed;
      if (_filter == _SavedFilter.practiced) return w.isPracticed;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Revisit summary card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.bookmark_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${saved.length} saved ${saved.length == 1 ? 'word' : 'words'}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          needsReview == 0
                              ? 'Great job! All saved words are practiced.'
                              : '$needsReview waiting for review • $practicedSaved practiced',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: saved.isEmpty ? 0 : practicedSaved / saved.length,
                  minHeight: 7,
                  backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.65),
                  valueColor: AlwaysStoppedAnimation<Color>(success),
                ),
              ),
              if (widget.onPracticeSaved != null) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.onPracticeSaved,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Practice saved words'),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Filter pills
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: Text('All (${saved.length})'),
              selected: _filter == _SavedFilter.all,
              showCheckmark: false,
              onSelected: (_) => setState(() => _filter = _SavedFilter.all),
            ),
            FilterChip(
              label: Text('Needs review ($needsReview)'),
              selected: _filter == _SavedFilter.needsReview,
              showCheckmark: false,
              onSelected: (_) => setState(() => _filter = _SavedFilter.needsReview),
            ),
            FilterChip(
              label: Text('Practiced ($practicedSaved)'),
              selected: _filter == _SavedFilter.practiced,
              showCheckmark: false,
              onSelected: (_) => setState(() => _filter = _SavedFilter.practiced),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: _filter == _SavedFilter.needsReview
                  ? 'All caught up!'
                  : 'None practiced yet',
              message: _filter == _SavedFilter.needsReview
                  ? 'Every word in your saved list has been practiced.'
                  : 'Quiz your saved words to build confidence and move them here.',
              actionLabel: 'Show all saved',
              onAction: () => setState(() => _filter = _SavedFilter.all),
            ),
          )
        else
          ...filtered.map(
            (word) => WordCard(
              word: word,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => WordDetailScreen(
                    state: widget.state,
                    wordId: word.id,
                    onPracticeWord: widget.onPracticeWord,
                  ),
                ),
              ),
              onSave: () => widget.state.toggleSaved(word.id),
            ),
          ),
      ],
    );
  }
}
