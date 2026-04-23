import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class AdminAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  AdminAuthProvider() {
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
      if (user.role != UserRole.admin) {
        await _authService.signOut();
        return AppMessages.noAdminPermission;
      }
      return null; // 成功
    } catch (e) {
      return AppMessages.loginFailedWithDetail(e);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}
