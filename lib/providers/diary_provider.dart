import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/diary_model.dart';

class DiaryProvider with ChangeNotifier {
  Map<String, List<DiaryEntry>> _entries = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<DiaryEntry> getEntriesForChild(String childId) {
    final entries = _entries[childId] ?? [];
    return List.from(entries)..sort((a, b) => b.date.compareTo(a.date));
  }

  DiaryEntry? getEntryForDate(String childId, DateTime date) {
    final entries = _entries[childId] ?? [];
    final dateOnly = DateTime(date.year, date.month, date.day);
    try {
      return entries.firstWhere((e) {
        final entryDate = DateTime(e.date.year, e.date.month, e.date.day);
        return entryDate == dateOnly;
      });
    } catch (_) {
      return null;
    }
  }

  List<DiaryEntry> getEntriesForMonth(String childId, int year, int month) {
    final entries = _entries[childId] ?? [];
    return entries.where((e) => e.date.year == year && e.date.month == month).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<DiaryEntry> getRecentEntries(String childId, {int limit = 5}) {
    final entries = getEntriesForChild(childId);
    return entries.take(limit).toList();
  }

  int getEntryCountForChild(String childId) {
    return (_entries[childId] ?? []).length;
  }

  Future<void> loadEntries() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = prefs.getString('diary_entries');

      if (entriesJson != null) {
        final Map<String, dynamic> decoded = json.decode(entriesJson);
        _entries = decoded.map((childId, entriesList) {
          final List<dynamic> list = entriesList;
          return MapEntry(
            childId,
            list.map((e) => DiaryEntry.fromMap(e['id'], e)).toList(),
          );
        });
      }
    } catch (e) {
      debugPrint('Error loading diary entries: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final entriesJson = json.encode(_entries.map((childId, entries) {
        return MapEntry(
          childId,
          entries.map((e) => {
            'id': e.id,
            ...e.toMap(),
          }).toList(),
        );
      }));
      await prefs.setString('diary_entries', entriesJson);
    } catch (e) {
      debugPrint('Error saving diary entries: $e');
    }
  }

  Future<void> addEntry({
    required String childId,
    required DateTime date,
    required String content,
    String? mood,
    List<String> tags = const [],
  }) async {
    // Check if entry already exists for this date
    final existing = getEntryForDate(childId, date);
    if (existing != null) {
      // Update existing entry
      await updateEntry(
        entryId: existing.id,
        childId: childId,
        content: content,
        mood: mood,
        tags: tags,
      );
      return;
    }

    final entry = DiaryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      childId: childId,
      date: date,
      content: content,
      mood: mood,
      tags: tags,
      createdAt: DateTime.now(),
    );

    if (_entries[childId] == null) {
      _entries[childId] = [];
    }
    _entries[childId]!.add(entry);

    await _saveEntries();
    notifyListeners();
  }

  Future<void> updateEntry({
    required String entryId,
    required String childId,
    required String content,
    String? mood,
    List<String> tags = const [],
  }) async {
    if (_entries[childId] != null) {
      final index = _entries[childId]!.indexWhere((e) => e.id == entryId);
      if (index != -1) {
        _entries[childId]![index] = _entries[childId]![index].copyWith(
          content: content,
          mood: mood,
          tags: tags,
        );
        await _saveEntries();
        notifyListeners();
      }
    }
  }

  Future<void> deleteEntry(String childId, String entryId) async {
    if (_entries[childId] != null) {
      _entries[childId]!.removeWhere((e) => e.id == entryId);
      await _saveEntries();
      notifyListeners();
    }
  }

  Set<DateTime> getDatesWithEntries(String childId, int year, int month) {
    final entries = _entries[childId] ?? [];
    return entries
        .where((e) => e.date.year == year && e.date.month == month)
        .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
        .toSet();
  }
}
