class DiaryEntry {
  final String id;
  final String childId;
  final DateTime date;
  final String content;
  final String? mood; // happy, normal, tired, sick
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DiaryEntry({
    required this.id,
    required this.childId,
    required this.date,
    required this.content,
    this.mood,
    this.tags = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'date': date.toIso8601String(),
      'content': content,
      'mood': mood,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory DiaryEntry.fromMap(String id, Map<String, dynamic> map) {
    return DiaryEntry(
      id: id,
      childId: map['childId'] ?? '',
      date: DateTime.parse(map['date']),
      content: map['content'] ?? '',
      mood: map['mood'],
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  DiaryEntry copyWith({
    String? content,
    String? mood,
    List<String>? tags,
  }) {
    return DiaryEntry(
      id: id,
      childId: childId,
      date: date,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  static String getMoodEmoji(String? mood) {
    switch (mood) {
      case 'happy':
        return '😊';
      case 'normal':
        return '😐';
      case 'tired':
        return '😴';
      case 'sick':
        return '🤒';
      default:
        return '📝';
    }
  }

  static String getMoodLabel(String? mood) {
    switch (mood) {
      case 'happy':
        return 'ごきげん';
      case 'normal':
        return 'ふつう';
      case 'tired':
        return '眠い';
      case 'sick':
        return '体調不良';
      default:
        return '';
    }
  }
}

const diaryMoods = ['happy', 'normal', 'tired', 'sick'];

const diaryTags = [
  'おでかけ',
  '記念日',
  '初めて',
  '病院',
  'イベント',
  '成長',
  '食事',
  '遊び',
];
