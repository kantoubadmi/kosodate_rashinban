import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/emergency_info_model.dart';

class EmergencyInfoProvider with ChangeNotifier {
  Map<String, EmergencyInfo> _infoMap = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  EmergencyInfo? getInfoForChild(String childId) {
    return _infoMap[childId];
  }

  Future<void> loadInfo() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final infoJson = prefs.getString('emergency_info');

      if (infoJson != null) {
        final Map<String, dynamic> decoded = json.decode(infoJson);
        _infoMap = decoded.map((childId, info) {
          return MapEntry(childId, EmergencyInfo.fromMap(info));
        });
      }
    } catch (e) {
      debugPrint('Error loading emergency info: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final infoJson = json.encode(
        _infoMap.map((childId, info) => MapEntry(childId, info.toMap())),
      );
      await prefs.setString('emergency_info', infoJson);
    } catch (e) {
      debugPrint('Error saving emergency info: $e');
    }
  }

  Future<void> saveInfo(EmergencyInfo info) async {
    _infoMap[info.childId] = info;
    await _saveInfo();
    notifyListeners();
  }

  Future<void> updateBloodType(String childId, String? bloodType) async {
    final current = _infoMap[childId] ?? EmergencyInfo(childId: childId);
    _infoMap[childId] = current.copyWith(bloodType: bloodType);
    await _saveInfo();
    notifyListeners();
  }

  Future<void> updateAllergies(String childId, List<String> allergies) async {
    final current = _infoMap[childId] ?? EmergencyInfo(childId: childId);
    _infoMap[childId] = current.copyWith(allergies: allergies);
    await _saveInfo();
    notifyListeners();
  }

  Future<void> addEmergencyContact(
    String childId,
    EmergencyContact contact,
  ) async {
    final current = _infoMap[childId] ?? EmergencyInfo(childId: childId);
    final contacts = List<EmergencyContact>.from(current.emergencyContacts)
      ..add(contact);
    _infoMap[childId] = current.copyWith(emergencyContacts: contacts);
    await _saveInfo();
    notifyListeners();
  }

  Future<void> removeEmergencyContact(String childId, int index) async {
    final current = _infoMap[childId];
    if (current != null && index < current.emergencyContacts.length) {
      final contacts = List<EmergencyContact>.from(current.emergencyContacts)
        ..removeAt(index);
      _infoMap[childId] = current.copyWith(emergencyContacts: contacts);
      await _saveInfo();
      notifyListeners();
    }
  }
}
