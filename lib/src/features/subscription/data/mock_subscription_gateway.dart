import 'dart:async';

import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_local_store.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// `local` / `dev` 環境およびシミュレーター向けのローカルモック課金エンジン
///
/// Apple Developer Program や外部ダッシュボード契約なしで、購入成功・キャンセル・
/// 決済エラー・有効期限切れ・購入復元をすべて再現できます。
class MockSubscriptionGateway implements SubscriptionGateway {
  /// コンストラクタ
  new({
    required this._localStore,
    required this._clock,
    required this._talker,
    this.simulatedDelay = const Duration(milliseconds: 300),
  });

  final SubscriptionLocalStore _localStore;
  final DateTime Function() _clock;
  final Talker _talker;

  /// 購入・復元時の擬似待機時間（テストでは [Duration.zero] を注入可能）
  final Duration simulatedDelay;

  /// ユーザーIDごとの書き込み世代（退会削除時にインクリメントして進行中書込を無効化）
  final Map<String, int> _userWriteEpochs = <String, int>{};

  /// ユーザーIDごとの読み書き・削除直列化キュー
  final Map<String, Future<void>> _userQueues = <String, Future<void>>{};

  int _epochFor(String userId) => _userWriteEpochs[userId.trim()] ?? 0;

  Future<T> _runQueued<T>(String userId, Future<T> Function() action) {
    final key = userId.trim();
    final previous = _userQueues[key] ?? Future<void>.value();
    final next = previous.then((_) => action());
    final tail = next.then<void>((_) {}, onError: (Object _) {});
    _userQueues[key] = tail;
    return next.whenComplete(() {
      if (identical(_userQueues[key], tail)) {
        unawaited(_userQueues.remove(key));
      }
    });
  }

  @override
  bool get isMockEngine => true;

  @override
  Future<List<SubscriptionProduct>> fetchProducts() async {
    return subscriptionProductCatalog;
  }

  @override
  Future<SubscriptionEntitlement> loadEntitlement({required String userId}) {
    final startEpoch = _epochFor(userId);
    return _runQueued(userId, () async {
      final stored = await _localStore.loadEntitlement(userId: userId);
      final normalized = stored.normalizeAt(_clock());
      if (normalized != stored && _epochFor(userId) == startEpoch) {
        await _localStore.saveEntitlement(
          userId: userId,
          entitlement: normalized,
        );
        _talker.info(
          '[MockSubscriptionGateway] Entitlement auto-expired for plan '
          '${normalized.plan.name}.',
        );
      }
      return normalized;
    });
  }

  @override
  Future<SubscriptionPurchaseResult> purchase({
    required String userId,
    required SubscriptionPlanId plan,
  }) async {
    if (plan == SubscriptionPlanId.free) {
      return const SubscriptionPurchaseResult.failed(
        SubscriptionFailureReason.unknown,
      );
    }

    final startEpoch = _epochFor(userId);
    await _waitSimulatedLatency();

    return await _runQueued(userId, () async {
      if (_epochFor(userId) != startEpoch) {
        return const SubscriptionPurchaseResult.superseded();
      }
      final config = await _localStore.loadMockConfig(userId: userId);
      if (_epochFor(userId) != startEpoch) {
        return const SubscriptionPurchaseResult.superseded();
      }
      final nowUtc = _clock().toUtc();

      switch (config.purchaseScenario) {
        case MockBillingScenario.success:
          final entitlement = _buildActiveEntitlement(
            plan: plan,
            nowUtc: nowUtc,
          );
          await _localStore.saveEntitlement(
            userId: userId,
            entitlement: entitlement,
          );
          _talker.info(
            '[MockSubscriptionGateway] Mock purchase succeeded: ${plan.name}',
          );
          return SubscriptionPurchaseResult.purchased(entitlement);

        case MockBillingScenario.userCancelled:
          _talker.info(
            '[MockSubscriptionGateway] Mock purchase cancelled by user.',
          );
          return const SubscriptionPurchaseResult.cancelled();

        case MockBillingScenario.paymentError:
          _talker.warning(
            '[MockSubscriptionGateway] Mock payment error simulated.',
          );
          return const SubscriptionPurchaseResult.failed(
            SubscriptionFailureReason.paymentError,
          );

        case MockBillingScenario.expiredImmediately:
          final expired = _buildExpiredEntitlement(plan: plan, nowUtc: nowUtc);
          await _localStore.saveEntitlement(
            userId: userId,
            entitlement: expired,
          );
          _talker.info(
            '[MockSubscriptionGateway] Mock purchase stored as expired: '
            '${plan.name}',
          );
          return SubscriptionPurchaseResult.purchased(expired);
      }
    });
  }

  @override
  Future<SubscriptionRestoreResult> restorePurchases({
    required String userId,
  }) async {
    final startEpoch = _epochFor(userId);
    await _waitSimulatedLatency();

    return await _runQueued(userId, () async {
      if (_epochFor(userId) != startEpoch) {
        return const SubscriptionRestoreResult.superseded();
      }
      final config = await _localStore.loadMockConfig(userId: userId);
      if (_epochFor(userId) != startEpoch) {
        return const SubscriptionRestoreResult.superseded();
      }
      final nowUtc = _clock().toUtc();

      switch (config.restoreScenario) {
        case MockRestoreScenario.followPersisted:
          final stored = await _localStore.loadEntitlement(userId: userId);
          final normalized = stored.normalizeAt(nowUtc);
          if (normalized != stored && _epochFor(userId) == startEpoch) {
            await _localStore.saveEntitlement(
              userId: userId,
              entitlement: normalized,
            );
          }
          return switch (normalized.status) {
            SubscriptionStatus.active => SubscriptionRestoreResult.restored(
              normalized,
            ),
            SubscriptionStatus.expired => SubscriptionRestoreResult.expired(
              normalized,
            ),
            SubscriptionStatus.free => const SubscriptionRestoreResult.empty(),
          };

        case MockRestoreScenario.activeProMonthly:
          final active = _buildActiveEntitlement(
            plan: SubscriptionPlanId.proMonthly,
            nowUtc: nowUtc,
          );
          await _localStore.saveEntitlement(
            userId: userId,
            entitlement: active,
          );
          return SubscriptionRestoreResult.restored(active);

        case MockRestoreScenario.activeProYearly:
          final active = _buildActiveEntitlement(
            plan: SubscriptionPlanId.proYearly,
            nowUtc: nowUtc,
          );
          await _localStore.saveEntitlement(
            userId: userId,
            entitlement: active,
          );
          return SubscriptionRestoreResult.restored(active);

        case MockRestoreScenario.expiredReceipt:
          final expired = _buildExpiredEntitlement(
            plan: SubscriptionPlanId.proMonthly,
            nowUtc: nowUtc,
          );
          await _localStore.saveEntitlement(
            userId: userId,
            entitlement: expired,
          );
          return SubscriptionRestoreResult.expired(expired);

        case MockRestoreScenario.noPurchaseHistory:
          return const SubscriptionRestoreResult.empty();

        case MockRestoreScenario.restoreError:
          _talker.warning(
            '[MockSubscriptionGateway] Mock restore error simulated.',
          );
          return const SubscriptionRestoreResult.failed(
            SubscriptionFailureReason.paymentError,
          );
      }
    });
  }

  @override
  Future<void> clearUserData({required String userId}) {
    final key = userId.trim();
    // 進行中の購入・復元・保存・期限正規化を先に無効化し、
    // 既に開始済みの書き込み完了後に削除を実行してデータ再作成を防ぐ
    _userWriteEpochs[key] = _epochFor(key) + 1;
    return _runQueued(key, () => _localStore.clearUserData(userId: key));
  }

  /// DevTools 用: 現在のモック課金設定を読み込む
  Future<MockBillingConfig> loadMockConfig({required String userId}) {
    return _runQueued(userId, () => _localStore.loadMockConfig(userId: userId));
  }

  /// DevTools 用: モック課金設定を保存する
  Future<void> saveMockConfig({
    required String userId,
    required MockBillingConfig config,
  }) {
    final startEpoch = _epochFor(userId);
    return _runQueued(userId, () async {
      if (_epochFor(userId) != startEpoch) {
        return;
      }
      await _localStore.saveMockConfig(userId: userId, config: config);
    });
  }

  /// DevTools 用: モック課金設定を原子的に読み込んで更新・保存する
  ///
  /// 退会削除（[clearUserData]）が待機前または読込中に割り込んだ場合は
  /// 保存を行わず `null` を返してデータ再作成を防ぎます。
  Future<MockBillingConfig?> updateMockConfig({
    required String userId,
    required MockBillingConfig Function(MockBillingConfig current) transform,
  }) {
    final startEpoch = _epochFor(userId);
    return _runQueued(userId, () async {
      if (_epochFor(userId) != startEpoch) {
        return null;
      }
      final latest = await _localStore.loadMockConfig(userId: userId);
      if (_epochFor(userId) != startEpoch) {
        return null;
      }
      final updated = transform(latest);
      await _localStore.saveMockConfig(userId: userId, config: updated);
      return updated;
    });
  }

  /// DevTools 用: 任意の利用権状態を直接保存する
  Future<void> applyEntitlementOverride({
    required String userId,
    required SubscriptionEntitlement entitlement,
  }) {
    final startEpoch = _epochFor(userId);
    return _runQueued(userId, () async {
      if (_epochFor(userId) != startEpoch) {
        return;
      }
      await _localStore.saveEntitlement(
        userId: userId,
        entitlement: entitlement,
      );
    });
  }

  /// 指定プランで有効状態のモック利用権を生成する
  SubscriptionEntitlement buildActiveEntitlement({
    required SubscriptionPlanId plan,
  }) => _buildActiveEntitlement(plan: plan, nowUtc: _clock().toUtc());

  /// 指定プランで期限切れ状態のモック利用権を生成する
  SubscriptionEntitlement buildExpiredEntitlement({
    required SubscriptionPlanId plan,
  }) => _buildExpiredEntitlement(plan: plan, nowUtc: _clock().toUtc());

  SubscriptionEntitlement _buildActiveEntitlement({
    required SubscriptionPlanId plan,
    required DateTime nowUtc,
  }) {
    final days = _billingPeriodDaysFor(plan);
    return SubscriptionEntitlement(
      plan: plan,
      status: SubscriptionStatus.active,
      purchasedAt: nowUtc,
      expiresAt: nowUtc.add(Duration(days: days)),
      autoRenewing: true,
    );
  }

  SubscriptionEntitlement _buildExpiredEntitlement({
    required SubscriptionPlanId plan,
    required DateTime nowUtc,
  }) {
    final days = _billingPeriodDaysFor(plan);
    final expiredAt = nowUtc.subtract(const Duration(minutes: 1));
    return SubscriptionEntitlement(
      plan: plan,
      status: SubscriptionStatus.expired,
      purchasedAt: expiredAt.subtract(Duration(days: days)),
      expiresAt: expiredAt,
    );
  }

  int _billingPeriodDaysFor(SubscriptionPlanId plan) {
    for (final product in subscriptionProductCatalog) {
      if (product.id == plan) {
        return product.billingPeriodDays;
      }
    }
    return 30;
  }

  Future<void> _waitSimulatedLatency() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }
}
