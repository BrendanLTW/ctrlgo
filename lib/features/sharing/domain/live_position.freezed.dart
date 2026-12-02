// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_position.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LivePosition {

 String get ownerId; double get lat; double get lng; double get accuracyM; DateTime get updatedAt; double? get headingDeg; double? get speedKmh;/// 0–100, when the phone says.
 int? get battery;
/// Create a copy of LivePosition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LivePositionCopyWith<LivePosition> get copyWith => _$LivePositionCopyWithImpl<LivePosition>(this as LivePosition, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LivePosition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LivePosition&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.accuracyM, _this.accuracyM) || other.accuracyM == _this.accuracyM)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.headingDeg, _this.headingDeg) || other.headingDeg == _this.headingDeg)&&(identical(other.speedKmh, _this.speedKmh) || other.speedKmh == _this.speedKmh)&&(identical(other.battery, _this.battery) || other.battery == _this.battery));
}


@override
int get hashCode {
  final _this = this as LivePosition;
  return Object.hash(runtimeType,_this.ownerId,_this.lat,_this.lng,_this.accuracyM,_this.updatedAt,_this.headingDeg,_this.speedKmh,_this.battery);
}

@override
String toString() {
  final _this = this as LivePosition;
  return 'LivePosition(ownerId: ${_this.ownerId}, lat: ${_this.lat}, lng: ${_this.lng}, accuracyM: ${_this.accuracyM}, updatedAt: ${_this.updatedAt}, headingDeg: ${_this.headingDeg}, speedKmh: ${_this.speedKmh}, battery: ${_this.battery})';
}


}

/// @nodoc
abstract mixin class $LivePositionCopyWith<$Res>  {
  factory $LivePositionCopyWith(LivePosition value, $Res Function(LivePosition) _then) = _$LivePositionCopyWithImpl;
@useResult
$Res call({
 String ownerId, double lat, double lng, double accuracyM, DateTime updatedAt, double? headingDeg, double? speedKmh, int? battery
});




}
/// @nodoc
class _$LivePositionCopyWithImpl<$Res>
    implements $LivePositionCopyWith<$Res> {
  _$LivePositionCopyWithImpl(this._self, this._then);

  final LivePosition _self;
  final $Res Function(LivePosition) _then;

/// Create a copy of LivePosition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ownerId = null,Object? lat = null,Object? lng = null,Object? accuracyM = null,Object? updatedAt = null,Object? headingDeg = freezed,Object? speedKmh = freezed,Object? battery = freezed,}) {
  return _then(LivePosition(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,accuracyM: null == accuracyM ? _self.accuracyM : accuracyM // ignore: cast_nullable_to_non_nullable
as double,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,headingDeg: freezed == headingDeg ? _self.headingDeg : headingDeg // ignore: cast_nullable_to_non_nullable
as double?,speedKmh: freezed == speedKmh ? _self.speedKmh : speedKmh // ignore: cast_nullable_to_non_nullable
as double?,battery: freezed == battery ? _self.battery : battery // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [LivePosition].
extension LivePositionPatterns on LivePosition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LivePosition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LivePosition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LivePosition value)  $default,){
final _that = this;
switch (_that) {
case _LivePosition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LivePosition value)?  $default,){
final _that = this;
switch (_that) {
case _LivePosition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ownerId,  double lat,  double lng,  double accuracyM,  DateTime updatedAt,  double? headingDeg,  double? speedKmh,  int? battery)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LivePosition() when $default != null:
return $default(_that.ownerId,_that.lat,_that.lng,_that.accuracyM,_that.updatedAt,_that.headingDeg,_that.speedKmh,_that.battery);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ownerId,  double lat,  double lng,  double accuracyM,  DateTime updatedAt,  double? headingDeg,  double? speedKmh,  int? battery)  $default,) {final _that = this;
switch (_that) {
case _LivePosition():
return $default(_that.ownerId,_that.lat,_that.lng,_that.accuracyM,_that.updatedAt,_that.headingDeg,_that.speedKmh,_that.battery);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ownerId,  double lat,  double lng,  double accuracyM,  DateTime updatedAt,  double? headingDeg,  double? speedKmh,  int? battery)?  $default,) {final _that = this;
switch (_that) {
case _LivePosition() when $default != null:
return $default(_that.ownerId,_that.lat,_that.lng,_that.accuracyM,_that.updatedAt,_that.headingDeg,_that.speedKmh,_that.battery);case _:
  return null;

}
}

}

/// @nodoc


class _LivePosition extends LivePosition {
  const _LivePosition({required this.ownerId, required this.lat, required this.lng, required this.accuracyM, required this.updatedAt, this.headingDeg, this.speedKmh, this.battery}): super._();
  

@override final  String ownerId;
@override final  double lat;
@override final  double lng;
@override final  double accuracyM;
@override final  DateTime updatedAt;
@override final  double? headingDeg;
@override final  double? speedKmh;
/// 0–100, when the phone says.
@override final  int? battery;

/// Create a copy of LivePosition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LivePositionCopyWith<_LivePosition> get copyWith => __$LivePositionCopyWithImpl<_LivePosition>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LivePosition&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.accuracyM, accuracyM) || other.accuracyM == accuracyM)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.headingDeg, headingDeg) || other.headingDeg == headingDeg)&&(identical(other.speedKmh, speedKmh) || other.speedKmh == speedKmh)&&(identical(other.battery, battery) || other.battery == battery));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ownerId,lat,lng,accuracyM,updatedAt,headingDeg,speedKmh,battery);
}

@override
String toString() {
    return 'LivePosition(ownerId: $ownerId, lat: $lat, lng: $lng, accuracyM: $accuracyM, updatedAt: $updatedAt, headingDeg: $headingDeg, speedKmh: $speedKmh, battery: $battery)';
}


}

/// @nodoc
abstract mixin class _$LivePositionCopyWith<$Res> implements $LivePositionCopyWith<$Res> {
  factory _$LivePositionCopyWith(_LivePosition value, $Res Function(_LivePosition) _then) = __$LivePositionCopyWithImpl;
@override @useResult
$Res call({
 String ownerId, double lat, double lng, double accuracyM, DateTime updatedAt, double? headingDeg, double? speedKmh, int? battery
});




}
/// @nodoc
class __$LivePositionCopyWithImpl<$Res>
    implements _$LivePositionCopyWith<$Res> {
  __$LivePositionCopyWithImpl(this._self, this._then);

  final _LivePosition _self;
  final $Res Function(_LivePosition) _then;

/// Create a copy of LivePosition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ownerId = null,Object? lat = null,Object? lng = null,Object? accuracyM = null,Object? updatedAt = null,Object? headingDeg = freezed,Object? speedKmh = freezed,Object? battery = freezed,}) {
  return _then(_LivePosition(
ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,accuracyM: null == accuracyM ? _self.accuracyM : accuracyM // ignore: cast_nullable_to_non_nullable
as double,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,headingDeg: freezed == headingDeg ? _self.headingDeg : headingDeg // ignore: cast_nullable_to_non_nullable
as double?,speedKmh: freezed == speedKmh ? _self.speedKmh : speedKmh // ignore: cast_nullable_to_non_nullable
as double?,battery: freezed == battery ? _self.battery : battery // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$SharedWithMe {

 Share get share; LivePosition? get position;
/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharedWithMeCopyWith<SharedWithMe> get copyWith => _$SharedWithMeCopyWithImpl<SharedWithMe>(this as SharedWithMe, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SharedWithMe;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharedWithMe&&(identical(other.share, _this.share) || other.share == _this.share)&&(identical(other.position, _this.position) || other.position == _this.position));
}


@override
int get hashCode {
  final _this = this as SharedWithMe;
  return Object.hash(runtimeType,_this.share,_this.position);
}

@override
String toString() {
  final _this = this as SharedWithMe;
  return 'SharedWithMe(share: ${_this.share}, position: ${_this.position})';
}


}

/// @nodoc
abstract mixin class $SharedWithMeCopyWith<$Res>  {
  factory $SharedWithMeCopyWith(SharedWithMe value, $Res Function(SharedWithMe) _then) = _$SharedWithMeCopyWithImpl;
@useResult
$Res call({
 Share share, LivePosition? position
});


$ShareCopyWith<$Res> get share;$LivePositionCopyWith<$Res>? get position;

}
/// @nodoc
class _$SharedWithMeCopyWithImpl<$Res>
    implements $SharedWithMeCopyWith<$Res> {
  _$SharedWithMeCopyWithImpl(this._self, this._then);

  final SharedWithMe _self;
  final $Res Function(SharedWithMe) _then;

/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? share = null,Object? position = freezed,}) {
  return _then(SharedWithMe(
share: null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as Share,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as LivePosition?,
  ));
}
/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShareCopyWith<$Res> get share {
  
  return $ShareCopyWith<$Res>(_self.share, (value) {
    return _then(_self.copyWith(share: value));
  });
}/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LivePositionCopyWith<$Res>? get position {
    if (_self.position == null) {
    return null;
  }

  return $LivePositionCopyWith<$Res>(_self.position!, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}


/// Adds pattern-matching-related methods to [SharedWithMe].
extension SharedWithMePatterns on SharedWithMe {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SharedWithMe value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SharedWithMe() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SharedWithMe value)  $default,){
final _that = this;
switch (_that) {
case _SharedWithMe():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SharedWithMe value)?  $default,){
final _that = this;
switch (_that) {
case _SharedWithMe() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Share share,  LivePosition? position)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SharedWithMe() when $default != null:
return $default(_that.share,_that.position);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Share share,  LivePosition? position)  $default,) {final _that = this;
switch (_that) {
case _SharedWithMe():
return $default(_that.share,_that.position);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Share share,  LivePosition? position)?  $default,) {final _that = this;
switch (_that) {
case _SharedWithMe() when $default != null:
return $default(_that.share,_that.position);case _:
  return null;

}
}

}

/// @nodoc


class _SharedWithMe implements SharedWithMe {
  const _SharedWithMe({required this.share, this.position});
  

@override final  Share share;
@override final  LivePosition? position;

/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SharedWithMeCopyWith<_SharedWithMe> get copyWith => __$SharedWithMeCopyWithImpl<_SharedWithMe>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SharedWithMe&&(identical(other.share, share) || other.share == share)&&(identical(other.position, position) || other.position == position));
}


@override
int get hashCode {
    return Object.hash(runtimeType,share,position);
}

@override
String toString() {
    return 'SharedWithMe(share: $share, position: $position)';
}


}

/// @nodoc
abstract mixin class _$SharedWithMeCopyWith<$Res> implements $SharedWithMeCopyWith<$Res> {
  factory _$SharedWithMeCopyWith(_SharedWithMe value, $Res Function(_SharedWithMe) _then) = __$SharedWithMeCopyWithImpl;
@override @useResult
$Res call({
 Share share, LivePosition? position
});


@override $ShareCopyWith<$Res> get share;@override $LivePositionCopyWith<$Res>? get position;

}
/// @nodoc
class __$SharedWithMeCopyWithImpl<$Res>
    implements _$SharedWithMeCopyWith<$Res> {
  __$SharedWithMeCopyWithImpl(this._self, this._then);

  final _SharedWithMe _self;
  final $Res Function(_SharedWithMe) _then;

/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? share = null,Object? position = freezed,}) {
  return _then(_SharedWithMe(
share: null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as Share,position: freezed == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as LivePosition?,
  ));
}

/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShareCopyWith<$Res> get share {
  
  return $ShareCopyWith<$Res>(_self.share, (value) {
    return _then(_self.copyWith(share: value));
  });
}/// Create a copy of SharedWithMe
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LivePositionCopyWith<$Res>? get position {
    if (_self.position == null) {
    return null;
  }

  return $LivePositionCopyWith<$Res>(_self.position!, (value) {
    return _then(_self.copyWith(position: value));
  });
}
}

// dart format on
