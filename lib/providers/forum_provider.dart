import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/forum_post_model.dart';
import '../services/firestore_service.dart';

class ForumProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ForumPostModel> _posts = [];
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<List<ForumPostModel>>? _postsSubscription;
  final Map<String, List<Map<String, dynamic>>> _repliesCache = {};
  final Map<String, StreamSubscription<List<Map<String, dynamic>>>> _repliesSubscriptions = {};

  List<ForumPostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ForumProvider() {
    _subscribeToPosts();
  }

  void _subscribeToPosts() {
    _isLoading = true;
    notifyListeners();

    _postsSubscription = _firestoreService.getForumPostsStream().listen(
      (posts) {
        _posts = posts;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = '投稿の読み込みに失敗しました: $error';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _postsSubscription?.cancel();
    for (final sub in _repliesSubscriptions.values) {
      sub.cancel();
    }
    super.dispose();
  }

  Future<void> refresh() async {
    _subscribeToPosts();
  }

  Future<bool> addPost({
    required String title,
    required String content,
    required List<String> tags,
    required String authorId,
    required String authorName,
  }) async {
    final now = DateTime.now();
    final newPost = ForumPostModel(
      id: '', // Will be assigned by Firestore
      title: title,
      content: content,
      authorId: authorId,
      authorName: authorName,
      tags: tags,
      createdAt: now,
      updatedAt: now,
    );

    try {
      final docId = await _firestoreService.addForumPost(newPost);
      // Add to local list immediately for instant feedback
      final savedPost = ForumPostModel(
        id: docId,
        title: title,
        content: content,
        authorId: authorId,
        authorName: authorName,
        tags: tags,
        createdAt: now,
        updatedAt: now,
      );
      _posts.insert(0, savedPost);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = '投稿に失敗しました: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleLike(String postId, String userId) async {
    try {
      await _firestoreService.toggleLike(postId, userId);
    } catch (e) {
      _errorMessage = 'いいねに失敗しました';
      notifyListeners();
    }
  }

  // Get replies for a post
  List<Map<String, dynamic>> getReplies(String postId) {
    // Subscribe to replies if not already subscribed
    if (!_repliesSubscriptions.containsKey(postId)) {
      _subscribeToReplies(postId);
    }
    return _repliesCache[postId] ?? [];
  }

  void _subscribeToReplies(String postId) {
    _repliesSubscriptions[postId] = _firestoreService.getRepliesStream(postId).listen(
      (replies) {
        _repliesCache[postId] = replies;
        notifyListeners();
      },
      onError: (error) {
        // Load mock replies on error
        _repliesCache[postId] = _getMockReplies(postId);
        notifyListeners();
      },
    );
  }

  // Add a reply to a post
  Future<bool> addReply({
    required String postId,
    required String content,
    required String authorId,
    required String authorName,
  }) async {
    try {
      await _firestoreService.addReply(
        postId: postId,
        content: content,
        authorId: authorId,
        authorName: authorName,
      );
      return true;
    } catch (e) {
      _errorMessage = '返信に失敗しました: $e';
      notifyListeners();

      // Add mock reply for demo
      _repliesCache[postId] ??= [];
      _repliesCache[postId]!.add({
        'id': 'mock_${DateTime.now().millisecondsSinceEpoch}',
        'postId': postId,
        'content': content,
        'authorId': authorId,
        'authorName': authorName,
        'createdAt': DateTime.now(),
      });

      // Update reply count in mock post
      final index = _posts.indexWhere((p) => p.id == postId);
      if (index != -1) {
        _posts[index] = _posts[index].copyWith(
          replyCount: _posts[index].replyCount + 1,
        );
      }
      notifyListeners();
      return true;
    }
  }

  List<Map<String, dynamic>> _getMockReplies(String postId) {
    if (postId == '1') {
      return [
        {
          'id': 'r1',
          'postId': '1',
          'content': 'うちも同じ時期に夜泣きがひどかったです。添い寝してあげると少し落ち着きました。',
          'authorId': 'user4',
          'authorName': 'ひまわりママ',
          'createdAt': DateTime.now().subtract(const Duration(hours: 3)),
        },
        {
          'id': 'r2',
          'postId': '1',
          'content': 'ホワイトノイズを流してあげると寝つきが良くなることがありますよ！',
          'authorId': 'user5',
          'authorName': 'たけしパパ',
          'createdAt': DateTime.now().subtract(const Duration(hours: 2)),
        },
      ];
    }
    return [];
  }

  // Legacy method for compatibility
  void toggleLikeLegacy(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(
        likeCount: _posts[index].likeCount + 1,
      );
      notifyListeners();
    }
  }

  // Fallback mock data for when Firebase is not configured
  void _loadMockPosts() {
    _posts = [
      ForumPostModel(
        id: '1',
        title: '夜泣きがひどくて困っています',
        content:
            '生後6ヶ月の娘がいます。最近夜泣きがひどくて、1時間おきに起きてしまいます。同じような経験をされた方、アドバイスいただけると嬉しいです。',
        authorId: 'user1',
        authorName: 'さくらママ',
        tags: ['夜泣き', '0歳', '相談'],
        replyCount: 12,
        likeCount: 25,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ForumPostModel(
        id: '2',
        title: 'おすすめの公園を教えてください',
        content:
            '引っ越してきたばかりで、近くの公園情報を探しています。2歳児が遊べるような遊具がある公園があれば教えてください！',
        authorId: 'user2',
        authorName: 'ゆうたパパ',
        tags: ['公園', '2歳', '地域情報'],
        replyCount: 8,
        likeCount: 15,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      ForumPostModel(
        id: '3',
        title: '保育園の入園準備について',
        content:
            '来年4月から保育園に入園予定です。準備物のリストをもらったのですが、名前付けが大変そうで...効率的な方法ありますか？',
        authorId: 'user3',
        authorName: 'あおいママ',
        tags: ['保育園', '入園準備'],
        replyCount: 20,
        likeCount: 42,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
    _isLoading = false;
    notifyListeners();
  }
}
