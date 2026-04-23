# Flutter Info App

ユーザー向けインフォメーション配信アプリ（Flutter）

## 構成

```
flutter_info_project/
├── admin_web/          # 管理者用 Flutter Web アプリ
├── user_app/           # ユーザー用 Flutter モバイルアプリ
├── shared/             # 共通モデル・サービスパッケージ
├── firestore.rules     # Firestore セキュリティルール
└── README.md
```

## 機能

### Admin Web（管理者）
- メールアドレス・パスワードでログイン（Admin権限のみ）
- ダッシュボード（ユーザー数・インフォメーション数の概要）
- ユーザー管理（作成・編集・有効/無効・削除）
- インフォメーション管理（作成・編集・公開/非公開・削除）

### User App（ユーザー）
- メールアドレス・パスワードでログイン
- インフォメーション一覧（カテゴリフィルター付き）
- インフォメーション詳細
- プッシュ通知（FCM）

## セットアップ

### 1. Firebase プロジェクト作成

1. [Firebase Console](https://console.firebase.google.com/) でプロジェクトを作成
2. Authentication → メール/パスワード を有効化
3. Firestore Database を作成
4. Cloud Messaging を有効化

### 2. FlutterFire CLI のインストール

```bash
dart pub global activate flutterfire_cli
```

### 3. Firebase 設定ファイルの生成

```bash
# admin_web の設定
cd admin_web
flutterfire configure --platforms=web

# user_app の設定
cd ../user_app
flutterfire configure --platforms=android,ios
```

### 4. 依存パッケージのインストール

```bash
# shared
cd shared && flutter pub get

# admin_web
cd ../admin_web && flutter pub get

# user_app
cd ../user_app && flutter pub get
```

### 5. Firestore セキュリティルールのデプロイ

```bash
firebase deploy --only firestore:rules
```

### 6. 最初の Admin ユーザー作成

Firebase Console → Authentication でユーザーを手動作成後、
Firestore の `users` コレクションに以下のドキュメントを追加：

```json
{
  "email": "admin@example.com",
  "displayName": "管理者",
  "role": "admin",
  "createdAt": <Timestamp>,
  "isActive": true
}
```

ドキュメントIDはFirebase AuthのUIDと一致させてください。

## 実行

```bash
# Admin Web
cd admin_web
flutter run -d chrome

# User App (Android)
cd user_app
flutter run -d android

# User App (iOS)
cd user_app
flutter run -d ios
```

## 技術スタック

| 項目 | 技術 |
|------|------|
| フレームワーク | Flutter 3.x |
| 認証 | Firebase Authentication |
| データベース | Cloud Firestore |
| プッシュ通知 | Firebase Cloud Messaging (FCM) |
| 状態管理 | Provider |
| ルーティング | go_router |

## インフォメーションカテゴリ

- 新着情報 (news)
- メンテナンス (maintenance)
- キャンペーン (campaign)
- その他 (other)

## ユーザー権限

| 権限 | 説明 |
|------|------|
| admin | 全機能利用可能（ユーザー管理・インフォメーション管理） |
| user | インフォメーション閲覧のみ |
