import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String facilityName;
  final double latitude;
  final double longitude;
  final String address;
  final String? prefecture;
  final String? city;
  final DateTime eventDate;
  final String? imageUrl;
  final List<String> tags;
  final String ageRange;
  final bool isOnline;
  final String? sourceUrl;
  final String? sourceName;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.facilityName,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.prefecture,
    this.city,
    required this.eventDate,
    this.imageUrl,
    required this.tags,
    required this.ageRange,
    this.isOnline = false,
    this.sourceUrl,
    this.sourceName,
    required this.createdAt,
  });

  bool get isUpcoming => eventDate.isAfter(DateTime.now());

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'facilityName': facilityName,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'prefecture': prefecture,
      'city': city,
      'eventDate': Timestamp.fromDate(eventDate),
      'imageUrl': imageUrl,
      'tags': tags,
      'ageRange': ageRange,
      'isOnline': isOnline,
      'sourceUrl': sourceUrl,
      'sourceName': sourceName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      facilityName: map['facilityName'] ?? '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      address: map['address'] ?? '',
      prefecture: map['prefecture'],
      city: map['city'],
      eventDate: DateTime.parse(map['eventDate']),
      imageUrl: map['imageUrl'],
      tags: List<String>.from(map['tags'] ?? []),
      ageRange: map['ageRange'] ?? '',
      isOnline: map['isOnline'] ?? false,
      sourceUrl: map['sourceUrl'],
      sourceName: map['sourceName'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      facilityName: map['facilityName'] ?? '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      address: map['address'] ?? '',
      prefecture: map['prefecture'],
      city: map['city'],
      eventDate: (map['eventDate'] as Timestamp).toDate(),
      imageUrl: map['imageUrl'],
      tags: List<String>.from(map['tags'] ?? []),
      ageRange: map['ageRange'] ?? '',
      isOnline: map['isOnline'] ?? false,
      sourceUrl: map['sourceUrl'],
      sourceName: map['sourceName'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// イベントが指定された地域に該当するかチェック
  bool matchesLocation({String? prefecture, String? city}) {
    // オンラインイベントは全国対象
    if (isOnline) return true;

    // 地域未設定のイベントは全国対象
    if (this.prefecture == null) return true;

    // 都道府県が一致するかチェック
    if (prefecture != null && this.prefecture != prefecture) return false;

    // 市区町村が指定されている場合、一致するかチェック
    if (city != null && this.city != null && this.city != city) return false;

    return true;
  }
}
