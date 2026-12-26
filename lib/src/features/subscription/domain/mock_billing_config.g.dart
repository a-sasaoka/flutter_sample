// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mock_billing_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MockBillingConfig _$MockBillingConfigFromJson(Map<String, dynamic> json) =>
    _MockBillingConfig(
      purchaseScenario:
          $enumDecodeNullable(
            _$MockBillingScenarioEnumMap,
            json['purchaseScenario'],
          ) ??
          MockBillingScenario.success,
      restoreScenario:
          $enumDecodeNullable(
            _$MockRestoreScenarioEnumMap,
            json['restoreScenario'],
          ) ??
          MockRestoreScenario.followPersisted,
    );

Map<String, dynamic> _$MockBillingConfigToJson(
  _MockBillingConfig instance,
) => <String, dynamic>{
  'purchaseScenario': _$MockBillingScenarioEnumMap[instance.purchaseScenario]!,
  'restoreScenario': _$MockRestoreScenarioEnumMap[instance.restoreScenario]!,
};

const _$MockBillingScenarioEnumMap = {
  MockBillingScenario.success: 'success',
  MockBillingScenario.userCancelled: 'user_cancelled',
  MockBillingScenario.paymentError: 'payment_error',
  MockBillingScenario.expiredImmediately: 'expired_immediately',
};

const _$MockRestoreScenarioEnumMap = {
  MockRestoreScenario.followPersisted: 'follow_persisted',
  MockRestoreScenario.activeProMonthly: 'active_pro_monthly',
  MockRestoreScenario.activeProYearly: 'active_pro_yearly',
  MockRestoreScenario.expiredReceipt: 'expired_receipt',
  MockRestoreScenario.noPurchaseHistory: 'no_purchase_history',
  MockRestoreScenario.restoreError: 'restore_error',
};
