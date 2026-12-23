import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/highlighted_example.dart';
import '../widgets/pill_badge.dart';

class PracticeScreen extends StatefulWidget {
  final AppState state;
  const PracticeScreen({super.key, required this.state});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  List<String> _options = [];
  String? _selected;
  String? _wordId;
  PracticeMode? _lastMode;
  bool _showHint = false;

  void _syncOptions() {
    final pool = widget.state.practicePool;
    if (pool.isEmpty) return;
    final word = widget.state.currentPracticeWord;
    final mode = widget.state.practiceMode;
    if (_wordId != word.id || _lastMode != mode || _options.isEmpty) {
      _wordId = word.id;
      _lastMode = mode;
      _options = mode == PracticeMode.meaning
          ? widget.state.optionsFor(word)
          : widget.state.termOptionsFor(word);
      _selected = null;
      _showHint = false;
    }
  }

  void _resetSession() {
    widget.state.resetPractice();
    setState(() {
      _options = [];
      _wordId = null;
      _selected = null;
      _showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    if (state.words.isEmpty) {
      return const EmptyState(
        icon: Icons.psychology_outlined,
        title: 'No words to practice',
        message: 'Load words first to start a practice session.',
      );
    }

    _syncOptions();
    final word = state.currentPracticeWord;
    final scheme = Theme.of(context).colorScheme;
    final success = AppTheme.successColor(context);
    final danger = AppTheme.dangerColor(context);
    final tipColor = AppTheme.tipColor(context);
    final isMeaningMode = state.practiceMode == PracticeMode.meaning;
    final expected = isMeaningMode ? word.definition : word.term;
    final answered = state.lastAnswerCorrect != null;
    final accuracyPct = (state.accuracy * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Score & streak summary card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    _MiniMetric(
                      icon: Icons.track_changes_rounded,
                      color: scheme.primary,
                      label: 'Score',
                      value: '${state.score}/${state.answered}',
                    ),
                    _VerticalDivider(color: scheme.outlineVariant),
                    _MiniMetric(
                      icon: Icons.percent_rounded,
                      color: success,
                      label: 'Accuracy',
                      value: state.answered == 0 ? '—' : '$accuracyPct%',
                    ),
                    _VerticalDivider(color: scheme.outlineVariant),
                    _MiniMetric(
                      icon: Icons.local_fire_department_rounded,
                      color: tipColor,
                      label: 'Streak',
                      value: '${state.streak}',
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: _resetSession,
                      tooltip: 'Reset session',
                      icon: Icon(Icons.refresh_rounded, color: scheme.onSurfaceVariant, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Mastered ${state.practicedWords.length} of ${state.words.length} words',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      '${(state.masteryProgress * 100).round()}%',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: state.masteryProgress,
                    minHeight: 6,
                    backgroundColor: scheme.surfaceContainerHigh,
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Mode switcher & optional saved-only toggle
        SegmentedButton<PracticeMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment<PracticeMode>(
              value: PracticeMode.meaning,
              icon: Icon(Icons.menu_book_rounded, size: 18),
              label: Text('Meaning'),
            ),
            ButtonSegment<PracticeMode>(
              value: PracticeMode.fillInBlank,
              icon: Icon(Icons.edit_note_rounded, size: 20),
              label: Text('Fill blank'),
            ),
          ],
          selected: {state.practiceMode},
          onSelectionChanged: (selection) {
            state.setPracticeMode(selection.first);
            setState(() {
              _options = [];
              _wordId = null;
              _selected = null;
              _showHint = false;
            });
          },
        ),
        if (state.savedWords.isNotEmpty) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              avatar: Icon(
                Icons.bookmark_rounded,
                size: 16,
                color: state.practiceSavedOnly ? scheme.primary : scheme.onSurfaceVariant,
              ),
              label: Text('Saved words only (${state.savedWords.length})'),
              selected: state.practiceSavedOnly,
              showCheckmark: false,
              onSelected: (v) {
                state.setPracticeSavedOnly(v);
                setState(() {
                  _options = [];
                  _wordId = null;
                  _selected = null;
                  _showHint = false;
                });
              },
            ),
          ),
        ],
        const SizedBox(height: 14),

        // Question prompt card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                scheme.primaryContainer,
                scheme.primaryContainer.withValues(alpha: 0.65),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        PillBadge(
                          label: isMeaningMode ? 'CHOOSE MEANING' : 'COMPLETE SENTENCE',
                          backgroundColor: scheme.primary.withValues(alpha: 0.14),
                          foregroundColor: scheme.primary,
                        ),
                        PillBadge(
                          label: word.partOfSpeech,
                          backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.7),
                          foregroundColor: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  if (!answered) ...[
                    const SizedBox(width: 6),
                    TextButton.icon(
                      onPressed: () => setState(() => _showHint = !_showHint),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      icon: Icon(
                        _showHint ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded,
                        size: 16,
                        color: tipColor,
                      ),
                      label: Text(
                        _showHint ? 'Hide' : 'Hint',
                        style: TextStyle(color: tipColor, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (isMeaningMode) ...[
                Text(
                  word.term,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: 30,
                        color: scheme.onPrimaryContainer,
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
              ] else ...[
                Text(
                  word.blankedExample,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
              if (_showHint && !answered) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.tips_and_updates_rounded, size: 16, color: tipColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isMeaningMode
                              ? 'In context: ${word.blankedExample}'
                              : 'Meaning hint: ${word.definition}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Answer options
        ...List.generate(_options.length, (i) {
          final option = _options[i];
          final letter = String.fromCharCode(65 + i); // A, B, C, D
          final isSelected = _selected == option;
          final isCorrectOption = option == expected;

          Color cardBg = scheme.surfaceContainerLow;
          Color borderColor = scheme.outlineVariant;
          Color badgeBg = scheme.surfaceContainer;
          Color badgeFg = scheme.onSurfaceVariant;
          Widget? trailingIcon;

          if (answered) {
            if (isCorrectOption) {
              cardBg = success.withValues(alpha: 0.12);
              borderColor = success;
              badgeBg = success;
              badgeFg = Colors.white;
              trailingIcon = Icon(Icons.check_circle_rounded, color: success, size: 22);
            } else if (isSelected) {
              cardBg = danger.withValues(alpha: 0.1);
              borderColor = danger;
              badgeBg = danger;
              badgeFg = Colors.white;
              trailingIcon = Icon(Icons.cancel_rounded, color: danger, size: 22);
            }
          } else if (isSelected) {
            borderColor = scheme.primary;
            badgeBg = scheme.primary;
            badgeFg = Colors.white;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: answered
                    ? null
                    : () async {
                        setState(() => _selected = option);
                        await state.answerPractice(option);
                        setState(() {});
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: borderColor,
                      width: (answered && (isCorrectOption || isSelected)) ? 1.8 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          letter,
                          style: TextStyle(
                            color: badgeFg,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          option,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: isMeaningMode ? FontWeight.w500 : FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                        ),
                      ),
                      if (trailingIcon != null) ...[
                        const SizedBox(width: 8),
                        trailingIcon,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        // Guidance feedback card
        if (answered) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: state.lastAnswerCorrect == 'correct'
                  ? success.withValues(alpha: 0.1)
                  : tipColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: (state.lastAnswerCorrect == 'correct' ? success : tipColor)
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      state.lastAnswerCorrect == 'correct'
                          ? Icons.celebration_rounded
                          : Icons.info_outline_rounded,
                      color: state.lastAnswerCorrect == 'correct' ? success : tipColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.lastAnswerCorrect == 'correct'
                            ? (state.streak >= 3
                                ? 'Correct! ${state.streak} in a row!'
                                : 'Correct! Marked as practiced.')
                            : 'Almost! Review "${word.term}" below.',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => state.toggleSaved(word.id),
                      tooltip: word.isSaved ? 'Remove bookmark' : 'Save for review',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        word.isSaved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                        color: word.isSaved ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                HighlightedExample(
                  example: word.example,
                  term: word.term,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                ),
                if (word.tip.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Tip: ${word.tip}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),

        FilledButton.icon(
          onPressed: () {
            state.nextPractice();
            setState(() {
              _options = [];
              _wordId = null;
              _selected = null;
              _showHint = false;
            });
          },
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(answered ? 'Next question' : 'Skip word'),
        ),
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MiniMetric({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final Color color;
  const _VerticalDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: color, margin: const EdgeInsets.symmetric(horizontal: 4));
  }
}
