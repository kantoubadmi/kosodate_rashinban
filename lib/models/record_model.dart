import 'package:cloud_firestore/cloud_firestore.dart';

enum RecordType {
  milestone,
  health,
  growth,
  memory,
}

class RecordModel {
  final String id;
  final String childId;
  final RecordType type;
  final String title;
  final String? content;
  final DateTime recordDate;
  final List<String> photoUrls;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  RecordModel({
    required this.id,
    required this.childId,
    required this.type,
    required this.title,
    this.content,
    required this.recordDate,
    this.photoUrls = const [],
    this.metadata,
    required this.createdAt,
  });

  String get typeDisplay {
    switch (type) {
      case RecordType.milestone:
        return '成長記録';
      case RecordType.health:
        return '健康記録';
      case RecordType.growth:
        return '身長・体重';
      case RecordType.memory:
        return '思い出';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'childId': childId,
      'type': type.toString(),
      'title': title,
      'content': content,
      'recordDate': Timestamp.fromDate(recordDate),
      'photoUrls': photoUrls,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory RecordModel.fromMap(Map<String, dynamic> map) {
    return RecordModel(
      id: map['id'] ?? '',
      childId: map['childId'] ?? '',
      type: RecordType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => RecordType.memory,
      ),
      title: map['title'] ?? '',
      content: map['content'],
      recordDate: DateTime.parse(map['recordDate']),
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      metadata: map['metadata'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  factory RecordModel.fromFirestore(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return RecordModel(
      id: doc.id,
      childId: map['childId'] ?? '',
      type: RecordType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => RecordType.memory,
      ),
      title: map['title'] ?? '',
      content: map['content'],
      recordDate: map['recordDate'] is Timestamp
          ? (map['recordDate'] as Timestamp).toDate()
          : DateTime.now(),
      photoUrls: List<String>.from(map['photoUrls'] ?? []),
      metadata: map['metadata'] != null
          ? Map<String, dynamic>.from(map['metadata'] as Map)
          : null,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
