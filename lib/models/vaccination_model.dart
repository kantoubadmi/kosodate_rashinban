class VaccinationModel {
  final String id;
  final String name;
  final String description;
  final int recommendedAgeMonths;
  final int? maxAgeMonths;
  final bool isRequired;
  final int doseNumber;
  final int totalDoses;

  VaccinationModel({
    required this.id,
    required this.name,
    required this.description,
    required this.recommendedAgeMonths,
    this.maxAgeMonths,
    required this.isRequired,
    required this.doseNumber,
    required this.totalDoses,
  });

  String get recommendedAgeDisplay {
    if (recommendedAgeMonths < 12) {
      return '$recommendedAgeMonths ヶ月';
    } else {
      final years = recommendedAgeMonths ~/ 12;
      final months = recommendedAgeMonths % 12;
      if (months == 0) {
        return '$years 歳';
      }
      return '$years 歳 $months ヶ月';
    }
  }

  String get doseDisplay {
    if (totalDoses == 1) {
      return '';
    }
    return '($doseNumber回目/$totalDoses回)';
  }
}

class VaccinationRecord {
  final String id;
  final String childId;
  final String vaccinationId;
  final DateTime vaccinatedDate;
  final String? memo;
  final DateTime createdAt;

  VaccinationRecord({
    required this.id,
    required this.childId,
    required this.vaccinationId,
    required this.vaccinatedDate,
    this.memo,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'childId': childId,
      'vaccinationId': vaccinationId,
      'vaccinatedDate': vaccinatedDate.toIso8601String(),
      'memo': memo,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory VaccinationRecord.fromMap(String id, Map<String, dynamic> map) {
    return VaccinationRecord(
      id: id,
      childId: map['childId'] ?? '',
      vaccinationId: map['vaccinationId'] ?? '',
      vaccinatedDate: DateTime.parse(map['vaccinatedDate']),
      memo: map['memo'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

// 日本の定期予防接種スケジュール
final List<VaccinationModel> japanVaccinationSchedule = [
  // ヒブ（Hib）
  VaccinationModel(
    id: 'hib_1',
    name: 'ヒブ（Hib）',
    description: 'インフルエンザ菌b型による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 2,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'hib_2',
    name: 'ヒブ（Hib）',
    description: 'インフルエンザ菌b型による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 3,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'hib_3',
    name: 'ヒブ（Hib）',
    description: 'インフルエンザ菌b型による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 4,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 3,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'hib_4',
    name: 'ヒブ（Hib）',
    description: 'インフルエンザ菌b型による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 12,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 4,
    totalDoses: 4,
  ),

  // 小児用肺炎球菌
  VaccinationModel(
    id: 'pcv_1',
    name: '小児用肺炎球菌',
    description: '肺炎球菌による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 2,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'pcv_2',
    name: '小児用肺炎球菌',
    description: '肺炎球菌による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 3,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'pcv_3',
    name: '小児用肺炎球菌',
    description: '肺炎球菌による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 4,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 3,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'pcv_4',
    name: '小児用肺炎球菌',
    description: '肺炎球菌による細菌性髄膜炎などを予防',
    recommendedAgeMonths: 12,
    maxAgeMonths: 60,
    isRequired: true,
    doseNumber: 4,
    totalDoses: 4,
  ),

  // B型肝炎
  VaccinationModel(
    id: 'hepb_1',
    name: 'B型肝炎',
    description: 'B型肝炎ウイルスによる感染を予防',
    recommendedAgeMonths: 2,
    maxAgeMonths: 12,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 3,
  ),
  VaccinationModel(
    id: 'hepb_2',
    name: 'B型肝炎',
    description: 'B型肝炎ウイルスによる感染を予防',
    recommendedAgeMonths: 3,
    maxAgeMonths: 12,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 3,
  ),
  VaccinationModel(
    id: 'hepb_3',
    name: 'B型肝炎',
    description: 'B型肝炎ウイルスによる感染を予防',
    recommendedAgeMonths: 7,
    maxAgeMonths: 12,
    isRequired: true,
    doseNumber: 3,
    totalDoses: 3,
  ),

  // ロタウイルス
  VaccinationModel(
    id: 'rota_1',
    name: 'ロタウイルス',
    description: 'ロタウイルスによる胃腸炎を予防',
    recommendedAgeMonths: 2,
    maxAgeMonths: 8,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 3,
  ),
  VaccinationModel(
    id: 'rota_2',
    name: 'ロタウイルス',
    description: 'ロタウイルスによる胃腸炎を予防',
    recommendedAgeMonths: 3,
    maxAgeMonths: 8,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 3,
  ),
  VaccinationModel(
    id: 'rota_3',
    name: 'ロタウイルス',
    description: 'ロタウイルスによる胃腸炎を予防',
    recommendedAgeMonths: 4,
    maxAgeMonths: 8,
    isRequired: true,
    doseNumber: 3,
    totalDoses: 3,
  ),

  // 四種混合（DPT-IPV）
  VaccinationModel(
    id: 'dpt_ipv_1',
    name: '四種混合（DPT-IPV）',
    description: 'ジフテリア・百日咳・破傷風・ポリオを予防',
    recommendedAgeMonths: 3,
    maxAgeMonths: 90,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'dpt_ipv_2',
    name: '四種混合（DPT-IPV）',
    description: 'ジフテリア・百日咳・破傷風・ポリオを予防',
    recommendedAgeMonths: 4,
    maxAgeMonths: 90,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'dpt_ipv_3',
    name: '四種混合（DPT-IPV）',
    description: 'ジフテリア・百日咳・破傷風・ポリオを予防',
    recommendedAgeMonths: 5,
    maxAgeMonths: 90,
    isRequired: true,
    doseNumber: 3,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'dpt_ipv_4',
    name: '四種混合（DPT-IPV）',
    description: 'ジフテリア・百日咳・破傷風・ポリオを予防',
    recommendedAgeMonths: 18,
    maxAgeMonths: 90,
    isRequired: true,
    doseNumber: 4,
    totalDoses: 4,
  ),

  // BCG
  VaccinationModel(
    id: 'bcg_1',
    name: 'BCG',
    description: '結核を予防',
    recommendedAgeMonths: 5,
    maxAgeMonths: 12,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 1,
  ),

  // 麻しん風しん（MR）
  VaccinationModel(
    id: 'mr_1',
    name: '麻しん風しん（MR）',
    description: '麻しん（はしか）と風しんを予防',
    recommendedAgeMonths: 12,
    maxAgeMonths: 24,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 2,
  ),
  VaccinationModel(
    id: 'mr_2',
    name: '麻しん風しん（MR）',
    description: '麻しん（はしか）と風しんを予防',
    recommendedAgeMonths: 60,
    maxAgeMonths: 84,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 2,
  ),

  // 水痘（みずぼうそう）
  VaccinationModel(
    id: 'varicella_1',
    name: '水痘（みずぼうそう）',
    description: '水痘（みずぼうそう）を予防',
    recommendedAgeMonths: 12,
    maxAgeMonths: 36,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 2,
  ),
  VaccinationModel(
    id: 'varicella_2',
    name: '水痘（みずぼうそう）',
    description: '水痘（みずぼうそう）を予防',
    recommendedAgeMonths: 18,
    maxAgeMonths: 36,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 2,
  ),

  // 日本脳炎
  VaccinationModel(
    id: 'je_1',
    name: '日本脳炎',
    description: '日本脳炎ウイルスによる感染を予防',
    recommendedAgeMonths: 36,
    maxAgeMonths: 90,
    isRequired: true,
    doseNumber: 1,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'je_2',
    name: '日本脳炎',
    description: '日本脳炎ウイルスによる感染を予防',
    recommendedAgeMonths: 36,
    maxAgeMonths: 90,
    isRequired: true,
    doseNumber: 2,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'je_3',
    name: '日本脳炎',
    description: '日本脳炎ウイルスによる感染を予防',
    recommendedAgeMonths: 48,
    maxAgeMonths: 90,
    isRequired: true,
    doseNumber: 3,
    totalDoses: 4,
  ),
  VaccinationModel(
    id: 'je_4',
    name: '日本脳炎',
    description: '日本脳炎ウイルスによる感染を予防',
    recommendedAgeMonths: 108,
    maxAgeMonths: 156,
    isRequired: true,
    doseNumber: 4,
    totalDoses: 4,
  ),
];
