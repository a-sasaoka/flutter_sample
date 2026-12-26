// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionProduct {

/// プラン識別子
 SubscriptionPlanId get id;/// ストア側の商品ID（将来の実課金SDK連携時に使用）
 String get storeProductId;/// 課金サイクルの日数（月額: 30日 / 年額: 365日）
 int get billingPeriodDays;/// おすすめプランとして強調表示するかどうか
 bool get isRecommended;
/// Create a copy of SubscriptionProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionProductCopyWith<SubscriptionProduct> get copyWith => _$SubscriptionProductCopyWithImpl<SubscriptionProduct>(this as SubscriptionProduct, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubscriptionProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionProduct&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.storeProductId, _this.storeProductId) || other.storeProductId == _this.storeProductId)&&(identical(other.billingPeriodDays, _this.billingPeriodDays) || other.billingPeriodDays == _this.billingPeriodDays)&&(identical(other.isRecommended, _this.isRecommended) || other.isRecommended == _this.isRecommended));
}


@override
int get hashCode {
  final _this = this as SubscriptionProduct;
  return Object.hash(runtimeType,_this.id,_this.storeProductId,_this.billingPeriodDays,_this.isRecommended);
}

@override
String toString() {
  final _this = this as SubscriptionProduct;
  return 'SubscriptionProduct(id: ${_this.id}, storeProductId: ${_this.storeProductId}, billingPeriodDays: ${_this.billingPeriodDays}, isRecommended: ${_this.isRecommended})';
}


}

/// @nodoc
abstract mixin class $SubscriptionProductCopyWith<$Res>  {
  factory $SubscriptionProductCopyWith(SubscriptionProduct value, $Res Function(SubscriptionProduct) _then) = _$SubscriptionProductCopyWithImpl;
@useResult
$Res call({
 SubscriptionPlanId id, String storeProductId, int billingPeriodDays, bool isRecommended
});




}
/// @nodoc
class _$SubscriptionProductCopyWithImpl<$Res>
    implements $SubscriptionProductCopyWith<$Res> {
  _$SubscriptionProductCopyWithImpl(this._self, this._then);

  final SubscriptionProduct _self;
  final $Res Function(SubscriptionProduct) _then;

/// Create a copy of SubscriptionProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? storeProductId = null,Object? billingPeriodDays = null,Object? isRecommended = null,}) {
  return _then(SubscriptionProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as SubscriptionPlanId,storeProductId: null == storeProductId ? _self.storeProductId : storeProductId // ignore: cast_nullable_to_non_nullable
as String,billingPeriodDays: null == billingPeriodDays ? _self.billingPeriodDays : billingPeriodDays // ignore: cast_nullable_to_non_nullable
as int,isRecommended: null == isRecommended ? _self.isRecommended : isRecommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionProduct].
extension SubscriptionProductPatterns on SubscriptionProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionProduct value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionProduct value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SubscriptionPlanId id,  String storeProductId,  int billingPeriodDays,  bool isRecommended)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionProduct() when $default != null:
return $default(_that.id,_that.storeProductId,_that.billingPeriodDays,_that.isRecommended);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SubscriptionPlanId id,  String storeProductId,  int billingPeriodDays,  bool isRecommended)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionProduct():
return $default(_that.id,_that.storeProductId,_that.billingPeriodDays,_that.isRecommended);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SubscriptionPlanId id,  String storeProductId,  int billingPeriodDays,  bool isRecommended)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionProduct() when $default != null:
return $default(_that.id,_that.storeProductId,_that.billingPeriodDays,_that.isRecommended);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionProduct implements SubscriptionProduct {
  const _SubscriptionProduct({required this.id, required this.storeProductId, required this.billingPeriodDays, this.isRecommended = false});
  

/// プラン識別子
@override final  SubscriptionPlanId id;
/// ストア側の商品ID（将来の実課金SDK連携時に使用）
@override final  String storeProductId;
/// 課金サイクルの日数（月額: 30日 / 年額: 365日）
@override final  int billingPeriodDays;
/// おすすめプランとして強調表示するかどうか
@override@JsonKey() final  bool isRecommended;

/// Create a copy of SubscriptionProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionProductCopyWith<_SubscriptionProduct> get copyWith => __$SubscriptionProductCopyWithImpl<_SubscriptionProduct>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.storeProductId, storeProductId) || other.storeProductId == storeProductId)&&(identical(other.billingPeriodDays, billingPeriodDays) || other.billingPeriodDays == billingPeriodDays)&&(identical(other.isRecommended, isRecommended) || other.isRecommended == isRecommended));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,storeProductId,billingPeriodDays,isRecommended);
}

@override
String toString() {
    return 'SubscriptionProduct(id: $id, storeProductId: $storeProductId, billingPeriodDays: $billingPeriodDays, isRecommended: $isRecommended)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionProductCopyWith<$Res> implements $SubscriptionProductCopyWith<$Res> {
  factory _$SubscriptionProductCopyWith(_SubscriptionProduct value, $Res Function(_SubscriptionProduct) _then) = __$SubscriptionProductCopyWithImpl;
@override @useResult
$Res call({
 SubscriptionPlanId id, String storeProductId, int billingPeriodDays, bool isRecommended
});




}
/// @nodoc
class __$SubscriptionProductCopyWithImpl<$Res>
    implements _$SubscriptionProductCopyWith<$Res> {
  __$SubscriptionProductCopyWithImpl(this._self, this._then);

  final _SubscriptionProduct _self;
  final $Res Function(_SubscriptionProduct) _then;

/// Create a copy of SubscriptionProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? storeProductId = null,Object? billingPeriodDays = null,Object? isRecommended = null,}) {
  return _then(_SubscriptionProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as SubscriptionPlanId,storeProductId: null == storeProductId ? _self.storeProductId : storeProductId // ignore: cast_nullable_to_non_nullable
as String,billingPeriodDays: null == billingPeriodDays ? _self.billingPeriodDays : billingPeriodDays // ignore: cast_nullable_to_non_nullable
as int,isRecommended: null == isRecommended ? _self.isRecommended : isRecommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
