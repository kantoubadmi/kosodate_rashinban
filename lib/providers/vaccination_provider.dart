import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/vaccination_model.dart';

class VaccinationProvider with ChangeNotifier {
  Map<String, List<VaccinationRecord>> _records = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<VaccinationRecord> getRecordsForChild(String childId) {
    return _records[childId] ?? [];
  }

  bool isVaccinated(String childId, String vaccinationId) {
    final childRecords = _records[childId] ?? [];
    return childRecords.any((r) => r.vaccinationId == vaccinationId);
  }

  VaccinationRecord? getVaccinationRecord(String childId, String vaccinationId) {
    final childRecords = _records[childId] ?? [];
    try {
      return childRecords.firstWhere((r) => r.vaccinationId == vaccinationId);
    } catch (_) {
      return null;
    }
  }

  List<VaccinationModel> getUpcomingVaccinations(String childId, int ageInMonths) {
    final childRecords = _records[childId] ?? [];
    final vaccinatedIds = childRecords.map((r) => r.vaccinationId).toSet();

    return japanVaccinationSchedule.where((v) {
      // Skip if already vaccinated
      if (vaccinatedIds.contains(v.id)) return false;

      // Include if within recommended age range
      final withinRange = ageInMonths >= v.recommendedAgeMonths - 1 &&
          (v.maxAgeMonths == null || ageInMonths <= v.maxAgeMonths!);

      return withinRange;
    }).toList();
  }

  List<VaccinationModel> getPendingVaccinations(String childId, int ageInMonths) {
    final childRecords = _records[childId] ?? [];
    final vaccinatedIds = childRecords.map((r) => r.vaccinationId).toSet();

    return japanVaccinationSchedule.where((v) {
      // Skip if already vaccinated
      if (vaccinatedIds.contains(v.id)) return false;

      // Include if past recommended age but still within max age
      final isPending = ageInMonths > v.recommendedAgeMonths &&
          (v.maxAgeMonths == null || ageInMonths <= v.maxAgeMonths!);

      return isPending;
    }).toList();
  }

  List<VaccinationModel> getCompletedVaccinations(String childId) {
    final childRecords = _records[childId] ?? [];
    final vaccinatedIds = childRecords.map((r) => r.vaccinationId).toSet();

    return japanVaccinationSchedule.where((v) => vaccinatedIds.contains(v.id)).toList();
  }

  int getCompletionPercentage(String childId) {
    final childRecords = _records[childId] ?? [];
    if (japanVaccinationSchedule.isEmpty) return 0;
    return ((childRecords.length / japanVaccinationSchedule.length) * 100).round();
  }

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final recordsJson = prefs.getString('vaccination_records');

      if (recordsJson != null) {
        final Map<String, dynamic> decoded = json.decode(recordsJson);
        _records = decoded.map((childId, recordsList) {
          final List<dynamic> list = recordsList;
          return MapEntry(
            childId,
            list.map((r) => VaccinationRecord.fromMap(r['id'], r)).toList(),
          );
        });
      }
    } catch (e) {
      debugPrint('Error loading vaccination records: $e');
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
      await prefs.setString('vaccination_records', recordsJson);
    } catch (e) {
      debugPrint('Error saving vaccination records: $e');
    }
  }

  Future<void> addRecord({
    required String childId,
    required String vaccinationId,
    required DateTime vaccinatedDate,
    String? memo,
  }) async {
    final record = VaccinationRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      childId: childId,
      vaccinationId: vaccinationId,
      vaccinatedDate: vaccinatedDate,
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

  Future<void> removeRecord(String childId, String vaccinationId) async {
    if (_records[childId] != null) {
      _records[childId]!.removeWhere((r) => r.vaccinationId == vaccinationId);
      await _saveRecords();
      notifyListeners();
    }
  }
}
