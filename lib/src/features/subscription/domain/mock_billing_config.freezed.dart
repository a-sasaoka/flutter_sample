// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mock_billing_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MockBillingConfig {

/// 購入操作時のシミュレーション設定
 MockBillingScenario get purchaseScenario;/// 購入復元操作時のシミュレーション設定
 MockRestoreScenario get restoreScenario;
/// Create a copy of MockBillingConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MockBillingConfigCopyWith<MockBillingConfig> get copyWith => _$MockBillingConfigCopyWithImpl<MockBillingConfig>(this as MockBillingConfig, _$identity);

  /// Serializes this MockBillingConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MockBillingConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MockBillingConfig&&(identical(other.purchaseScenario, _this.purchaseScenario) || other.purchaseScenario == _this.purchaseScenario)&&(identical(other.restoreScenario, _this.restoreScenario) || other.restoreScenario == _this.restoreScenario));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MockBillingConfig;
  return Object.hash(runtimeType,_this.purchaseScenario,_this.restoreScenario);
}

@override
String toString() {
  final _this = this as MockBillingConfig;
  return 'MockBillingConfig(purchaseScenario: ${_this.purchaseScenario}, restoreScenario: ${_this.restoreScenario})';
}


}

/// @nodoc
abstract mixin class $MockBillingConfigCopyWith<$Res>  {
  factory $MockBillingConfigCopyWith(MockBillingConfig value, $Res Function(MockBillingConfig) _then) = _$MockBillingConfigCopyWithImpl;
@useResult
$Res call({
 MockBillingScenario purchaseScenario, MockRestoreScenario restoreScenario
});




}
/// @nodoc
class _$MockBillingConfigCopyWithImpl<$Res>
    implements $MockBillingConfigCopyWith<$Res> {
  _$MockBillingConfigCopyWithImpl(this._self, this._then);

  final MockBillingConfig _self;
  final $Res Function(MockBillingConfig) _then;

/// Create a copy of MockBillingConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? purchaseScenario = null,Object? restoreScenario = null,}) {
  return _then(MockBillingConfig(
purchaseScenario: null == purchaseScenario ? _self.purchaseScenario : purchaseScenario // ignore: cast_nullable_to_non_nullable
as MockBillingScenario,restoreScenario: null == restoreScenario ? _self.restoreScenario : restoreScenario // ignore: cast_nullable_to_non_nullable
as MockRestoreScenario,
  ));
}

}


/// Adds pattern-matching-related methods to [MockBillingConfig].
extension MockBillingConfigPatterns on MockBillingConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MockBillingConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MockBillingConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MockBillingConfig value)  $default,){
final _that = this;
switch (_that) {
case _MockBillingConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MockBillingConfig value)?  $default,){
final _that = this;
switch (_that) {
case _MockBillingConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MockBillingScenario purchaseScenario,  MockRestoreScenario restoreScenario)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MockBillingConfig() when $default != null:
return $default(_that.purchaseScenario,_that.restoreScenario);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MockBillingScenario purchaseScenario,  MockRestoreScenario restoreScenario)  $default,) {final _that = this;
switch (_that) {
case _MockBillingConfig():
return $default(_that.purchaseScenario,_that.restoreScenario);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MockBillingScenario purchaseScenario,  MockRestoreScenario restoreScenario)?  $default,) {final _that = this;
switch (_that) {
case _MockBillingConfig() when $default != null:
return $default(_that.purchaseScenario,_that.restoreScenario);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MockBillingConfig implements MockBillingConfig {
  const _MockBillingConfig({this.purchaseScenario = MockBillingScenario.success, this.restoreScenario = MockRestoreScenario.followPersisted});
  factory _MockBillingConfig.fromJson(Map<String, dynamic> json) => _$MockBillingConfigFromJson(json);

/// 購入操作時のシミュレーション設定
@override@JsonKey() final  MockBillingScenario purchaseScenario;
/// 購入復元操作時のシミュレーション設定
@override@JsonKey() final  MockRestoreScenario restoreScenario;

/// Create a copy of MockBillingConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MockBillingConfigCopyWith<_MockBillingConfig> get copyWith => __$MockBillingConfigCopyWithImpl<_MockBillingConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MockBillingConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MockBillingConfig&&(identical(other.purchaseScenario, purchaseScenario) || other.purchaseScenario == purchaseScenario)&&(identical(other.restoreScenario, restoreScenario) || other.restoreScenario == restoreScenario));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,purchaseScenario,restoreScenario);
}

@override
String toString() {
    return 'MockBillingConfig(purchaseScenario: $purchaseScenario, restoreScenario: $restoreScenario)';
}


}

/// @nodoc
abstract mixin class _$MockBillingConfigCopyWith<$Res> implements $MockBillingConfigCopyWith<$Res> {
  factory _$MockBillingConfigCopyWith(_MockBillingConfig value, $Res Function(_MockBillingConfig) _then) = __$MockBillingConfigCopyWithImpl;
@override @useResult
$Res call({
 MockBillingScenario purchaseScenario, MockRestoreScenario restoreScenario
});




}
/// @nodoc
class __$MockBillingConfigCopyWithImpl<$Res>
    implements _$MockBillingConfigCopyWith<$Res> {
  __$MockBillingConfigCopyWithImpl(this._self, this._then);

  final _MockBillingConfig _self;
  final $Res Function(_MockBillingConfig) _then;

/// Create a copy of MockBillingConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? purchaseScenario = null,Object? restoreScenario = null,}) {
  return _then(_MockBillingConfig(
purchaseScenario: null == purchaseScenario ? _self.purchaseScenario : purchaseScenario // ignore: cast_nullable_to_non_nullable
as MockBillingScenario,restoreScenario: null == restoreScenario ? _self.restoreScenario : restoreScenario // ignore: cast_nullable_to_non_nullable
as MockRestoreScenario,
  ));
}


}

// dart format on
