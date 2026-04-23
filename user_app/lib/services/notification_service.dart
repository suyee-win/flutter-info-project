import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared/shared.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize(BuildContext context) async {
    // 通知許可リクエスト
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // FCMトークン取得（サーバーへの送信に使用）
      final token = await _messaging.getToken();
      debugPrint('FCM Token: $token');
      // Firestoreのユーザードキュメントにトークンを保存する
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (token != null && uid != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .update({'fcmToken': token});
      }

      // フォアグラウンド通知ハンドラ
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (context.mounted) {
          _showInAppNotification(context, message);
        }
      });

      // 通知タップでアプリ起動時のハンドラ
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('通知からアプリ起動: ${message.data}');
        // 通知データにinformationIdがあれば詳細画面へ遷移
        final informationId = message.data['informationId'];
        if (informationId != null && context.mounted) {
          // go_routerを使って詳細画面へ遷移
          // ignore: use_build_context_synchronously
          Navigator.of(context).pushNamed('/information/$informationId');
        }
      });
    }
  }

  void _showInAppNotification(BuildContext context, RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notification.title ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (notification.body != null)
              Text(notification.body!),
          ],
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: AppMessages.notificationConfirm,
          onPressed: () {},
        ),
      ),
    );
  }
}
