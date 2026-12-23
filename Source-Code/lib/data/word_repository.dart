import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/word.dart';

class WordRepository {
  static const _savedKey = 'saved_word_ids';
  static const _practicedKey = 'practiced_word_ids';

  Future<List<Word>> loadWords() async {
    final raw = await rootBundle.loadString('assets/data/words.json');
    final list = (json.decode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_savedKey)?.toSet() ?? <String>{};
    final practiced = prefs.getStringList(_practicedKey)?.toSet() ?? <String>{};
    return list
        .map((e) => Word.fromJson(e).copyWith(
              isSaved: saved.contains(e['id']),
              isPracticed: practiced.contains(e['id']),
            ))
        .toList();
  }

  Future<void> saveSavedIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedKey, ids.toList());
  }

  Future<void> savePracticedIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_practicedKey, ids.toList());
  }
}
