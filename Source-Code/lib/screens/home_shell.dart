import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'learn_screen.dart';
import 'practice_screen.dart';
import 'saved_screen.dart';
import 'search_screen.dart';

class HomeShell extends StatefulWidget {
  final AppState state;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeShell({
    super.key,
    required this.state,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _goToTab(int tabIndex) {
    setState(() => _index = tabIndex);
  }

  void _practiceWord(String wordId) {
    widget.state.focusWordInPractice(wordId);
    setState(() => _index = 2);
  }

  void _practiceSaved() {
    widget.state.setPracticeSavedOnly(true);
    setState(() => _index = 2);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final titles = ['Lexivo', 'Search', 'Practice', 'Saved'];

    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final savedCount = widget.state.savedWords.length;
        final pages = [
          LearnScreen(
            state: widget.state,
            onOpenPractice: () => _goToTab(2),
            onPracticeWord: _practiceWord,
          ),
          SearchScreen(
            state: widget.state,
            onPracticeWord: _practiceWord,
          ),
          PracticeScreen(state: widget.state),
          SavedScreen(
            state: widget.state,
            onExploreLearn: () => _goToTab(0),
            onPracticeSaved: _practiceSaved,
            onPracticeWord: _practiceWord,
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_index == 0) ...[
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, scheme.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 19),
                  ),
                  const SizedBox(width: 10),
                ],
                Text(titles[_index]),
              ],
            ),
            actions: [
              if (_index == 0 && widget.state.words.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${widget.state.practicedWords.length}/${widget.state.words.length} mastered',
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              IconButton(
                onPressed: widget.onToggleTheme,
                tooltip: widget.isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
                icon: Icon(
                  widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
                ),
              ),
              const SizedBox(width: 6),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(height: 1, color: scheme.outlineVariant),
            ),
          ),
          body: widget.state.loading
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: IndexedStack(index: _index, children: pages),
                  ),
                ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _goToTab,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Learn',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search_rounded),
                  label: 'Search',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.psychology_outlined),
                  selectedIcon: Icon(Icons.psychology_rounded),
                  label: 'Practice',
                ),
                NavigationDestination(
                  icon: savedCount > 0
                      ? Badge.count(count: savedCount, child: const Icon(Icons.bookmark_border_rounded))
                      : const Icon(Icons.bookmark_border_rounded),
                  selectedIcon: savedCount > 0
                      ? Badge.count(count: savedCount, child: const Icon(Icons.bookmark_rounded))
                      : const Icon(Icons.bookmark_rounded),
                  label: 'Saved',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
