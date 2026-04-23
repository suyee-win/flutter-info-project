import 'package:cloud_firestore/cloud_firestore.dart';

enum InformationCategory { news, maintenance, campaign, other }

class InformationModel {
  final String id;
  final String title;
  final String body;
  final InformationCategory category;
  final DateTime publishedAt;
  final DateTime? expiresAt;
  final bool isPublished;
  final String createdByUid;
  final String? imageUrl;

  InformationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.publishedAt,
    this.expiresAt,
    this.isPublished = false,
    required this.createdByUid,
    this.imageUrl,
  });

  factory InformationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InformationModel(
      id: doc.id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      category: InformationCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => InformationCategory.other,
      ),
      publishedAt: (data['publishedAt'] as Timestamp).toDate(),
      expiresAt: data['expiresAt'] != null
          ? (data['expiresAt'] as Timestamp).toDate()
          : null,
      isPublished: data['isPublished'] ?? false,
      createdByUid: data['createdByUid'] ?? '',
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'body': body,
      'category': category.name,
      'publishedAt': Timestamp.fromDate(publishedAt),
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
      'isPublished': isPublished,
      'createdByUid': createdByUid,
      'imageUrl': imageUrl,
    };
  }

  String get categoryLabel {
    switch (category) {
      case InformationCategory.news:
        return '新着情報';
      case InformationCategory.maintenance:
        return 'メンテナンス';
      case InformationCategory.campaign:
        return 'キャンペーン';
      case InformationCategory.other:
        return 'その他';
    }
  }
}
