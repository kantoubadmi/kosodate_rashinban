import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';
import '../services/firestore_service.dart';

class EventProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<EventModel> _events = [];
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<List<EventModel>>? _eventsSubscription;
  Set<String> _favoriteEventIds = {};
  String? _filterPrefecture;
  String? _filterCity;

  List<EventModel> get events => _events;
  List<EventModel> get allEvents => _events;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get filterPrefecture => _filterPrefecture;
  String? get filterCity => _filterCity;

  /// フィルタリングされたイベント一覧
  List<EventModel> get filteredEvents {
    if (_filterPrefecture == null) return _events;
    return _events
        .where((e) => e.matchesLocation(
              prefecture: _filterPrefecture,
              city: _filterCity,
            ))
        .toList();
  }

  List<EventModel> get upcomingEvents =>
      filteredEvents.where((e) => e.isUpcoming).toList();

  List<EventModel> get favoriteEvents =>
      _events.where((e) => _favoriteEventIds.contains(e.id)).toList();

  EventProvider() {
    _loadFavorites();
    _subscribeToEvents();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList('favorite_events') ?? [];
    _favoriteEventIds = favorites.toSet();
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_events', _favoriteEventIds.toList());
  }

  bool isFavorite(String eventId) {
    return _favoriteEventIds.contains(eventId);
  }

  Future<void> toggleFavorite(String eventId) async {
    if (_favoriteEventIds.contains(eventId)) {
      _favoriteEventIds.remove(eventId);
    } else {
      _favoriteEventIds.add(eventId);
    }
    await _saveFavorites();
    notifyListeners();
  }

  void _subscribeToEvents() {
    _isLoading = true;
    notifyListeners();

    _eventsSubscription = _firestoreService.getEventsStream().listen(
      (events) {
        _events = events;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'イベントの読み込みに失敗しました';
        _isLoading = false;
        notifyListeners();
        // Fallback to mock data if Firebase fails
        _loadMockEvents();
      },
    );
  }

  @override
  void dispose() {
    _eventsSubscription?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    _subscribeToEvents();
  }

  /// 地域フィルターを設定
  void setLocationFilter({String? prefecture, String? city}) {
    _filterPrefecture = prefecture;
    _filterCity = city;
    notifyListeners();
  }

  /// 地域フィルターをクリア
  void clearLocationFilter() {
    _filterPrefecture = null;
    _filterCity = null;
    notifyListeners();
  }

  // Fallback mock data for when Firebase is not configured
  void _loadMockEvents() {
    _events = [
      // 東京都のイベント
      EventModel(
        id: '1',
        title: '親子リトミック教室',
        description: '音楽に合わせて親子で楽しく体を動かしましょう！初心者大歓迎です。',
        facilityName: '中央公民館',
        latitude: 35.6812,
        longitude: 139.7671,
        address: '東京都千代田区丸の内1-1-1',
        prefecture: '東京都',
        city: '千代田区',
        eventDate: DateTime.now().add(const Duration(days: 3)),
        tags: ['音楽', '運動', '親子'],
        ageRange: '0〜3歳',
        createdAt: DateTime.now(),
      ),
      EventModel(
        id: '2',
        title: '絵本の読み聞かせ会',
        description: '季節の絵本を楽しく読み聞かせます。お気軽にご参加ください。',
        facilityName: '市立図書館',
        latitude: 35.6895,
        longitude: 139.6917,
        address: '東京都新宿区西新宿2-8-1',
        prefecture: '東京都',
        city: '新宿区',
        eventDate: DateTime.now().add(const Duration(days: 7)),
        tags: ['絵本', '読み聞かせ'],
        ageRange: '1〜5歳',
        createdAt: DateTime.now(),
      ),
      EventModel(
        id: '3',
        title: 'ママのためのヨガ教室',
        description: '育児の疲れをリフレッシュ！託児サービスあり。',
        facilityName: '子育て支援センター',
        latitude: 35.6580,
        longitude: 139.7016,
        address: '東京都渋谷区渋谷1-1-1',
        prefecture: '東京都',
        city: '渋谷区',
        eventDate: DateTime.now().add(const Duration(days: 5)),
        tags: ['ヨガ', 'リフレッシュ', '託児あり'],
        ageRange: '0〜6歳',
        createdAt: DateTime.now(),
      ),
      // 大阪府のイベント
      EventModel(
        id: '5',
        title: 'ベビーマッサージ体験会',
        description: '赤ちゃんとのスキンシップを楽しみましょう。オイル付き。',
        facilityName: '大阪市子育て支援センター',
        latitude: 34.6937,
        longitude: 135.5023,
        address: '大阪府大阪市北区梅田1-1-1',
        prefecture: '大阪府',
        city: '大阪市',
        eventDate: DateTime.now().add(const Duration(days: 4)),
        tags: ['ベビーマッサージ', 'スキンシップ'],
        ageRange: '0〜1歳',
        createdAt: DateTime.now(),
      ),
      EventModel(
        id: '6',
        title: '親子クッキング教室',
        description: '簡単なおやつ作りを親子で楽しみましょう。',
        facilityName: '堺市立公民館',
        latitude: 34.5733,
        longitude: 135.4830,
        address: '大阪府堺市堺区南瓦町3-1',
        prefecture: '大阪府',
        city: '堺市',
        eventDate: DateTime.now().add(const Duration(days: 8)),
        tags: ['料理', '親子', 'おやつ'],
        ageRange: '3〜6歳',
        createdAt: DateTime.now(),
      ),
      // 神奈川県のイベント
      EventModel(
        id: '7',
        title: '親子で楽しむ水遊び',
        description: '水に慣れる第一歩！ベビースイミング体験。',
        facilityName: '横浜市民プール',
        latitude: 35.4437,
        longitude: 139.6380,
        address: '神奈川県横浜市中区山下町1-1',
        prefecture: '神奈川県',
        city: '横浜市',
        eventDate: DateTime.now().add(const Duration(days: 6)),
        tags: ['水遊び', 'スイミング', '体験'],
        ageRange: '6ヶ月〜3歳',
        createdAt: DateTime.now(),
      ),
      // 愛知県のイベント
      EventModel(
        id: '8',
        title: '子育てママの交流会',
        description: '同じ月齢のお子さんを持つママ同士で情報交換しましょう。',
        facilityName: '名古屋市子育て支援センター',
        latitude: 35.1815,
        longitude: 136.9066,
        address: '愛知県名古屋市中区栄3-1-1',
        prefecture: '愛知県',
        city: '名古屋市',
        eventDate: DateTime.now().add(const Duration(days: 9)),
        tags: ['交流会', 'ママ友', '情報交換'],
        ageRange: '0〜2歳',
        createdAt: DateTime.now(),
      ),
      // 福岡県のイベント
      EventModel(
        id: '9',
        title: '親子で英語リトミック',
        description: '英語の歌とリズムで楽しく遊びましょう。',
        facilityName: '福岡市中央児童館',
        latitude: 33.5904,
        longitude: 130.4017,
        address: '福岡県福岡市中央区天神1-1-1',
        prefecture: '福岡県',
        city: '福岡市',
        eventDate: DateTime.now().add(const Duration(days: 11)),
        tags: ['英語', 'リトミック', '音楽'],
        ageRange: '1〜4歳',
        createdAt: DateTime.now(),
      ),
      // 埼玉県のイベント
      EventModel(
        id: '11',
        title: '親子ふれあい遊び教室',
        description: '手遊びや歌を通じて親子のスキンシップを深めましょう。保育士が楽しい遊びを紹介します。',
        facilityName: '川口市立子育て支援センター',
        latitude: 35.8076,
        longitude: 139.7241,
        address: '埼玉県川口市本町1-1-1',
        prefecture: '埼玉県',
        city: '川口市',
        eventDate: DateTime.now().add(const Duration(days: 2)),
        tags: ['ふれあい遊び', '手遊び', '親子'],
        ageRange: '0〜2歳',
        createdAt: DateTime.now(),
      ),
      EventModel(
        id: '12',
        title: '絵本読み聞かせ＆工作会',
        description: '季節の絵本を読んだ後、簡単な工作を楽しみます。材料費無料。',
        facilityName: '川口市立中央図書館',
        latitude: 35.8056,
        longitude: 139.7201,
        address: '埼玉県川口市川口1-1-1',
        prefecture: '埼玉県',
        city: '川口市',
        eventDate: DateTime.now().add(const Duration(days: 5)),
        tags: ['絵本', '工作', '無料'],
        ageRange: '2〜5歳',
        createdAt: DateTime.now(),
      ),
      EventModel(
        id: '13',
        title: 'パパママ育児講座',
        description: '小児科医による子どもの健康管理と応急処置の基礎を学びます。',
        facilityName: 'さいたま市子育て支援センター',
        latitude: 35.8617,
        longitude: 139.6455,
        address: '埼玉県さいたま市大宮区桜木町1-7-5',
        prefecture: '埼玉県',
        city: 'さいたま市',
        eventDate: DateTime.now().add(const Duration(days: 7)),
        tags: ['育児講座', '健康', '応急処置'],
        ageRange: '0〜6歳',
        createdAt: DateTime.now(),
      ),
      EventModel(
        id: '14',
        title: 'ベビーヨガ体験会',
        description: '赤ちゃんと一緒にできるやさしいヨガ。産後のママのリフレッシュにも。',
        facilityName: '川口総合文化センター',
        latitude: 35.8066,
        longitude: 139.7221,
        address: '埼玉県川口市川口3-1-1',
        prefecture: '埼玉県',
        city: '川口市',
        eventDate: DateTime.now().add(const Duration(days: 9)),
        tags: ['ベビーヨガ', 'リフレッシュ', '産後'],
        ageRange: '3ヶ月〜1歳',
        createdAt: DateTime.now(),
      ),
      // オンラインイベント（全国対象）
      EventModel(
        id: '4',
        title: 'オンライン離乳食講座',
        description: '管理栄養士による離乳食の基本と時短レシピをお伝えします。',
        facilityName: 'オンライン開催',
        latitude: 0,
        longitude: 0,
        address: 'Zoomにて開催',
        eventDate: DateTime.now().add(const Duration(days: 10)),
        tags: ['離乳食', '栄養', 'オンライン'],
        ageRange: '5ヶ月〜1歳半',
        isOnline: true,
        createdAt: DateTime.now(),
      ),
      EventModel(
        id: '10',
        title: 'オンライン子育て相談会',
        description: '保育士・心理士による子育ての悩み相談。匿名OK。',
        facilityName: 'オンライン開催',
        latitude: 0,
        longitude: 0,
        address: 'Zoomにて開催',
        eventDate: DateTime.now().add(const Duration(days: 14)),
        tags: ['相談', 'オンライン', '育児相談'],
        ageRange: '0〜6歳',
        isOnline: true,
        createdAt: DateTime.now(),
      ),
    ];
    _isLoading = false;
    notifyListeners();
  }

  List<EventModel> searchEvents(String query) {
    if (query.isEmpty) return _events;
    return _events
        .where((e) =>
            e.title.contains(query) ||
            e.description.contains(query) ||
            e.tags.any((t) => t.contains(query)))
        .toList();
  }
}
