// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState()';
}


}

/// @nodoc
class $AuthStateCopyWith<$Res>  {
$AuthStateCopyWith(AuthState _, $Res Function(AuthState) __);
}


/// Adds pattern-matching-related methods to [AuthState].
extension AuthStatePatterns on AuthState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _Loading value)?  loading,TResult Function( _Authenticated value)?  authenticated,TResult Function( _AwaitingEmailVerification value)?  awaitingEmailVerification,TResult Function( _PasswordResetCodeSent value)?  passwordResetCodeSent,TResult Function( _PasswordRecoveryVerified value)?  passwordRecoveryVerified,TResult Function( _PasswordResetSuccess value)?  passwordResetSuccess,TResult Function( _PasswordUpdated value)?  passwordUpdated,TResult Function( _Unauthenticated value)?  unauthenticated,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Authenticated() when authenticated != null:
return authenticated(_that);case _AwaitingEmailVerification() when awaitingEmailVerification != null:
return awaitingEmailVerification(_that);case _PasswordResetCodeSent() when passwordResetCodeSent != null:
return passwordResetCodeSent(_that);case _PasswordRecoveryVerified() when passwordRecoveryVerified != null:
return passwordRecoveryVerified(_that);case _PasswordResetSuccess() when passwordResetSuccess != null:
return passwordResetSuccess(_that);case _PasswordUpdated() when passwordUpdated != null:
return passwordUpdated(_that);case _Unauthenticated() when unauthenticated != null:
return unauthenticated(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _Loading value)  loading,required TResult Function( _Authenticated value)  authenticated,required TResult Function( _AwaitingEmailVerification value)  awaitingEmailVerification,required TResult Function( _PasswordResetCodeSent value)  passwordResetCodeSent,required TResult Function( _PasswordRecoveryVerified value)  passwordRecoveryVerified,required TResult Function( _PasswordResetSuccess value)  passwordResetSuccess,required TResult Function( _PasswordUpdated value)  passwordUpdated,required TResult Function( _Unauthenticated value)  unauthenticated,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _Loading():
return loading(_that);case _Authenticated():
return authenticated(_that);case _AwaitingEmailVerification():
return awaitingEmailVerification(_that);case _PasswordResetCodeSent():
return passwordResetCodeSent(_that);case _PasswordRecoveryVerified():
return passwordRecoveryVerified(_that);case _PasswordResetSuccess():
return passwordResetSuccess(_that);case _PasswordUpdated():
return passwordUpdated(_that);case _Unauthenticated():
return unauthenticated(_that);case _Error():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _Loading value)?  loading,TResult? Function( _Authenticated value)?  authenticated,TResult? Function( _AwaitingEmailVerification value)?  awaitingEmailVerification,TResult? Function( _PasswordResetCodeSent value)?  passwordResetCodeSent,TResult? Function( _PasswordRecoveryVerified value)?  passwordRecoveryVerified,TResult? Function( _PasswordResetSuccess value)?  passwordResetSuccess,TResult? Function( _PasswordUpdated value)?  passwordUpdated,TResult? Function( _Unauthenticated value)?  unauthenticated,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Authenticated() when authenticated != null:
return authenticated(_that);case _AwaitingEmailVerification() when awaitingEmailVerification != null:
return awaitingEmailVerification(_that);case _PasswordResetCodeSent() when passwordResetCodeSent != null:
return passwordResetCodeSent(_that);case _PasswordRecoveryVerified() when passwordRecoveryVerified != null:
return passwordRecoveryVerified(_that);case _PasswordResetSuccess() when passwordResetSuccess != null:
return passwordResetSuccess(_that);case _PasswordUpdated() when passwordUpdated != null:
return passwordUpdated(_that);case _Unauthenticated() when unauthenticated != null:
return unauthenticated(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( UserProfile profile)?  authenticated,TResult Function( String email,  String password,  String displayName)?  awaitingEmailVerification,TResult Function( String email)?  passwordResetCodeSent,TResult Function()?  passwordRecoveryVerified,TResult Function( UserProfile profile)?  passwordResetSuccess,TResult Function()?  passwordUpdated,TResult Function()?  unauthenticated,TResult Function( String message,  AppErrorCode? errorCode)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Authenticated() when authenticated != null:
return authenticated(_that.profile);case _AwaitingEmailVerification() when awaitingEmailVerification != null:
return awaitingEmailVerification(_that.email,_that.password,_that.displayName);case _PasswordResetCodeSent() when passwordResetCodeSent != null:
return passwordResetCodeSent(_that.email);case _PasswordRecoveryVerified() when passwordRecoveryVerified != null:
return passwordRecoveryVerified();case _PasswordResetSuccess() when passwordResetSuccess != null:
return passwordResetSuccess(_that.profile);case _PasswordUpdated() when passwordUpdated != null:
return passwordUpdated();case _Unauthenticated() when unauthenticated != null:
return unauthenticated();case _Error() when error != null:
return error(_that.message,_that.errorCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( UserProfile profile)  authenticated,required TResult Function( String email,  String password,  String displayName)  awaitingEmailVerification,required TResult Function( String email)  passwordResetCodeSent,required TResult Function()  passwordRecoveryVerified,required TResult Function( UserProfile profile)  passwordResetSuccess,required TResult Function()  passwordUpdated,required TResult Function()  unauthenticated,required TResult Function( String message,  AppErrorCode? errorCode)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Authenticated():
return authenticated(_that.profile);case _AwaitingEmailVerification():
return awaitingEmailVerification(_that.email,_that.password,_that.displayName);case _PasswordResetCodeSent():
return passwordResetCodeSent(_that.email);case _PasswordRecoveryVerified():
return passwordRecoveryVerified();case _PasswordResetSuccess():
return passwordResetSuccess(_that.profile);case _PasswordUpdated():
return passwordUpdated();case _Unauthenticated():
return unauthenticated();case _Error():
return error(_that.message,_that.errorCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( UserProfile profile)?  authenticated,TResult? Function( String email,  String password,  String displayName)?  awaitingEmailVerification,TResult? Function( String email)?  passwordResetCodeSent,TResult? Function()?  passwordRecoveryVerified,TResult? Function( UserProfile profile)?  passwordResetSuccess,TResult? Function()?  passwordUpdated,TResult? Function()?  unauthenticated,TResult? Function( String message,  AppErrorCode? errorCode)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Authenticated() when authenticated != null:
return authenticated(_that.profile);case _AwaitingEmailVerification() when awaitingEmailVerification != null:
return awaitingEmailVerification(_that.email,_that.password,_that.displayName);case _PasswordResetCodeSent() when passwordResetCodeSent != null:
return passwordResetCodeSent(_that.email);case _PasswordRecoveryVerified() when passwordRecoveryVerified != null:
return passwordRecoveryVerified();case _PasswordResetSuccess() when passwordResetSuccess != null:
return passwordResetSuccess(_that.profile);case _PasswordUpdated() when passwordUpdated != null:
return passwordUpdated();case _Unauthenticated() when unauthenticated != null:
return unauthenticated();case _Error() when error != null:
return error(_that.message,_that.errorCode);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements AuthState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState.initial()';
}


}




/// @nodoc


class _Loading implements AuthState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState.loading()';
}


}




/// @nodoc


class _Authenticated implements AuthState {
  const _Authenticated({required this.profile});
  

 final  UserProfile profile;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticatedCopyWith<_Authenticated> get copyWith => __$AuthenticatedCopyWithImpl<_Authenticated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Authenticated&&(identical(other.profile, profile) || other.profile == profile));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profile);
}

@override
String toString() {
    return 'AuthState.authenticated(profile: $profile)';
}


}

/// @nodoc
abstract mixin class _$AuthenticatedCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$AuthenticatedCopyWith(_Authenticated value, $Res Function(_Authenticated) _then) = __$AuthenticatedCopyWithImpl;
@useResult
$Res call({
 UserProfile profile
});


$UserProfileCopyWith<$Res> get profile;

}
/// @nodoc
class __$AuthenticatedCopyWithImpl<$Res>
    implements _$AuthenticatedCopyWith<$Res> {
  __$AuthenticatedCopyWithImpl(this._self, this._then);

  final _Authenticated _self;
  final $Res Function(_Authenticated) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profile = null,}) {
  return _then(_Authenticated(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserProfile,
  ));
}

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get profile {
  
  return $UserProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

/// @nodoc


class _AwaitingEmailVerification implements AuthState {
  const _AwaitingEmailVerification({required this.email, this.password = '', this.displayName = ''});
  

 final  String email;
@JsonKey() final  String password;
@JsonKey() final  String displayName;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AwaitingEmailVerificationCopyWith<_AwaitingEmailVerification> get copyWith => __$AwaitingEmailVerificationCopyWithImpl<_AwaitingEmailVerification>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AwaitingEmailVerification&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password)&&(identical(other.displayName, displayName) || other.displayName == displayName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,email,password,displayName);
}

@override
String toString() {
    return 'AuthState.awaitingEmailVerification(email: $email, password: $password, displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$AwaitingEmailVerificationCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$AwaitingEmailVerificationCopyWith(_AwaitingEmailVerification value, $Res Function(_AwaitingEmailVerification) _then) = __$AwaitingEmailVerificationCopyWithImpl;
@useResult
$Res call({
 String email, String password, String displayName
});




}
/// @nodoc
class __$AwaitingEmailVerificationCopyWithImpl<$Res>
    implements _$AwaitingEmailVerificationCopyWith<$Res> {
  __$AwaitingEmailVerificationCopyWithImpl(this._self, this._then);

  final _AwaitingEmailVerification _self;
  final $Res Function(_AwaitingEmailVerification) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,Object? password = null,Object? displayName = null,}) {
  return _then(_AwaitingEmailVerification(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _PasswordResetCodeSent implements AuthState {
  const _PasswordResetCodeSent({required this.email});
  

 final  String email;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordResetCodeSentCopyWith<_PasswordResetCodeSent> get copyWith => __$PasswordResetCodeSentCopyWithImpl<_PasswordResetCodeSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordResetCodeSent&&(identical(other.email, email) || other.email == email));
}


@override
int get hashCode {
    return Object.hash(runtimeType,email);
}

@override
String toString() {
    return 'AuthState.passwordResetCodeSent(email: $email)';
}


}

/// @nodoc
abstract mixin class _$PasswordResetCodeSentCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$PasswordResetCodeSentCopyWith(_PasswordResetCodeSent value, $Res Function(_PasswordResetCodeSent) _then) = __$PasswordResetCodeSentCopyWithImpl;
@useResult
$Res call({
 String email
});




}
/// @nodoc
class __$PasswordResetCodeSentCopyWithImpl<$Res>
    implements _$PasswordResetCodeSentCopyWith<$Res> {
  __$PasswordResetCodeSentCopyWithImpl(this._self, this._then);

  final _PasswordResetCodeSent _self;
  final $Res Function(_PasswordResetCodeSent) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? email = null,}) {
  return _then(_PasswordResetCodeSent(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _PasswordRecoveryVerified implements AuthState {
  const _PasswordRecoveryVerified();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordRecoveryVerified);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState.passwordRecoveryVerified()';
}


}




/// @nodoc


class _PasswordResetSuccess implements AuthState {
  const _PasswordResetSuccess({required this.profile});
  

 final  UserProfile profile;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasswordResetSuccessCopyWith<_PasswordResetSuccess> get copyWith => __$PasswordResetSuccessCopyWithImpl<_PasswordResetSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordResetSuccess&&(identical(other.profile, profile) || other.profile == profile));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profile);
}

@override
String toString() {
    return 'AuthState.passwordResetSuccess(profile: $profile)';
}


}

/// @nodoc
abstract mixin class _$PasswordResetSuccessCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$PasswordResetSuccessCopyWith(_PasswordResetSuccess value, $Res Function(_PasswordResetSuccess) _then) = __$PasswordResetSuccessCopyWithImpl;
@useResult
$Res call({
 UserProfile profile
});


$UserProfileCopyWith<$Res> get profile;

}
/// @nodoc
class __$PasswordResetSuccessCopyWithImpl<$Res>
    implements _$PasswordResetSuccessCopyWith<$Res> {
  __$PasswordResetSuccessCopyWithImpl(this._self, this._then);

  final _PasswordResetSuccess _self;
  final $Res Function(_PasswordResetSuccess) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profile = null,}) {
  return _then(_PasswordResetSuccess(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserProfile,
  ));
}

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get profile {
  
  return $UserProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

/// @nodoc


class _PasswordUpdated implements AuthState {
  const _PasswordUpdated();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordUpdated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState.passwordUpdated()';
}


}




/// @nodoc


class _Unauthenticated implements AuthState {
  const _Unauthenticated();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Unauthenticated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthState.unauthenticated()';
}


}




/// @nodoc


class _Error implements AuthState {
  const _Error({required this.message, this.errorCode});
  

 final  String message;
 final  AppErrorCode? errorCode;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ErrorCopyWith<_Error> get copyWith => __$ErrorCopyWithImpl<_Error>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Error&&(identical(other.message, message) || other.message == message)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,errorCode);
}

@override
String toString() {
    return 'AuthState.error(message: $message, errorCode: $errorCode)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$ErrorCopyWith(_Error value, $Res Function(_Error) _then) = __$ErrorCopyWithImpl;
@useResult
$Res call({
 String message, AppErrorCode? errorCode
});




}
/// @nodoc
class __$ErrorCopyWithImpl<$Res>
    implements _$ErrorCopyWith<$Res> {
  __$ErrorCopyWithImpl(this._self, this._then);

  final _Error _self;
  final $Res Function(_Error) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,Object? errorCode = freezed,}) {
  return _then(_Error(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as AppErrorCode?,
  ));
}


}

// dart format on
