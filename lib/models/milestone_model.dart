class MilestoneCategory {
  final String id;
  final String name;
  final String icon;

  const MilestoneCategory({
    required this.id,
    required this.name,
    required this.icon,
  });
}

class MilestoneModel {
  final String id;
  final String categoryId;
  final String title;
  final String description;
  final int typicalAgeMonthsMin;
  final int typicalAgeMonthsMax;

  const MilestoneModel({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.typicalAgeMonthsMin,
    required this.typicalAgeMonthsMax,
  });

  String get typicalAgeDisplay {
    if (typicalAgeMonthsMin == typicalAgeMonthsMax) {
      return _formatAge(typicalAgeMonthsMin);
    }
    return '${_formatAge(typicalAgeMonthsMin)}〜${_formatAge(typicalAgeMonthsMax)}';
  }

  String _formatAge(int months) {
    if (months < 12) {
      return '$monthsヶ月';
    } else {
      final years = months ~/ 12;
      final remainingMonths = months % 12;
      if (remainingMonths == 0) {
        return '$years歳';
      }
      return '$years歳$remainingMonthsヶ月';
    }
  }
}

class MilestoneRecord {
  final String id;
  final String childId;
  final String milestoneId;
  final DateTime achievedDate;
  final String? memo;
  final String? photoUrl;
  final DateTime createdAt;

  MilestoneRecord({
    required this.id,
    required this.childId,
    required this.milestoneId,
    required this.achievedDate,
    this.memo,
    this.photoUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'milestoneId': milestoneId,
      'achievedDate': achievedDate.toIso8601String(),
      'memo': memo,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MilestoneRecord.fromMap(String id, Map<String, dynamic> map) {
    return MilestoneRecord(
      id: id,
      childId: map['childId'] ?? '',
      milestoneId: map['milestoneId'] ?? '',
      achievedDate: DateTime.parse(map['achievedDate']),
      memo: map['memo'],
      photoUrl: map['photoUrl'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

// カテゴリー定義
const milestoneCategories = [
  MilestoneCategory(id: 'motor', name: '運動', icon: 'directions_run'),
  MilestoneCategory(id: 'language', name: 'ことば', icon: 'chat'),
  MilestoneCategory(id: 'social', name: '社会性', icon: 'people'),
  MilestoneCategory(id: 'cognitive', name: '認知', icon: 'psychology'),
  MilestoneCategory(id: 'self_care', name: '生活', icon: 'restaurant'),
];

// マイルストーン定義
const milestones = [
  // 運動発達
  MilestoneModel(
    id: 'motor_head_control',
    categoryId: 'motor',
    title: '首すわり',
    description: '頭を自分で支えられるようになる',
    typicalAgeMonthsMin: 3,
    typicalAgeMonthsMax: 4,
  ),
  MilestoneModel(
    id: 'motor_roll_over',
    categoryId: 'motor',
    title: '寝返り',
    description: '仰向けからうつ伏せに自分で転がれる',
    typicalAgeMonthsMin: 4,
    typicalAgeMonthsMax: 6,
  ),
  MilestoneModel(
    id: 'motor_sit',
    categoryId: 'motor',
    title: 'おすわり',
    description: '支えなしで座れるようになる',
    typicalAgeMonthsMin: 6,
    typicalAgeMonthsMax: 8,
  ),
  MilestoneModel(
    id: 'motor_crawl',
    categoryId: 'motor',
    title: 'ハイハイ',
    description: '手と膝を使って移動できる',
    typicalAgeMonthsMin: 7,
    typicalAgeMonthsMax: 10,
  ),
  MilestoneModel(
    id: 'motor_pull_up',
    categoryId: 'motor',
    title: 'つかまり立ち',
    description: '家具などにつかまって立てる',
    typicalAgeMonthsMin: 8,
    typicalAgeMonthsMax: 10,
  ),
  MilestoneModel(
    id: 'motor_walk',
    categoryId: 'motor',
    title: '一人歩き',
    description: '支えなしで歩けるようになる',
    typicalAgeMonthsMin: 12,
    typicalAgeMonthsMax: 15,
  ),
  MilestoneModel(
    id: 'motor_run',
    categoryId: 'motor',
    title: '走る',
    description: '走れるようになる',
    typicalAgeMonthsMin: 18,
    typicalAgeMonthsMax: 24,
  ),
  MilestoneModel(
    id: 'motor_jump',
    categoryId: 'motor',
    title: 'ジャンプ',
    description: '両足でジャンプできる',
    typicalAgeMonthsMin: 24,
    typicalAgeMonthsMax: 30,
  ),

  // ことば
  MilestoneModel(
    id: 'language_coo',
    categoryId: 'language',
    title: 'クーイング',
    description: '「あー」「うー」などの声を出す',
    typicalAgeMonthsMin: 2,
    typicalAgeMonthsMax: 3,
  ),
  MilestoneModel(
    id: 'language_babble',
    categoryId: 'language',
    title: '喃語',
    description: '「ばぶばぶ」などの音を出す',
    typicalAgeMonthsMin: 4,
    typicalAgeMonthsMax: 6,
  ),
  MilestoneModel(
    id: 'language_first_word',
    categoryId: 'language',
    title: '初めての言葉',
    description: '意味のある言葉を話す（ママ、パパなど）',
    typicalAgeMonthsMin: 10,
    typicalAgeMonthsMax: 14,
  ),
  MilestoneModel(
    id: 'language_two_words',
    categoryId: 'language',
    title: '二語文',
    description: '2つの言葉を組み合わせて話す',
    typicalAgeMonthsMin: 18,
    typicalAgeMonthsMax: 24,
  ),
  MilestoneModel(
    id: 'language_sentences',
    categoryId: 'language',
    title: '文章で話す',
    description: '3語以上の文章で話せる',
    typicalAgeMonthsMin: 24,
    typicalAgeMonthsMax: 36,
  ),

  // 社会性
  MilestoneModel(
    id: 'social_smile',
    categoryId: 'social',
    title: '社会的微笑',
    description: '人を見て笑う',
    typicalAgeMonthsMin: 1,
    typicalAgeMonthsMax: 2,
  ),
  MilestoneModel(
    id: 'social_laugh',
    categoryId: 'social',
    title: '声を出して笑う',
    description: '声を出して笑うようになる',
    typicalAgeMonthsMin: 3,
    typicalAgeMonthsMax: 4,
  ),
  MilestoneModel(
    id: 'social_stranger_anxiety',
    categoryId: 'social',
    title: '人見知り',
    description: '知らない人を警戒する',
    typicalAgeMonthsMin: 6,
    typicalAgeMonthsMax: 9,
  ),
  MilestoneModel(
    id: 'social_wave',
    categoryId: 'social',
    title: 'バイバイ',
    description: '手を振ってバイバイする',
    typicalAgeMonthsMin: 9,
    typicalAgeMonthsMax: 12,
  ),
  MilestoneModel(
    id: 'social_point',
    categoryId: 'social',
    title: '指差し',
    description: '興味のあるものを指差す',
    typicalAgeMonthsMin: 10,
    typicalAgeMonthsMax: 14,
  ),
  MilestoneModel(
    id: 'social_play_together',
    categoryId: 'social',
    title: '一緒に遊ぶ',
    description: '他の子どもと一緒に遊べる',
    typicalAgeMonthsMin: 24,
    typicalAgeMonthsMax: 36,
  ),

  // 認知
  MilestoneModel(
    id: 'cognitive_track',
    categoryId: 'cognitive',
    title: '目で追う',
    description: '動くものを目で追う',
    typicalAgeMonthsMin: 1,
    typicalAgeMonthsMax: 2,
  ),
  MilestoneModel(
    id: 'cognitive_grasp',
    categoryId: 'cognitive',
    title: 'おもちゃをつかむ',
    description: 'おもちゃを手でつかめる',
    typicalAgeMonthsMin: 3,
    typicalAgeMonthsMax: 5,
  ),
  MilestoneModel(
    id: 'cognitive_object_permanence',
    categoryId: 'cognitive',
    title: '物の永続性',
    description: '隠されたおもちゃを探す',
    typicalAgeMonthsMin: 8,
    typicalAgeMonthsMax: 12,
  ),
  MilestoneModel(
    id: 'cognitive_stack',
    categoryId: 'cognitive',
    title: '積み木を積む',
    description: '積み木を2〜3個積める',
    typicalAgeMonthsMin: 12,
    typicalAgeMonthsMax: 18,
  ),
  MilestoneModel(
    id: 'cognitive_colors',
    categoryId: 'cognitive',
    title: '色の理解',
    description: '基本的な色を認識できる',
    typicalAgeMonthsMin: 24,
    typicalAgeMonthsMax: 36,
  ),

  // 生活
  MilestoneModel(
    id: 'self_hold_bottle',
    categoryId: 'self_care',
    title: '哺乳瓶を持つ',
    description: '自分で哺乳瓶を持てる',
    typicalAgeMonthsMin: 6,
    typicalAgeMonthsMax: 8,
  ),
  MilestoneModel(
    id: 'self_finger_food',
    categoryId: 'self_care',
    title: '手づかみ食べ',
    description: '手で食べ物をつかんで食べる',
    typicalAgeMonthsMin: 8,
    typicalAgeMonthsMax: 10,
  ),
  MilestoneModel(
    id: 'self_drink_cup',
    categoryId: 'self_care',
    title: 'コップ飲み',
    description: 'コップから飲める',
    typicalAgeMonthsMin: 12,
    typicalAgeMonthsMax: 15,
  ),
  MilestoneModel(
    id: 'self_spoon',
    categoryId: 'self_care',
    title: 'スプーンを使う',
    description: 'スプーンで食べられる',
    typicalAgeMonthsMin: 15,
    typicalAgeMonthsMax: 18,
  ),
  MilestoneModel(
    id: 'self_toilet',
    categoryId: 'self_care',
    title: 'トイレトレーニング開始',
    description: 'トイレに興味を示す',
    typicalAgeMonthsMin: 18,
    typicalAgeMonthsMax: 24,
  ),
  MilestoneModel(
    id: 'self_dress',
    categoryId: 'self_care',
    title: '着替えの手伝い',
    description: '着替えを手伝おうとする',
    typicalAgeMonthsMin: 18,
    typicalAgeMonthsMax: 24,
  ),
];
