import 'package:flutter/foundation.dart';

import '../data/word_repository.dart';
import '../models/word.dart';

enum PracticeMode { meaning, fillInBlank }

enum WordFilter { all, saved, practiced, unpracticed }

class AppState extends ChangeNotifier {
  AppState(this._repository);

  final WordRepository _repository;
  List<Word> _words = [];
  bool _loading = true;
  String _query = '';
  WordFilter _searchFilter = WordFilter.all;
  String? _selectedCategory;

  int _practiceIndex = 0;
  int _score = 0;
  int _answered = 0;
  int _streak = 0;
  int _bestStreak = 0;
  String? _lastAnswerCorrect; // null / 'correct' / 'wrong'
  PracticeMode _practiceMode = PracticeMode.meaning;
  bool _practiceSavedOnly = false;

  List<Word> get words => _words;
  bool get loading => _loading;
  String get query => _query;
  WordFilter get searchFilter => _searchFilter;
  String? get selectedCategory => _selectedCategory;

  int get practiceIndex => _practiceIndex;
  int get score => _score;
  int get answered => _answered;
  int get streak => _streak;
  int get bestStreak => _bestStreak;
  String? get lastAnswerCorrect => _lastAnswerCorrect;
  PracticeMode get practiceMode => _practiceMode;
  bool get practiceSavedOnly => _practiceSavedOnly;

  List<String> get categories {
    final set = _words.map((w) => w.category).toSet().toList()..sort();
    return set;
  }

  List<Word> get filteredWords {
    final q = _query.trim().toLowerCase();
    return _words.where((w) {
      if (_searchFilter == WordFilter.saved && !w.isSaved) return false;
      if (_searchFilter == WordFilter.practiced && !w.isPracticed) return false;
      if (_searchFilter == WordFilter.unpracticed && w.isPracticed) return false;
      if (_selectedCategory != null && w.category != _selectedCategory) return false;
      if (q.isEmpty) return true;
      return w.term.toLowerCase().contains(q) ||
          w.definition.toLowerCase().contains(q) ||
          w.example.toLowerCase().contains(q) ||
          w.category.toLowerCase().contains(q) ||
          w.synonyms.any((s) => s.toLowerCase().contains(q));
    }).toList();
  }

  List<Word> get savedWords => _words.where((w) => w.isSaved).toList();
  List<Word> get practicedWords => _words.where((w) => w.isPracticed).toList();

  double get masteryProgress {
    if (_words.isEmpty) return 0;
    return practicedWords.length / _words.length;
  }

  double get accuracy {
    if (_answered == 0) return 0;
    return _score / _answered;
  }

  List<Word> get practicePool {
    if (_practiceSavedOnly && savedWords.isNotEmpty) {
      return savedWords;
    }
    return _words;
  }

  Word? byId(String id) {
    for (final w in _words) {
      if (w.id == id) return w;
    }
    return null;
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _words = await _repository.loadWords();
    _loading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setSearchFilter(WordFilter filter) {
    _searchFilter = filter;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearSearchFilters() {
    _query = '';
    _searchFilter = WordFilter.all;
    _selectedCategory = null;
    notifyListeners();
  }

  Future<void> toggleSaved(String id) async {
    _words = _words.map((w) => w.id == id ? w.copyWith(isSaved: !w.isSaved) : w).toList();
    if (_practiceSavedOnly && savedWords.isEmpty) {
      _practiceSavedOnly = false;
    }
    notifyListeners();
    await _repository.saveSavedIds(_words.where((w) => w.isSaved).map((w) => w.id).toSet());
  }

  Future<void> markPracticed(String id) async {
    _words = _words.map((w) => w.id == id ? w.copyWith(isPracticed: true) : w).toList();
    notifyListeners();
    await _repository.savePracticedIds(_words.where((w) => w.isPracticed).map((w) => w.id).toSet());
  }

  void setPracticeMode(PracticeMode mode) {
    if (_practiceMode == mode) return;
    _practiceMode = mode;
    _lastAnswerCorrect = null;
    notifyListeners();
  }

  void setPracticeSavedOnly(bool value) {
    if (value && savedWords.isEmpty) return;
    _practiceSavedOnly = value;
    _practiceIndex = 0;
    _lastAnswerCorrect = null;
    notifyListeners();
  }

  void focusWordInPractice(String id) {
    _practiceSavedOnly = false;
    final idx = _words.indexWhere((w) => w.id == id);
    if (idx >= 0) {
      _practiceIndex = idx;
      _lastAnswerCorrect = null;
      notifyListeners();
    }
  }

  Word get currentPracticeWord {
    final pool = practicePool;
    return pool[_practiceIndex % pool.length];
  }

  List<String> optionsFor(Word word) {
    final others = _words.where((w) => w.id != word.id).map((w) => w.definition).toList();
    others.shuffle();
    return ([word.definition] + others.take(3).toList())..shuffle();
  }

  List<String> termOptionsFor(Word word) {
    final others = _words.where((w) => w.id != word.id).map((w) => w.term).toList();
    others.shuffle();
    return ([word.term] + others.take(3).toList())..shuffle();
  }

  Future<void> answerPractice(String selected) async {
    final word = currentPracticeWord;
    final expected = _practiceMode == PracticeMode.meaning ? word.definition : word.term;
    final correct = selected == expected;
    _answered++;
    if (correct) {
      _score++;
      _streak++;
      if (_streak > _bestStreak) _bestStreak = _streak;
      _lastAnswerCorrect = 'correct';
      await markPracticed(word.id);
    } else {
      _streak = 0;
      _lastAnswerCorrect = 'wrong';
    }
    notifyListeners();
  }

  void nextPractice() {
    final pool = practicePool;
    if (pool.isEmpty) return;
    _practiceIndex = (_practiceIndex + 1) % pool.length;
    _lastAnswerCorrect = null;
    notifyListeners();
  }

  void resetPractice() {
    _practiceIndex = 0;
    _score = 0;
    _answered = 0;
    _streak = 0;
    _bestStreak = 0;
    _lastAnswerCorrect = null;
    notifyListeners();
  }
}
