// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_document_scan_section.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiScanState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiScanState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AiScanState()';
}


}

/// @nodoc
class $AiScanStateCopyWith<$Res>  {
$AiScanStateCopyWith(AiScanState _, $Res Function(AiScanState) __);
}


/// Adds pattern-matching-related methods to [AiScanState].
extension AiScanStatePatterns on AiScanState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AiScanStateIdle value)?  idle,TResult Function( AiScanStateAnalyzing value)?  analyzing,TResult Function( AiScanStateCompleted value)?  completed,TResult Function( AiScanStateError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AiScanStateIdle() when idle != null:
return idle(_that);case AiScanStateAnalyzing() when analyzing != null:
return analyzing(_that);case AiScanStateCompleted() when completed != null:
return completed(_that);case AiScanStateError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AiScanStateIdle value)  idle,required TResult Function( AiScanStateAnalyzing value)  analyzing,required TResult Function( AiScanStateCompleted value)  completed,required TResult Function( AiScanStateError value)  error,}){
final _that = this;
switch (_that) {
case AiScanStateIdle():
return idle(_that);case AiScanStateAnalyzing():
return analyzing(_that);case AiScanStateCompleted():
return completed(_that);case AiScanStateError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AiScanStateIdle value)?  idle,TResult? Function( AiScanStateAnalyzing value)?  analyzing,TResult? Function( AiScanStateCompleted value)?  completed,TResult? Function( AiScanStateError value)?  error,}){
final _that = this;
switch (_that) {
case AiScanStateIdle() when idle != null:
return idle(_that);case AiScanStateAnalyzing() when analyzing != null:
return analyzing(_that);case AiScanStateCompleted() when completed != null:
return completed(_that);case AiScanStateError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( Uint8List imageBytes)?  analyzing,TResult Function( Uint8List imageBytes,  ScannedDocumentData data)?  completed,TResult Function( String message,  bool canRetry)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AiScanStateIdle() when idle != null:
return idle();case AiScanStateAnalyzing() when analyzing != null:
return analyzing(_that.imageBytes);case AiScanStateCompleted() when completed != null:
return completed(_that.imageBytes,_that.data);case AiScanStateError() when error != null:
return error(_that.message,_that.canRetry);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( Uint8List imageBytes)  analyzing,required TResult Function( Uint8List imageBytes,  ScannedDocumentData data)  completed,required TResult Function( String message,  bool canRetry)  error,}) {final _that = this;
switch (_that) {
case AiScanStateIdle():
return idle();case AiScanStateAnalyzing():
return analyzing(_that.imageBytes);case AiScanStateCompleted():
return completed(_that.imageBytes,_that.data);case AiScanStateError():
return error(_that.message,_that.canRetry);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( Uint8List imageBytes)?  analyzing,TResult? Function( Uint8List imageBytes,  ScannedDocumentData data)?  completed,TResult? Function( String message,  bool canRetry)?  error,}) {final _that = this;
switch (_that) {
case AiScanStateIdle() when idle != null:
return idle();case AiScanStateAnalyzing() when analyzing != null:
return analyzing(_that.imageBytes);case AiScanStateCompleted() when completed != null:
return completed(_that.imageBytes,_that.data);case AiScanStateError() when error != null:
return error(_that.message,_that.canRetry);case _:
  return null;

}
}

}

/// @nodoc


class AiScanStateIdle implements AiScanState {
  const AiScanStateIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiScanStateIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AiScanState.idle()';
}


}




/// @nodoc


class AiScanStateAnalyzing implements AiScanState {
  const AiScanStateAnalyzing({required this.imageBytes});
  

 final  Uint8List imageBytes;

/// Create a copy of AiScanState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiScanStateAnalyzingCopyWith<AiScanStateAnalyzing> get copyWith => _$AiScanStateAnalyzingCopyWithImpl<AiScanStateAnalyzing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiScanStateAnalyzing&&const DeepCollectionEquality().equals(other.imageBytes, imageBytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(imageBytes));
}

@override
String toString() {
    return 'AiScanState.analyzing(imageBytes: $imageBytes)';
}


}

/// @nodoc
abstract mixin class $AiScanStateAnalyzingCopyWith<$Res> implements $AiScanStateCopyWith<$Res> {
  factory $AiScanStateAnalyzingCopyWith(AiScanStateAnalyzing value, $Res Function(AiScanStateAnalyzing) _then) = _$AiScanStateAnalyzingCopyWithImpl;
@useResult
$Res call({
 Uint8List imageBytes
});




}
/// @nodoc
class _$AiScanStateAnalyzingCopyWithImpl<$Res>
    implements $AiScanStateAnalyzingCopyWith<$Res> {
  _$AiScanStateAnalyzingCopyWithImpl(this._self, this._then);

  final AiScanStateAnalyzing _self;
  final $Res Function(AiScanStateAnalyzing) _then;

/// Create a copy of AiScanState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? imageBytes = null,}) {
  return _then(AiScanStateAnalyzing(
imageBytes: null == imageBytes ? _self.imageBytes : imageBytes // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

/// @nodoc


class AiScanStateCompleted implements AiScanState {
  const AiScanStateCompleted({required this.imageBytes, required this.data});
  

 final  Uint8List imageBytes;
 final  ScannedDocumentData data;

/// Create a copy of AiScanState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiScanStateCompletedCopyWith<AiScanStateCompleted> get copyWith => _$AiScanStateCompletedCopyWithImpl<AiScanStateCompleted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiScanStateCompleted&&const DeepCollectionEquality().equals(other.imageBytes, imageBytes)&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(imageBytes),data);
}

@override
String toString() {
    return 'AiScanState.completed(imageBytes: $imageBytes, data: $data)';
}


}

/// @nodoc
abstract mixin class $AiScanStateCompletedCopyWith<$Res> implements $AiScanStateCopyWith<$Res> {
  factory $AiScanStateCompletedCopyWith(AiScanStateCompleted value, $Res Function(AiScanStateCompleted) _then) = _$AiScanStateCompletedCopyWithImpl;
@useResult
$Res call({
 Uint8List imageBytes, ScannedDocumentData data
});


$ScannedDocumentDataCopyWith<$Res> get data;

}
/// @nodoc
class _$AiScanStateCompletedCopyWithImpl<$Res>
    implements $AiScanStateCompletedCopyWith<$Res> {
  _$AiScanStateCompletedCopyWithImpl(this._self, this._then);

  final AiScanStateCompleted _self;
  final $Res Function(AiScanStateCompleted) _then;

/// Create a copy of AiScanState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? imageBytes = null,Object? data = null,}) {
  return _then(AiScanStateCompleted(
imageBytes: null == imageBytes ? _self.imageBytes : imageBytes // ignore: cast_nullable_to_non_nullable
as Uint8List,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ScannedDocumentData,
  ));
}

/// Create a copy of AiScanState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScannedDocumentDataCopyWith<$Res> get data {
  
  return $ScannedDocumentDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class AiScanStateError implements AiScanState {
  const AiScanStateError({required this.message, required this.canRetry});
  

 final  String message;
 final  bool canRetry;

/// Create a copy of AiScanState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiScanStateErrorCopyWith<AiScanStateError> get copyWith => _$AiScanStateErrorCopyWithImpl<AiScanStateError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiScanStateError&&(identical(other.message, message) || other.message == message)&&(identical(other.canRetry, canRetry) || other.canRetry == canRetry));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,canRetry);
}

@override
String toString() {
    return 'AiScanState.error(message: $message, canRetry: $canRetry)';
}


}

/// @nodoc
abstract mixin class $AiScanStateErrorCopyWith<$Res> implements $AiScanStateCopyWith<$Res> {
  factory $AiScanStateErrorCopyWith(AiScanStateError value, $Res Function(AiScanStateError) _then) = _$AiScanStateErrorCopyWithImpl;
@useResult
$Res call({
 String message, bool canRetry
});




}
/// @nodoc
class _$AiScanStateErrorCopyWithImpl<$Res>
    implements $AiScanStateErrorCopyWith<$Res> {
  _$AiScanStateErrorCopyWithImpl(this._self, this._then);

  final AiScanStateError _self;
  final $Res Function(AiScanStateError) _then;

/// Create a copy of AiScanState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,Object? canRetry = null,}) {
  return _then(AiScanStateError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,canRetry: null == canRetry ? _self.canRetry : canRetry // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
