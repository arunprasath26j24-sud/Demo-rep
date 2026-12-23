import 'package:flutter_test/flutter_test.dart';

import 'package:lexivo/models/word.dart';

void main() {
  test('Word fromJson parses fields', () {
    final word = Word.fromJson({
      'id': 'x1',
      'term': 'Lucid',
      'partOfSpeech': 'adjective',
      'definition': 'Clear and easy to understand.',
      'example': 'Her explanation was lucid.',
    });
    expect(word.term, 'Lucid');
    expect(word.isSaved, false);
    expect(word.isPracticed, false);
  });

  test('Word copyWith updates flags', () {
    const word = Word(
      id: 'x1',
      term: 'Lucid',
      partOfSpeech: 'adjective',
      definition: 'Clear.',
      example: 'Example.',
    );
    final saved = word.copyWith(isSaved: true);
    expect(saved.isSaved, true);
    expect(word.isSaved, false);
  });

  test('Word blankedExample replaces term case-insensitively', () {
    const word = Word(
      id: 'x2',
      term: 'Lucid',
      partOfSpeech: 'adjective',
      definition: 'Clear.',
      example: 'Her explanation was lucid and concise.',
    );
    expect(word.blankedExample, 'Her explanation was ________ and concise.');
  });

  test('Word fromJson parses optional guidance fields', () {
    final word = Word.fromJson({
      'id': 'x3',
      'term': 'Candid',
      'partOfSpeech': 'adjective',
      'definition': 'Honest and straightforward.',
      'example': 'His candid feedback helped me.',
      'pronunciation': '/ˈkæn.dɪd/',
      'category': 'Communication',
      'synonyms': ['frank', 'honest'],
      'tip': 'Great for constructive feedback.',
    });
    expect(word.pronunciation, '/ˈkæn.dɪd/');
    expect(word.category, 'Communication');
    expect(word.synonyms, ['frank', 'honest']);
    expect(word.tip, 'Great for constructive feedback.');
  });
}
