import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/child_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  User? _user;
  bool _isLoading = true;
  String? _errorMessage;
  List<ChildModel> _children = [];
  String? _userPrefecture;
  String? _userCity;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _childrenSubscription;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  bool get isEmailVerified => _user?.emailVerified ?? false;
  String? get userId => _user?.uid;
  String? get userName => _user?.displayName;
  String? get userEmail => _user?.email;
  String? get userPhotoUrl => _user?.photoURL;
  String? get userPrefecture => _userPrefecture;
  String? get userCity => _userCity;
  String? get errorMessage => _errorMessage;
  List<ChildModel> get children => _children;

  String get userLocationDisplay {
    if (_userPrefecture == null) return '未設定';
    if (_userCity == null) return _userPrefecture!;
    return '$_userPrefecture $_userCity';
  }

  AuthProvider() {
    _init();
  }

  void _init() {
    _authSubscription = _authService.authStateChanges.listen((user) {
      _user = user;
      _isLoading = false;

      if (user != null) {
        _subscribeToChildren();
        _loadUserProfile();
      } else {
        _childrenSubscription?.cancel();
        _children = [];
        _userPrefecture = null;
        _userCity = null;
      }

      notifyListeners();
    });
  }

  Future<void> _loadUserProfile() async {
    if (_user == null) return;

    try {
      final profile = await _firestoreService.getUserProfile(_user!.uid);
      if (profile != null) {
        _userPrefecture = profile['prefecture'];
        _userCity = profile['city'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  void _subscribeToChildren() {
    _childrenSubscription?.cancel();
    if (_user != null) {
      _childrenSubscription =
          _firestoreService.getChildrenStream(_user!.uid).listen(
        (childrenData) {
          _children = childrenData
              .map((data) => ChildModel.fromFirestore(data['id'], data))
              .toList();
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Error subscribing to children: $error');
          _errorMessage = '子供情報の取得に失敗しました';
          notifyListeners();
        },
      );
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _childrenSubscription?.cancel();
    super.dispose();
  }

  // Sign in with email
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;

    try {
      await _authService.signInWithEmail(email: email, password: password);
      // Only notify on success - auth state changes will handle the rest
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Sign up with email
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign in with Google
  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign in with Apple
  Future<void> signInWithApple() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signInWithApple();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update display name
  Future<void> updateDisplayName(String name) async {
    if (_user == null) return;

    try {
      await _user!.updateDisplayName(name);
      await _user!.reload();
      _user = FirebaseAuth.instance.currentUser;
      await _firestoreService.updateUserProfile(_user!.uid, {
        'displayName': name,
      });
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Update location
  Future<void> updateLocation({
    String? prefecture,
    String? city,
  }) async {
    if (_user == null) return;

    try {
      await _firestoreService.updateUserProfile(_user!.uid, {
        'prefecture': prefecture,
        'city': city,
      });
      _userPrefecture = prefecture;
      _userCity = city;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Add child
  Future<void> addChild({
    required String name,
    required DateTime birthDate,
  }) async {
    if (_user == null) return;

    try {
      await _firestoreService.addChild(_user!.uid, {
        'name': name,
        'birthDate': birthDate,
      });
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Update child
  Future<void> updateChild({
    required String childId,
    required String name,
    required DateTime birthDate,
  }) async {
    if (_user == null) return;

    try {
      await _firestoreService.updateChild(_user!.uid, childId, {
        'name': name,
        'birthDate': birthDate,
      });
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Delete child
  Future<void> deleteChild(String childId) async {
    if (_user == null) return;

    try {
      await _firestoreService.deleteChild(_user!.uid, childId);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  // Reload user to check verification status
  Future<bool> checkEmailVerified() async {
    try {
      await _authService.reloadUser();
      _user = FirebaseAuth.instance.currentUser;
      notifyListeners();
      return _user?.emailVerified ?? false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }
}
