import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event_model.dart';

/// 外部ソースからイベント情報を取得するサービス
///
/// 将来的な拡張のための基盤クラス。
/// Cloud Functions と連携してイベント情報を取得・更新する想定。
class EventFetchService {
  // シングルトンパターン
  static final EventFetchService _instance = EventFetchService._internal();
  factory EventFetchService() => _instance;
  EventFetchService._internal();

  /// イベントソースの種類
  static const String sourceConnpass = 'connpass';
  static const String sourcePeatix = 'peatix';
  static const String sourceMunicipal = 'municipal'; // 自治体
  static const String sourceManual = 'manual'; // 手動登録

  /// 外部APIからイベントを取得（将来実装用のスタブ）
  ///
  /// 実際の実装では、Cloud Functions を呼び出してイベント情報を取得します。
  /// Cloud Functions 側で各種APIやWebスクレイピングを行い、
  /// 結果を Firestore に保存する構成を想定。
  Future<List<EventModel>> fetchExternalEvents({
    required String prefecture,
    String? city,
    String? source,
  }) async {
    // TODO: Cloud Functions のエンドポイントを呼び出す
    // 例: https://us-central1-your-project.cloudfunctions.net/fetchEvents

    // 現在はスタブとして空のリストを返す
    return [];
  }

  /// Connpass API からイベントを取得（サンプル実装）
  ///
  /// 注意: 実際に使用する場合は利用規約を確認してください。
  /// https://connpass.com/about/api/
  Future<List<EventModel>> fetchConnpassEvents({
    required String keyword,
    int count = 10,
  }) async {
    try {
      final uri = Uri.parse(
        'https://connpass.com/api/v1/event/'
        '?keyword=$keyword'
        '&count=$count'
        '&order=2', // 開催日順
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final events = data['events'] as List<dynamic>;

        return events.map((e) {
          return EventModel(
            id: 'connpass_${e['event_id']}',
            title: e['title'] ?? '',
            description: e['description'] ?? '',
            facilityName: e['place'] ?? 'オンライン',
            latitude: e['lat'] ?? 0.0,
            longitude: e['lon'] ?? 0.0,
            address: e['address'] ?? '',
            eventDate: DateTime.tryParse(e['started_at'] ?? '') ?? DateTime.now(),
            imageUrl: e['event_url'],
            tags: ['connpass'],
            ageRange: '全年齢',
            isOnline: e['place'] == null || e['place'].toString().isEmpty,
            sourceUrl: e['event_url'],
            sourceName: 'connpass',
            createdAt: DateTime.now(),
          );
        }).toList();
      }
    } catch (e) {
      // エラーは無視して空のリストを返す
    }

    return [];
  }

  /// イベント情報を更新するタイミングをチェック
  ///
  /// 最後の更新から一定時間経過している場合は true を返す
  Future<bool> shouldRefreshEvents({
    required String prefecture,
    Duration refreshInterval = const Duration(hours: 6),
  }) async {
    // TODO: SharedPreferences または Firestore から最終更新時刻を取得
    // 現在は常に false（更新不要）を返す
    return false;
  }

  /// イベントソースの表示名を取得
  static String getSourceDisplayName(String? sourceName) {
    switch (sourceName) {
      case sourceConnpass:
        return 'connpass';
      case sourcePeatix:
        return 'Peatix';
      case sourceMunicipal:
        return '自治体';
      case sourceManual:
        return '公式';
      default:
        return '';
    }
  }
}

/// イベント取得の設定
class EventFetchConfig {
  /// 子育て関連のキーワード
  static const List<String> childcareKeywords = [
    '子育て',
    '親子',
    '育児',
    'ベビー',
    'キッズ',
    'ママ',
    'パパ',
    '保育',
    '幼児',
    '乳児',
  ];

  /// 除外キーワード
  static const List<String> excludeKeywords = [
    'エンジニア',
    'プログラミング',
    '採用',
    'ビジネス',
  ];
}
