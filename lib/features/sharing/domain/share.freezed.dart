// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'share.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Share {

 String get ownerId; List<String> get audienceIds; ShareMode get mode; DateTime get startsAt; DateTime get expiresAt;/// Started as "Always": offer to keep it going.
 bool get untilStopped;/// A trip's ETA (FR-17): where you're heading and when you'll get
/// there, kept current while navigating.
 String? get destination; DateTime? get eta;/// Stops by itself when navigation arrives (FR-17).
 bool get endsOnArrival;
/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShareCopyWith<Share> get copyWith => _$ShareCopyWithImpl<Share>(this as Share, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Share;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Share&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&const DeepCollectionEquality().equals(other.audienceIds, _this.audienceIds)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.untilStopped, _this.untilStopped) || other.untilStopped == _this.untilStopped)&&(identical(other.destination, _this.destination) || other.destination == _this.destination)&&(identical(other.eta, _this.eta) || other.eta == _this.eta)&&(identical(other.endsOnArrival, _this.endsOnArrival) || other.endsOnArrival == _this.endsOnArrival));
}


@override
int get hashCode {
  final _this = this as Share;
  return Object.hash(runtimeType,_this.ownerId,const DeepCollectionEquality().hash(_this.audienceIds),_this.mode,_this.startsAt,_this.expiresAt,_this.untilStopped,_this.destination,_this.eta,_this.endsOnArrival);
}

@override
String toString() {
  final _this = this as Share;
  return 'Share(ownerId: ${_this.ownerId}, audienceIds: ${_this.audienceIds}, mode: ${_this.mode}, startsAt: ${_this.startsAt}, expiresAt: ${_this.expiresAt}, untilStopped: ${_this.untilStopped}, destination: ${_this.destination}, eta: ${_this.eta}, endsOnArrival: ${_this.endsOnArrival})';
}


}

/// @nodoc
abstract mixin class $ShareCopyWith<$Res>  {
  factory $ShareCopyWith(Share value, $Res Function(Share) _then) = _$ShareCopyWithImpl;
@useResult
$Res call({
 String ownerId, List<String> audienceIds, ShareMode mode, DateTime startsAt, DateTime expiresAt, bool untilStopped, String? destination, DateTime? eta, bool endsOnArrival
});




}
/// @nodoc
class _$ShareCopyWithImpl<$Res>
    implements $ShareCopyWith<$Res> {
  _$ShareCopyWithImpl(this._self, this._then);

  final Share _self;
  final $Res Function(Share) _then;

/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerId = null,Object? audienceIds = null,Object? mode = null,Object? startsAt = null,Object? expiresAt = null,Object? untilStopped = null,Object? destination = freezed,Object? eta = freezed,Object? endsOnArrival = null,}) {
  return _then(Share(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,audienceIds: null == audienceIds ? _self.audienceIds : audienceIds // ignore: cast_nullable_to_non_nullable
as List<String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ShareMode,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,untilStopped: null == untilStopped ? _self.untilStopped : untilStopped // ignore: cast_nullable_to_non_nullable
as bool,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as String?,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime?,endsOnArrival: null == endsOnArrival ? _self.endsOnArrival : endsOnArrival // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Share].
extension SharePatterns on Share {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Share value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Share() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Share value)  $default,){
final _that = this;
switch (_that) {
case _Share():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Share value)?  $default,){
final _that = this;
switch (_that) {
case _Share() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ownerId,  List<String> audienceIds,  ShareMode mode,  DateTime startsAt,  DateTime expiresAt,  bool untilStopped,  String? destination,  DateTime? eta,  bool endsOnArrival)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Share() when $default != null:
return $default(_that.ownerId,_that.audienceIds,_that.mode,_that.startsAt,_that.expiresAt,_that.untilStopped,_that.destination,_that.eta,_that.endsOnArrival);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ownerId,  List<String> audienceIds,  ShareMode mode,  DateTime startsAt,  DateTime expiresAt,  bool untilStopped,  String? destination,  DateTime? eta,  bool endsOnArrival)  $default,) {final _that = this;
switch (_that) {
case _Share():
return $default(_that.ownerId,_that.audienceIds,_that.mode,_that.startsAt,_that.expiresAt,_that.untilStopped,_that.destination,_that.eta,_that.endsOnArrival);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ownerId,  List<String> audienceIds,  ShareMode mode,  DateTime startsAt,  DateTime expiresAt,  bool untilStopped,  String? destination,  DateTime? eta,  bool endsOnArrival)?  $default,) {final _that = this;
switch (_that) {
case _Share() when $default != null:
return $default(_that.ownerId,_that.audienceIds,_that.mode,_that.startsAt,_that.expiresAt,_that.untilStopped,_that.destination,_that.eta,_that.endsOnArrival);case _:
  return null;

}
}

}

/// @nodoc


class _Share extends Share {
  const _Share({required this.ownerId, required  List<String> audienceIds, required this.mode, required this.startsAt, required this.expiresAt, this.untilStopped = false, this.destination, this.eta, this.endsOnArrival = false}): _audienceIds = audienceIds,super._();
  

@override final  String ownerId;
 final  List<String> _audienceIds;
@override List<String> get audienceIds {
  if (_audienceIds is EqualUnmodifiableListView) return _audienceIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_audienceIds);
}

@override final  ShareMode mode;
@override final  DateTime startsAt;
@override final  DateTime expiresAt;
/// Started as "Always": offer to keep it going.
@override@JsonKey() final  bool untilStopped;
/// A trip's ETA (FR-17): where you're heading and when you'll get
/// there, kept current while navigating.
@override final  String? destination;
@override final  DateTime? eta;
/// Stops by itself when navigation arrives (FR-17).
@override@JsonKey() final  bool endsOnArrival;

/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShareCopyWith<_Share> get copyWith => __$ShareCopyWithImpl<_Share>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Share&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&const DeepCollectionEquality().equals(other.audienceIds, _audienceIds)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.untilStopped, untilStopped) || other.untilStopped == untilStopped)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.endsOnArrival, endsOnArrival) || other.endsOnArrival == endsOnArrival));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ownerId,const DeepCollectionEquality().hash(_audienceIds),mode,startsAt,expiresAt,untilStopped,destination,eta,endsOnArrival);
}

@override
String toString() {
    return 'Share(ownerId: $ownerId, audienceIds: $audienceIds, mode: $mode, startsAt: $startsAt, expiresAt: $expiresAt, untilStopped: $untilStopped, destination: $destination, eta: $eta, endsOnArrival: $endsOnArrival)';
}


}

/// @nodoc
abstract mixin class _$ShareCopyWith<$Res> implements $ShareCopyWith<$Res> {
  factory _$ShareCopyWith(_Share value, $Res Function(_Share) _then) = __$ShareCopyWithImpl;
@override @useResult
$Res call({
 String ownerId, List<String> audienceIds, ShareMode mode, DateTime startsAt, DateTime expiresAt, bool untilStopped, String? destination, DateTime? eta, bool endsOnArrival
});




}
/// @nodoc
class __$ShareCopyWithImpl<$Res>
    implements _$ShareCopyWith<$Res> {
  __$ShareCopyWithImpl(this._self, this._then);

  final _Share _self;
  final $Res Function(_Share) _then;

/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerId = null,Object? audienceIds = null,Object? mode = null,Object? startsAt = null,Object? expiresAt = null,Object? untilStopped = null,Object? destination = freezed,Object? eta = freezed,Object? endsOnArrival = null,}) {
  return _then(_Share(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,audienceIds: null == audienceIds ? _self._audienceIds : audienceIds // ignore: cast_nullable_to_non_nullable
as List<String>,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ShareMode,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,untilStopped: null == untilStopped ? _self.untilStopped : untilStopped // ignore: cast_nullable_to_non_nullable
as bool,destination: freezed == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as String?,eta: freezed == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime?,endsOnArrival: null == endsOnArrival ? _self.endsOnArrival : endsOnArrival // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
