// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_entitlement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubscriptionEntitlement {

/// 契約中または直近のプラン識別子
 SubscriptionPlanId get plan;/// 契約ステータス
 SubscriptionStatus get status;/// 有効期限（UTC保存・画面表示時にローカル時刻へ変換）
 DateTime? get expiresAt;/// 購入日時（UTC保存）
 DateTime? get purchasedAt;/// 自動更新が有効かどうか
 bool get autoRenewing;/// モック課金エンジン由来の状態かどうか
 bool get isMock;
/// Create a copy of SubscriptionEntitlement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionEntitlementCopyWith<SubscriptionEntitlement> get copyWith => _$SubscriptionEntitlementCopyWithImpl<SubscriptionEntitlement>(this as SubscriptionEntitlement, _$identity);

  /// Serializes this SubscriptionEntitlement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubscriptionEntitlement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionEntitlement&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.purchasedAt, _this.purchasedAt) || other.purchasedAt == _this.purchasedAt)&&(identical(other.autoRenewing, _this.autoRenewing) || other.autoRenewing == _this.autoRenewing)&&(identical(other.isMock, _this.isMock) || other.isMock == _this.isMock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubscriptionEntitlement;
  return Object.hash(runtimeType,_this.plan,_this.status,_this.expiresAt,_this.purchasedAt,_this.autoRenewing,_this.isMock);
}

@override
String toString() {
  final _this = this as SubscriptionEntitlement;
  return 'SubscriptionEntitlement(plan: ${_this.plan}, status: ${_this.status}, expiresAt: ${_this.expiresAt}, purchasedAt: ${_this.purchasedAt}, autoRenewing: ${_this.autoRenewing}, isMock: ${_this.isMock})';
}


}

/// @nodoc
abstract mixin class $SubscriptionEntitlementCopyWith<$Res>  {
  factory $SubscriptionEntitlementCopyWith(SubscriptionEntitlement value, $Res Function(SubscriptionEntitlement) _then) = _$SubscriptionEntitlementCopyWithImpl;
@useResult
$Res call({
 SubscriptionPlanId plan, SubscriptionStatus status, DateTime? expiresAt, DateTime? purchasedAt, bool autoRenewing, bool isMock
});




}
/// @nodoc
class _$SubscriptionEntitlementCopyWithImpl<$Res>
    implements $SubscriptionEntitlementCopyWith<$Res> {
  _$SubscriptionEntitlementCopyWithImpl(this._self, this._then);

  final SubscriptionEntitlement _self;
  final $Res Function(SubscriptionEntitlement) _then;

/// Create a copy of SubscriptionEntitlement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plan = null,Object? status = null,Object? expiresAt = freezed,Object? purchasedAt = freezed,Object? autoRenewing = null,Object? isMock = null,}) {
  return _then(SubscriptionEntitlement(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as SubscriptionPlanId,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionStatus,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,purchasedAt: freezed == purchasedAt ? _self.purchasedAt : purchasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,autoRenewing: null == autoRenewing ? _self.autoRenewing : autoRenewing // ignore: cast_nullable_to_non_nullable
as bool,isMock: null == isMock ? _self.isMock : isMock // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionEntitlement].
extension SubscriptionEntitlementPatterns on SubscriptionEntitlement {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionEntitlement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionEntitlement() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionEntitlement value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionEntitlement():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionEntitlement value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionEntitlement() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SubscriptionPlanId plan,  SubscriptionStatus status,  DateTime? expiresAt,  DateTime? purchasedAt,  bool autoRenewing,  bool isMock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionEntitlement() when $default != null:
return $default(_that.plan,_that.status,_that.expiresAt,_that.purchasedAt,_that.autoRenewing,_that.isMock);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SubscriptionPlanId plan,  SubscriptionStatus status,  DateTime? expiresAt,  DateTime? purchasedAt,  bool autoRenewing,  bool isMock)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionEntitlement():
return $default(_that.plan,_that.status,_that.expiresAt,_that.purchasedAt,_that.autoRenewing,_that.isMock);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SubscriptionPlanId plan,  SubscriptionStatus status,  DateTime? expiresAt,  DateTime? purchasedAt,  bool autoRenewing,  bool isMock)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionEntitlement() when $default != null:
return $default(_that.plan,_that.status,_that.expiresAt,_that.purchasedAt,_that.autoRenewing,_that.isMock);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubscriptionEntitlement extends SubscriptionEntitlement {
  const _SubscriptionEntitlement({this.plan = SubscriptionPlanId.free, this.status = SubscriptionStatus.free, this.expiresAt, this.purchasedAt, this.autoRenewing = false, this.isMock = true}): super._();
  factory _SubscriptionEntitlement.fromJson(Map<String, dynamic> json) => _$SubscriptionEntitlementFromJson(json);

/// 契約中または直近のプラン識別子
@override@JsonKey() final  SubscriptionPlanId plan;
/// 契約ステータス
@override@JsonKey() final  SubscriptionStatus status;
/// 有効期限（UTC保存・画面表示時にローカル時刻へ変換）
@override final  DateTime? expiresAt;
/// 購入日時（UTC保存）
@override final  DateTime? purchasedAt;
/// 自動更新が有効かどうか
@override@JsonKey() final  bool autoRenewing;
/// モック課金エンジン由来の状態かどうか
@override@JsonKey() final  bool isMock;

/// Create a copy of SubscriptionEntitlement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionEntitlementCopyWith<_SubscriptionEntitlement> get copyWith => __$SubscriptionEntitlementCopyWithImpl<_SubscriptionEntitlement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionEntitlementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionEntitlement&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.status, status) || other.status == status)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.purchasedAt, purchasedAt) || other.purchasedAt == purchasedAt)&&(identical(other.autoRenewing, autoRenewing) || other.autoRenewing == autoRenewing)&&(identical(other.isMock, isMock) || other.isMock == isMock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,plan,status,expiresAt,purchasedAt,autoRenewing,isMock);
}

@override
String toString() {
    return 'SubscriptionEntitlement(plan: $plan, status: $status, expiresAt: $expiresAt, purchasedAt: $purchasedAt, autoRenewing: $autoRenewing, isMock: $isMock)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionEntitlementCopyWith<$Res> implements $SubscriptionEntitlementCopyWith<$Res> {
  factory _$SubscriptionEntitlementCopyWith(_SubscriptionEntitlement value, $Res Function(_SubscriptionEntitlement) _then) = __$SubscriptionEntitlementCopyWithImpl;
@override @useResult
$Res call({
 SubscriptionPlanId plan, SubscriptionStatus status, DateTime? expiresAt, DateTime? purchasedAt, bool autoRenewing, bool isMock
});




}
/// @nodoc
class __$SubscriptionEntitlementCopyWithImpl<$Res>
    implements _$SubscriptionEntitlementCopyWith<$Res> {
  __$SubscriptionEntitlementCopyWithImpl(this._self, this._then);

  final _SubscriptionEntitlement _self;
  final $Res Function(_SubscriptionEntitlement) _then;

/// Create a copy of SubscriptionEntitlement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plan = null,Object? status = null,Object? expiresAt = freezed,Object? purchasedAt = freezed,Object? autoRenewing = null,Object? isMock = null,}) {
  return _then(_SubscriptionEntitlement(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as SubscriptionPlanId,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionStatus,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,purchasedAt: freezed == purchasedAt ? _self.purchasedAt : purchasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,autoRenewing: null == autoRenewing ? _self.autoRenewing : autoRenewing // ignore: cast_nullable_to_non_nullable
as bool,isMock: null == isMock ? _self.isMock : isMock // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
