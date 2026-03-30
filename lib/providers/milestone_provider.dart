import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/milestone_model.dart';

class MilestoneProvider with ChangeNotifier {
  Map<String, List<MilestoneRecord>> _records = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<MilestoneRecord> getRecordsForChild(String childId) {
    return _records[childId] ?? [];
  }

  bool isAchieved(String childId, String milestoneId) {
    final childRecords = _records[childId] ?? [];
    return childRecords.any((r) => r.milestoneId == milestoneId);
  }

  MilestoneRecord? getRecord(String childId, String milestoneId) {
    final childRecords = _records[childId] ?? [];
    try {
      return childRecords.firstWhere((r) => r.milestoneId == milestoneId);
    } catch (_) {
      return null;
    }
  }

  List<MilestoneModel> getUpcomingMilestones(String childId, int ageInMonths) {
    final childRecords = _records[childId] ?? [];
    final achievedIds = childRecords.map((r) => r.milestoneId).toSet();

    return milestones.where((m) {
      if (achievedIds.contains(m.id)) return false;
      // Show milestones within +/- 2 months of typical range
      return ageInMonths >= m.typicalAgeMonthsMin - 2 &&
          ageInMonths <= m.typicalAgeMonthsMax + 2;
    }).toList();
  }

  List<MilestoneModel> getAchievedMilestones(String childId) {
    final childRecords = _records[childId] ?? [];
    final achievedIds = childRecords.map((r) => r.milestoneId).toSet();
    return milestones.where((m) => achievedIds.contains(m.id)).toList();
  }

  List<MilestoneModel> getMilestonesByCategory(String categoryId) {
    return milestones.where((m) => m.categoryId == categoryId).toList();
  }

  int getCompletionPercentage(String childId) {
    final childRecords = _records[childId] ?? [];
    if (milestones.isEmpty) return 0;
    return ((childRecords.length / milestones.length) * 100).round();
  }

  int getCategoryCompletionCount(String childId, String categoryId) {
    final childRecords = _records[childId] ?? [];
    final achievedIds = childRecords.map((r) => r.milestoneId).toSet();
    final categoryMilestones = milestones.where((m) => m.categoryId == categoryId);
    return categoryMilestones.where((m) => achievedIds.contains(m.id)).length;
  }

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final recordsJson = prefs.getString('milestone_records');

      if (recordsJson != null) {
        final Map<String, dynamic> decoded = json.decode(recordsJson);
        _records = decoded.map((childId, recordsList) {
          final List<dynamic> list = recordsList;
          return MapEntry(
            childId,
            list.map((r) => MilestoneRecord.fromMap(r['id'], r)).toList(),
          );
        });
      }
    } catch (e) {
      debugPrint('Error loading milestone records: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveRecords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recordsJson = json.encode(_records.map((childId, records) {
        return MapEntry(
          childId,
          records.map((r) => {
            'id': r.id,
            ...r.toMap(),
          }).toList(),
        );
      }));
      await prefs.setString('milestone_records', recordsJson);
    } catch (e) {
      debugPrint('Error saving milestone records: $e');
    }
  }

  Future<void> addRecord({
    required String childId,
    required String milestoneId,
    required DateTime achievedDate,
    String? memo,
  }) async {
    final record = MilestoneRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      childId: childId,
      milestoneId: milestoneId,
      achievedDate: achievedDate,
      memo: memo,
      createdAt: DateTime.now(),
    );

    if (_records[childId] == null) {
      _records[childId] = [];
    }
    _records[childId]!.add(record);

    await _saveRecords();
    notifyListeners();
  }

  Future<void> removeRecord(String childId, String milestoneId) async {
    if (_records[childId] != null) {
      _records[childId]!.removeWhere((r) => r.milestoneId == milestoneId);
      await _saveRecords();
      notifyListeners();
    }
  }

  List<MilestoneRecord> getRecentAchievements(String childId, {int limit = 5}) {
    final childRecords = _records[childId] ?? [];
    final sorted = List<MilestoneRecord>.from(childRecords)
      ..sort((a, b) => b.achievedDate.compareTo(a.achievedDate));
    return sorted.take(limit).toList();
  }
}
