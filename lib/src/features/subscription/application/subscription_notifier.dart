import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_sample/src/core/analytics/analytics_event.dart';
import 'package:flutter_sample/src/core/analytics/analytics_service.dart';
import 'package:flutter_sample/src/core/services/lock_suppression_handler.dart';
import 'package:flutter_sample/src/core/utils/app_lifecycle_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_state.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_notifier.g.dart';

/// サブスクリプション状態（プラン・購入・復元・有効期限・マルチユーザー分離）を管理する Notifier
@Riverpod(keepAlive: true)
class SubscriptionNotifier extends _$SubscriptionNotifier {
  int _authGeneration = 0;

  @override
  Future<SubscriptionState> build() async {
    // ログアウト・アカウント切り替えを検知して世代番号を進め、
    // 実行中の古い購入・復元レスポンスが新アカウントへ混入するのを防ぐ
    ref
      ..listen<String?>(currentUserIdProvider, (previous, next) {
        if (previous != next) {
          _authGeneration++;
        }
      })
      // フォアグラウンド復帰時に有効期限切れを自動再評価する
      ..listen<AppLifecycleState>(appLifecycleProvider, (previous, next) {
        if (next == AppLifecycleState.resumed) {
          unawaited(checkExpiration());
        }
      });

    final userId = ref.watch(currentUserIdProvider);
    final gateway = ref.watch(subscriptionGatewayProvider);
    final clock = ref.watch(clockProvider);

    if (userId == null) {
      return SubscriptionState(
        entitlement: SubscriptionEntitlement.free(isMock: gateway.isMockEngine),
        isMockEngine: gateway.isMockEngine,
      );
    }

    final generation = _authGeneration;
    final products = await gateway.fetchProducts();
    final entitlement = (await gateway.loadEntitlement(userId: userId))
        .normalizeAt(clock());

    if (generation != _authGeneration) {
      return SubscriptionState(
        entitlement: SubscriptionEntitlement.free(isMock: gateway.isMockEngine),
        isMockEngine: gateway.isMockEngine,
      );
    }

    return SubscriptionState(
      products: products,
      entitlement: entitlement,
      isMockEngine: gateway.isMockEngine,
    );
  }

  /// 指定プランの購入を実行する
  Future<SubscriptionPurchaseResult> purchase(SubscriptionPlanId plan) async {
    final current = state.value;
    if (current == null || current.isProcessing) {
      return const SubscriptionPurchaseResult.cancelled();
    }

    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return const SubscriptionPurchaseResult.failed(
        SubscriptionFailureReason.unauthenticated,
      );
    }

    final gateway = ref.read(subscriptionGatewayProvider);
    final runWithLockSuppression = ref.read(lockSuppressionRunnerProvider);
    final clock = ref.read(clockProvider);
    final talker = ref.read(loggerProvider);
    final analytics = ref.read(analyticsServiceProvider);
    final generation = _authGeneration;

    state = AsyncData(current.copyWith(isProcessing: true));

    try {
      // OS決済シート表示中にバックグラウンド誤ロックが発生しないよう抑止する
      final result = await runWithLockSuppression(
        () => gateway.purchase(userId: userId, plan: plan),
      );

      if (!ref.mounted || generation != _authGeneration) {
        return result;
      }

      switch (result) {
        case SubscriptionPurchaseSucceeded(:final entitlement):
          final normalized = entitlement.normalizeAt(clock());
          state = AsyncData(
            current.copyWith(entitlement: normalized, isProcessing: false),
          );
          if (normalized.status == SubscriptionStatus.active) {
            unawaited(
              analytics.logEvent(
                event: AnalyticsEvent.subscriptionPurchased,
                parameters: {
                  'plan': normalized.plan.name,
                  'is_mock': normalized.isMock.toString(),
                },
              ),
            );
          }
          return SubscriptionPurchaseResult.purchased(normalized);

        case SubscriptionPurchaseCancelled():
          talker.info('[SubscriptionNotifier] Purchase cancelled by user.');
          state = AsyncData(current.copyWith(isProcessing: false));
          return result;

        case SubscriptionPurchaseFailed():
          state = AsyncData(current.copyWith(isProcessing: false));
          return result;
      }
    } on Object catch (e, st) {
      talker.handle(e, st, '[SubscriptionNotifier] Unexpected purchase error');
      if (ref.mounted && generation == _authGeneration) {
        state = AsyncData(current.copyWith(isProcessing: false));
      }
      return const SubscriptionPurchaseResult.failed(
        SubscriptionFailureReason.unknown,
      );
    }
  }

  /// 過去の購入履歴を復元する
  Future<SubscriptionRestoreResult> restorePurchases() async {
    final current = state.value;
    if (current == null || current.isProcessing) {
      return const SubscriptionRestoreResult.empty();
    }

    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return const SubscriptionRestoreResult.failed(
        SubscriptionFailureReason.unauthenticated,
      );
    }

    final gateway = ref.read(subscriptionGatewayProvider);
    final runWithLockSuppression = ref.read(lockSuppressionRunnerProvider);
    final clock = ref.read(clockProvider);
    final talker = ref.read(loggerProvider);
    final analytics = ref.read(analyticsServiceProvider);
    final generation = _authGeneration;

    state = AsyncData(current.copyWith(isProcessing: true));

    try {
      final result = await runWithLockSuppression(
        () => gateway.restorePurchases(userId: userId),
      );

      if (!ref.mounted || generation != _authGeneration) {
        return result;
      }

      switch (result) {
        case SubscriptionRestoreSucceeded(:final entitlement):
          final normalized = entitlement.normalizeAt(clock());
          state = AsyncData(
            current.copyWith(entitlement: normalized, isProcessing: false),
          );
          if (normalized.status == SubscriptionStatus.active) {
            unawaited(
              analytics.logEvent(
                event: AnalyticsEvent.subscriptionRestored,
                parameters: {
                  'plan': normalized.plan.name,
                  'is_mock': normalized.isMock.toString(),
                },
              ),
            );
            return SubscriptionRestoreResult.restored(normalized);
          }
          return SubscriptionRestoreResult.expired(normalized);

        case SubscriptionRestoreExpired(:final entitlement):
          state = AsyncData(
            current.copyWith(entitlement: entitlement, isProcessing: false),
          );
          return result;

        case SubscriptionRestoreEmpty():
        case SubscriptionRestoreFailed():
          state = AsyncData(current.copyWith(isProcessing: false));
          return result;
      }
    } on Object catch (e, st) {
      talker.handle(e, st, '[SubscriptionNotifier] Unexpected restore error');
      if (ref.mounted && generation == _authGeneration) {
        state = AsyncData(current.copyWith(isProcessing: false));
      }
      return const SubscriptionRestoreResult.failed(
        SubscriptionFailureReason.unknown,
      );
    }
  }

  /// 現在の利用権を再取得して状態を更新する
  Future<void> refresh() async {
    final userId = ref.read(currentUserIdProvider);
    final gateway = ref.read(subscriptionGatewayProvider);
    final clock = ref.read(clockProvider);
    final generation = _authGeneration;

    if (userId == null) {
      state = AsyncData(
        SubscriptionState(
          entitlement: SubscriptionEntitlement.free(
            isMock: gateway.isMockEngine,
          ),
          isMockEngine: gateway.isMockEngine,
        ),
      );
      return;
    }

    final products = await gateway.fetchProducts();
    final entitlement = (await gateway.loadEntitlement(userId: userId))
        .normalizeAt(clock());

    if (!ref.mounted || generation != _authGeneration) {
      return;
    }

    state = AsyncData(
      SubscriptionState(
        products: products,
        entitlement: entitlement,
        isMockEngine: gateway.isMockEngine,
      ),
    );
  }

  /// 有効期限切れを判定し、切れていればゲートウェイ経由で最新状態へ反映する
  Future<void> checkExpiration() async {
    final current = state.value;
    if (current == null ||
        current.isProcessing ||
        current.entitlement.status != SubscriptionStatus.active) {
      return;
    }

    final now = ref.read(clockProvider)();
    final normalized = current.entitlement.normalizeAt(now);
    if (normalized == current.entitlement) {
      return;
    }

    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return;
    }

    final gateway = ref.read(subscriptionGatewayProvider);
    final generation = _authGeneration;
    final refreshed = (await gateway.loadEntitlement(userId: userId))
        .normalizeAt(now);

    if (!ref.mounted || generation != _authGeneration) {
      return;
    }

    state = AsyncData(current.copyWith(entitlement: refreshed));
  }
}

/// 現在 Pro 機能が有効かどうかを提供する派生プロバイダー
@Riverpod(keepAlive: true)
bool isPro(Ref ref) {
  return ref.watch(subscriptionProvider.select((s) => s.value?.isPro ?? false));
}
