// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'env_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EnvConfigState {

/// API ベース URL
 String get baseUrl;/// AI モデル名
 String get aiModel;/// 接続タイムアウト（秒）
 int get connectTimeout;/// 受信タイムアウト（秒）
 int get receiveTimeout;/// 送信タイムアウト（秒）
 int get sendTimeout;/// Firebase Auth を使用するかどうか
 bool get useFirebaseAuth;/// Agent Platform (旧 Vertex AI) を使用するかどうか (false の場合は Google AI / Developer API)
 bool get useAgentPlatform;/// 画像ベース URL (未設定時は空文字)
 String get imageBaseUrl;/// Wikipedia Web検索時の User-Agent（未設定時はnull）
 String? get wikipediaUserAgent;
/// Create a copy of EnvConfigState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EnvConfigStateCopyWith<EnvConfigState> get copyWith => _$EnvConfigStateCopyWithImpl<EnvConfigState>(this as EnvConfigState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EnvConfigState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EnvConfigState&&(identical(other.baseUrl, _this.baseUrl) || other.baseUrl == _this.baseUrl)&&(identical(other.aiModel, _this.aiModel) || other.aiModel == _this.aiModel)&&(identical(other.connectTimeout, _this.connectTimeout) || other.connectTimeout == _this.connectTimeout)&&(identical(other.receiveTimeout, _this.receiveTimeout) || other.receiveTimeout == _this.receiveTimeout)&&(identical(other.sendTimeout, _this.sendTimeout) || other.sendTimeout == _this.sendTimeout)&&(identical(other.useFirebaseAuth, _this.useFirebaseAuth) || other.useFirebaseAuth == _this.useFirebaseAuth)&&(identical(other.useAgentPlatform, _this.useAgentPlatform) || other.useAgentPlatform == _this.useAgentPlatform)&&(identical(other.imageBaseUrl, _this.imageBaseUrl) || other.imageBaseUrl == _this.imageBaseUrl)&&(identical(other.wikipediaUserAgent, _this.wikipediaUserAgent) || other.wikipediaUserAgent == _this.wikipediaUserAgent));
}


@override
int get hashCode {
  final _this = this as EnvConfigState;
  return Object.hash(runtimeType,_this.baseUrl,_this.aiModel,_this.connectTimeout,_this.receiveTimeout,_this.sendTimeout,_this.useFirebaseAuth,_this.useAgentPlatform,_this.imageBaseUrl,_this.wikipediaUserAgent);
}

@override
String toString() {
  final _this = this as EnvConfigState;
  return 'EnvConfigState(baseUrl: ${_this.baseUrl}, aiModel: ${_this.aiModel}, connectTimeout: ${_this.connectTimeout}, receiveTimeout: ${_this.receiveTimeout}, sendTimeout: ${_this.sendTimeout}, useFirebaseAuth: ${_this.useFirebaseAuth}, useAgentPlatform: ${_this.useAgentPlatform}, imageBaseUrl: ${_this.imageBaseUrl}, wikipediaUserAgent: ${_this.wikipediaUserAgent})';
}


}

/// @nodoc
abstract mixin class $EnvConfigStateCopyWith<$Res>  {
  factory $EnvConfigStateCopyWith(EnvConfigState value, $Res Function(EnvConfigState) _then) = _$EnvConfigStateCopyWithImpl;
@useResult
$Res call({
 String baseUrl, String aiModel, int connectTimeout, int receiveTimeout, int sendTimeout, bool useFirebaseAuth, bool useAgentPlatform, String imageBaseUrl, String? wikipediaUserAgent
});




}
/// @nodoc
class _$EnvConfigStateCopyWithImpl<$Res>
    implements $EnvConfigStateCopyWith<$Res> {
  _$EnvConfigStateCopyWithImpl(this._self, this._then);

  final EnvConfigState _self;
  final $Res Function(EnvConfigState) _then;

/// Create a copy of EnvConfigState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? baseUrl = null,Object? aiModel = null,Object? connectTimeout = null,Object? receiveTimeout = null,Object? sendTimeout = null,Object? useFirebaseAuth = null,Object? useAgentPlatform = null,Object? imageBaseUrl = null,Object? wikipediaUserAgent = freezed,}) {
  return _then(EnvConfigState(
baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,aiModel: null == aiModel ? _self.aiModel : aiModel // ignore: cast_nullable_to_non_nullable
as String,connectTimeout: null == connectTimeout ? _self.connectTimeout : connectTimeout // ignore: cast_nullable_to_non_nullable
as int,receiveTimeout: null == receiveTimeout ? _self.receiveTimeout : receiveTimeout // ignore: cast_nullable_to_non_nullable
as int,sendTimeout: null == sendTimeout ? _self.sendTimeout : sendTimeout // ignore: cast_nullable_to_non_nullable
as int,useFirebaseAuth: null == useFirebaseAuth ? _self.useFirebaseAuth : useFirebaseAuth // ignore: cast_nullable_to_non_nullable
as bool,useAgentPlatform: null == useAgentPlatform ? _self.useAgentPlatform : useAgentPlatform // ignore: cast_nullable_to_non_nullable
as bool,imageBaseUrl: null == imageBaseUrl ? _self.imageBaseUrl : imageBaseUrl // ignore: cast_nullable_to_non_nullable
as String,wikipediaUserAgent: freezed == wikipediaUserAgent ? _self.wikipediaUserAgent : wikipediaUserAgent // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EnvConfigState].
extension EnvConfigStatePatterns on EnvConfigState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EnvConfigState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EnvConfigState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EnvConfigState value)  $default,){
final _that = this;
switch (_that) {
case _EnvConfigState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EnvConfigState value)?  $default,){
final _that = this;
switch (_that) {
case _EnvConfigState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String baseUrl,  String aiModel,  int connectTimeout,  int receiveTimeout,  int sendTimeout,  bool useFirebaseAuth,  bool useAgentPlatform,  String imageBaseUrl,  String? wikipediaUserAgent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EnvConfigState() when $default != null:
return $default(_that.baseUrl,_that.aiModel,_that.connectTimeout,_that.receiveTimeout,_that.sendTimeout,_that.useFirebaseAuth,_that.useAgentPlatform,_that.imageBaseUrl,_that.wikipediaUserAgent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String baseUrl,  String aiModel,  int connectTimeout,  int receiveTimeout,  int sendTimeout,  bool useFirebaseAuth,  bool useAgentPlatform,  String imageBaseUrl,  String? wikipediaUserAgent)  $default,) {final _that = this;
switch (_that) {
case _EnvConfigState():
return $default(_that.baseUrl,_that.aiModel,_that.connectTimeout,_that.receiveTimeout,_that.sendTimeout,_that.useFirebaseAuth,_that.useAgentPlatform,_that.imageBaseUrl,_that.wikipediaUserAgent);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String baseUrl,  String aiModel,  int connectTimeout,  int receiveTimeout,  int sendTimeout,  bool useFirebaseAuth,  bool useAgentPlatform,  String imageBaseUrl,  String? wikipediaUserAgent)?  $default,) {final _that = this;
switch (_that) {
case _EnvConfigState() when $default != null:
return $default(_that.baseUrl,_that.aiModel,_that.connectTimeout,_that.receiveTimeout,_that.sendTimeout,_that.useFirebaseAuth,_that.useAgentPlatform,_that.imageBaseUrl,_that.wikipediaUserAgent);case _:
  return null;

}
}

}

/// @nodoc


class _EnvConfigState extends EnvConfigState {
  const _EnvConfigState({required this.baseUrl, required this.aiModel, required this.connectTimeout, required this.receiveTimeout, required this.sendTimeout, required this.useFirebaseAuth, required this.useAgentPlatform, required this.imageBaseUrl, this.wikipediaUserAgent}): super._();
  

/// API ベース URL
@override final  String baseUrl;
/// AI モデル名
@override final  String aiModel;
/// 接続タイムアウト（秒）
@override final  int connectTimeout;
/// 受信タイムアウト（秒）
@override final  int receiveTimeout;
/// 送信タイムアウト（秒）
@override final  int sendTimeout;
/// Firebase Auth を使用するかどうか
@override final  bool useFirebaseAuth;
/// Agent Platform (旧 Vertex AI) を使用するかどうか (false の場合は Google AI / Developer API)
@override final  bool useAgentPlatform;
/// 画像ベース URL (未設定時は空文字)
@override final  String imageBaseUrl;
/// Wikipedia Web検索時の User-Agent（未設定時はnull）
@override final  String? wikipediaUserAgent;

/// Create a copy of EnvConfigState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EnvConfigStateCopyWith<_EnvConfigState> get copyWith => __$EnvConfigStateCopyWithImpl<_EnvConfigState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EnvConfigState&&(identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl)&&(identical(other.aiModel, aiModel) || other.aiModel == aiModel)&&(identical(other.connectTimeout, connectTimeout) || other.connectTimeout == connectTimeout)&&(identical(other.receiveTimeout, receiveTimeout) || other.receiveTimeout == receiveTimeout)&&(identical(other.sendTimeout, sendTimeout) || other.sendTimeout == sendTimeout)&&(identical(other.useFirebaseAuth, useFirebaseAuth) || other.useFirebaseAuth == useFirebaseAuth)&&(identical(other.useAgentPlatform, useAgentPlatform) || other.useAgentPlatform == useAgentPlatform)&&(identical(other.imageBaseUrl, imageBaseUrl) || other.imageBaseUrl == imageBaseUrl)&&(identical(other.wikipediaUserAgent, wikipediaUserAgent) || other.wikipediaUserAgent == wikipediaUserAgent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,baseUrl,aiModel,connectTimeout,receiveTimeout,sendTimeout,useFirebaseAuth,useAgentPlatform,imageBaseUrl,wikipediaUserAgent);
}

@override
String toString() {
    return 'EnvConfigState(baseUrl: $baseUrl, aiModel: $aiModel, connectTimeout: $connectTimeout, receiveTimeout: $receiveTimeout, sendTimeout: $sendTimeout, useFirebaseAuth: $useFirebaseAuth, useAgentPlatform: $useAgentPlatform, imageBaseUrl: $imageBaseUrl, wikipediaUserAgent: $wikipediaUserAgent)';
}


}

/// @nodoc
abstract mixin class _$EnvConfigStateCopyWith<$Res> implements $EnvConfigStateCopyWith<$Res> {
  factory _$EnvConfigStateCopyWith(_EnvConfigState value, $Res Function(_EnvConfigState) _then) = __$EnvConfigStateCopyWithImpl;
@override @useResult
$Res call({
 String baseUrl, String aiModel, int connectTimeout, int receiveTimeout, int sendTimeout, bool useFirebaseAuth, bool useAgentPlatform, String imageBaseUrl, String? wikipediaUserAgent
});




}
/// @nodoc
class __$EnvConfigStateCopyWithImpl<$Res>
    implements _$EnvConfigStateCopyWith<$Res> {
  __$EnvConfigStateCopyWithImpl(this._self, this._then);

  final _EnvConfigState _self;
  final $Res Function(_EnvConfigState) _then;

/// Create a copy of EnvConfigState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? baseUrl = null,Object? aiModel = null,Object? connectTimeout = null,Object? receiveTimeout = null,Object? sendTimeout = null,Object? useFirebaseAuth = null,Object? useAgentPlatform = null,Object? imageBaseUrl = null,Object? wikipediaUserAgent = freezed,}) {
  return _then(_EnvConfigState(
baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,aiModel: null == aiModel ? _self.aiModel : aiModel // ignore: cast_nullable_to_non_nullable
as String,connectTimeout: null == connectTimeout ? _self.connectTimeout : connectTimeout // ignore: cast_nullable_to_non_nullable
as int,receiveTimeout: null == receiveTimeout ? _self.receiveTimeout : receiveTimeout // ignore: cast_nullable_to_non_nullable
as int,sendTimeout: null == sendTimeout ? _self.sendTimeout : sendTimeout // ignore: cast_nullable_to_non_nullable
as int,useFirebaseAuth: null == useFirebaseAuth ? _self.useFirebaseAuth : useFirebaseAuth // ignore: cast_nullable_to_non_nullable
as bool,useAgentPlatform: null == useAgentPlatform ? _self.useAgentPlatform : useAgentPlatform // ignore: cast_nullable_to_non_nullable
as bool,imageBaseUrl: null == imageBaseUrl ? _self.imageBaseUrl : imageBaseUrl // ignore: cast_nullable_to_non_nullable
as String,wikipediaUserAgent: freezed == wikipediaUserAgent ? _self.wikipediaUserAgent : wikipediaUserAgent // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
