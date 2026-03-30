import 'package:cloud_firestore/cloud_firestore.dart';

class ChildModel {
  final String id;
  final String name;
  final DateTime birthDate;
  final String? photoUrl;
  final String userId;
  final DateTime createdAt;

  ChildModel({
    required this.id,
    required this.name,
    required this.birthDate,
    this.photoUrl,
    required this.userId,
    required this.createdAt,
  });

  int get ageInMonths {
    final now = DateTime.now();
    return (now.year - birthDate.year) * 12 + (now.month - birthDate.month);
  }

  String get ageDisplay {
    final months = ageInMonths;
    if (months < 12) {
      return '$months ヶ月';
    } else {
      final years = months ~/ 12;
      final remainingMonths = months % 12;
      if (remainingMonths == 0) {
        return '$years 歳';
      }
      return '$years 歳 $remainingMonths ヶ月';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'birthDate': Timestamp.fromDate(birthDate),
      'photoUrl': photoUrl,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ChildModel.fromMap(String id, Map<String, dynamic> map) {
    return ChildModel(
      id: id,
      name: map['name'] ?? '',
      birthDate: (map['birthDate'] as Timestamp).toDate(),
      photoUrl: map['photoUrl'],
      userId: map['userId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  factory ChildModel.fromFirestore(String id, Map<String, dynamic> map) {
    return ChildModel(
      id: id,
      name: map['name'] ?? '',
      birthDate: map['birthDate'] is Timestamp
          ? (map['birthDate'] as Timestamp).toDate()
          : DateTime.now(),
      photoUrl: map['photoUrl'],
      userId: map['userId'] ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}