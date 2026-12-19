// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_extracted_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AiExtractedDocument {

/// 書類・メモのタイトル（必須）
 String get title;/// 要約内容（必須）
 String get summary;/// カテゴリ（必須）
 AiDocumentCategory get category;/// 金額（任意・0以上の整数）
 int? get amount;/// 日付（任意・ISO YYYY-MM-DD 形式）
 String? get date;/// タグ一覧（任意・重複除外済み）
 List<String> get tags;
/// Create a copy of AiExtractedDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiExtractedDocumentCopyWith<AiExtractedDocument> get copyWith => _$AiExtractedDocumentCopyWithImpl<AiExtractedDocument>(this as AiExtractedDocument, _$identity);

  /// Serializes this AiExtractedDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiExtractedDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiExtractedDocument&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.date, _this.date) || other.date == _this.date)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiExtractedDocument;
  return Object.hash(runtimeType,_this.title,_this.summary,_this.category,_this.amount,_this.date,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as AiExtractedDocument;
  return 'AiExtractedDocument(title: ${_this.title}, summary: ${_this.summary}, category: ${_this.category}, amount: ${_this.amount}, date: ${_this.date}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $AiExtractedDocumentCopyWith<$Res>  {
  factory $AiExtractedDocumentCopyWith(AiExtractedDocument value, $Res Function(AiExtractedDocument) _then) = _$AiExtractedDocumentCopyWithImpl;
@useResult
$Res call({
 String title, String summary, AiDocumentCategory category, int? amount, String? date, List<String> tags
});




}
/// @nodoc
class _$AiExtractedDocumentCopyWithImpl<$Res>
    implements $AiExtractedDocumentCopyWith<$Res> {
  _$AiExtractedDocumentCopyWithImpl(this._self, this._then);

  final AiExtractedDocument _self;
  final $Res Function(AiExtractedDocument) _then;

/// Create a copy of AiExtractedDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? summary = null,Object? category = null,Object? amount = freezed,Object? date = freezed,Object? tags = null,}) {
  return _then(AiExtractedDocument(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AiDocumentCategory,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiExtractedDocument].
extension AiExtractedDocumentPatterns on AiExtractedDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiExtractedDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiExtractedDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiExtractedDocument value)  $default,){
final _that = this;
switch (_that) {
case _AiExtractedDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiExtractedDocument value)?  $default,){
final _that = this;
switch (_that) {
case _AiExtractedDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String summary,  AiDocumentCategory category,  int? amount,  String? date,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiExtractedDocument() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String summary,  AiDocumentCategory category,  int? amount,  String? date,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _AiExtractedDocument():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String summary,  AiDocumentCategory category,  int? amount,  String? date,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _AiExtractedDocument() when $default != null:
return $default(_that.title,_that.summary,_that.category,_that.amount,_that.date,_that.tags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiExtractedDocument extends AiExtractedDocument {
  const _AiExtractedDocument({required this.title, required this.summary, required this.category, this.amount, this.date,  List<String> tags = const <String>[]}): _tags = tags,super._();
  factory _AiExtractedDocument.fromJson(Map<String, dynamic> json) => _$AiExtractedDocumentFromJson(json);

/// 書類・メモのタイトル（必須）
@override final  String title;
/// 要約内容（必須）
@override final  String summary;
/// カテゴリ（必須）
@override final  AiDocumentCategory category;
/// 金額（任意・0以上の整数）
@override final  int? amount;
/// 日付（任意・ISO YYYY-MM-DD 形式）
@override final  String? date;
/// タグ一覧（任意・重複除外済み）
 final  List<String> _tags;
/// タグ一覧（任意・重複除外済み）
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of AiExtractedDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiExtractedDocumentCopyWith<_AiExtractedDocument> get copyWith => __$AiExtractedDocumentCopyWithImpl<_AiExtractedDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiExtractedDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiExtractedDocument&&(identical(other.title, title) || other.title == title)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&const DeepCollectionEquality().equals(other.tags, _tags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,summary,category,amount,date,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'AiExtractedDocument(title: $title, summary: $summary, category: $category, amount: $amount, date: $date, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$AiExtractedDocumentCopyWith<$Res> implements $AiExtractedDocumentCopyWith<$Res> {
  factory _$AiExtractedDocumentCopyWith(_AiExtractedDocument value, $Res Function(_AiExtractedDocument) _then) = __$AiExtractedDocumentCopyWithImpl;
@override @useResult
$Res call({
 String title, String summary, AiDocumentCategory category, int? amount, String? date, List<String> tags
});




}
/// @nodoc
class __$AiExtractedDocumentCopyWithImpl<$Res>
    implements _$AiExtractedDocumentCopyWith<$Res> {
  __$AiExtractedDocumentCopyWithImpl(this._self, this._then);

  final _AiExtractedDocument _self;
  final $Res Function(_AiExtractedDocument) _then;

/// Create a copy of AiExtractedDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? summary = null,Object? category = null,Object? amount = freezed,Object? date = freezed,Object? tags = null,}) {
  return _then(_AiExtractedDocument(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AiDocumentCategory,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
