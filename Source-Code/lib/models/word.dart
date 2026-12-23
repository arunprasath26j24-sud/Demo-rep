class Word {
  final String id;
  final String term;
  final String partOfSpeech;
  final String definition;
  final String example;
  final String pronunciation;
  final String category;
  final List<String> synonyms;
  final String tip;
  final bool isSaved;
  final bool isPracticed;

  const Word({
    required this.id,
    required this.term,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    this.pronunciation = '',
    this.category = 'General',
    this.synonyms = const [],
    this.tip = '',
    this.isSaved = false,
    this.isPracticed = false,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    final rawSynonyms = json['synonyms'];
    final parsedSynonyms = rawSynonyms is List
        ? rawSynonyms.map((e) => e.toString()).toList()
        : const <String>[];
    return Word(
      id: json['id'] as String,
      term: json['term'] as String,
      partOfSpeech: json['partOfSpeech'] as String,
      definition: json['definition'] as String,
      example: json['example'] as String,
      pronunciation: json['pronunciation'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      synonyms: parsedSynonyms,
      tip: json['tip'] as String? ?? '',
      isSaved: json['isSaved'] as bool? ?? false,
      isPracticed: json['isPracticed'] as bool? ?? false,
    );
  }

  /// Returns the example sentence with the target word replaced by a blank
  /// for fill-in-the-blank practice activities.
  String get blankedExample {
    final pattern = RegExp(RegExp.escape(term), caseSensitive: false);
    if (pattern.hasMatch(example)) {
      return example.replaceFirst(pattern, '________');
    }
    return '________ — $definition';
  }

  Word copyWith({bool? isSaved, bool? isPracticed}) {
    return Word(
      id: id,
      term: term,
      partOfSpeech: partOfSpeech,
      definition: definition,
      example: example,
      pronunciation: pronunciation,
      category: category,
      synonyms: synonyms,
      tip: tip,
      isSaved: isSaved ?? this.isSaved,
      isPracticed: isPracticed ?? this.isPracticed,
    );
  }
}
