// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_scanner_service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScannedDocumentData {

/// 書類・メモのタイトル
 String get title;/// 要約本文
 String get summary;/// 推定カテゴリ
 ScannedDocumentCategory get category;/// 金額（整数・通貨記号なし。未検出時は null）
 int? get amount;/// 書類の日付（ローカル暦日。未検出時は null）
 DateTime? get date;/// タグ一覧（書類種別やキーワード）
 List<String> get tags;
/// Create a copy of ScannedDocumentData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannedDocumentDataCopyWith<ScannedDocumentData> get copyWith => _$ScannedDocumentDataCopyWithImpl<ScannedDocumentData>(this as ScannedDocumentData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScannedDocumentData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannedDocumentData&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}


@override
int get hashCode {
  final _this = this as ScannedDocumentData;
  return Object.hash(runtimeType,_this.title,_this.summary,_this.category,_this.amount,_this.date,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as ScannedDocumentData;
  return 'ScannedDocumentData(title: ${_this.title}, summary: ${_this.summary}, category: ${_this.category}, amount: ${_this.amount}, date: ${_this.date}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $ScannedDocumentDataCopyWith<$Res>  {
  factory $ScannedDocumentDataCopyWith(ScannedDocumentData value, $Res Function(ScannedDocumentData) _then) = _$ScannedDocumentDataCopyWithImpl;
@useResult
$Res call({
 String title, String summary, ScannedDocumentCategory category, int? amount, DateTime? date, List<String> tags
});




}
/// @nodoc
class _$ScannedDocumentDataCopyWithImpl<$Res>
    implements $ScannedDocumentDataCopyWith<$Res> {
  _$ScannedDocumentDataCopyWithImpl(this._self, this._then);

  final ScannedDocumentData _self;
  final $Res Function(ScannedDocumentData) _then;

/// Create a copy of ScannedDocumentData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? summary = null,Object? category = null,Object? amount = freezed,Object? date = freezed,Object? tags = null,}) {
  return _then(ScannedDocumentData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ScannedDocumentCategory,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScannedDocumentData].
extension ScannedDocumentDataPatterns on ScannedDocumentData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScannedDocumentData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScannedDocumentData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScannedDocumentData value)  $default,){
final _that = this;
switch (_that) {
case _ScannedDocumentData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScannedDocumentData value)?  $default,){
final _that = this;
switch (_that) {
case _ScannedDocumentData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String summary,  ScannedDocumentCategory category,  int? amount,  DateTime? date,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScannedDocumentData() when $default != null:
return $default(_that.title,_that.summary,_that.category,_that.amount,_that.date,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String summary,  ScannedDocumentCategory category,  int? amount,  DateTime? date,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _ScannedDocumentData():
return $default(_that.title,_that.summary,_that.category,_that.amount,_that.date,_that.tags);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String summary,  ScannedDocumentCategory category,  int? amount,  DateTime? date,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _ScannedDocumentData() when $default != null:
return $default(_that.title,_that.summary,_that.category,_that.amount,_that.date,_that.tags);case _:
  return null;

}
}

}

/// @nodoc


class _ScannedDocumentData implements ScannedDocumentData {
  const _ScannedDocumentData({required this.title, required this.summary, required this.category, this.amount, this.date,  List<String> tags = const <String>[]}): _tags = tags;
  

/// 書類・メモのタイトル
@override final  String title;
/// 要約本文
@override final  String summary;
/// 推定カテゴリ
@override final  ScannedDocumentCategory category;
/// 金額（整数・通貨記号なし。未検出時は null）
@override final  int? amount;
/// 書類の日付（ローカル暦日。未検出時は null）
@override final  DateTime? date;
/// タグ一覧（書類種別やキーワード）
 final  List<String> _tags;
/// タグ一覧（書類種別やキーワード）
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of ScannedDocumentData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannedDocumentDataCopyWith<_ScannedDocumentData> get copyWith => __$ScannedDocumentDataCopyWithImpl<_ScannedDocumentData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannedDocumentData&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.tags, _tags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,summary,category,amount,date,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'ScannedDocumentData(title: $title, summary: $summary, category: $category, amount: $amount, date: $date, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$ScannedDocumentDataCopyWith<$Res> implements $ScannedDocumentDataCopyWith<$Res> {
  factory _$ScannedDocumentDataCopyWith(_ScannedDocumentData value, $Res Function(_ScannedDocumentData) _then) = __$ScannedDocumentDataCopyWithImpl;
@override @useResult
$Res call({
 String title, String summary, ScannedDocumentCategory category, int? amount, DateTime? date, List<String> tags
});




}
/// @nodoc
class __$ScannedDocumentDataCopyWithImpl<$Res>
    implements _$ScannedDocumentDataCopyWith<$Res> {
  __$ScannedDocumentDataCopyWithImpl(this._self, this._then);

  final _ScannedDocumentData _self;
  final $Res Function(_ScannedDocumentData) _then;

/// Create a copy of ScannedDocumentData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? summary = null,Object? category = null,Object? amount = freezed,Object? date = freezed,Object? tags = null,}) {
  return _then(_ScannedDocumentData(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ScannedDocumentCategory,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
