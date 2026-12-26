// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionState {

/// 現在の利用権状態
 SubscriptionEntitlement get entitlement;/// 利用可能な有料プラン商品一覧
 List<SubscriptionProduct> get products;/// 購入または復元処理の実行中フラグ（連打防止用）
 bool get isProcessing;/// モック課金エンジンで動作中かどうか
 bool get isMockEngine;
/// Create a copy of SubscriptionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionStateCopyWith<SubscriptionState> get copyWith => _$SubscriptionStateCopyWithImpl<SubscriptionState>(this as SubscriptionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubscriptionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionState&&(identical(other.entitlement, _this.entitlement) || other.entitlement == _this.entitlement)&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.isProcessing, _this.isProcessing) || other.isProcessing == _this.isProcessing)&&(identical(other.isMockEngine, _this.isMockEngine) || other.isMockEngine == _this.isMockEngine));
}


@override
int get hashCode {
  final _this = this as SubscriptionState;
  return Object.hash(runtimeType,_this.entitlement,const DeepCollectionEquality().hash(_this.products),_this.isProcessing,_this.isMockEngine);
}

@override
String toString() {
  final _this = this as SubscriptionState;
  return 'SubscriptionState(entitlement: ${_this.entitlement}, products: ${_this.products}, isProcessing: ${_this.isProcessing}, isMockEngine: ${_this.isMockEngine})';
}


}

/// @nodoc
abstract mixin class $SubscriptionStateCopyWith<$Res>  {
  factory $SubscriptionStateCopyWith(SubscriptionState value, $Res Function(SubscriptionState) _then) = _$SubscriptionStateCopyWithImpl;
@useResult
$Res call({
 SubscriptionEntitlement entitlement, List<SubscriptionProduct> products, bool isProcessing, bool isMockEngine
});


$SubscriptionEntitlementCopyWith<$Res> get entitlement;

}
/// @nodoc
class _$SubscriptionStateCopyWithImpl<$Res>
    implements $SubscriptionStateCopyWith<$Res> {
  _$SubscriptionStateCopyWithImpl(this._self, this._then);

  final SubscriptionState _self;
  final $Res Function(SubscriptionState) _then;

/// Create a copy of SubscriptionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entitlement = null,Object? products = null,Object? isProcessing = null,Object? isMockEngine = null,}) {
  return _then(SubscriptionState(
entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as SubscriptionEntitlement,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<SubscriptionProduct>,isProcessing: null == isProcessing ? _self.isProcessing : isProcessing // ignore: cast_nullable_to_non_nullable
as bool,isMockEngine: null == isMockEngine ? _self.isMockEngine : isMockEngine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SubscriptionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionEntitlementCopyWith<$Res> get entitlement {
  
  return $SubscriptionEntitlementCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}


/// Adds pattern-matching-related methods to [SubscriptionState].
extension SubscriptionStatePatterns on SubscriptionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionState value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionState value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SubscriptionEntitlement entitlement,  List<SubscriptionProduct> products,  bool isProcessing,  bool isMockEngine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionState() when $default != null:
return $default(_that.entitlement,_that.products,_that.isProcessing,_that.isMockEngine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SubscriptionEntitlement entitlement,  List<SubscriptionProduct> products,  bool isProcessing,  bool isMockEngine)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionState():
return $default(_that.entitlement,_that.products,_that.isProcessing,_that.isMockEngine);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SubscriptionEntitlement entitlement,  List<SubscriptionProduct> products,  bool isProcessing,  bool isMockEngine)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionState() when $default != null:
return $default(_that.entitlement,_that.products,_that.isProcessing,_that.isMockEngine);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionState extends SubscriptionState {
  const _SubscriptionState({required this.entitlement,  List<SubscriptionProduct> products = const <SubscriptionProduct>[], this.isProcessing = false, this.isMockEngine = false}): _products = products,super._();
  

/// 現在の利用権状態
@override final  SubscriptionEntitlement entitlement;
/// 利用可能な有料プラン商品一覧
 final  List<SubscriptionProduct> _products;
/// 利用可能な有料プラン商品一覧
@override@JsonKey() List<SubscriptionProduct> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

/// 購入または復元処理の実行中フラグ（連打防止用）
@override@JsonKey() final  bool isProcessing;
/// モック課金エンジンで動作中かどうか
@override@JsonKey() final  bool isMockEngine;

/// Create a copy of SubscriptionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionStateCopyWith<_SubscriptionState> get copyWith => __$SubscriptionStateCopyWithImpl<_SubscriptionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionState&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement)&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.isProcessing, isProcessing) || other.isProcessing == isProcessing)&&(identical(other.isMockEngine, isMockEngine) || other.isMockEngine == isMockEngine));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entitlement,const DeepCollectionEquality().hash(_products),isProcessing,isMockEngine);
}

@override
String toString() {
    return 'SubscriptionState(entitlement: $entitlement, products: $products, isProcessing: $isProcessing, isMockEngine: $isMockEngine)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionStateCopyWith<$Res> implements $SubscriptionStateCopyWith<$Res> {
  factory _$SubscriptionStateCopyWith(_SubscriptionState value, $Res Function(_SubscriptionState) _then) = __$SubscriptionStateCopyWithImpl;
@override @useResult
$Res call({
 SubscriptionEntitlement entitlement, List<SubscriptionProduct> products, bool isProcessing, bool isMockEngine
});


@override $SubscriptionEntitlementCopyWith<$Res> get entitlement;

}
/// @nodoc
class __$SubscriptionStateCopyWithImpl<$Res>
    implements _$SubscriptionStateCopyWith<$Res> {
  __$SubscriptionStateCopyWithImpl(this._self, this._then);

  final _SubscriptionState _self;
  final $Res Function(_SubscriptionState) _then;

/// Create a copy of SubscriptionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entitlement = null,Object? products = null,Object? isProcessing = null,Object? isMockEngine = null,}) {
  return _then(_SubscriptionState(
entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as SubscriptionEntitlement,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<SubscriptionProduct>,isProcessing: null == isProcessing ? _self.isProcessing : isProcessing // ignore: cast_nullable_to_non_nullable
as bool,isMockEngine: null == isMockEngine ? _self.isMockEngine : isMockEngine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SubscriptionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionEntitlementCopyWith<$Res> get entitlement {
  
  return $SubscriptionEntitlementCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}

// dart format on
