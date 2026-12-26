// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionPurchaseResult {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPurchaseResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SubscriptionPurchaseResult()';
}


}

/// @nodoc
class $SubscriptionPurchaseResultCopyWith<$Res>  {
$SubscriptionPurchaseResultCopyWith(SubscriptionPurchaseResult _, $Res Function(SubscriptionPurchaseResult) __);
}


/// Adds pattern-matching-related methods to [SubscriptionPurchaseResult].
extension SubscriptionPurchaseResultPatterns on SubscriptionPurchaseResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SubscriptionPurchaseSucceeded value)?  purchased,TResult Function( SubscriptionPurchaseCancelled value)?  cancelled,TResult Function( SubscriptionPurchaseSuperseded value)?  superseded,TResult Function( SubscriptionPurchaseFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SubscriptionPurchaseSucceeded() when purchased != null:
return purchased(_that);case SubscriptionPurchaseCancelled() when cancelled != null:
return cancelled(_that);case SubscriptionPurchaseSuperseded() when superseded != null:
return superseded(_that);case SubscriptionPurchaseFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SubscriptionPurchaseSucceeded value)  purchased,required TResult Function( SubscriptionPurchaseCancelled value)  cancelled,required TResult Function( SubscriptionPurchaseSuperseded value)  superseded,required TResult Function( SubscriptionPurchaseFailed value)  failed,}){
final _that = this;
switch (_that) {
case SubscriptionPurchaseSucceeded():
return purchased(_that);case SubscriptionPurchaseCancelled():
return cancelled(_that);case SubscriptionPurchaseSuperseded():
return superseded(_that);case SubscriptionPurchaseFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SubscriptionPurchaseSucceeded value)?  purchased,TResult? Function( SubscriptionPurchaseCancelled value)?  cancelled,TResult? Function( SubscriptionPurchaseSuperseded value)?  superseded,TResult? Function( SubscriptionPurchaseFailed value)?  failed,}){
final _that = this;
switch (_that) {
case SubscriptionPurchaseSucceeded() when purchased != null:
return purchased(_that);case SubscriptionPurchaseCancelled() when cancelled != null:
return cancelled(_that);case SubscriptionPurchaseSuperseded() when superseded != null:
return superseded(_that);case SubscriptionPurchaseFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SubscriptionEntitlement entitlement)?  purchased,TResult Function()?  cancelled,TResult Function()?  superseded,TResult Function( SubscriptionFailureReason reason)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SubscriptionPurchaseSucceeded() when purchased != null:
return purchased(_that.entitlement);case SubscriptionPurchaseCancelled() when cancelled != null:
return cancelled();case SubscriptionPurchaseSuperseded() when superseded != null:
return superseded();case SubscriptionPurchaseFailed() when failed != null:
return failed(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SubscriptionEntitlement entitlement)  purchased,required TResult Function()  cancelled,required TResult Function()  superseded,required TResult Function( SubscriptionFailureReason reason)  failed,}) {final _that = this;
switch (_that) {
case SubscriptionPurchaseSucceeded():
return purchased(_that.entitlement);case SubscriptionPurchaseCancelled():
return cancelled();case SubscriptionPurchaseSuperseded():
return superseded();case SubscriptionPurchaseFailed():
return failed(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SubscriptionEntitlement entitlement)?  purchased,TResult? Function()?  cancelled,TResult? Function()?  superseded,TResult? Function( SubscriptionFailureReason reason)?  failed,}) {final _that = this;
switch (_that) {
case SubscriptionPurchaseSucceeded() when purchased != null:
return purchased(_that.entitlement);case SubscriptionPurchaseCancelled() when cancelled != null:
return cancelled();case SubscriptionPurchaseSuperseded() when superseded != null:
return superseded();case SubscriptionPurchaseFailed() when failed != null:
return failed(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class SubscriptionPurchaseSucceeded implements SubscriptionPurchaseResult {
  const SubscriptionPurchaseSucceeded(this.entitlement);
  

 final  SubscriptionEntitlement entitlement;

/// Create a copy of SubscriptionPurchaseResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionPurchaseSucceededCopyWith<SubscriptionPurchaseSucceeded> get copyWith => _$SubscriptionPurchaseSucceededCopyWithImpl<SubscriptionPurchaseSucceeded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPurchaseSucceeded&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entitlement);
}

@override
String toString() {
    return 'SubscriptionPurchaseResult.purchased(entitlement: $entitlement)';
}


}

/// @nodoc
abstract mixin class $SubscriptionPurchaseSucceededCopyWith<$Res> implements $SubscriptionPurchaseResultCopyWith<$Res> {
  factory $SubscriptionPurchaseSucceededCopyWith(SubscriptionPurchaseSucceeded value, $Res Function(SubscriptionPurchaseSucceeded) _then) = _$SubscriptionPurchaseSucceededCopyWithImpl;
@useResult
$Res call({
 SubscriptionEntitlement entitlement
});


$SubscriptionEntitlementCopyWith<$Res> get entitlement;

}
/// @nodoc
class _$SubscriptionPurchaseSucceededCopyWithImpl<$Res>
    implements $SubscriptionPurchaseSucceededCopyWith<$Res> {
  _$SubscriptionPurchaseSucceededCopyWithImpl(this._self, this._then);

  final SubscriptionPurchaseSucceeded _self;
  final $Res Function(SubscriptionPurchaseSucceeded) _then;

/// Create a copy of SubscriptionPurchaseResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? entitlement = null,}) {
  return _then(SubscriptionPurchaseSucceeded(
null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as SubscriptionEntitlement,
  ));
}

/// Create a copy of SubscriptionPurchaseResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionEntitlementCopyWith<$Res> get entitlement {
  
  return $SubscriptionEntitlementCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}

/// @nodoc


class SubscriptionPurchaseCancelled implements SubscriptionPurchaseResult {
  const SubscriptionPurchaseCancelled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPurchaseCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SubscriptionPurchaseResult.cancelled()';
}


}




/// @nodoc


class SubscriptionPurchaseSuperseded implements SubscriptionPurchaseResult {
  const SubscriptionPurchaseSuperseded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPurchaseSuperseded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SubscriptionPurchaseResult.superseded()';
}


}




/// @nodoc


class SubscriptionPurchaseFailed implements SubscriptionPurchaseResult {
  const SubscriptionPurchaseFailed(this.reason);
  

 final  SubscriptionFailureReason reason;

/// Create a copy of SubscriptionPurchaseResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionPurchaseFailedCopyWith<SubscriptionPurchaseFailed> get copyWith => _$SubscriptionPurchaseFailedCopyWithImpl<SubscriptionPurchaseFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionPurchaseFailed&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'SubscriptionPurchaseResult.failed(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $SubscriptionPurchaseFailedCopyWith<$Res> implements $SubscriptionPurchaseResultCopyWith<$Res> {
  factory $SubscriptionPurchaseFailedCopyWith(SubscriptionPurchaseFailed value, $Res Function(SubscriptionPurchaseFailed) _then) = _$SubscriptionPurchaseFailedCopyWithImpl;
@useResult
$Res call({
 SubscriptionFailureReason reason
});




}
/// @nodoc
class _$SubscriptionPurchaseFailedCopyWithImpl<$Res>
    implements $SubscriptionPurchaseFailedCopyWith<$Res> {
  _$SubscriptionPurchaseFailedCopyWithImpl(this._self, this._then);

  final SubscriptionPurchaseFailed _self;
  final $Res Function(SubscriptionPurchaseFailed) _then;

/// Create a copy of SubscriptionPurchaseResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(SubscriptionPurchaseFailed(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SubscriptionFailureReason,
  ));
}


}

/// @nodoc
mixin _$SubscriptionRestoreResult {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionRestoreResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SubscriptionRestoreResult()';
}


}

/// @nodoc
class $SubscriptionRestoreResultCopyWith<$Res>  {
$SubscriptionRestoreResultCopyWith(SubscriptionRestoreResult _, $Res Function(SubscriptionRestoreResult) __);
}


/// Adds pattern-matching-related methods to [SubscriptionRestoreResult].
extension SubscriptionRestoreResultPatterns on SubscriptionRestoreResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SubscriptionRestoreSucceeded value)?  restored,TResult Function( SubscriptionRestoreExpired value)?  expired,TResult Function( SubscriptionRestoreEmpty value)?  empty,TResult Function( SubscriptionRestoreSuperseded value)?  superseded,TResult Function( SubscriptionRestoreFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SubscriptionRestoreSucceeded() when restored != null:
return restored(_that);case SubscriptionRestoreExpired() when expired != null:
return expired(_that);case SubscriptionRestoreEmpty() when empty != null:
return empty(_that);case SubscriptionRestoreSuperseded() when superseded != null:
return superseded(_that);case SubscriptionRestoreFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SubscriptionRestoreSucceeded value)  restored,required TResult Function( SubscriptionRestoreExpired value)  expired,required TResult Function( SubscriptionRestoreEmpty value)  empty,required TResult Function( SubscriptionRestoreSuperseded value)  superseded,required TResult Function( SubscriptionRestoreFailed value)  failed,}){
final _that = this;
switch (_that) {
case SubscriptionRestoreSucceeded():
return restored(_that);case SubscriptionRestoreExpired():
return expired(_that);case SubscriptionRestoreEmpty():
return empty(_that);case SubscriptionRestoreSuperseded():
return superseded(_that);case SubscriptionRestoreFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SubscriptionRestoreSucceeded value)?  restored,TResult? Function( SubscriptionRestoreExpired value)?  expired,TResult? Function( SubscriptionRestoreEmpty value)?  empty,TResult? Function( SubscriptionRestoreSuperseded value)?  superseded,TResult? Function( SubscriptionRestoreFailed value)?  failed,}){
final _that = this;
switch (_that) {
case SubscriptionRestoreSucceeded() when restored != null:
return restored(_that);case SubscriptionRestoreExpired() when expired != null:
return expired(_that);case SubscriptionRestoreEmpty() when empty != null:
return empty(_that);case SubscriptionRestoreSuperseded() when superseded != null:
return superseded(_that);case SubscriptionRestoreFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SubscriptionEntitlement entitlement)?  restored,TResult Function( SubscriptionEntitlement entitlement)?  expired,TResult Function()?  empty,TResult Function()?  superseded,TResult Function( SubscriptionFailureReason reason)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SubscriptionRestoreSucceeded() when restored != null:
return restored(_that.entitlement);case SubscriptionRestoreExpired() when expired != null:
return expired(_that.entitlement);case SubscriptionRestoreEmpty() when empty != null:
return empty();case SubscriptionRestoreSuperseded() when superseded != null:
return superseded();case SubscriptionRestoreFailed() when failed != null:
return failed(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SubscriptionEntitlement entitlement)  restored,required TResult Function( SubscriptionEntitlement entitlement)  expired,required TResult Function()  empty,required TResult Function()  superseded,required TResult Function( SubscriptionFailureReason reason)  failed,}) {final _that = this;
switch (_that) {
case SubscriptionRestoreSucceeded():
return restored(_that.entitlement);case SubscriptionRestoreExpired():
return expired(_that.entitlement);case SubscriptionRestoreEmpty():
return empty();case SubscriptionRestoreSuperseded():
return superseded();case SubscriptionRestoreFailed():
return failed(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SubscriptionEntitlement entitlement)?  restored,TResult? Function( SubscriptionEntitlement entitlement)?  expired,TResult? Function()?  empty,TResult? Function()?  superseded,TResult? Function( SubscriptionFailureReason reason)?  failed,}) {final _that = this;
switch (_that) {
case SubscriptionRestoreSucceeded() when restored != null:
return restored(_that.entitlement);case SubscriptionRestoreExpired() when expired != null:
return expired(_that.entitlement);case SubscriptionRestoreEmpty() when empty != null:
return empty();case SubscriptionRestoreSuperseded() when superseded != null:
return superseded();case SubscriptionRestoreFailed() when failed != null:
return failed(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class SubscriptionRestoreSucceeded implements SubscriptionRestoreResult {
  const SubscriptionRestoreSucceeded(this.entitlement);
  

 final  SubscriptionEntitlement entitlement;

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionRestoreSucceededCopyWith<SubscriptionRestoreSucceeded> get copyWith => _$SubscriptionRestoreSucceededCopyWithImpl<SubscriptionRestoreSucceeded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionRestoreSucceeded&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entitlement);
}

@override
String toString() {
    return 'SubscriptionRestoreResult.restored(entitlement: $entitlement)';
}


}

/// @nodoc
abstract mixin class $SubscriptionRestoreSucceededCopyWith<$Res> implements $SubscriptionRestoreResultCopyWith<$Res> {
  factory $SubscriptionRestoreSucceededCopyWith(SubscriptionRestoreSucceeded value, $Res Function(SubscriptionRestoreSucceeded) _then) = _$SubscriptionRestoreSucceededCopyWithImpl;
@useResult
$Res call({
 SubscriptionEntitlement entitlement
});


$SubscriptionEntitlementCopyWith<$Res> get entitlement;

}
/// @nodoc
class _$SubscriptionRestoreSucceededCopyWithImpl<$Res>
    implements $SubscriptionRestoreSucceededCopyWith<$Res> {
  _$SubscriptionRestoreSucceededCopyWithImpl(this._self, this._then);

  final SubscriptionRestoreSucceeded _self;
  final $Res Function(SubscriptionRestoreSucceeded) _then;

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? entitlement = null,}) {
  return _then(SubscriptionRestoreSucceeded(
null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as SubscriptionEntitlement,
  ));
}

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionEntitlementCopyWith<$Res> get entitlement {
  
  return $SubscriptionEntitlementCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}

/// @nodoc


class SubscriptionRestoreExpired implements SubscriptionRestoreResult {
  const SubscriptionRestoreExpired(this.entitlement);
  

 final  SubscriptionEntitlement entitlement;

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionRestoreExpiredCopyWith<SubscriptionRestoreExpired> get copyWith => _$SubscriptionRestoreExpiredCopyWithImpl<SubscriptionRestoreExpired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionRestoreExpired&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entitlement);
}

@override
String toString() {
    return 'SubscriptionRestoreResult.expired(entitlement: $entitlement)';
}


}

/// @nodoc
abstract mixin class $SubscriptionRestoreExpiredCopyWith<$Res> implements $SubscriptionRestoreResultCopyWith<$Res> {
  factory $SubscriptionRestoreExpiredCopyWith(SubscriptionRestoreExpired value, $Res Function(SubscriptionRestoreExpired) _then) = _$SubscriptionRestoreExpiredCopyWithImpl;
@useResult
$Res call({
 SubscriptionEntitlement entitlement
});


$SubscriptionEntitlementCopyWith<$Res> get entitlement;

}
/// @nodoc
class _$SubscriptionRestoreExpiredCopyWithImpl<$Res>
    implements $SubscriptionRestoreExpiredCopyWith<$Res> {
  _$SubscriptionRestoreExpiredCopyWithImpl(this._self, this._then);

  final SubscriptionRestoreExpired _self;
  final $Res Function(SubscriptionRestoreExpired) _then;

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? entitlement = null,}) {
  return _then(SubscriptionRestoreExpired(
null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as SubscriptionEntitlement,
  ));
}

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionEntitlementCopyWith<$Res> get entitlement {
  
  return $SubscriptionEntitlementCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}

/// @nodoc


class SubscriptionRestoreEmpty implements SubscriptionRestoreResult {
  const SubscriptionRestoreEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionRestoreEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SubscriptionRestoreResult.empty()';
}


}




/// @nodoc


class SubscriptionRestoreSuperseded implements SubscriptionRestoreResult {
  const SubscriptionRestoreSuperseded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionRestoreSuperseded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SubscriptionRestoreResult.superseded()';
}


}




/// @nodoc


class SubscriptionRestoreFailed implements SubscriptionRestoreResult {
  const SubscriptionRestoreFailed(this.reason);
  

 final  SubscriptionFailureReason reason;

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionRestoreFailedCopyWith<SubscriptionRestoreFailed> get copyWith => _$SubscriptionRestoreFailedCopyWithImpl<SubscriptionRestoreFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionRestoreFailed&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'SubscriptionRestoreResult.failed(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $SubscriptionRestoreFailedCopyWith<$Res> implements $SubscriptionRestoreResultCopyWith<$Res> {
  factory $SubscriptionRestoreFailedCopyWith(SubscriptionRestoreFailed value, $Res Function(SubscriptionRestoreFailed) _then) = _$SubscriptionRestoreFailedCopyWithImpl;
@useResult
$Res call({
 SubscriptionFailureReason reason
});




}
/// @nodoc
class _$SubscriptionRestoreFailedCopyWithImpl<$Res>
    implements $SubscriptionRestoreFailedCopyWith<$Res> {
  _$SubscriptionRestoreFailedCopyWithImpl(this._self, this._then);

  final SubscriptionRestoreFailed _self;
  final $Res Function(SubscriptionRestoreFailed) _then;

/// Create a copy of SubscriptionRestoreResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(SubscriptionRestoreFailed(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SubscriptionFailureReason,
  ));
}


}

// dart format on
