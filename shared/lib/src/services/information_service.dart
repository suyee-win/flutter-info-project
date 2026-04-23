import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/information_model.dart';

class InformationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 公開済みインフォメーション一覧（ユーザー向け）
  Stream<List<InformationModel>> getPublishedInformations() {
    return _firestore
        .collection('informations')
        .where('isPublished', isEqualTo: true)
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(InformationModel.fromFirestore).toList());
  }

  /// 全インフォメーション一覧（Admin向け）
  Stream<List<InformationModel>> getAllInformations() {
    return _firestore
        .collection('informations')
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(InformationModel.fromFirestore).toList());
  }

  /// インフォメーション作成（Admin専用）
  Future<void> createInformation(InformationModel info) async {
    await _firestore.collection('informations').add(info.toFirestore());
  }

  /// インフォメーション更新（Admin専用）
  Future<void> updateInformation(String id, Map<String, dynamic> data) async {
    await _firestore.collection('informations').doc(id).update(data);
  }

  /// インフォメーション削除（Admin専用）
  Future<void> deleteInformation(String id) async {
    await _firestore.collection('informations').doc(id).delete();
  }

  /// 公開・非公開切り替え（Admin専用）
  Future<void> togglePublish(String id, bool isPublished) async {
    await _firestore.collection('informations').doc(id).update({
      'isPublished': isPublished,
    });
  }
}
