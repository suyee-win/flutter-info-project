import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 全ユーザー一覧（Admin専用）
  Stream<List<UserModel>> getAllUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(UserModel.fromFirestore).toList());
  }

  /// ユーザー情報更新（Admin専用）
  Future<void> updateUser(String uid, {String? displayName, UserRole? role, bool? isActive}) async {
    final updates = <String, dynamic>{};
    if (displayName != null) updates['displayName'] = displayName;
    if (role != null) updates['role'] = role.name;
    if (isActive != null) updates['isActive'] = isActive;

    await _firestore.collection('users').doc(uid).update(updates);
  }

  /// ユーザー削除（Admin専用）
  Future<void> deleteUser(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  /// 特定ユーザー取得
  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }
}
