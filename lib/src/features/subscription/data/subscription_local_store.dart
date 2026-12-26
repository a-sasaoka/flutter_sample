import 'dart:convert';

import 'package:flutter_sample/src/app/constants/storage_keys.dart';
import 'package:flutter_sample/src/core/storage/shared_preferences_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'subscription_local_store.g.dart';

/// サブスクリプション状態およびモック設定をユーザーID別に永続化するストア
class SubscriptionLocalStore {
  /// コンストラクタ
  const new({required this._prefs, required this._talker});

  final SharedPreferencesAsync _prefs;
  final Talker _talker;

  String _entitlementKey(String userId) =>
      '${SharedPrefKeys.subscriptionEntitlementPrefix}${userId.trim()}';

  String _mockConfigKey(String userId) =>
      '${SharedPrefKeys.subscriptionMockConfigPrefix}${userId.trim()}';

  /// 指定ユーザーの保存済み利用権を読み込む（破損・未保存時は無料状態を返却）
  Future<SubscriptionEntitlement> loadEntitlement({
    required String userId,
  }) async {
    if (userId.trim().isEmpty) {
      return SubscriptionEntitlement.free();
    }

    final key = _entitlementKey(userId);
    final raw = await _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return SubscriptionEntitlement.free();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Entitlement JSON must be an object.');
      }
      return SubscriptionEntitlement.fromJson(decoded);
    } on Object catch (e, st) {
      _talker.handle(
        e,
        st,
        '[SubscriptionLocalStore] Corrupted entitlement JSON detected. '
        'Resetting key.',
      );
      await _prefs.remove(key);
      return SubscriptionEntitlement.free();
    }
  }

  /// 指定ユーザーの利用権を保存する
  Future<void> saveEntitlement({
    required String userId,
    required SubscriptionEntitlement entitlement,
  }) async {
    if (userId.trim().isEmpty) {
      return;
    }
    final key = _entitlementKey(userId);
    await _prefs.setString(key, jsonEncode(entitlement.toJson()));
  }

  /// 指定ユーザーのモック課金設定を読み込む（破損・未保存時はデフォルトを返却）
  Future<MockBillingConfig> loadMockConfig({required String userId}) async {
    if (userId.trim().isEmpty) {
      return const MockBillingConfig();
    }

    final key = _mockConfigKey(userId);
    final raw = await _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return const MockBillingConfig();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('MockBillingConfig JSON must be object.');
      }
      return MockBillingConfig.fromJson(decoded);
    } on Object catch (e, st) {
      _talker.handle(
        e,
        st,
        '[SubscriptionLocalStore] Corrupted mock config JSON detected. '
        'Resetting key.',
      );
      await _prefs.remove(key);
      return const MockBillingConfig();
    }
  }

  /// 指定ユーザーのモック課金設定を保存する
  Future<void> saveMockConfig({
    required String userId,
    required MockBillingConfig config,
  }) async {
    if (userId.trim().isEmpty) {
      return;
    }
    final key = _mockConfigKey(userId);
    await _prefs.setString(key, jsonEncode(config.toJson()));
  }

  /// 指定ユーザーのサブスクリプション関連ローカルデータを削除する
  Future<void> clearUserData({required String userId}) async {
    if (userId.trim().isEmpty) {
      return;
    }
    await _prefs.remove(_entitlementKey(userId));
    await _prefs.remove(_mockConfigKey(userId));
  }
}

/// [SubscriptionLocalStore] を提供するプロバイダー
@Riverpod(keepAlive: true)
SubscriptionLocalStore subscriptionLocalStore(Ref ref) {
  return SubscriptionLocalStore(
    prefs: ref.watch(sharedPreferencesProvider),
    talker: ref.watch(loggerProvider),
  );
}
