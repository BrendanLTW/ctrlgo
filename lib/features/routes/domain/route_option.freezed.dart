// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'route_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RoutePrefs {

 bool get avoidTolls; bool get avoidHighways; bool get avoidFerries;
/// Create a copy of RoutePrefs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoutePrefsCopyWith<RoutePrefs> get copyWith => _$RoutePrefsCopyWithImpl<RoutePrefs>(this as RoutePrefs, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RoutePrefs;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoutePrefs&&(identical(other.avoidTolls, _this.avoidTolls) || other.avoidTolls == _this.avoidTolls)&&(identical(other.avoidHighways, _this.avoidHighways) || other.avoidHighways == _this.avoidHighways)&&(identical(other.avoidFerries, _this.avoidFerries) || other.avoidFerries == _this.avoidFerries));
}


@override
int get hashCode {
  final _this = this as RoutePrefs;
  return Object.hash(runtimeType,_this.avoidTolls,_this.avoidHighways,_this.avoidFerries);
}

@override
String toString() {
  final _this = this as RoutePrefs;
  return 'RoutePrefs(avoidTolls: ${_this.avoidTolls}, avoidHighways: ${_this.avoidHighways}, avoidFerries: ${_this.avoidFerries})';
}


}

/// @nodoc
abstract mixin class $RoutePrefsCopyWith<$Res>  {
  factory $RoutePrefsCopyWith(RoutePrefs value, $Res Function(RoutePrefs) _then) = _$RoutePrefsCopyWithImpl;
@useResult
$Res call({
 bool avoidTolls, bool avoidHighways, bool avoidFerries
});




}
/// @nodoc
class _$RoutePrefsCopyWithImpl<$Res>
    implements $RoutePrefsCopyWith<$Res> {
  _$RoutePrefsCopyWithImpl(this._self, this._then);

  final RoutePrefs _self;
  final $Res Function(RoutePrefs) _then;

/// Create a copy of RoutePrefs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? avoidTolls = null,Object? avoidHighways = null,Object? avoidFerries = null,}) {
  return _then(RoutePrefs(
avoidTolls: null == avoidTolls ? _self.avoidTolls : avoidTolls // ignore: cast_nullable_to_non_nullable
as bool,avoidHighways: null == avoidHighways ? _self.avoidHighways : avoidHighways // ignore: cast_nullable_to_non_nullable
as bool,avoidFerries: null == avoidFerries ? _self.avoidFerries : avoidFerries // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RoutePrefs].
extension RoutePrefsPatterns on RoutePrefs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoutePrefs value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoutePrefs() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoutePrefs value)  $default,){
final _that = this;
switch (_that) {
case _RoutePrefs():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoutePrefs value)?  $default,){
final _that = this;
switch (_that) {
case _RoutePrefs() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool avoidTolls,  bool avoidHighways,  bool avoidFerries)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoutePrefs() when $default != null:
return $default(_that.avoidTolls,_that.avoidHighways,_that.avoidFerries);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool avoidTolls,  bool avoidHighways,  bool avoidFerries)  $default,) {final _that = this;
switch (_that) {
case _RoutePrefs():
return $default(_that.avoidTolls,_that.avoidHighways,_that.avoidFerries);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool avoidTolls,  bool avoidHighways,  bool avoidFerries)?  $default,) {final _that = this;
switch (_that) {
case _RoutePrefs() when $default != null:
return $default(_that.avoidTolls,_that.avoidHighways,_that.avoidFerries);case _:
  return null;

}
}

}

/// @nodoc


class _RoutePrefs implements RoutePrefs {
  const _RoutePrefs({this.avoidTolls = false, this.avoidHighways = false, this.avoidFerries = false});
  

@override@JsonKey() final  bool avoidTolls;
@override@JsonKey() final  bool avoidHighways;
@override@JsonKey() final  bool avoidFerries;

/// Create a copy of RoutePrefs
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoutePrefsCopyWith<_RoutePrefs> get copyWith => __$RoutePrefsCopyWithImpl<_RoutePrefs>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoutePrefs&&(identical(other.avoidTolls, avoidTolls) || other.avoidTolls == avoidTolls)&&(identical(other.avoidHighways, avoidHighways) || other.avoidHighways == avoidHighways)&&(identical(other.avoidFerries, avoidFerries) || other.avoidFerries == avoidFerries));
}


@override
int get hashCode {
    return Object.hash(runtimeType,avoidTolls,avoidHighways,avoidFerries);
}

@override
String toString() {
    return 'RoutePrefs(avoidTolls: $avoidTolls, avoidHighways: $avoidHighways, avoidFerries: $avoidFerries)';
}


}

/// @nodoc
abstract mixin class _$RoutePrefsCopyWith<$Res> implements $RoutePrefsCopyWith<$Res> {
  factory _$RoutePrefsCopyWith(_RoutePrefs value, $Res Function(_RoutePrefs) _then) = __$RoutePrefsCopyWithImpl;
@override @useResult
$Res call({
 bool avoidTolls, bool avoidHighways, bool avoidFerries
});




}
/// @nodoc
class __$RoutePrefsCopyWithImpl<$Res>
    implements _$RoutePrefsCopyWith<$Res> {
  __$RoutePrefsCopyWithImpl(this._self, this._then);

  final _RoutePrefs _self;
  final $Res Function(_RoutePrefs) _then;

/// Create a copy of RoutePrefs
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? avoidTolls = null,Object? avoidHighways = null,Object? avoidFerries = null,}) {
  return _then(_RoutePrefs(
avoidTolls: null == avoidTolls ? _self.avoidTolls : avoidTolls // ignore: cast_nullable_to_non_nullable
as bool,avoidHighways: null == avoidHighways ? _self.avoidHighways : avoidHighways // ignore: cast_nullable_to_non_nullable
as bool,avoidFerries: null == avoidFerries ? _self.avoidFerries : avoidFerries // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$Waypoint {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Waypoint);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Waypoint()';
}


}

/// @nodoc
class $WaypointCopyWith<$Res>  {
$WaypointCopyWith(Waypoint _, $Res Function(Waypoint) __);
}


/// Adds pattern-matching-related methods to [Waypoint].
extension WaypointPatterns on Waypoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WaypointAt value)?  at,TResult Function( WaypointPlace value)?  place,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WaypointAt() when at != null:
return at(_that);case WaypointPlace() when place != null:
return place(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WaypointAt value)  at,required TResult Function( WaypointPlace value)  place,}){
final _that = this;
switch (_that) {
case WaypointAt():
return at(_that);case WaypointPlace():
return place(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WaypointAt value)?  at,TResult? Function( WaypointPlace value)?  place,}){
final _that = this;
switch (_that) {
case WaypointAt() when at != null:
return at(_that);case WaypointPlace() when place != null:
return place(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( double lat,  double lng)?  at,TResult Function( String placeId)?  place,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WaypointAt() when at != null:
return at(_that.lat,_that.lng);case WaypointPlace() when place != null:
return place(_that.placeId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( double lat,  double lng)  at,required TResult Function( String placeId)  place,}) {final _that = this;
switch (_that) {
case WaypointAt():
return at(_that.lat,_that.lng);case WaypointPlace():
return place(_that.placeId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( double lat,  double lng)?  at,TResult? Function( String placeId)?  place,}) {final _that = this;
switch (_that) {
case WaypointAt() when at != null:
return at(_that.lat,_that.lng);case WaypointPlace() when place != null:
return place(_that.placeId);case _:
  return null;

}
}

}

/// @nodoc


class WaypointAt implements Waypoint {
  const WaypointAt(this.lat, this.lng);
  

 final  double lat;
 final  double lng;

/// Create a copy of Waypoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaypointAtCopyWith<WaypointAt> get copyWith => _$WaypointAtCopyWithImpl<WaypointAt>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaypointAt&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lat,lng);
}

@override
String toString() {
    return 'Waypoint.at(lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class $WaypointAtCopyWith<$Res> implements $WaypointCopyWith<$Res> {
  factory $WaypointAtCopyWith(WaypointAt value, $Res Function(WaypointAt) _then) = _$WaypointAtCopyWithImpl;
@useResult
$Res call({
 double lat, double lng
});




}
/// @nodoc
class _$WaypointAtCopyWithImpl<$Res>
    implements $WaypointAtCopyWith<$Res> {
  _$WaypointAtCopyWithImpl(this._self, this._then);

  final WaypointAt _self;
  final $Res Function(WaypointAt) _then;

/// Create a copy of Waypoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,}) {
  return _then(WaypointAt(
null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class WaypointPlace implements Waypoint {
  const WaypointPlace(this.placeId);
  

 final  String placeId;

/// Create a copy of Waypoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaypointPlaceCopyWith<WaypointPlace> get copyWith => _$WaypointPlaceCopyWithImpl<WaypointPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WaypointPlace&&(identical(other.placeId, placeId) || other.placeId == placeId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,placeId);
}

@override
String toString() {
    return 'Waypoint.place(placeId: $placeId)';
}


}

/// @nodoc
abstract mixin class $WaypointPlaceCopyWith<$Res> implements $WaypointCopyWith<$Res> {
  factory $WaypointPlaceCopyWith(WaypointPlace value, $Res Function(WaypointPlace) _then) = _$WaypointPlaceCopyWithImpl;
@useResult
$Res call({
 String placeId
});




}
/// @nodoc
class _$WaypointPlaceCopyWithImpl<$Res>
    implements $WaypointPlaceCopyWith<$Res> {
  _$WaypointPlaceCopyWithImpl(this._self, this._then);

  final WaypointPlace _self;
  final $Res Function(WaypointPlace) _then;

/// Create a copy of Waypoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? placeId = null,}) {
  return _then(WaypointPlace(
null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RouteStep {

 Maneuver get maneuver; int get startIndex;/// As the provider words it, e.g. "Turn right onto Jalan Bangsar".
 String get instruction; int get distanceM;
/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteStepCopyWith<RouteStep> get copyWith => _$RouteStepCopyWithImpl<RouteStep>(this as RouteStep, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RouteStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteStep&&(identical(other.maneuver, _this.maneuver) || other.maneuver == _this.maneuver)&&(identical(other.startIndex, _this.startIndex) || other.startIndex == _this.startIndex)&&(identical(other.instruction, _this.instruction) || other.instruction == _this.instruction)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM));
}


@override
int get hashCode {
  final _this = this as RouteStep;
  return Object.hash(runtimeType,_this.maneuver,_this.startIndex,_this.instruction,_this.distanceM);
}

@override
String toString() {
  final _this = this as RouteStep;
  return 'RouteStep(maneuver: ${_this.maneuver}, startIndex: ${_this.startIndex}, instruction: ${_this.instruction}, distanceM: ${_this.distanceM})';
}


}

/// @nodoc
abstract mixin class $RouteStepCopyWith<$Res>  {
  factory $RouteStepCopyWith(RouteStep value, $Res Function(RouteStep) _then) = _$RouteStepCopyWithImpl;
@useResult
$Res call({
 Maneuver maneuver, int startIndex, String instruction, int distanceM
});




}
/// @nodoc
class _$RouteStepCopyWithImpl<$Res>
    implements $RouteStepCopyWith<$Res> {
  _$RouteStepCopyWithImpl(this._self, this._then);

  final RouteStep _self;
  final $Res Function(RouteStep) _then;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maneuver = null,Object? startIndex = null,Object? instruction = null,Object? distanceM = null,}) {
  return _then(RouteStep(
maneuver: null == maneuver ? _self.maneuver : maneuver // ignore: cast_nullable_to_non_nullable
as Maneuver,startIndex: null == startIndex ? _self.startIndex : startIndex // ignore: cast_nullable_to_non_nullable
as int,instruction: null == instruction ? _self.instruction : instruction // ignore: cast_nullable_to_non_nullable
as String,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteStep].
extension RouteStepPatterns on RouteStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteStep value)  $default,){
final _that = this;
switch (_that) {
case _RouteStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteStep value)?  $default,){
final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Maneuver maneuver,  int startIndex,  String instruction,  int distanceM)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
return $default(_that.maneuver,_that.startIndex,_that.instruction,_that.distanceM);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Maneuver maneuver,  int startIndex,  String instruction,  int distanceM)  $default,) {final _that = this;
switch (_that) {
case _RouteStep():
return $default(_that.maneuver,_that.startIndex,_that.instruction,_that.distanceM);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Maneuver maneuver,  int startIndex,  String instruction,  int distanceM)?  $default,) {final _that = this;
switch (_that) {
case _RouteStep() when $default != null:
return $default(_that.maneuver,_that.startIndex,_that.instruction,_that.distanceM);case _:
  return null;

}
}

}

/// @nodoc


class _RouteStep implements RouteStep {
  const _RouteStep({required this.maneuver, required this.startIndex, this.instruction = '', this.distanceM = 0});
  

@override final  Maneuver maneuver;
@override final  int startIndex;
/// As the provider words it, e.g. "Turn right onto Jalan Bangsar".
@override@JsonKey() final  String instruction;
@override@JsonKey() final  int distanceM;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteStepCopyWith<_RouteStep> get copyWith => __$RouteStepCopyWithImpl<_RouteStep>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteStep&&(identical(other.maneuver, maneuver) || other.maneuver == maneuver)&&(identical(other.startIndex, startIndex) || other.startIndex == startIndex)&&(identical(other.instruction, instruction) || other.instruction == instruction)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM));
}


@override
int get hashCode {
    return Object.hash(runtimeType,maneuver,startIndex,instruction,distanceM);
}

@override
String toString() {
    return 'RouteStep(maneuver: $maneuver, startIndex: $startIndex, instruction: $instruction, distanceM: $distanceM)';
}


}

/// @nodoc
abstract mixin class _$RouteStepCopyWith<$Res> implements $RouteStepCopyWith<$Res> {
  factory _$RouteStepCopyWith(_RouteStep value, $Res Function(_RouteStep) _then) = __$RouteStepCopyWithImpl;
@override @useResult
$Res call({
 Maneuver maneuver, int startIndex, String instruction, int distanceM
});




}
/// @nodoc
class __$RouteStepCopyWithImpl<$Res>
    implements _$RouteStepCopyWith<$Res> {
  __$RouteStepCopyWithImpl(this._self, this._then);

  final _RouteStep _self;
  final $Res Function(_RouteStep) _then;

/// Create a copy of RouteStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maneuver = null,Object? startIndex = null,Object? instruction = null,Object? distanceM = null,}) {
  return _then(_RouteStep(
maneuver: null == maneuver ? _self.maneuver : maneuver // ignore: cast_nullable_to_non_nullable
as Maneuver,startIndex: null == startIndex ? _self.startIndex : startIndex // ignore: cast_nullable_to_non_nullable
as int,instruction: null == instruction ? _self.instruction : instruction // ignore: cast_nullable_to_non_nullable
as String,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$RouteOption {

/// With traffic, as the provider expects it now.
 Duration get duration;/// The same route with no traffic.
 Duration get typicalDuration; int get distanceM; List<LatLngPoint> get points;/// Road names to tell routes apart, e.g. "Federal Hwy".
 String get via; List<TrafficSegment> get traffic;/// The provider's recommended route.
 bool get recommended;/// Turn by turn, in order; the first is the departure.
 List<RouteStep> get steps;/// The provider says the route uses a toll road.
 bool get hasTolls;
/// Create a copy of RouteOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteOptionCopyWith<RouteOption> get copyWith => _$RouteOptionCopyWithImpl<RouteOption>(this as RouteOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RouteOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteOption&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.typicalDuration, _this.typicalDuration) || other.typicalDuration == _this.typicalDuration)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&const DeepCollectionEquality().equals(other.points, _this.points)&&(identical(other.via, _this.via) || other.via == _this.via)&&const DeepCollectionEquality().equals(other.traffic, _this.traffic)&&(identical(other.recommended, _this.recommended) || other.recommended == _this.recommended)&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&(identical(other.hasTolls, _this.hasTolls) || other.hasTolls == _this.hasTolls));
}


@override
int get hashCode {
  final _this = this as RouteOption;
  return Object.hash(runtimeType,_this.duration,_this.typicalDuration,_this.distanceM,const DeepCollectionEquality().hash(_this.points),_this.via,const DeepCollectionEquality().hash(_this.traffic),_this.recommended,const DeepCollectionEquality().hash(_this.steps),_this.hasTolls);
}

@override
String toString() {
  final _this = this as RouteOption;
  return 'RouteOption(duration: ${_this.duration}, typicalDuration: ${_this.typicalDuration}, distanceM: ${_this.distanceM}, points: ${_this.points}, via: ${_this.via}, traffic: ${_this.traffic}, recommended: ${_this.recommended}, steps: ${_this.steps}, hasTolls: ${_this.hasTolls})';
}


}

/// @nodoc
abstract mixin class $RouteOptionCopyWith<$Res>  {
  factory $RouteOptionCopyWith(RouteOption value, $Res Function(RouteOption) _then) = _$RouteOptionCopyWithImpl;
@useResult
$Res call({
 Duration duration, Duration typicalDuration, int distanceM, List<LatLngPoint> points, String via, List<TrafficSegment> traffic, bool recommended, List<RouteStep> steps, bool hasTolls
});




}
/// @nodoc
class _$RouteOptionCopyWithImpl<$Res>
    implements $RouteOptionCopyWith<$Res> {
  _$RouteOptionCopyWithImpl(this._self, this._then);

  final RouteOption _self;
  final $Res Function(RouteOption) _then;

/// Create a copy of RouteOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duration = null,Object? typicalDuration = null,Object? distanceM = null,Object? points = null,Object? via = null,Object? traffic = null,Object? recommended = null,Object? steps = null,Object? hasTolls = null,}) {
  return _then(RouteOption(
duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,typicalDuration: null == typicalDuration ? _self.typicalDuration : typicalDuration // ignore: cast_nullable_to_non_nullable
as Duration,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<LatLngPoint>,via: null == via ? _self.via : via // ignore: cast_nullable_to_non_nullable
as String,traffic: null == traffic ? _self.traffic : traffic // ignore: cast_nullable_to_non_nullable
as List<TrafficSegment>,recommended: null == recommended ? _self.recommended : recommended // ignore: cast_nullable_to_non_nullable
as bool,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<RouteStep>,hasTolls: null == hasTolls ? _self.hasTolls : hasTolls // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RouteOption].
extension RouteOptionPatterns on RouteOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteOption value)  $default,){
final _that = this;
switch (_that) {
case _RouteOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteOption value)?  $default,){
final _that = this;
switch (_that) {
case _RouteOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration duration,  Duration typicalDuration,  int distanceM,  List<LatLngPoint> points,  String via,  List<TrafficSegment> traffic,  bool recommended,  List<RouteStep> steps,  bool hasTolls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteOption() when $default != null:
return $default(_that.duration,_that.typicalDuration,_that.distanceM,_that.points,_that.via,_that.traffic,_that.recommended,_that.steps,_that.hasTolls);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration duration,  Duration typicalDuration,  int distanceM,  List<LatLngPoint> points,  String via,  List<TrafficSegment> traffic,  bool recommended,  List<RouteStep> steps,  bool hasTolls)  $default,) {final _that = this;
switch (_that) {
case _RouteOption():
return $default(_that.duration,_that.typicalDuration,_that.distanceM,_that.points,_that.via,_that.traffic,_that.recommended,_that.steps,_that.hasTolls);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration duration,  Duration typicalDuration,  int distanceM,  List<LatLngPoint> points,  String via,  List<TrafficSegment> traffic,  bool recommended,  List<RouteStep> steps,  bool hasTolls)?  $default,) {final _that = this;
switch (_that) {
case _RouteOption() when $default != null:
return $default(_that.duration,_that.typicalDuration,_that.distanceM,_that.points,_that.via,_that.traffic,_that.recommended,_that.steps,_that.hasTolls);case _:
  return null;

}
}

}

/// @nodoc


class _RouteOption extends RouteOption {
  const _RouteOption({required this.duration, required this.typicalDuration, required this.distanceM, required  List<LatLngPoint> points, this.via = '',  List<TrafficSegment> traffic = const [], this.recommended = false,  List<RouteStep> steps = const [], this.hasTolls = false}): _points = points,_traffic = traffic,_steps = steps,super._();
  

/// With traffic, as the provider expects it now.
@override final  Duration duration;
/// The same route with no traffic.
@override final  Duration typicalDuration;
@override final  int distanceM;
 final  List<LatLngPoint> _points;
@override List<LatLngPoint> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

/// Road names to tell routes apart, e.g. "Federal Hwy".
@override@JsonKey() final  String via;
 final  List<TrafficSegment> _traffic;
@override@JsonKey() List<TrafficSegment> get traffic {
  if (_traffic is EqualUnmodifiableListView) return _traffic;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_traffic);
}

/// The provider's recommended route.
@override@JsonKey() final  bool recommended;
/// Turn by turn, in order; the first is the departure.
 final  List<RouteStep> _steps;
/// Turn by turn, in order; the first is the departure.
@override@JsonKey() List<RouteStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

/// The provider says the route uses a toll road.
@override@JsonKey() final  bool hasTolls;

/// Create a copy of RouteOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteOptionCopyWith<_RouteOption> get copyWith => __$RouteOptionCopyWithImpl<_RouteOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteOption&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.typicalDuration, typicalDuration) || other.typicalDuration == typicalDuration)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.via, via) || other.via == via)&&const DeepCollectionEquality().equals(other.traffic, _traffic)&&(identical(other.recommended, recommended) || other.recommended == recommended)&&const DeepCollectionEquality().equals(other.steps, _steps)&&(identical(other.hasTolls, hasTolls) || other.hasTolls == hasTolls));
}


@override
int get hashCode {
    return Object.hash(runtimeType,duration,typicalDuration,distanceM,const DeepCollectionEquality().hash(_points),via,const DeepCollectionEquality().hash(_traffic),recommended,const DeepCollectionEquality().hash(_steps),hasTolls);
}

@override
String toString() {
    return 'RouteOption(duration: $duration, typicalDuration: $typicalDuration, distanceM: $distanceM, points: $points, via: $via, traffic: $traffic, recommended: $recommended, steps: $steps, hasTolls: $hasTolls)';
}


}

/// @nodoc
abstract mixin class _$RouteOptionCopyWith<$Res> implements $RouteOptionCopyWith<$Res> {
  factory _$RouteOptionCopyWith(_RouteOption value, $Res Function(_RouteOption) _then) = __$RouteOptionCopyWithImpl;
@override @useResult
$Res call({
 Duration duration, Duration typicalDuration, int distanceM, List<LatLngPoint> points, String via, List<TrafficSegment> traffic, bool recommended, List<RouteStep> steps, bool hasTolls
});




}
/// @nodoc
class __$RouteOptionCopyWithImpl<$Res>
    implements _$RouteOptionCopyWith<$Res> {
  __$RouteOptionCopyWithImpl(this._self, this._then);

  final _RouteOption _self;
  final $Res Function(_RouteOption) _then;

/// Create a copy of RouteOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duration = null,Object? typicalDuration = null,Object? distanceM = null,Object? points = null,Object? via = null,Object? traffic = null,Object? recommended = null,Object? steps = null,Object? hasTolls = null,}) {
  return _then(_RouteOption(
duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,typicalDuration: null == typicalDuration ? _self.typicalDuration : typicalDuration // ignore: cast_nullable_to_non_nullable
as Duration,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<LatLngPoint>,via: null == via ? _self.via : via // ignore: cast_nullable_to_non_nullable
as String,traffic: null == traffic ? _self._traffic : traffic // ignore: cast_nullable_to_non_nullable
as List<TrafficSegment>,recommended: null == recommended ? _self.recommended : recommended // ignore: cast_nullable_to_non_nullable
as bool,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<RouteStep>,hasTolls: null == hasTolls ? _self.hasTolls : hasTolls // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
