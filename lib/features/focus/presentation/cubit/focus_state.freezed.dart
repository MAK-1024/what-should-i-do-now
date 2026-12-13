// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'focus_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FocusState {

 int get selectedSeconds; int get totalSeconds; int get remainingSeconds; bool get isRunning; bool get isPaused; bool get isCompleted;
/// Create a copy of FocusState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FocusStateCopyWith<FocusState> get copyWith => _$FocusStateCopyWithImpl<FocusState>(this as FocusState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FocusState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FocusState&&(identical(other.selectedSeconds, _this.selectedSeconds) || other.selectedSeconds == _this.selectedSeconds)&&(identical(other.totalSeconds, _this.totalSeconds) || other.totalSeconds == _this.totalSeconds)&&(identical(other.remainingSeconds, _this.remainingSeconds) || other.remainingSeconds == _this.remainingSeconds)&&(identical(other.isRunning, _this.isRunning) || other.isRunning == _this.isRunning)&&(identical(other.isPaused, _this.isPaused) || other.isPaused == _this.isPaused)&&(identical(other.isCompleted, _this.isCompleted) || other.isCompleted == _this.isCompleted));
}


@override
int get hashCode {
  final _this = this as FocusState;
  return Object.hash(runtimeType,_this.selectedSeconds,_this.totalSeconds,_this.remainingSeconds,_this.isRunning,_this.isPaused,_this.isCompleted);
}

@override
String toString() {
  final _this = this as FocusState;
  return 'FocusState(selectedSeconds: ${_this.selectedSeconds}, totalSeconds: ${_this.totalSeconds}, remainingSeconds: ${_this.remainingSeconds}, isRunning: ${_this.isRunning}, isPaused: ${_this.isPaused}, isCompleted: ${_this.isCompleted})';
}


}

/// @nodoc
abstract mixin class $FocusStateCopyWith<$Res>  {
  factory $FocusStateCopyWith(FocusState value, $Res Function(FocusState) _then) = _$FocusStateCopyWithImpl;
@useResult
$Res call({
 int selectedSeconds, int totalSeconds, int remainingSeconds, bool isRunning, bool isPaused, bool isCompleted
});




}
/// @nodoc
class _$FocusStateCopyWithImpl<$Res>
    implements $FocusStateCopyWith<$Res> {
  _$FocusStateCopyWithImpl(this._self, this._then);

  final FocusState _self;
  final $Res Function(FocusState) _then;

/// Create a copy of FocusState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selectedSeconds = null,Object? totalSeconds = null,Object? remainingSeconds = null,Object? isRunning = null,Object? isPaused = null,Object? isCompleted = null,}) {
  return _then(FocusState(
selectedSeconds: null == selectedSeconds ? _self.selectedSeconds : selectedSeconds // ignore: cast_nullable_to_non_nullable
as int,totalSeconds: null == totalSeconds ? _self.totalSeconds : totalSeconds // ignore: cast_nullable_to_non_nullable
as int,remainingSeconds: null == remainingSeconds ? _self.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FocusState].
extension FocusStatePatterns on FocusState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FocusState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FocusState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FocusState value)  $default,){
final _that = this;
switch (_that) {
case _FocusState():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FocusState value)?  $default,){
final _that = this;
switch (_that) {
case _FocusState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int selectedSeconds,  int totalSeconds,  int remainingSeconds,  bool isRunning,  bool isPaused,  bool isCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FocusState() when $default != null:
return $default(_that.selectedSeconds,_that.totalSeconds,_that.remainingSeconds,_that.isRunning,_that.isPaused,_that.isCompleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int selectedSeconds,  int totalSeconds,  int remainingSeconds,  bool isRunning,  bool isPaused,  bool isCompleted)  $default,) {final _that = this;
switch (_that) {
case _FocusState():
return $default(_that.selectedSeconds,_that.totalSeconds,_that.remainingSeconds,_that.isRunning,_that.isPaused,_that.isCompleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int selectedSeconds,  int totalSeconds,  int remainingSeconds,  bool isRunning,  bool isPaused,  bool isCompleted)?  $default,) {final _that = this;
switch (_that) {
case _FocusState() when $default != null:
return $default(_that.selectedSeconds,_that.totalSeconds,_that.remainingSeconds,_that.isRunning,_that.isPaused,_that.isCompleted);case _:
  return null;

}
}

}

/// @nodoc


class _FocusState implements FocusState {
  const _FocusState({this.selectedSeconds = 1800, this.totalSeconds = 1800, this.remainingSeconds = 1800, this.isRunning = false, this.isPaused = false, this.isCompleted = false});
  

@override@JsonKey() final  int selectedSeconds;
@override@JsonKey() final  int totalSeconds;
@override@JsonKey() final  int remainingSeconds;
@override@JsonKey() final  bool isRunning;
@override@JsonKey() final  bool isPaused;
@override@JsonKey() final  bool isCompleted;

/// Create a copy of FocusState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FocusStateCopyWith<_FocusState> get copyWith => __$FocusStateCopyWithImpl<_FocusState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FocusState&&(identical(other.selectedSeconds, selectedSeconds) || other.selectedSeconds == selectedSeconds)&&(identical(other.totalSeconds, totalSeconds) || other.totalSeconds == totalSeconds)&&(identical(other.remainingSeconds, remainingSeconds) || other.remainingSeconds == remainingSeconds)&&(identical(other.isRunning, isRunning) || other.isRunning == isRunning)&&(identical(other.isPaused, isPaused) || other.isPaused == isPaused)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,selectedSeconds,totalSeconds,remainingSeconds,isRunning,isPaused,isCompleted);
}

@override
String toString() {
    return 'FocusState(selectedSeconds: $selectedSeconds, totalSeconds: $totalSeconds, remainingSeconds: $remainingSeconds, isRunning: $isRunning, isPaused: $isPaused, isCompleted: $isCompleted)';
}


}

/// @nodoc
abstract mixin class _$FocusStateCopyWith<$Res> implements $FocusStateCopyWith<$Res> {
  factory _$FocusStateCopyWith(_FocusState value, $Res Function(_FocusState) _then) = __$FocusStateCopyWithImpl;
@override @useResult
$Res call({
 int selectedSeconds, int totalSeconds, int remainingSeconds, bool isRunning, bool isPaused, bool isCompleted
});




}
/// @nodoc
class __$FocusStateCopyWithImpl<$Res>
    implements _$FocusStateCopyWith<$Res> {
  __$FocusStateCopyWithImpl(this._self, this._then);

  final _FocusState _self;
  final $Res Function(_FocusState) _then;

/// Create a copy of FocusState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedSeconds = null,Object? totalSeconds = null,Object? remainingSeconds = null,Object? isRunning = null,Object? isPaused = null,Object? isCompleted = null,}) {
  return _then(_FocusState(
selectedSeconds: null == selectedSeconds ? _self.selectedSeconds : selectedSeconds // ignore: cast_nullable_to_non_nullable
as int,totalSeconds: null == totalSeconds ? _self.totalSeconds : totalSeconds // ignore: cast_nullable_to_non_nullable
as int,remainingSeconds: null == remainingSeconds ? _self.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,isRunning: null == isRunning ? _self.isRunning : isRunning // ignore: cast_nullable_to_non_nullable
as bool,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
