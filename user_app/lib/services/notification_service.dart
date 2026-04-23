import 'package:flutter/material.dart';
// firebase_messagingは後で有効化（BoringSSL-GRPCのダウンロード問題のため一時無効）
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:shared/shared.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize(BuildContext context) async {
    // TODO: firebase_messagingを有効化後に実装を復元する
    debugPrint('NotificationService: 一時的に無効化中');
  }
}
