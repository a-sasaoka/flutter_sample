// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_entitlement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SubscriptionEntitlement _$SubscriptionEntitlementFromJson(
  Map<String, dynamic> json,
) => _SubscriptionEntitlement(
  plan:
      $enumDecodeNullable(_$SubscriptionPlanIdEnumMap, json['plan']) ??
      SubscriptionPlanId.free,
  status:
      $enumDecodeNullable(_$SubscriptionStatusEnumMap, json['status']) ??
      SubscriptionStatus.free,
  expiresAt: json['expiresAt'] == null
      ? null
      : DateTime.parse(json['expiresAt'] as String),
  purchasedAt: json['purchasedAt'] == null
      ? null
      : DateTime.parse(json['purchasedAt'] as String),
  autoRenewing: json['autoRenewing'] as bool? ?? false,
  isMock: json['isMock'] as bool? ?? true,
);

Map<String, dynamic> _$SubscriptionEntitlementToJson(
  _SubscriptionEntitlement instance,
) => <String, dynamic>{
  'plan': _$SubscriptionPlanIdEnumMap[instance.plan]!,
  'status': _$SubscriptionStatusEnumMap[instance.status]!,
  'expiresAt': instance.expiresAt?.toIso8601String(),
  'purchasedAt': instance.purchasedAt?.toIso8601String(),
  'autoRenewing': instance.autoRenewing,
  'isMock': instance.isMock,
};

const _$SubscriptionPlanIdEnumMap = {
  SubscriptionPlanId.free: 'free',
  SubscriptionPlanId.proMonthly: 'pro_monthly',
  SubscriptionPlanId.proYearly: 'pro_yearly',
};

const _$SubscriptionStatusEnumMap = {
  SubscriptionStatus.free: 'free',
  SubscriptionStatus.active: 'active',
  SubscriptionStatus.expired: 'expired',
};
