// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'guidance_engine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GuidanceState {

/// Where you are, moved onto the route line.
 LatLngPoint get snapped;/// How far along the route that is, in metres.
 double get alongM;/// The polyline segment you're on: points up to it are travelled.
 int get segment;/// How far your fix is from the route line (rerouting, 2.5).
 double get offRouteM;/// The next manoeuvre; [Maneuver.arrive] on the last stretch.
 RouteStep get next; double get toNextM;/// The one after it, for the "Then" strip; null when [next] is arrival.
 RouteStep? get then;/// The manoeuvre you last passed, and how far back it was: if you leave
/// the route just after one, that's the turn you missed.
 RouteStep? get passed; double get passedM; double get remainingM; Duration get remaining; DateTime get eta; bool get arrived;
/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuidanceStateCopyWith<GuidanceState> get copyWith => _$GuidanceStateCopyWithImpl<GuidanceState>(this as GuidanceState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GuidanceState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuidanceState&&(identical(other.snapped, _this.snapped) || other.snapped == _this.snapped)&&(identical(other.alongM, _this.alongM) || other.alongM == _this.alongM)&&(identical(other.segment, _this.segment) || other.segment == _this.segment)&&(identical(other.offRouteM, _this.offRouteM) || other.offRouteM == _this.offRouteM)&&(identical(other.next, _this.next) || other.next == _this.next)&&(identical(other.toNextM, _this.toNextM) || other.toNextM == _this.toNextM)&&(identical(other.then, _this.then) || other.then == _this.then)&&(identical(other.passed, _this.passed) || other.passed == _this.passed)&&(identical(other.passedM, _this.passedM) || other.passedM == _this.passedM)&&(identical(other.remainingM, _this.remainingM) || other.remainingM == _this.remainingM)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.eta, _this.eta) || other.eta == _this.eta)&&(identical(other.arrived, _this.arrived) || other.arrived == _this.arrived));
}


@override
int get hashCode {
  final _this = this as GuidanceState;
  return Object.hash(runtimeType,_this.snapped,_this.alongM,_this.segment,_this.offRouteM,_this.next,_this.toNextM,_this.then,_this.passed,_this.passedM,_this.remainingM,_this.remaining,_this.eta,_this.arrived);
}

@override
String toString() {
  final _this = this as GuidanceState;
  return 'GuidanceState(snapped: ${_this.snapped}, alongM: ${_this.alongM}, segment: ${_this.segment}, offRouteM: ${_this.offRouteM}, next: ${_this.next}, toNextM: ${_this.toNextM}, then: ${_this.then}, passed: ${_this.passed}, passedM: ${_this.passedM}, remainingM: ${_this.remainingM}, remaining: ${_this.remaining}, eta: ${_this.eta}, arrived: ${_this.arrived})';
}


}

/// @nodoc
abstract mixin class $GuidanceStateCopyWith<$Res>  {
  factory $GuidanceStateCopyWith(GuidanceState value, $Res Function(GuidanceState) _then) = _$GuidanceStateCopyWithImpl;
@useResult
$Res call({
 LatLngPoint snapped, double alongM, int segment, double offRouteM, RouteStep next, double toNextM, RouteStep? then, RouteStep? passed, double passedM, double remainingM, Duration remaining, DateTime eta, bool arrived
});


$RouteStepCopyWith<$Res> get next;$RouteStepCopyWith<$Res>? get then;$RouteStepCopyWith<$Res>? get passed;

}
/// @nodoc
class _$GuidanceStateCopyWithImpl<$Res>
    implements $GuidanceStateCopyWith<$Res> {
  _$GuidanceStateCopyWithImpl(this._self, this._then);

  final GuidanceState _self;
  final $Res Function(GuidanceState) _then;

/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? snapped = null,Object? alongM = null,Object? segment = null,Object? offRouteM = null,Object? next = null,Object? toNextM = null,Object? then = freezed,Object? passed = freezed,Object? passedM = null,Object? remainingM = null,Object? remaining = null,Object? eta = null,Object? arrived = null,}) {
  return _then(GuidanceState(
snapped: null == snapped ? _self.snapped : snapped // ignore: cast_nullable_to_non_nullable
as LatLngPoint,alongM: null == alongM ? _self.alongM : alongM // ignore: cast_nullable_to_non_nullable
as double,segment: null == segment ? _self.segment : segment // ignore: cast_nullable_to_non_nullable
as int,offRouteM: null == offRouteM ? _self.offRouteM : offRouteM // ignore: cast_nullable_to_non_nullable
as double,next: null == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as RouteStep,toNextM: null == toNextM ? _self.toNextM : toNextM // ignore: cast_nullable_to_non_nullable
as double,then: freezed == then ? _self.then : then // ignore: cast_nullable_to_non_nullable
as RouteStep?,passed: freezed == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as RouteStep?,passedM: null == passedM ? _self.passedM : passedM // ignore: cast_nullable_to_non_nullable
as double,remainingM: null == remainingM ? _self.remainingM : remainingM // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Duration,eta: null == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime,arrived: null == arrived ? _self.arrived : arrived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteStepCopyWith<$Res> get next {
  
  return $RouteStepCopyWith<$Res>(_self.next, (value) {
    return _then(_self.copyWith(next: value));
  });
}/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteStepCopyWith<$Res>? get then {
    if (_self.then == null) {
    return null;
  }

  return $RouteStepCopyWith<$Res>(_self.then!, (value) {
    return _then(_self.copyWith(then: value));
  });
}/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteStepCopyWith<$Res>? get passed {
    if (_self.passed == null) {
    return null;
  }

  return $RouteStepCopyWith<$Res>(_self.passed!, (value) {
    return _then(_self.copyWith(passed: value));
  });
}
}


/// Adds pattern-matching-related methods to [GuidanceState].
extension GuidanceStatePatterns on GuidanceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuidanceState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuidanceState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuidanceState value)  $default,){
final _that = this;
switch (_that) {
case _GuidanceState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuidanceState value)?  $default,){
final _that = this;
switch (_that) {
case _GuidanceState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LatLngPoint snapped,  double alongM,  int segment,  double offRouteM,  RouteStep next,  double toNextM,  RouteStep? then,  RouteStep? passed,  double passedM,  double remainingM,  Duration remaining,  DateTime eta,  bool arrived)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuidanceState() when $default != null:
return $default(_that.snapped,_that.alongM,_that.segment,_that.offRouteM,_that.next,_that.toNextM,_that.then,_that.passed,_that.passedM,_that.remainingM,_that.remaining,_that.eta,_that.arrived);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LatLngPoint snapped,  double alongM,  int segment,  double offRouteM,  RouteStep next,  double toNextM,  RouteStep? then,  RouteStep? passed,  double passedM,  double remainingM,  Duration remaining,  DateTime eta,  bool arrived)  $default,) {final _that = this;
switch (_that) {
case _GuidanceState():
return $default(_that.snapped,_that.alongM,_that.segment,_that.offRouteM,_that.next,_that.toNextM,_that.then,_that.passed,_that.passedM,_that.remainingM,_that.remaining,_that.eta,_that.arrived);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LatLngPoint snapped,  double alongM,  int segment,  double offRouteM,  RouteStep next,  double toNextM,  RouteStep? then,  RouteStep? passed,  double passedM,  double remainingM,  Duration remaining,  DateTime eta,  bool arrived)?  $default,) {final _that = this;
switch (_that) {
case _GuidanceState() when $default != null:
return $default(_that.snapped,_that.alongM,_that.segment,_that.offRouteM,_that.next,_that.toNextM,_that.then,_that.passed,_that.passedM,_that.remainingM,_that.remaining,_that.eta,_that.arrived);case _:
  return null;

}
}

}

/// @nodoc


class _GuidanceState implements GuidanceState {
  const _GuidanceState({required this.snapped, required this.alongM, required this.segment, required this.offRouteM, required this.next, required this.toNextM, required this.then, required this.passed, required this.passedM, required this.remainingM, required this.remaining, required this.eta, required this.arrived});
  

/// Where you are, moved onto the route line.
@override final  LatLngPoint snapped;
/// How far along the route that is, in metres.
@override final  double alongM;
/// The polyline segment you're on: points up to it are travelled.
@override final  int segment;
/// How far your fix is from the route line (rerouting, 2.5).
@override final  double offRouteM;
/// The next manoeuvre; [Maneuver.arrive] on the last stretch.
@override final  RouteStep next;
@override final  double toNextM;
/// The one after it, for the "Then" strip; null when [next] is arrival.
@override final  RouteStep? then;
/// The manoeuvre you last passed, and how far back it was: if you leave
/// the route just after one, that's the turn you missed.
@override final  RouteStep? passed;
@override final  double passedM;
@override final  double remainingM;
@override final  Duration remaining;
@override final  DateTime eta;
@override final  bool arrived;

/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuidanceStateCopyWith<_GuidanceState> get copyWith => __$GuidanceStateCopyWithImpl<_GuidanceState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuidanceState&&(identical(other.snapped, snapped) || other.snapped == snapped)&&(identical(other.alongM, alongM) || other.alongM == alongM)&&(identical(other.segment, segment) || other.segment == segment)&&(identical(other.offRouteM, offRouteM) || other.offRouteM == offRouteM)&&(identical(other.next, next) || other.next == next)&&(identical(other.toNextM, toNextM) || other.toNextM == toNextM)&&(identical(other.then, then) || other.then == then)&&(identical(other.passed, passed) || other.passed == passed)&&(identical(other.passedM, passedM) || other.passedM == passedM)&&(identical(other.remainingM, remainingM) || other.remainingM == remainingM)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.eta, eta) || other.eta == eta)&&(identical(other.arrived, arrived) || other.arrived == arrived));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snapped,alongM,segment,offRouteM,next,toNextM,then,passed,passedM,remainingM,remaining,eta,arrived);
}

@override
String toString() {
    return 'GuidanceState(snapped: $snapped, alongM: $alongM, segment: $segment, offRouteM: $offRouteM, next: $next, toNextM: $toNextM, then: $then, passed: $passed, passedM: $passedM, remainingM: $remainingM, remaining: $remaining, eta: $eta, arrived: $arrived)';
}


}

/// @nodoc
abstract mixin class _$GuidanceStateCopyWith<$Res> implements $GuidanceStateCopyWith<$Res> {
  factory _$GuidanceStateCopyWith(_GuidanceState value, $Res Function(_GuidanceState) _then) = __$GuidanceStateCopyWithImpl;
@override @useResult
$Res call({
 LatLngPoint snapped, double alongM, int segment, double offRouteM, RouteStep next, double toNextM, RouteStep? then, RouteStep? passed, double passedM, double remainingM, Duration remaining, DateTime eta, bool arrived
});


@override $RouteStepCopyWith<$Res> get next;@override $RouteStepCopyWith<$Res>? get then;@override $RouteStepCopyWith<$Res>? get passed;

}
/// @nodoc
class __$GuidanceStateCopyWithImpl<$Res>
    implements _$GuidanceStateCopyWith<$Res> {
  __$GuidanceStateCopyWithImpl(this._self, this._then);

  final _GuidanceState _self;
  final $Res Function(_GuidanceState) _then;

/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? snapped = null,Object? alongM = null,Object? segment = null,Object? offRouteM = null,Object? next = null,Object? toNextM = null,Object? then = freezed,Object? passed = freezed,Object? passedM = null,Object? remainingM = null,Object? remaining = null,Object? eta = null,Object? arrived = null,}) {
  return _then(_GuidanceState(
snapped: null == snapped ? _self.snapped : snapped // ignore: cast_nullable_to_non_nullable
as LatLngPoint,alongM: null == alongM ? _self.alongM : alongM // ignore: cast_nullable_to_non_nullable
as double,segment: null == segment ? _self.segment : segment // ignore: cast_nullable_to_non_nullable
as int,offRouteM: null == offRouteM ? _self.offRouteM : offRouteM // ignore: cast_nullable_to_non_nullable
as double,next: null == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as RouteStep,toNextM: null == toNextM ? _self.toNextM : toNextM // ignore: cast_nullable_to_non_nullable
as double,then: freezed == then ? _self.then : then // ignore: cast_nullable_to_non_nullable
as RouteStep?,passed: freezed == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as RouteStep?,passedM: null == passedM ? _self.passedM : passedM // ignore: cast_nullable_to_non_nullable
as double,remainingM: null == remainingM ? _self.remainingM : remainingM // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Duration,eta: null == eta ? _self.eta : eta // ignore: cast_nullable_to_non_nullable
as DateTime,arrived: null == arrived ? _self.arrived : arrived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteStepCopyWith<$Res> get next {
  
  return $RouteStepCopyWith<$Res>(_self.next, (value) {
    return _then(_self.copyWith(next: value));
  });
}/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteStepCopyWith<$Res>? get then {
    if (_self.then == null) {
    return null;
  }

  return $RouteStepCopyWith<$Res>(_self.then!, (value) {
    return _then(_self.copyWith(then: value));
  });
}/// Create a copy of GuidanceState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RouteStepCopyWith<$Res>? get passed {
    if (_self.passed == null) {
    return null;
  }

  return $RouteStepCopyWith<$Res>(_self.passed!, (value) {
    return _then(_self.copyWith(passed: value));
  });
}
}

// dart format on
