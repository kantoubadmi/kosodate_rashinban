import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/record_model.dart';
import '../services/firestore_service.dart';

class RecordProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<RecordModel> _records = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _userId;
  StreamSubscription<List<RecordModel>>? _recordsSubscription;

  List<RecordModel> get records => _records;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RecordProvider() {
    // Will be initialized when setUserId is called
    _isLoading = false;
  }

  void setUserId(String? userId) {
    if (userId == _userId) return;
    _userId = userId;

    if (userId != null) {
      _subscribeToRecords(userId);
    } else {
      _recordsSubscription?.cancel();
      _records = [];
      _isLoading = false;
      notifyListeners();
    }
  }

  void _subscribeToRecords(String userId) {
    _isLoading = true;
    notifyListeners();

    _recordsSubscription?.cancel();
    _recordsSubscription = _firestoreService.getRecordsStream(userId).listen(
      (records) {
        _records = records;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = '記録の読み込みに失敗しました: $error';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _recordsSubscription?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    if (_userId != null) {
      _subscribeToRecords(_userId!);
    }
  }

  Future<bool> addRecord({
    required RecordType type,
    required String title,
    String? content,
    required DateTime recordDate,
    Map<String, dynamic>? metadata,
    String? childId,
  }) async {
    if (_userId == null) {
      _errorMessage = 'ログインが必要です';
      notifyListeners();
      return false;
    }

    final now = DateTime.now();
    final newRecord = RecordModel(
      id: '', // Will be assigned by Firestore
      childId: childId ?? 'default',
      type: type,
      title: title,
      content: content,
      recordDate: recordDate,
      metadata: metadata,
      createdAt: now,
    );

    try {
      final docId = await _firestoreService.addRecord(newRecord, _userId!);
      // Add to local list immediately for instant feedback
      final savedRecord = RecordModel(
        id: docId,
        childId: childId ?? 'default',
        type: type,
        title: title,
        content: content,
        recordDate: recordDate,
        metadata: metadata,
        createdAt: now,
      );
      _records.insert(0, savedRecord);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = '記録の追加に失敗しました: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRecord({
    required String recordId,
    String? title,
    String? content,
    DateTime? recordDate,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (title != null) updates['title'] = title;
      if (content != null) updates['content'] = content;
      if (recordDate != null) updates['recordDate'] = recordDate;
      if (metadata != null) updates['metadata'] = metadata;

      await _firestoreService.updateRecord(recordId, updates);
      return true;
    } catch (e) {
      _errorMessage = '記録の更新に失敗しました: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteRecord(String recordId) async {
    try {
      await _firestoreService.deleteRecord(recordId);
      return true;
    } catch (e) {
      _errorMessage = '記録の削除に失敗しました: $e';
      notifyListeners();
      return false;
    }
  }

  List<RecordModel> getRecordsByType(RecordType type) {
    return _records.where((r) => r.type == type).toList();
  }

  // Fallback mock data for when Firebase is not configured
  void _loadMockRecords() {
    _records = [
      RecordModel(
        id: '1',
        childId: 'child1',
        type: RecordType.milestone,
        title: '初めての寝返り！',
        content:
            '今日初めて寝返りができました。何度も練習していたので、できた時は家族みんなで大喜び！',
        recordDate: DateTime.now().subtract(const Duration(days: 10)),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      RecordModel(
        id: '2',
        childId: 'child1',
        type: RecordType.growth,
        title: '6ヶ月健診',
        content: '身長65cm、体重7.2kg。順調に成長しています。',
        recordDate: DateTime.now().subtract(const Duration(days: 5)),
        metadata: {'height': 65.0, 'weight': 7.2},
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      RecordModel(
        id: '3',
        childId: 'child1',
        type: RecordType.health,
        title: '予防接種（BCG）',
        content: 'BCG接種完了。特に副反応なし。',
        recordDate: DateTime.now().subtract(const Duration(days: 3)),
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      RecordModel(
        id: '4',
        childId: 'child1',
        type: RecordType.memory,
        title: '初めての離乳食',
        content:
            '10倍がゆを初めて食べました。最初は不思議そうな顔をしていたけど、少しずつ食べてくれました。',
        recordDate: DateTime.now().subtract(const Duration(days: 1)),
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
    _isLoading = false;
    notifyListeners();
  }
}
