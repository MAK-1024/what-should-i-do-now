// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'suggestion_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SuggestionState {

 String? get selectedCategoryId; List<Category> get categories;
/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuggestionStateCopyWith<SuggestionState> get copyWith => _$SuggestionStateCopyWithImpl<SuggestionState>(this as SuggestionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SuggestionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuggestionState&&(identical(other.selectedCategoryId, _this.selectedCategoryId) || other.selectedCategoryId == _this.selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _this.categories));
}


@override
int get hashCode {
  final _this = this as SuggestionState;
  return Object.hash(runtimeType,_this.selectedCategoryId,const DeepCollectionEquality().hash(_this.categories));
}

@override
String toString() {
  final _this = this as SuggestionState;
  return 'SuggestionState(selectedCategoryId: ${_this.selectedCategoryId}, categories: ${_this.categories})';
}


}

/// @nodoc
abstract mixin class $SuggestionStateCopyWith<$Res>  {
  factory $SuggestionStateCopyWith(SuggestionState value, $Res Function(SuggestionState) _then) = _$SuggestionStateCopyWithImpl;
@useResult
$Res call({
 String? selectedCategoryId, List<Category> categories
});




}
/// @nodoc
class _$SuggestionStateCopyWithImpl<$Res>
    implements $SuggestionStateCopyWith<$Res> {
  _$SuggestionStateCopyWithImpl(this._self, this._then);

  final SuggestionState _self;
  final $Res Function(SuggestionState) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_self.copyWith(
selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}

}


/// Adds pattern-matching-related methods to [SuggestionState].
extension SuggestionStatePatterns on SuggestionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _Loading value)?  loading,TResult Function( _Suggesting value)?  suggesting,TResult Function( _HasActiveTask value)?  hasActiveTask,TResult Function( _HasSuggestion value)?  hasSuggestion,TResult Function( _Empty value)?  empty,TResult Function( _EmptyForCategory value)?  emptyForCategory,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Suggesting() when suggesting != null:
return suggesting(_that);case _HasActiveTask() when hasActiveTask != null:
return hasActiveTask(_that);case _HasSuggestion() when hasSuggestion != null:
return hasSuggestion(_that);case _Empty() when empty != null:
return empty(_that);case _EmptyForCategory() when emptyForCategory != null:
return emptyForCategory(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _Loading value)  loading,required TResult Function( _Suggesting value)  suggesting,required TResult Function( _HasActiveTask value)  hasActiveTask,required TResult Function( _HasSuggestion value)  hasSuggestion,required TResult Function( _Empty value)  empty,required TResult Function( _EmptyForCategory value)  emptyForCategory,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _Loading():
return loading(_that);case _Suggesting():
return suggesting(_that);case _HasActiveTask():
return hasActiveTask(_that);case _HasSuggestion():
return hasSuggestion(_that);case _Empty():
return empty(_that);case _EmptyForCategory():
return emptyForCategory(_that);case _Error():
return error(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _Loading value)?  loading,TResult? Function( _Suggesting value)?  suggesting,TResult? Function( _HasActiveTask value)?  hasActiveTask,TResult? Function( _HasSuggestion value)?  hasSuggestion,TResult? Function( _Empty value)?  empty,TResult? Function( _EmptyForCategory value)?  emptyForCategory,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Suggesting() when suggesting != null:
return suggesting(_that);case _HasActiveTask() when hasActiveTask != null:
return hasActiveTask(_that);case _HasSuggestion() when hasSuggestion != null:
return hasSuggestion(_that);case _Empty() when empty != null:
return empty(_that);case _EmptyForCategory() when emptyForCategory != null:
return emptyForCategory(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? selectedCategoryId,  List<Category> categories)?  initial,TResult Function( String? selectedCategoryId,  List<Category> categories)?  loading,TResult Function( String? selectedCategoryId,  List<Category> categories)?  suggesting,TResult Function( Task activeTask,  String? selectedCategoryId,  List<Category> categories)?  hasActiveTask,TResult Function( Task suggestedTask,  List<String> excludedIds,  String? selectedCategoryId,  List<Category> categories)?  hasSuggestion,TResult Function( String message,  String? selectedCategoryId,  List<Category> categories)?  empty,TResult Function( String categoryId,  String? selectedCategoryId,  List<Category> categories)?  emptyForCategory,TResult Function( String message,  String? selectedCategoryId,  List<Category> categories)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that.selectedCategoryId,_that.categories);case _Loading() when loading != null:
return loading(_that.selectedCategoryId,_that.categories);case _Suggesting() when suggesting != null:
return suggesting(_that.selectedCategoryId,_that.categories);case _HasActiveTask() when hasActiveTask != null:
return hasActiveTask(_that.activeTask,_that.selectedCategoryId,_that.categories);case _HasSuggestion() when hasSuggestion != null:
return hasSuggestion(_that.suggestedTask,_that.excludedIds,_that.selectedCategoryId,_that.categories);case _Empty() when empty != null:
return empty(_that.message,_that.selectedCategoryId,_that.categories);case _EmptyForCategory() when emptyForCategory != null:
return emptyForCategory(_that.categoryId,_that.selectedCategoryId,_that.categories);case _Error() when error != null:
return error(_that.message,_that.selectedCategoryId,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? selectedCategoryId,  List<Category> categories)  initial,required TResult Function( String? selectedCategoryId,  List<Category> categories)  loading,required TResult Function( String? selectedCategoryId,  List<Category> categories)  suggesting,required TResult Function( Task activeTask,  String? selectedCategoryId,  List<Category> categories)  hasActiveTask,required TResult Function( Task suggestedTask,  List<String> excludedIds,  String? selectedCategoryId,  List<Category> categories)  hasSuggestion,required TResult Function( String message,  String? selectedCategoryId,  List<Category> categories)  empty,required TResult Function( String categoryId,  String? selectedCategoryId,  List<Category> categories)  emptyForCategory,required TResult Function( String message,  String? selectedCategoryId,  List<Category> categories)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial(_that.selectedCategoryId,_that.categories);case _Loading():
return loading(_that.selectedCategoryId,_that.categories);case _Suggesting():
return suggesting(_that.selectedCategoryId,_that.categories);case _HasActiveTask():
return hasActiveTask(_that.activeTask,_that.selectedCategoryId,_that.categories);case _HasSuggestion():
return hasSuggestion(_that.suggestedTask,_that.excludedIds,_that.selectedCategoryId,_that.categories);case _Empty():
return empty(_that.message,_that.selectedCategoryId,_that.categories);case _EmptyForCategory():
return emptyForCategory(_that.categoryId,_that.selectedCategoryId,_that.categories);case _Error():
return error(_that.message,_that.selectedCategoryId,_that.categories);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? selectedCategoryId,  List<Category> categories)?  initial,TResult? Function( String? selectedCategoryId,  List<Category> categories)?  loading,TResult? Function( String? selectedCategoryId,  List<Category> categories)?  suggesting,TResult? Function( Task activeTask,  String? selectedCategoryId,  List<Category> categories)?  hasActiveTask,TResult? Function( Task suggestedTask,  List<String> excludedIds,  String? selectedCategoryId,  List<Category> categories)?  hasSuggestion,TResult? Function( String message,  String? selectedCategoryId,  List<Category> categories)?  empty,TResult? Function( String categoryId,  String? selectedCategoryId,  List<Category> categories)?  emptyForCategory,TResult? Function( String message,  String? selectedCategoryId,  List<Category> categories)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that.selectedCategoryId,_that.categories);case _Loading() when loading != null:
return loading(_that.selectedCategoryId,_that.categories);case _Suggesting() when suggesting != null:
return suggesting(_that.selectedCategoryId,_that.categories);case _HasActiveTask() when hasActiveTask != null:
return hasActiveTask(_that.activeTask,_that.selectedCategoryId,_that.categories);case _HasSuggestion() when hasSuggestion != null:
return hasSuggestion(_that.suggestedTask,_that.excludedIds,_that.selectedCategoryId,_that.categories);case _Empty() when empty != null:
return empty(_that.message,_that.selectedCategoryId,_that.categories);case _EmptyForCategory() when emptyForCategory != null:
return emptyForCategory(_that.categoryId,_that.selectedCategoryId,_that.categories);case _Error() when error != null:
return error(_that.message,_that.selectedCategoryId,_that.categories);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements SuggestionState {
  const _Initial({this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _categories = categories;
  

@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InitialCopyWith<_Initial> get copyWith => __$InitialCopyWithImpl<_Initial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.initial(selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$InitialCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$InitialCopyWith(_Initial value, $Res Function(_Initial) _then) = __$InitialCopyWithImpl;
@override @useResult
$Res call({
 String? selectedCategoryId, List<Category> categories
});




}
/// @nodoc
class __$InitialCopyWithImpl<$Res>
    implements _$InitialCopyWith<$Res> {
  __$InitialCopyWithImpl(this._self, this._then);

  final _Initial _self;
  final $Res Function(_Initial) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_Initial(
selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}


}

/// @nodoc


class _Loading implements SuggestionState {
  const _Loading({this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _categories = categories;
  

@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadingCopyWith<_Loading> get copyWith => __$LoadingCopyWithImpl<_Loading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.loading(selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$LoadingCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$LoadingCopyWith(_Loading value, $Res Function(_Loading) _then) = __$LoadingCopyWithImpl;
@override @useResult
$Res call({
 String? selectedCategoryId, List<Category> categories
});




}
/// @nodoc
class __$LoadingCopyWithImpl<$Res>
    implements _$LoadingCopyWith<$Res> {
  __$LoadingCopyWithImpl(this._self, this._then);

  final _Loading _self;
  final $Res Function(_Loading) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_Loading(
selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}


}

/// @nodoc


class _Suggesting implements SuggestionState {
  const _Suggesting({this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _categories = categories;
  

@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SuggestingCopyWith<_Suggesting> get copyWith => __$SuggestingCopyWithImpl<_Suggesting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Suggesting&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.suggesting(selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$SuggestingCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$SuggestingCopyWith(_Suggesting value, $Res Function(_Suggesting) _then) = __$SuggestingCopyWithImpl;
@override @useResult
$Res call({
 String? selectedCategoryId, List<Category> categories
});




}
/// @nodoc
class __$SuggestingCopyWithImpl<$Res>
    implements _$SuggestingCopyWith<$Res> {
  __$SuggestingCopyWithImpl(this._self, this._then);

  final _Suggesting _self;
  final $Res Function(_Suggesting) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_Suggesting(
selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}


}

/// @nodoc


class _HasActiveTask implements SuggestionState {
  const _HasActiveTask({required this.activeTask, this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _categories = categories;
  

 final  Task activeTask;
@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HasActiveTaskCopyWith<_HasActiveTask> get copyWith => __$HasActiveTaskCopyWithImpl<_HasActiveTask>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HasActiveTask&&(identical(other.activeTask, activeTask) || other.activeTask == activeTask)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,activeTask,selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.hasActiveTask(activeTask: $activeTask, selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$HasActiveTaskCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$HasActiveTaskCopyWith(_HasActiveTask value, $Res Function(_HasActiveTask) _then) = __$HasActiveTaskCopyWithImpl;
@override @useResult
$Res call({
 Task activeTask, String? selectedCategoryId, List<Category> categories
});


$TaskCopyWith<$Res> get activeTask;

}
/// @nodoc
class __$HasActiveTaskCopyWithImpl<$Res>
    implements _$HasActiveTaskCopyWith<$Res> {
  __$HasActiveTaskCopyWithImpl(this._self, this._then);

  final _HasActiveTask _self;
  final $Res Function(_HasActiveTask) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? activeTask = null,Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_HasActiveTask(
activeTask: null == activeTask ? _self.activeTask : activeTask // ignore: cast_nullable_to_non_nullable
as Task,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskCopyWith<$Res> get activeTask {
  
  return $TaskCopyWith<$Res>(_self.activeTask, (value) {
    return _then(_self.copyWith(activeTask: value));
  });
}
}

/// @nodoc


class _HasSuggestion implements SuggestionState {
  const _HasSuggestion({required this.suggestedTask, required  List<String> excludedIds, this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _excludedIds = excludedIds,_categories = categories;
  

 final  Task suggestedTask;
 final  List<String> _excludedIds;
 List<String> get excludedIds {
  if (_excludedIds is EqualUnmodifiableListView) return _excludedIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_excludedIds);
}

@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HasSuggestionCopyWith<_HasSuggestion> get copyWith => __$HasSuggestionCopyWithImpl<_HasSuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HasSuggestion&&(identical(other.suggestedTask, suggestedTask) || other.suggestedTask == suggestedTask)&&const DeepCollectionEquality().equals(other.excludedIds, _excludedIds)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,suggestedTask,const DeepCollectionEquality().hash(_excludedIds),selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.hasSuggestion(suggestedTask: $suggestedTask, excludedIds: $excludedIds, selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$HasSuggestionCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$HasSuggestionCopyWith(_HasSuggestion value, $Res Function(_HasSuggestion) _then) = __$HasSuggestionCopyWithImpl;
@override @useResult
$Res call({
 Task suggestedTask, List<String> excludedIds, String? selectedCategoryId, List<Category> categories
});


$TaskCopyWith<$Res> get suggestedTask;

}
/// @nodoc
class __$HasSuggestionCopyWithImpl<$Res>
    implements _$HasSuggestionCopyWith<$Res> {
  __$HasSuggestionCopyWithImpl(this._self, this._then);

  final _HasSuggestion _self;
  final $Res Function(_HasSuggestion) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? suggestedTask = null,Object? excludedIds = null,Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_HasSuggestion(
suggestedTask: null == suggestedTask ? _self.suggestedTask : suggestedTask // ignore: cast_nullable_to_non_nullable
as Task,excludedIds: null == excludedIds ? _self._excludedIds : excludedIds // ignore: cast_nullable_to_non_nullable
as List<String>,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskCopyWith<$Res> get suggestedTask {
  
  return $TaskCopyWith<$Res>(_self.suggestedTask, (value) {
    return _then(_self.copyWith(suggestedTask: value));
  });
}
}

/// @nodoc


class _Empty implements SuggestionState {
  const _Empty({required this.message, this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _categories = categories;
  

 final  String message;
@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmptyCopyWith<_Empty> get copyWith => __$EmptyCopyWithImpl<_Empty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Empty&&(identical(other.message, message) || other.message == message)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.empty(message: $message, selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$EmptyCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$EmptyCopyWith(_Empty value, $Res Function(_Empty) _then) = __$EmptyCopyWithImpl;
@override @useResult
$Res call({
 String message, String? selectedCategoryId, List<Category> categories
});




}
/// @nodoc
class __$EmptyCopyWithImpl<$Res>
    implements _$EmptyCopyWith<$Res> {
  __$EmptyCopyWithImpl(this._self, this._then);

  final _Empty _self;
  final $Res Function(_Empty) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_Empty(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}


}

/// @nodoc


class _EmptyForCategory implements SuggestionState {
  const _EmptyForCategory({required this.categoryId, this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _categories = categories;
  

 final  String categoryId;
@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmptyForCategoryCopyWith<_EmptyForCategory> get copyWith => __$EmptyForCategoryCopyWithImpl<_EmptyForCategory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmptyForCategory&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.emptyForCategory(categoryId: $categoryId, selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$EmptyForCategoryCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$EmptyForCategoryCopyWith(_EmptyForCategory value, $Res Function(_EmptyForCategory) _then) = __$EmptyForCategoryCopyWithImpl;
@override @useResult
$Res call({
 String categoryId, String? selectedCategoryId, List<Category> categories
});




}
/// @nodoc
class __$EmptyForCategoryCopyWithImpl<$Res>
    implements _$EmptyForCategoryCopyWith<$Res> {
  __$EmptyForCategoryCopyWithImpl(this._self, this._then);

  final _EmptyForCategory _self;
  final $Res Function(_EmptyForCategory) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_EmptyForCategory(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}


}

/// @nodoc


class _Error implements SuggestionState {
  const _Error({required this.message, this.selectedCategoryId,  List<Category> categories = const <Category>[]}): _categories = categories;
  

 final  String message;
@override final  String? selectedCategoryId;
 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ErrorCopyWith<_Error> get copyWith => __$ErrorCopyWithImpl<_Error>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Error&&(identical(other.message, message) || other.message == message)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.categories, _categories));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,selectedCategoryId,const DeepCollectionEquality().hash(_categories));
}

@override
String toString() {
    return 'SuggestionState.error(message: $message, selectedCategoryId: $selectedCategoryId, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $SuggestionStateCopyWith<$Res> {
  factory _$ErrorCopyWith(_Error value, $Res Function(_Error) _then) = __$ErrorCopyWithImpl;
@override @useResult
$Res call({
 String message, String? selectedCategoryId, List<Category> categories
});




}
/// @nodoc
class __$ErrorCopyWithImpl<$Res>
    implements _$ErrorCopyWith<$Res> {
  __$ErrorCopyWithImpl(this._self, this._then);

  final _Error _self;
  final $Res Function(_Error) _then;

/// Create a copy of SuggestionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? selectedCategoryId = freezed,Object? categories = null,}) {
  return _then(_Error(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,
  ));
}


}

// dart format on
