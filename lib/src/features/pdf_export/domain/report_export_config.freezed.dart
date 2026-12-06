// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_export_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportExportConfig {

/// 出力対象データ種別
 ReportSource get source;/// メモ出力時に検索・絞り込みを無視して全メモを対象とするかどうか
 bool get includeAllMemos;/// CSV出力時に Excel 文字化け対策の UTF-8 BOM を付与するかどうか
 bool get includeCsvBom;
/// Create a copy of ReportExportConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportExportConfigCopyWith<ReportExportConfig> get copyWith => _$ReportExportConfigCopyWithImpl<ReportExportConfig>(this as ReportExportConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReportExportConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportExportConfig&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.includeAllMemos, _this.includeAllMemos) || other.includeAllMemos == _this.includeAllMemos)&&(identical(other.includeCsvBom, _this.includeCsvBom) || other.includeCsvBom == _this.includeCsvBom));
}


@override
int get hashCode {
  final _this = this as ReportExportConfig;
  return Object.hash(runtimeType,_this.source,_this.includeAllMemos,_this.includeCsvBom);
}

@override
String toString() {
  final _this = this as ReportExportConfig;
  return 'ReportExportConfig(source: ${_this.source}, includeAllMemos: ${_this.includeAllMemos}, includeCsvBom: ${_this.includeCsvBom})';
}


}

/// @nodoc
abstract mixin class $ReportExportConfigCopyWith<$Res>  {
  factory $ReportExportConfigCopyWith(ReportExportConfig value, $Res Function(ReportExportConfig) _then) = _$ReportExportConfigCopyWithImpl;
@useResult
$Res call({
 ReportSource source, bool includeAllMemos, bool includeCsvBom
});




}
/// @nodoc
class _$ReportExportConfigCopyWithImpl<$Res>
    implements $ReportExportConfigCopyWith<$Res> {
  _$ReportExportConfigCopyWithImpl(this._self, this._then);

  final ReportExportConfig _self;
  final $Res Function(ReportExportConfig) _then;

/// Create a copy of ReportExportConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? includeAllMemos = null,Object? includeCsvBom = null,}) {
  return _then(ReportExportConfig(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReportSource,includeAllMemos: null == includeAllMemos ? _self.includeAllMemos : includeAllMemos // ignore: cast_nullable_to_non_nullable
as bool,includeCsvBom: null == includeCsvBom ? _self.includeCsvBom : includeCsvBom // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportExportConfig].
extension ReportExportConfigPatterns on ReportExportConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportExportConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportExportConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportExportConfig value)  $default,){
final _that = this;
switch (_that) {
case _ReportExportConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportExportConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ReportExportConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReportSource source,  bool includeAllMemos,  bool includeCsvBom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportExportConfig() when $default != null:
return $default(_that.source,_that.includeAllMemos,_that.includeCsvBom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReportSource source,  bool includeAllMemos,  bool includeCsvBom)  $default,) {final _that = this;
switch (_that) {
case _ReportExportConfig():
return $default(_that.source,_that.includeAllMemos,_that.includeCsvBom);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReportSource source,  bool includeAllMemos,  bool includeCsvBom)?  $default,) {final _that = this;
switch (_that) {
case _ReportExportConfig() when $default != null:
return $default(_that.source,_that.includeAllMemos,_that.includeCsvBom);case _:
  return null;

}
}

}

/// @nodoc


class _ReportExportConfig implements ReportExportConfig {
  const _ReportExportConfig({this.source = ReportSource.memos, this.includeAllMemos = false, this.includeCsvBom = true});
  

/// 出力対象データ種別
@override@JsonKey() final  ReportSource source;
/// メモ出力時に検索・絞り込みを無視して全メモを対象とするかどうか
@override@JsonKey() final  bool includeAllMemos;
/// CSV出力時に Excel 文字化け対策の UTF-8 BOM を付与するかどうか
@override@JsonKey() final  bool includeCsvBom;

/// Create a copy of ReportExportConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportExportConfigCopyWith<_ReportExportConfig> get copyWith => __$ReportExportConfigCopyWithImpl<_ReportExportConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportExportConfig&&(identical(other.source, source) || other.source == source)&&(identical(other.includeAllMemos, includeAllMemos) || other.includeAllMemos == includeAllMemos)&&(identical(other.includeCsvBom, includeCsvBom) || other.includeCsvBom == includeCsvBom));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,includeAllMemos,includeCsvBom);
}

@override
String toString() {
    return 'ReportExportConfig(source: $source, includeAllMemos: $includeAllMemos, includeCsvBom: $includeCsvBom)';
}


}

/// @nodoc
abstract mixin class _$ReportExportConfigCopyWith<$Res> implements $ReportExportConfigCopyWith<$Res> {
  factory _$ReportExportConfigCopyWith(_ReportExportConfig value, $Res Function(_ReportExportConfig) _then) = __$ReportExportConfigCopyWithImpl;
@override @useResult
$Res call({
 ReportSource source, bool includeAllMemos, bool includeCsvBom
});




}
/// @nodoc
class __$ReportExportConfigCopyWithImpl<$Res>
    implements _$ReportExportConfigCopyWith<$Res> {
  __$ReportExportConfigCopyWithImpl(this._self, this._then);

  final _ReportExportConfig _self;
  final $Res Function(_ReportExportConfig) _then;

/// Create a copy of ReportExportConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? includeAllMemos = null,Object? includeCsvBom = null,}) {
  return _then(_ReportExportConfig(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReportSource,includeAllMemos: null == includeAllMemos ? _self.includeAllMemos : includeAllMemos // ignore: cast_nullable_to_non_nullable
as bool,includeCsvBom: null == includeCsvBom ? _self.includeCsvBom : includeCsvBom // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
