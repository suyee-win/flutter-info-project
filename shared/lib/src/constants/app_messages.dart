/// アプリ全体で使用するメッセージ定数
class AppMessages {
  AppMessages._();

  // --- 認証関連 ---
  static const String userNotFound = 'ユーザーが見つかりません';
  static const String accountDisabled = 'アカウントが無効です。管理者にお問い合わせください。';
  static const String loginFailed = 'ログインに失敗しました';
  static const String loginFailedWithError = 'ログインに失敗しました: ';
  static const String noAdminPermission = '管理者権限がありません';
  static const String pleaseLogin = 'ログインしてください';

  // --- バリデーション ---
  static const String emailRequired = 'メールアドレスを入力してください';
  static const String passwordRequired = 'パスワードを入力してください';

  // --- データ取得エラー ---
  static const String errorPrefix = 'エラー: ';
  static const String errorOccurred = 'エラーが発生しました';
  static const String informationNotFound = '情報が見つかりません';

  // --- 空状態 ---
  static const String noInformations = 'インフォメーションはありません';
  static const String noUsers = 'ユーザーがいません';

  // --- 通知 ---
  static const String notificationConfirm = '確認';

  // --- ダイアログ ---
  static const String cancel = 'キャンセル';
  static const String delete = '削除';
  static const String save = '保存';
  static const String create = '作成';

  /// ユーザー削除確認メッセージ
  static String confirmDeleteUser(String displayName) =>
      '$displayName を削除しますか？';

  /// インフォメーション削除確認メッセージ
  static String confirmDeleteInformation(String title) =>
      '「$title」を削除しますか？';

  /// エラーメッセージ（詳細付き）
  static String errorWithDetail(Object error) => '$errorPrefix$error';

  /// ログイン失敗メッセージ（詳細付き）
  static String loginFailedWithDetail(Object error) =>
      '$loginFailedWithError$error';
}
