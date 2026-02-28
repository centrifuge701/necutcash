// lib/presentation/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  void setUnauthenticated() {
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> signInWithGoogle() async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    // 웹 프리뷰용 시뮬레이션 (실제 배포 시 Firebase Auth 연동)
    await Future.delayed(const Duration(seconds: 1));

    _currentUser = UserModel(
      uid: 'preview_user_001',
      email: 'preview@necutcash.com',
      displayName: '미리보기 사용자',
      photoUrl: null,
      loginProvider: 'google',
      currentPoints: 1250,
      totalAccumulatedPoints: 3480,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      status: 'active',
    );
    _status = AuthStatus.authenticated;
    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void refreshPoints(int newPoints) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(currentPoints: newPoints);
      notifyListeners();
    }
  }
}
