import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../models/forum_post_model.dart';
import '../models/record_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ EVENTS ============

  // Get all events stream
  Stream<List<EventModel>> getEventsStream() {
    return _firestore
        .collection('events')
        .orderBy('eventDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get upcoming events
  Stream<List<EventModel>> getUpcomingEventsStream() {
    return _firestore
        .collection('events')
        .where('eventDate', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('eventDate')
        .limit(10)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc))
          .toList();
    });
  }

  // ============ FORUM POSTS ============

  // Get all forum posts stream
  Stream<List<ForumPostModel>> getForumPostsStream() {
    return _firestore
        .collection('forum_posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ForumPostModel.fromFirestore(doc))
          .toList();
    });
  }

  // Add a forum post
  Future<String> addForumPost(ForumPostModel post) async {
    final docRef = await _firestore.collection('forum_posts').add(post.toMap());
    return docRef.id;
  }

  // Toggle like on a post
  Future<void> toggleLike(String postId, String userId) async {
    final postRef = _firestore.collection('forum_posts').doc(postId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(postRef);
      if (!snapshot.exists) return;

      final data = snapshot.data()!;
      final likedBy = List<String>.from(data['likedBy'] ?? []);
      final currentLikeCount = data['likeCount'] ?? 0;

      if (likedBy.contains(userId)) {
        likedBy.remove(userId);
        transaction.update(postRef, {
          'likedBy': likedBy,
          'likeCount': currentLikeCount - 1,
        });
      } else {
        likedBy.add(userId);
        transaction.update(postRef, {
          'likedBy': likedBy,
          'likeCount': currentLikeCount + 1,
        });
      }
    });
  }

  // Add reply to a post
  Future<void> addReply({
    required String postId,
    required String content,
    required String authorId,
    required String authorName,
  }) async {
    // Add reply document
    await _firestore.collection('forum_replies').add({
      'postId': postId,
      'content': content,
      'authorId': authorId,
      'authorName': authorName,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Increment reply count
    await _firestore.collection('forum_posts').doc(postId).update({
      'replyCount': FieldValue.increment(1),
    });
  }

  // Get replies for a post
  Stream<List<Map<String, dynamic>>> getRepliesStream(String postId) {
    return _firestore
        .collection('forum_replies')
        .where('postId', isEqualTo: postId)
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // ============ RECORDS ============

  // Get user records stream
  Stream<List<RecordModel>> getRecordsStream(String userId) {
    return _firestore
        .collection('records')
        .where('userId', isEqualTo: userId)
        .orderBy('recordDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RecordModel.fromFirestore(doc))
          .toList();
    });
  }

  // Add a record
  Future<String> addRecord(RecordModel record, String userId) async {
    final data = record.toMap();
    data['userId'] = userId;
    data['createdAt'] = FieldValue.serverTimestamp();

    final docRef = await _firestore.collection('records').add(data);
    return docRef.id;
  }

  // Update a record
  Future<void> updateRecord(String recordId, Map<String, dynamic> data) async {
    // Convert DateTime to Timestamp for Firestore
    if (data['recordDate'] is DateTime) {
      data['recordDate'] = Timestamp.fromDate(data['recordDate']);
    }
    await _firestore.collection('records').doc(recordId).update(data);
  }

  // Delete a record
  Future<void> deleteRecord(String recordId) async {
    await _firestore.collection('records').doc(recordId).delete();
  }

  // ============ USER CHILDREN ============

  // Get user's children
  Stream<List<Map<String, dynamic>>> getChildrenStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('children')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Add a child
  Future<String> addChild(String userId, Map<String, dynamic> childData) async {
    // Convert DateTime to Timestamp for Firestore
    if (childData['birthDate'] is DateTime) {
      childData['birthDate'] = Timestamp.fromDate(childData['birthDate']);
    }
    childData['createdAt'] = FieldValue.serverTimestamp();
    final docRef = await _firestore
        .collection('users')
        .doc(userId)
        .collection('children')
        .add(childData);
    return docRef.id;
  }

  // Update a child
  Future<void> updateChild(
    String userId,
    String childId,
    Map<String, dynamic> data,
  ) async {
    // Convert DateTime to Timestamp for Firestore
    if (data['birthDate'] is DateTime) {
      data['birthDate'] = Timestamp.fromDate(data['birthDate']);
    }
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('children')
        .doc(childId)
        .update(data);
  }

  // Delete a child
  Future<void> deleteChild(String userId, String childId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('children')
        .doc(childId)
        .delete();
  }

  // ============ USER PROFILE ============

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    }
    return null;
  }

  // Update user profile
  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection('users').doc(userId).update(data);
  }
}
