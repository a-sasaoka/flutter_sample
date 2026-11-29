// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memo_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MemoModel {

 String get id; String get userId; String get title; String get content; DateTime get createdAt; DateTime get updatedAt; bool get isDeleted; bool get isSynced; MemoCategory? get category; int get sortOrder; DateTime? get reminderAt;
/// Create a copy of MemoModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoModelCopyWith<MemoModel> get copyWith => _$MemoModelCopyWithImpl<MemoModel>(this as MemoModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemoModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.isSynced, _this.isSynced) || other.isSynced == _this.isSynced)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.reminderAt, _this.reminderAt) || other.reminderAt == _this.reminderAt));
}


@override
int get hashCode {
  final _this = this as MemoModel;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.title,_this.content,_this.createdAt,_this.updatedAt,_this.isDeleted,_this.isSynced,_this.category,_this.sortOrder,_this.reminderAt);
}

@override
String toString() {
  final _this = this as MemoModel;
  return 'MemoModel(id: ${_this.id}, userId: ${_this.userId}, title: ${_this.title}, content: ${_this.content}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, isDeleted: ${_this.isDeleted}, isSynced: ${_this.isSynced}, category: ${_this.category}, sortOrder: ${_this.sortOrder}, reminderAt: ${_this.reminderAt})';
}


}

/// @nodoc
abstract mixin class $MemoModelCopyWith<$Res>  {
  factory $MemoModelCopyWith(MemoModel value, $Res Function(MemoModel) _then) = _$MemoModelCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String title, String content, DateTime createdAt, DateTime updatedAt, bool isDeleted, bool isSynced, MemoCategory? category, int sortOrder, DateTime? reminderAt
});




}
/// @nodoc
class _$MemoModelCopyWithImpl<$Res>
    implements $MemoModelCopyWith<$Res> {
  _$MemoModelCopyWithImpl(this._self, this._then);

  final MemoModel _self;
  final $Res Function(MemoModel) _then;

/// Create a copy of MemoModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? title = null,Object? content = null,Object? createdAt = null,Object? updatedAt = null,Object? isDeleted = null,Object? isSynced = null,Object? category = freezed,Object? sortOrder = null,Object? reminderAt = freezed,}) {
  return _then(MemoModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,isSynced: null == isSynced ? _self.isSynced : isSynced // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MemoCategory?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MemoModel].
extension MemoModelPatterns on MemoModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemoModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemoModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemoModel value)  $default,){
final _that = this;
switch (_that) {
case _MemoModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemoModel value)?  $default,){
final _that = this;
switch (_that) {
case _MemoModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String title,  String content,  DateTime createdAt,  DateTime updatedAt,  bool isDeleted,  bool isSynced,  MemoCategory? category,  int sortOrder,  DateTime? reminderAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemoModel() when $default != null:
return $default(_that.id,_that.userId,_that.title,_that.content,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.isSynced,_that.category,_that.sortOrder,_that.reminderAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String title,  String content,  DateTime createdAt,  DateTime updatedAt,  bool isDeleted,  bool isSynced,  MemoCategory? category,  int sortOrder,  DateTime? reminderAt)  $default,) {final _that = this;
switch (_that) {
case _MemoModel():
return $default(_that.id,_that.userId,_that.title,_that.content,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.isSynced,_that.category,_that.sortOrder,_that.reminderAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String title,  String content,  DateTime createdAt,  DateTime updatedAt,  bool isDeleted,  bool isSynced,  MemoCategory? category,  int sortOrder,  DateTime? reminderAt)?  $default,) {final _that = this;
switch (_that) {
case _MemoModel() when $default != null:
return $default(_that.id,_that.userId,_that.title,_that.content,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.isSynced,_that.category,_that.sortOrder,_that.reminderAt);case _:
  return null;

}
}

}

/// @nodoc


class _MemoModel implements MemoModel {
  const _MemoModel({required this.id, required this.userId, required this.title, required this.content, required this.createdAt, required this.updatedAt, this.isDeleted = false, this.isSynced = false, this.category, this.sortOrder = 0, this.reminderAt});
  

@override final  String id;
@override final  String userId;
@override final  String title;
@override final  String content;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  bool isDeleted;
@override@JsonKey() final  bool isSynced;
@override final  MemoCategory? category;
@override@JsonKey() final  int sortOrder;
@override final  DateTime? reminderAt;

/// Create a copy of MemoModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemoModelCopyWith<_MemoModel> get copyWith => __$MemoModelCopyWithImpl<_MemoModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemoModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.title, title) || other.title == title)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.isSynced, isSynced) || other.isSynced == isSynced)&&(identical(other.category, category) || other.category == category)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,title,content,createdAt,updatedAt,isDeleted,isSynced,category,sortOrder,reminderAt);
}

@override
String toString() {
    return 'MemoModel(id: $id, userId: $userId, title: $title, content: $content, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, isSynced: $isSynced, category: $category, sortOrder: $sortOrder, reminderAt: $reminderAt)';
}


}

/// @nodoc
abstract mixin class _$MemoModelCopyWith<$Res> implements $MemoModelCopyWith<$Res> {
  factory _$MemoModelCopyWith(_MemoModel value, $Res Function(_MemoModel) _then) = __$MemoModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String title, String content, DateTime createdAt, DateTime updatedAt, bool isDeleted, bool isSynced, MemoCategory? category, int sortOrder, DateTime? reminderAt
});




}
/// @nodoc
class __$MemoModelCopyWithImpl<$Res>
    implements _$MemoModelCopyWith<$Res> {
  __$MemoModelCopyWithImpl(this._self, this._then);

  final _MemoModel _self;
  final $Res Function(_MemoModel) _then;

/// Create a copy of MemoModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? title = null,Object? content = null,Object? createdAt = null,Object? updatedAt = null,Object? isDeleted = null,Object? isSynced = null,Object? category = freezed,Object? sortOrder = null,Object? reminderAt = freezed,}) {
  return _then(_MemoModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,isSynced: null == isSynced ? _self.isSynced : isSynced // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MemoCategory?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
