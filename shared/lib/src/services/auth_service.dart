import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// メールアドレス・パスワードでログイン
  Future<UserModel?> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user == null) return null;
    return _getUserModel(credential.user!.uid);
  }

  /// 新規ユーザー作成（Admin専用）
  Future<UserModel> createUser({
    required String email,
    required String password,
    required String displayName,
    UserRole role = UserRole.user,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(displayName);

    final userModel = UserModel(
      uid: user.uid,
      email: email,
      displayName: displayName,
      role: role,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(userModel.toFirestore());

    return userModel;
  }

  /// ログアウト
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Firestoreからユーザー情報取得
  Future<UserModel?> _getUserModel(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  /// 現在のユーザー情報をStreamで取得
  Stream<UserModel?> currentUserStream() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return _getUserModel(user.uid);
    });
  }
}
