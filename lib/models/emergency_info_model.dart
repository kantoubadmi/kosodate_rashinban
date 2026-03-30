class EmergencyInfo {
  final String childId;
  final String? bloodType;
  final List<String> allergies;
  final List<String> medicalConditions;
  final String? regularHospital;
  final String? hospitalPhone;
  final List<EmergencyContact> emergencyContacts;
  final String? notes;

  EmergencyInfo({
    required this.childId,
    this.bloodType,
    this.allergies = const [],
    this.medicalConditions = const [],
    this.regularHospital,
    this.hospitalPhone,
    this.emergencyContacts = const [],
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'bloodType': bloodType,
      'allergies': allergies,
      'medicalConditions': medicalConditions,
      'regularHospital': regularHospital,
      'hospitalPhone': hospitalPhone,
      'emergencyContacts': emergencyContacts.map((c) => c.toMap()).toList(),
      'notes': notes,
    };
  }

  factory EmergencyInfo.fromMap(Map<String, dynamic> map) {
    return EmergencyInfo(
      childId: map['childId'] ?? '',
      bloodType: map['bloodType'],
      allergies: List<String>.from(map['allergies'] ?? []),
      medicalConditions: List<String>.from(map['medicalConditions'] ?? []),
      regularHospital: map['regularHospital'],
      hospitalPhone: map['hospitalPhone'],
      emergencyContacts: (map['emergencyContacts'] as List<dynamic>?)
              ?.map((c) => EmergencyContact.fromMap(c))
              .toList() ??
          [],
      notes: map['notes'],
    );
  }

  EmergencyInfo copyWith({
    String? bloodType,
    List<String>? allergies,
    List<String>? medicalConditions,
    String? regularHospital,
    String? hospitalPhone,
    List<EmergencyContact>? emergencyContacts,
    String? notes,
  }) {
    return EmergencyInfo(
      childId: childId,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      regularHospital: regularHospital ?? this.regularHospital,
      hospitalPhone: hospitalPhone ?? this.hospitalPhone,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      notes: notes ?? this.notes,
    );
  }
}

class EmergencyContact {
  final String name;
  final String relationship;
  final String phone;

  EmergencyContact({
    required this.name,
    required this.relationship,
    required this.phone,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'relationship': relationship,
      'phone': phone,
    };
  }

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    return EmergencyContact(
      name: map['name'] ?? '',
      relationship: map['relationship'] ?? '',
      phone: map['phone'] ?? '',
    );
  }
}

const bloodTypes = ['A型', 'B型', 'O型', 'AB型', '不明'];

const commonAllergies = [
  '卵',
  '牛乳',
  '小麦',
  'そば',
  '落花生',
  'えび',
  'かに',
  '大豆',
  'くるみ',
  'アーモンド',
];
