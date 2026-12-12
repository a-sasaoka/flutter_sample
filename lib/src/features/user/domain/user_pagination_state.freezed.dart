// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_pagination_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserPaginationState {

 List<UserModel> get items; DateTime? get lastFetchedAt; int get currentPage; bool get hasMore; bool get isLoadingNextPage; Object? get nextPageError;
/// Create a copy of UserPaginationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPaginationStateCopyWith<UserPaginationState> get copyWith => _$UserPaginationStateCopyWithImpl<UserPaginationState>(this as UserPaginationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserPaginationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPaginationState&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.lastFetchedAt, _this.lastFetchedAt) || other.lastFetchedAt == _this.lastFetchedAt)&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.isLoadingNextPage, _this.isLoadingNextPage) || other.isLoadingNextPage == _this.isLoadingNextPage)&&const DeepCollectionEquality().equals(other.nextPageError, _this.nextPageError));
}


@override
int get hashCode {
  final _this = this as UserPaginationState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.lastFetchedAt,_this.currentPage,_this.hasMore,_this.isLoadingNextPage,const DeepCollectionEquality().hash(_this.nextPageError));
}

@override
String toString() {
  final _this = this as UserPaginationState;
  return 'UserPaginationState(items: ${_this.items}, lastFetchedAt: ${_this.lastFetchedAt}, currentPage: ${_this.currentPage}, hasMore: ${_this.hasMore}, isLoadingNextPage: ${_this.isLoadingNextPage}, nextPageError: ${_this.nextPageError})';
}


}

/// @nodoc
abstract mixin class $UserPaginationStateCopyWith<$Res>  {
  factory $UserPaginationStateCopyWith(UserPaginationState value, $Res Function(UserPaginationState) _then) = _$UserPaginationStateCopyWithImpl;
@useResult
$Res call({
 List<UserModel> items, DateTime? lastFetchedAt, int currentPage, bool hasMore, bool isLoadingNextPage, Object? nextPageError
});




}
/// @nodoc
class _$UserPaginationStateCopyWithImpl<$Res>
    implements $UserPaginationStateCopyWith<$Res> {
  _$UserPaginationStateCopyWithImpl(this._self, this._then);

  final UserPaginationState _self;
  final $Res Function(UserPaginationState) _then;

/// Create a copy of UserPaginationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? lastFetchedAt = freezed,Object? currentPage = null,Object? hasMore = null,Object? isLoadingNextPage = null,Object? nextPageError = freezed,}) {
  return _then(UserPaginationState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<UserModel>,lastFetchedAt: freezed == lastFetchedAt ? _self.lastFetchedAt : lastFetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingNextPage: null == isLoadingNextPage ? _self.isLoadingNextPage : isLoadingNextPage // ignore: cast_nullable_to_non_nullable
as bool,nextPageError: freezed == nextPageError ? _self.nextPageError : nextPageError ,
  ));
}

}


/// Adds pattern-matching-related methods to [UserPaginationState].
extension UserPaginationStatePatterns on UserPaginationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPaginationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPaginationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPaginationState value)  $default,){
final _that = this;
switch (_that) {
case _UserPaginationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPaginationState value)?  $default,){
final _that = this;
switch (_that) {
case _UserPaginationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<UserModel> items,  DateTime? lastFetchedAt,  int currentPage,  bool hasMore,  bool isLoadingNextPage,  Object? nextPageError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPaginationState() when $default != null:
return $default(_that.items,_that.lastFetchedAt,_that.currentPage,_that.hasMore,_that.isLoadingNextPage,_that.nextPageError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<UserModel> items,  DateTime? lastFetchedAt,  int currentPage,  bool hasMore,  bool isLoadingNextPage,  Object? nextPageError)  $default,) {final _that = this;
switch (_that) {
case _UserPaginationState():
return $default(_that.items,_that.lastFetchedAt,_that.currentPage,_that.hasMore,_that.isLoadingNextPage,_that.nextPageError);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<UserModel> items,  DateTime? lastFetchedAt,  int currentPage,  bool hasMore,  bool isLoadingNextPage,  Object? nextPageError)?  $default,) {final _that = this;
switch (_that) {
case _UserPaginationState() when $default != null:
return $default(_that.items,_that.lastFetchedAt,_that.currentPage,_that.hasMore,_that.isLoadingNextPage,_that.nextPageError);case _:
  return null;

}
}

}

/// @nodoc


class _UserPaginationState implements UserPaginationState {
  const _UserPaginationState({required  List<UserModel> items, this.lastFetchedAt, this.currentPage = 1, this.hasMore = false, this.isLoadingNextPage = false, this.nextPageError}): _items = items;
  

 final  List<UserModel> _items;
@override List<UserModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  DateTime? lastFetchedAt;
@override@JsonKey() final  int currentPage;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool isLoadingNextPage;
@override final  Object? nextPageError;

/// Create a copy of UserPaginationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPaginationStateCopyWith<_UserPaginationState> get copyWith => __$UserPaginationStateCopyWithImpl<_UserPaginationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPaginationState&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.lastFetchedAt, lastFetchedAt) || other.lastFetchedAt == lastFetchedAt)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isLoadingNextPage, isLoadingNextPage) || other.isLoadingNextPage == isLoadingNextPage)&&const DeepCollectionEquality().equals(other.nextPageError, nextPageError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),lastFetchedAt,currentPage,hasMore,isLoadingNextPage,const DeepCollectionEquality().hash(nextPageError));
}

@override
String toString() {
    return 'UserPaginationState(items: $items, lastFetchedAt: $lastFetchedAt, currentPage: $currentPage, hasMore: $hasMore, isLoadingNextPage: $isLoadingNextPage, nextPageError: $nextPageError)';
}


}

/// @nodoc
abstract mixin class _$UserPaginationStateCopyWith<$Res> implements $UserPaginationStateCopyWith<$Res> {
  factory _$UserPaginationStateCopyWith(_UserPaginationState value, $Res Function(_UserPaginationState) _then) = __$UserPaginationStateCopyWithImpl;
@override @useResult
$Res call({
 List<UserModel> items, DateTime? lastFetchedAt, int currentPage, bool hasMore, bool isLoadingNextPage, Object? nextPageError
});




}
/// @nodoc
class __$UserPaginationStateCopyWithImpl<$Res>
    implements _$UserPaginationStateCopyWith<$Res> {
  __$UserPaginationStateCopyWithImpl(this._self, this._then);

  final _UserPaginationState _self;
  final $Res Function(_UserPaginationState) _then;

/// Create a copy of UserPaginationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? lastFetchedAt = freezed,Object? currentPage = null,Object? hasMore = null,Object? isLoadingNextPage = null,Object? nextPageError = freezed,}) {
  return _then(_UserPaginationState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<UserModel>,lastFetchedAt: freezed == lastFetchedAt ? _self.lastFetchedAt : lastFetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingNextPage: null == isLoadingNextPage ? _self.isLoadingNextPage : isLoadingNextPage // ignore: cast_nullable_to_non_nullable
as bool,nextPageError: freezed == nextPageError ? _self.nextPageError : nextPageError ,
  ));
}


}

// dart format on
