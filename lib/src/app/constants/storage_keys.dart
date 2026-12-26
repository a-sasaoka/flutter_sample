import 'package:flutter/foundation.dart';

/// 🔐 SecureStorage（暗号化ストレージ）の保存キー一覧
@immutable
abstract final class SecureStorageKeys {
  /// 認証用アクセストークン
  static const accessToken = 'access_token';

  /// 認証用リフレッシュトークン
  static const refreshToken = 'refresh_token';

  /// 独自認証のログイン中ユーザーID
  static const customUserId = 'custom_user_id';

  /// 独自認証のログイン中メールアドレス
  static const customUserEmail = 'custom_user_email';

  /// アプリロック用パスコード
  static const appLockPasscode = 'app_lock_passcode';

  /// アプリロック用生体認証有効フラグ
  static const appLockBiometricEnabled = 'app_lock_biometric_enabled';

  /// アプリロック用失敗回数
  static const appLockFailedAttempts = 'app_lock_failed_attempts';

  /// アプリロック用一時ロックアウト終了日時
  static const appLockLockoutUntil = 'app_lock_lockout_until';
}

/// 💾 SharedPreferences（標準ローカルストレージ）の保存キー一覧
@immutable
abstract final class SharedPrefKeys {
  /// テーマ設定 (system / light / dark)
  static const themeMode = 'theme_mode';

  /// ロケール言語設定 (ja / en)
  static const localeCode = 'locale_key';

  /// オンボーディング表示完了フラグ
  static const onboardingCompleted = 'onboarding_completed';

  /// テーマカラー設定 (FlexSchemeのname)
  static const themeScheme = 'theme_scheme';

  /// 文字サイズ倍率設定 (small / normal / large)
  static const textScale = 'text_scale';

  /// サブスクリプション権利状態プレフィックス（末尾にユーザーIDを付与）
  static const subscriptionEntitlementPrefix = 'subscription_entitlement_';

  /// サブスクリプションモック設定プレフィックス（末尾にユーザーIDを付与）
  static const subscriptionMockConfigPrefix = 'subscription_mock_config_';
}
