import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_result.freezed.dart';

/// 課金・復元処理の失敗理由
enum SubscriptionFailureReason {
  /// 決済エラー（承認失敗・ストア側エラー等）
  paymentError,

  /// ネットワーク通信エラー
  networkError,

  /// 課金エンジン未接続（stg / prod スタブ時）
  notConfigured,

  /// 未ログイン状態
  unauthenticated,

  /// 予期せぬエラー
  unknown,
}

/// 購入操作の結果を表す Union 型
@freezed
sealed class SubscriptionPurchaseResult with _$SubscriptionPurchaseResult {
  /// 購入完了（即期限切れシナリオの場合も結果として [entitlement] を保持）
  const factory purchased(SubscriptionEntitlement entitlement) =
      SubscriptionPurchaseSucceeded;

  /// ユーザーによるキャンセル（エラー扱いしない）
  const factory cancelled() = SubscriptionPurchaseCancelled;

  /// 認証切替・ログアウト等により結果が無効化された状態（UI通知を抑止）
  const factory superseded() = SubscriptionPurchaseSuperseded;

  /// 購入失敗
  const factory failed(SubscriptionFailureReason reason) =
      SubscriptionPurchaseFailed;
}

/// 「購入を復元」操作の結果を表す Union 型
@freezed
sealed class SubscriptionRestoreResult with _$SubscriptionRestoreResult {
  /// 有効な有料プランを復元
  const factory restored(SubscriptionEntitlement entitlement) =
      SubscriptionRestoreSucceeded;

  /// 購入履歴は存在するが有効期限切れ
  const factory expired(SubscriptionEntitlement entitlement) =
      SubscriptionRestoreExpired;

  /// 復元できる購入履歴が存在しない
  const factory empty() = SubscriptionRestoreEmpty;

  /// 認証切替・ログアウト等により結果が無効化された状態（UI通知を抑止）
  const factory superseded() = SubscriptionRestoreSuperseded;

  /// 復元処理失敗
  const factory failed(SubscriptionFailureReason reason) =
      SubscriptionRestoreFailed;
}
