// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserPage {

 List<UserModel> get items; int get page; int get limit; int get totalCount; bool get hasMore;
/// Create a copy of UserPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPageCopyWith<UserPage> get copyWith => _$UserPageCopyWithImpl<UserPage>(this as UserPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}


@override
int get hashCode {
  final _this = this as UserPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.limit,_this.totalCount,_this.hasMore);
}

@override
String toString() {
  final _this = this as UserPage;
  return 'UserPage(items: ${_this.items}, page: ${_this.page}, limit: ${_this.limit}, totalCount: ${_this.totalCount}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $UserPageCopyWith<$Res>  {
  factory $UserPageCopyWith(UserPage value, $Res Function(UserPage) _then) = _$UserPageCopyWithImpl;
@useResult
$Res call({
 List<UserModel> items, int page, int limit, int totalCount, bool hasMore
});




}
/// @nodoc
class _$UserPageCopyWithImpl<$Res>
    implements $UserPageCopyWith<$Res> {
  _$UserPageCopyWithImpl(this._self, this._then);

  final UserPage _self;
  final $Res Function(UserPage) _then;

/// Create a copy of UserPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? limit = null,Object? totalCount = null,Object? hasMore = null,}) {
  return _then(UserPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<UserModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPage].
extension UserPagePatterns on UserPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPage value)  $default,){
final _that = this;
switch (_that) {
case _UserPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPage value)?  $default,){
final _that = this;
switch (_that) {
case _UserPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<UserModel> items,  int page,  int limit,  int totalCount,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPage() when $default != null:
return $default(_that.items,_that.page,_that.limit,_that.totalCount,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<UserModel> items,  int page,  int limit,  int totalCount,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _UserPage():
return $default(_that.items,_that.page,_that.limit,_that.totalCount,_that.hasMore);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<UserModel> items,  int page,  int limit,  int totalCount,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _UserPage() when $default != null:
return $default(_that.items,_that.page,_that.limit,_that.totalCount,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _UserPage implements UserPage {
  const _UserPage({required  List<UserModel> items, required this.page, required this.limit, required this.totalCount, required this.hasMore}): _items = items;
  

 final  List<UserModel> _items;
@override List<UserModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int limit;
@override final  int totalCount;
@override final  bool hasMore;

/// Create a copy of UserPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPageCopyWith<_UserPage> get copyWith => __$UserPageCopyWithImpl<_UserPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,limit,totalCount,hasMore);
}

@override
String toString() {
    return 'UserPage(items: $items, page: $page, limit: $limit, totalCount: $totalCount, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$UserPageCopyWith<$Res> implements $UserPageCopyWith<$Res> {
  factory _$UserPageCopyWith(_UserPage value, $Res Function(_UserPage) _then) = __$UserPageCopyWithImpl;
@override @useResult
$Res call({
 List<UserModel> items, int page, int limit, int totalCount, bool hasMore
});




}
/// @nodoc
class __$UserPageCopyWithImpl<$Res>
    implements _$UserPageCopyWith<$Res> {
  __$UserPageCopyWithImpl(this._self, this._then);

  final _UserPage _self;
  final $Res Function(_UserPage) _then;

/// Create a copy of UserPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? limit = null,Object? totalCount = null,Object? hasMore = null,}) {
  return _then(_UserPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<UserModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
