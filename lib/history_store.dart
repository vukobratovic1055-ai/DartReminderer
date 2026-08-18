import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryEntry {
  final String id;
  final String title;
  final String description;
  final DateTime dateAdded;   // dan kojem je task pripadao (task.date)
  final DateTime createdAt;   // tačan trenutak kreiranja
  final DateTime finishedAt;  // trenutak kompletiranja

  HistoryEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.dateAdded,
    required this.createdAt,
    required this.finishedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dateAdded': dateAdded.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'finishedAt': finishedAt.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
    id: json['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(), // fallback za stare zapise bez id-a
    title: json['title'],
    description: json['description'],
    dateAdded: DateTime.parse(json['dateAdded']),
    createdAt: DateTime.parse(json['createdAt']),
    finishedAt: DateTime.parse(json['finishedAt']),
  );
}

class HistoryStore {
  static const _key = 'task_history';

  static Future<List<HistoryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw.map((e) => HistoryEntry.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> add(HistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.add(jsonEncode(entry.toJson()));
    await prefs.setStringList(_key, raw);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<void> deleteById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final filtered = raw.where((e) {
      final decoded = jsonDecode(e) as Map<String, dynamic>;
      return decoded['id'] != id;
    }).toList();
    await prefs.setStringList(_key, filtered);
  }
}