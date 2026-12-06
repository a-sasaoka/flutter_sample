// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_preview_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportPreviewData {

/// 現在のレポート対象種別
 ReportSource get source;/// 生成されたPDFバイナリ
 Uint8List get pdfBytes;/// ラスタライズされた各ページのPNG画像バイト列リスト
 List<Uint8List> get pageImages;/// 共有・印刷時の拡張子なしベースファイル名
 String get fileBaseName;/// レポート対象レコード件数
 int get recordCount;/// レポート生成日時
 DateTime get generatedAt;
/// Create a copy of ReportPreviewData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportPreviewDataCopyWith<ReportPreviewData> get copyWith => _$ReportPreviewDataCopyWithImpl<ReportPreviewData>(this as ReportPreviewData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportPreviewData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportPreviewData&&(identical(other.source, _this.source) || other.source == _this.source)&&const DeepCollectionEquality().equals(other.pdfBytes, _this.pdfBytes)&&const DeepCollectionEquality().equals(other.pageImages, _this.pageImages)&&(identical(other.fileBaseName, _this.fileBaseName) || other.fileBaseName == _this.fileBaseName)&&(identical(other.recordCount, _this.recordCount) || other.recordCount == _this.recordCount)&&(identical(other.generatedAt, _this.generatedAt) || other.generatedAt == _this.generatedAt));
}


@override
int get hashCode {
  final _this = this as ReportPreviewData;
  return Object.hash(runtimeType,_this.source,const DeepCollectionEquality().hash(_this.pdfBytes),const DeepCollectionEquality().hash(_this.pageImages),_this.fileBaseName,_this.recordCount,_this.generatedAt);
}

@override
String toString() {
  final _this = this as ReportPreviewData;
  return 'ReportPreviewData(source: ${_this.source}, pdfBytes: ${_this.pdfBytes}, pageImages: ${_this.pageImages}, fileBaseName: ${_this.fileBaseName}, recordCount: ${_this.recordCount}, generatedAt: ${_this.generatedAt})';
}


}

/// @nodoc
abstract mixin class $ReportPreviewDataCopyWith<$Res>  {
  factory $ReportPreviewDataCopyWith(ReportPreviewData value, $Res Function(ReportPreviewData) _then) = _$ReportPreviewDataCopyWithImpl;
@useResult
$Res call({
 ReportSource source, Uint8List pdfBytes, List<Uint8List> pageImages, String fileBaseName, int recordCount, DateTime generatedAt
});




}
/// @nodoc
class _$ReportPreviewDataCopyWithImpl<$Res>
    implements $ReportPreviewDataCopyWith<$Res> {
  _$ReportPreviewDataCopyWithImpl(this._self, this._then);

  final ReportPreviewData _self;
  final $Res Function(ReportPreviewData) _then;

/// Create a copy of ReportPreviewData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? pdfBytes = null,Object? pageImages = null,Object? fileBaseName = null,Object? recordCount = null,Object? generatedAt = null,}) {
  return _then(ReportPreviewData(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReportSource,pdfBytes: null == pdfBytes ? _self.pdfBytes : pdfBytes // ignore: cast_nullable_to_non_nullable
as Uint8List,pageImages: null == pageImages ? _self.pageImages : pageImages // ignore: cast_nullable_to_non_nullable
as List<Uint8List>,fileBaseName: null == fileBaseName ? _self.fileBaseName : fileBaseName // ignore: cast_nullable_to_non_nullable
as String,recordCount: null == recordCount ? _self.recordCount : recordCount // ignore: cast_nullable_to_non_nullable
as int,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportPreviewData].
extension ReportPreviewDataPatterns on ReportPreviewData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportPreviewData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportPreviewData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportPreviewData value)  $default,){
final _that = this;
switch (_that) {
case _ReportPreviewData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportPreviewData value)?  $default,){
final _that = this;
switch (_that) {
case _ReportPreviewData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReportSource source,  Uint8List pdfBytes,  List<Uint8List> pageImages,  String fileBaseName,  int recordCount,  DateTime generatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportPreviewData() when $default != null:
return $default(_that.source,_that.pdfBytes,_that.pageImages,_that.fileBaseName,_that.recordCount,_that.generatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReportSource source,  Uint8List pdfBytes,  List<Uint8List> pageImages,  String fileBaseName,  int recordCount,  DateTime generatedAt)  $default,) {final _that = this;
switch (_that) {
case _ReportPreviewData():
return $default(_that.source,_that.pdfBytes,_that.pageImages,_that.fileBaseName,_that.recordCount,_that.generatedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReportSource source,  Uint8List pdfBytes,  List<Uint8List> pageImages,  String fileBaseName,  int recordCount,  DateTime generatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ReportPreviewData() when $default != null:
return $default(_that.source,_that.pdfBytes,_that.pageImages,_that.fileBaseName,_that.recordCount,_that.generatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _ReportPreviewData implements ReportPreviewData {
  const _ReportPreviewData({required this.source, required this.pdfBytes, required  List<Uint8List> pageImages, required this.fileBaseName, required this.recordCount, required this.generatedAt}): _pageImages = pageImages;
  

/// 現在のレポート対象種別
@override final  ReportSource source;
/// 生成されたPDFバイナリ
@override final  Uint8List pdfBytes;
/// ラスタライズされた各ページのPNG画像バイト列リスト
 final  List<Uint8List> _pageImages;
/// ラスタライズされた各ページのPNG画像バイト列リスト
@override List<Uint8List> get pageImages {
  if (_pageImages is EqualUnmodifiableListView) return _pageImages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pageImages);
}

/// 共有・印刷時の拡張子なしベースファイル名
@override final  String fileBaseName;
/// レポート対象レコード件数
@override final  int recordCount;
/// レポート生成日時
@override final  DateTime generatedAt;

/// Create a copy of ReportPreviewData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportPreviewDataCopyWith<_ReportPreviewData> get copyWith => __$ReportPreviewDataCopyWithImpl<_ReportPreviewData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportPreviewData&&(identical(other.source, source) || other.source == source)&&const DeepCollectionEquality().equals(other.pdfBytes, pdfBytes)&&const DeepCollectionEquality().equals(other.pageImages, _pageImages)&&(identical(other.fileBaseName, fileBaseName) || other.fileBaseName == fileBaseName)&&(identical(other.recordCount, recordCount) || other.recordCount == recordCount)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,const DeepCollectionEquality().hash(pdfBytes),const DeepCollectionEquality().hash(_pageImages),fileBaseName,recordCount,generatedAt);
}

@override
String toString() {
    return 'ReportPreviewData(source: $source, pdfBytes: $pdfBytes, pageImages: $pageImages, fileBaseName: $fileBaseName, recordCount: $recordCount, generatedAt: $generatedAt)';
}


}

/// @nodoc
abstract mixin class _$ReportPreviewDataCopyWith<$Res> implements $ReportPreviewDataCopyWith<$Res> {
  factory _$ReportPreviewDataCopyWith(_ReportPreviewData value, $Res Function(_ReportPreviewData) _then) = __$ReportPreviewDataCopyWithImpl;
@override @useResult
$Res call({
 ReportSource source, Uint8List pdfBytes, List<Uint8List> pageImages, String fileBaseName, int recordCount, DateTime generatedAt
});




}
/// @nodoc
class __$ReportPreviewDataCopyWithImpl<$Res>
    implements _$ReportPreviewDataCopyWith<$Res> {
  __$ReportPreviewDataCopyWithImpl(this._self, this._then);

  final _ReportPreviewData _self;
  final $Res Function(_ReportPreviewData) _then;

/// Create a copy of ReportPreviewData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? pdfBytes = null,Object? pageImages = null,Object? fileBaseName = null,Object? recordCount = null,Object? generatedAt = null,}) {
  return _then(_ReportPreviewData(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReportSource,pdfBytes: null == pdfBytes ? _self.pdfBytes : pdfBytes // ignore: cast_nullable_to_non_nullable
as Uint8List,pageImages: null == pageImages ? _self._pageImages : pageImages // ignore: cast_nullable_to_non_nullable
as List<Uint8List>,fileBaseName: null == fileBaseName ? _self.fileBaseName : fileBaseName // ignore: cast_nullable_to_non_nullable
as String,recordCount: null == recordCount ? _self.recordCount : recordCount // ignore: cast_nullable_to_non_nullable
as int,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
