import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_entitlement.freezed.dart';
part 'subscription_entitlement.g.dart';

/// サブスクリプション契約ステータス
enum SubscriptionStatus {
  /// 無料（未加入）
  @JsonValue('free')
  free,

  /// 有効な有料プラン加入中
  @JsonValue('active')
  active,

  /// 有効期限切れ
  @JsonValue('expired')
  expired,
}

/// ユーザーのサブスクリプション利用権（Entitlement）を表す不変モデル
@freezed
sealed class SubscriptionEntitlement with _$SubscriptionEntitlement {
  /// コンストラクタ
  const factory({
    /// 契約中または直近のプラン識別子
    @Default(SubscriptionPlanId.free) SubscriptionPlanId plan,

    /// 契約ステータス
    @Default(SubscriptionStatus.free) SubscriptionStatus status,

    /// 有効期限（UTC保存・画面表示時にローカル時刻へ変換）
    DateTime? expiresAt,

    /// 購入日時（UTC保存）
    DateTime? purchasedAt,

    /// 自動更新が有効かどうか
    @Default(false) bool autoRenewing,

    /// モック課金エンジン由来の状態かどうか
    @Default(true) bool isMock,
  }) = _SubscriptionEntitlement;

  const new _();

  /// 無料状態のデフォルトインスタンスを生成する
  factory free({bool isMock = true}) => SubscriptionEntitlement(isMock: isMock);

  /// JSONマップからインスタンスを生成する
  factory fromJson(Map<String, dynamic> json) =>
      _$SubscriptionEntitlementFromJson(json);

  /// 指定時刻 [now] 時点で Pro 機能が有効かどうかを判定する
  bool isProAt(DateTime now) {
    if (status != SubscriptionStatus.active ||
        plan == SubscriptionPlanId.free) {
      return false;
    }
    final expiry = expiresAt;
    if (expiry == null) {
      return true;
    }
    return expiry.toUtc().isAfter(now.toUtc());
  }

  /// 指定時刻 [now] 時点で有効期限が切れている場合に [SubscriptionStatus.expired] へ正規化する
  SubscriptionEntitlement normalizeAt(DateTime now) {
    if (status != SubscriptionStatus.active) {
      return this;
    }
    final expiry = expiresAt;
    if (expiry != null && !expiry.toUtc().isAfter(now.toUtc())) {
      return copyWith(status: SubscriptionStatus.expired, autoRenewing: false);
    }
    return this;
  }
}
