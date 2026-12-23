import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final AppState state;
  final ValueChanged<String>? onPracticeWord;

  const SearchScreen({super.key, required this.state, this.onPracticeWord});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clearAll() {
    _controller.clear();
    widget.state.clearSearchFilters();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final results = state.filteredWords;
    final scheme = Theme.of(context).colorScheme;
    final hasFilters = state.query.isNotEmpty ||
        state.searchFilter != WordFilter.all ||
        state.selectedCategory != null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: TextField(
            controller: _controller,
            onChanged: state.setQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search word, meaning, synonym, or example...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: state.query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _controller.clear();
                        state.setQuery('');
                      },
                    )
                  : null,
            ),
          ),
        ),

        // Status filter chips
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _FilterChipItem(
                label: 'All',
                selected: state.searchFilter == WordFilter.all,
                onSelected: () => state.setSearchFilter(WordFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Unpracticed',
                selected: state.searchFilter == WordFilter.unpracticed,
                onSelected: () => state.setSearchFilter(WordFilter.unpracticed),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Practiced',
                selected: state.searchFilter == WordFilter.practiced,
                onSelected: () => state.setSearchFilter(WordFilter.practiced),
              ),
              const SizedBox(width: 8),
              _FilterChipItem(
                label: 'Saved',
                selected: state.searchFilter == WordFilter.saved,
                onSelected: () => state.setSearchFilter(WordFilter.saved),
              ),
            ],
          ),
        ),

        // Category chips
        if (state.categories.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: state.categories.map((cat) {
                final selected = state.selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    visualDensity: VisualDensity.compact,
                    onSelected: (v) => state.setCategory(v ? cat : null),
                  ),
                );
              }).toList(),
            ),
          ),
        ],

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              Text(
                '${results.length} ${results.length == 1 ? 'word' : 'words'} found',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              if (hasFilters)
                TextButton(
                  onPressed: _clearAll,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('Reset filters'),
                ),
            ],
          ),
        ),

        Expanded(
          child: results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching words',
                  message: 'Try a different keyword, synonym, or reset your active filters.',
                  actionLabel: hasFilters ? 'Clear filters' : null,
                  onAction: hasFilters ? _clearAll : null,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: results.length,
                  itemBuilder: (context, i) {
                    final word = results[i];
                    return WordCard(
                      word: word,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WordDetailScreen(
                            state: state,
                            wordId: word.id,
                            onPracticeWord: widget.onPracticeWord,
                          ),
                        ),
                      ),
                      onSave: () => state.toggleSaved(word.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    );
  }
}
