// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatMessage {

 String get id; DateTime get createdAt;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as ChatMessage;
  return Object.hash(runtimeType,_this.id,_this.createdAt);
}

@override
String toString() {
  final _this = this as ChatMessage;
  return 'ChatMessage(id: ${_this.id}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String id, DateTime createdAt
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ChatMessageUser value)?  user,TResult Function( ChatMessageAi value)?  ai,TResult Function( ChatMessageLoading value)?  loading,TResult Function( ChatMessageError value)?  error,TResult Function( ChatMessageAction value)?  action,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ChatMessageUser() when user != null:
return user(_that);case ChatMessageAi() when ai != null:
return ai(_that);case ChatMessageLoading() when loading != null:
return loading(_that);case ChatMessageError() when error != null:
return error(_that);case ChatMessageAction() when action != null:
return action(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ChatMessageUser value)  user,required TResult Function( ChatMessageAi value)  ai,required TResult Function( ChatMessageLoading value)  loading,required TResult Function( ChatMessageError value)  error,required TResult Function( ChatMessageAction value)  action,}){
final _that = this;
switch (_that) {
case ChatMessageUser():
return user(_that);case ChatMessageAi():
return ai(_that);case ChatMessageLoading():
return loading(_that);case ChatMessageError():
return error(_that);case ChatMessageAction():
return action(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ChatMessageUser value)?  user,TResult? Function( ChatMessageAi value)?  ai,TResult? Function( ChatMessageLoading value)?  loading,TResult? Function( ChatMessageError value)?  error,TResult? Function( ChatMessageAction value)?  action,}){
final _that = this;
switch (_that) {
case ChatMessageUser() when user != null:
return user(_that);case ChatMessageAi() when ai != null:
return ai(_that);case ChatMessageLoading() when loading != null:
return loading(_that);case ChatMessageError() when error != null:
return error(_that);case ChatMessageAction() when action != null:
return action(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String text,  DateTime createdAt,  Uint8List? imageBytes)?  user,TResult Function( String id,  String text,  DateTime createdAt)?  ai,TResult Function( String id,  DateTime createdAt)?  loading,TResult Function( String id,  Object error,  DateTime createdAt)?  error,TResult Function( String id,  ChatActionType actionType,  DateTime createdAt,  bool isError,  String? detail)?  action,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ChatMessageUser() when user != null:
return user(_that.id,_that.text,_that.createdAt,_that.imageBytes);case ChatMessageAi() when ai != null:
return ai(_that.id,_that.text,_that.createdAt);case ChatMessageLoading() when loading != null:
return loading(_that.id,_that.createdAt);case ChatMessageError() when error != null:
return error(_that.id,_that.error,_that.createdAt);case ChatMessageAction() when action != null:
return action(_that.id,_that.actionType,_that.createdAt,_that.isError,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String text,  DateTime createdAt,  Uint8List? imageBytes)  user,required TResult Function( String id,  String text,  DateTime createdAt)  ai,required TResult Function( String id,  DateTime createdAt)  loading,required TResult Function( String id,  Object error,  DateTime createdAt)  error,required TResult Function( String id,  ChatActionType actionType,  DateTime createdAt,  bool isError,  String? detail)  action,}) {final _that = this;
switch (_that) {
case ChatMessageUser():
return user(_that.id,_that.text,_that.createdAt,_that.imageBytes);case ChatMessageAi():
return ai(_that.id,_that.text,_that.createdAt);case ChatMessageLoading():
return loading(_that.id,_that.createdAt);case ChatMessageError():
return error(_that.id,_that.error,_that.createdAt);case ChatMessageAction():
return action(_that.id,_that.actionType,_that.createdAt,_that.isError,_that.detail);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String text,  DateTime createdAt,  Uint8List? imageBytes)?  user,TResult? Function( String id,  String text,  DateTime createdAt)?  ai,TResult? Function( String id,  DateTime createdAt)?  loading,TResult? Function( String id,  Object error,  DateTime createdAt)?  error,TResult? Function( String id,  ChatActionType actionType,  DateTime createdAt,  bool isError,  String? detail)?  action,}) {final _that = this;
switch (_that) {
case ChatMessageUser() when user != null:
return user(_that.id,_that.text,_that.createdAt,_that.imageBytes);case ChatMessageAi() when ai != null:
return ai(_that.id,_that.text,_that.createdAt);case ChatMessageLoading() when loading != null:
return loading(_that.id,_that.createdAt);case ChatMessageError() when error != null:
return error(_that.id,_that.error,_that.createdAt);case ChatMessageAction() when action != null:
return action(_that.id,_that.actionType,_that.createdAt,_that.isError,_that.detail);case _:
  return null;

}
}

}

/// @nodoc


class ChatMessageUser extends ChatMessage {
  const ChatMessageUser({required this.id, required this.text, required this.createdAt, this.imageBytes}): super._();
  

@override final  String id;
 final  String text;
@override final  DateTime createdAt;
 final  Uint8List? imageBytes;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageUserCopyWith<ChatMessageUser> get copyWith => _$ChatMessageUserCopyWithImpl<ChatMessageUser>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageUser&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.imageBytes, imageBytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,text,createdAt,const DeepCollectionEquality().hash(imageBytes));
}

@override
String toString() {
    return 'ChatMessage.user(id: $id, text: $text, createdAt: $createdAt, imageBytes: $imageBytes)';
}


}

/// @nodoc
abstract mixin class $ChatMessageUserCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory $ChatMessageUserCopyWith(ChatMessageUser value, $Res Function(ChatMessageUser) _then) = _$ChatMessageUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, DateTime createdAt, Uint8List? imageBytes
});




}
/// @nodoc
class _$ChatMessageUserCopyWithImpl<$Res>
    implements $ChatMessageUserCopyWith<$Res> {
  _$ChatMessageUserCopyWithImpl(this._self, this._then);

  final ChatMessageUser _self;
  final $Res Function(ChatMessageUser) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? createdAt = null,Object? imageBytes = freezed,}) {
  return _then(ChatMessageUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,imageBytes: freezed == imageBytes ? _self.imageBytes : imageBytes // ignore: cast_nullable_to_non_nullable
as Uint8List?,
  ));
}


}

/// @nodoc


class ChatMessageAi extends ChatMessage {
  const ChatMessageAi({required this.id, required this.text, required this.createdAt}): super._();
  

@override final  String id;
 final  String text;
@override final  DateTime createdAt;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageAiCopyWith<ChatMessageAi> get copyWith => _$ChatMessageAiCopyWithImpl<ChatMessageAi>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageAi&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,text,createdAt);
}

@override
String toString() {
    return 'ChatMessage.ai(id: $id, text: $text, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $ChatMessageAiCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory $ChatMessageAiCopyWith(ChatMessageAi value, $Res Function(ChatMessageAi) _then) = _$ChatMessageAiCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, DateTime createdAt
});




}
/// @nodoc
class _$ChatMessageAiCopyWithImpl<$Res>
    implements $ChatMessageAiCopyWith<$Res> {
  _$ChatMessageAiCopyWithImpl(this._self, this._then);

  final ChatMessageAi _self;
  final $Res Function(ChatMessageAi) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? createdAt = null,}) {
  return _then(ChatMessageAi(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class ChatMessageLoading extends ChatMessage {
  const ChatMessageLoading({required this.id, required this.createdAt}): super._();
  

@override final  String id;
@override final  DateTime createdAt;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageLoadingCopyWith<ChatMessageLoading> get copyWith => _$ChatMessageLoadingCopyWithImpl<ChatMessageLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageLoading&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt);
}

@override
String toString() {
    return 'ChatMessage.loading(id: $id, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $ChatMessageLoadingCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory $ChatMessageLoadingCopyWith(ChatMessageLoading value, $Res Function(ChatMessageLoading) _then) = _$ChatMessageLoadingCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime createdAt
});




}
/// @nodoc
class _$ChatMessageLoadingCopyWithImpl<$Res>
    implements $ChatMessageLoadingCopyWith<$Res> {
  _$ChatMessageLoadingCopyWithImpl(this._self, this._then);

  final ChatMessageLoading _self;
  final $Res Function(ChatMessageLoading) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = null,}) {
  return _then(ChatMessageLoading(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class ChatMessageError extends ChatMessage {
  const ChatMessageError({required this.id, required this.error, required this.createdAt}): super._();
  

@override final  String id;
 final  Object error;
@override final  DateTime createdAt;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageErrorCopyWith<ChatMessageError> get copyWith => _$ChatMessageErrorCopyWithImpl<ChatMessageError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageError&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(error),createdAt);
}

@override
String toString() {
    return 'ChatMessage.error(id: $id, error: $error, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $ChatMessageErrorCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory $ChatMessageErrorCopyWith(ChatMessageError value, $Res Function(ChatMessageError) _then) = _$ChatMessageErrorCopyWithImpl;
@override @useResult
$Res call({
 String id, Object error, DateTime createdAt
});




}
/// @nodoc
class _$ChatMessageErrorCopyWithImpl<$Res>
    implements $ChatMessageErrorCopyWith<$Res> {
  _$ChatMessageErrorCopyWithImpl(this._self, this._then);

  final ChatMessageError _self;
  final $Res Function(ChatMessageError) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? error = null,Object? createdAt = null,}) {
  return _then(ChatMessageError(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error ,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class ChatMessageAction extends ChatMessage {
  const ChatMessageAction({required this.id, required this.actionType, required this.createdAt, this.isError = false, this.detail}): super._();
  

@override final  String id;
 final  ChatActionType actionType;
@override final  DateTime createdAt;
@JsonKey() final  bool isError;
 final  String? detail;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageActionCopyWith<ChatMessageAction> get copyWith => _$ChatMessageActionCopyWithImpl<ChatMessageAction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageAction&&(identical(other.id, id) || other.id == id)&&(identical(other.actionType, actionType) || other.actionType == actionType)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isError, isError) || other.isError == isError)&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,actionType,createdAt,isError,detail);
}

@override
String toString() {
    return 'ChatMessage.action(id: $id, actionType: $actionType, createdAt: $createdAt, isError: $isError, detail: $detail)';
}


}

/// @nodoc
abstract mixin class $ChatMessageActionCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory $ChatMessageActionCopyWith(ChatMessageAction value, $Res Function(ChatMessageAction) _then) = _$ChatMessageActionCopyWithImpl;
@override @useResult
$Res call({
 String id, ChatActionType actionType, DateTime createdAt, bool isError, String? detail
});




}
/// @nodoc
class _$ChatMessageActionCopyWithImpl<$Res>
    implements $ChatMessageActionCopyWith<$Res> {
  _$ChatMessageActionCopyWithImpl(this._self, this._then);

  final ChatMessageAction _self;
  final $Res Function(ChatMessageAction) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? actionType = null,Object? createdAt = null,Object? isError = null,Object? detail = freezed,}) {
  return _then(ChatMessageAction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,actionType: null == actionType ? _self.actionType : actionType // ignore: cast_nullable_to_non_nullable
as ChatActionType,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,isError: null == isError ? _self.isError : isError // ignore: cast_nullable_to_non_nullable
as bool,detail: freezed == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
