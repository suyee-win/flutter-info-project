import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class UserAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  UserAuthProvider() {
    _authService.currentUserStream().listen((user) {
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<String?> signIn(String email, String password) async {
    try {
      final user = await _authService.signInWithEmail(email, password);
      if (user == null) return AppMessages.userNotFound;
      if (!user.isActive) {
        await _authService.signOut();
        return AppMessages.accountDisabled;
      }
      return null;
    } catch (e) {
      return AppMessages.loginFailed;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}
