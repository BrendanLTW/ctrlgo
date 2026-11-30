// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedPlace {

 String get name; double get lat; double get lng;/// Null until stored.
 int? get id; PlaceKind get kind; PlaceTone get tone;/// Provider place id, when the place came from search.
 String? get placeId; String get address;
/// Create a copy of SavedPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlaceCopyWith<SavedPlace> get copyWith => _$SavedPlaceCopyWithImpl<SavedPlace>(this as SavedPlace, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlace&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.tone, _this.tone) || other.tone == _this.tone)&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.address, _this.address) || other.address == _this.address));
}


@override
int get hashCode {
  final _this = this as SavedPlace;
  return Object.hash(runtimeType,_this.name,_this.lat,_this.lng,_this.id,_this.kind,_this.tone,_this.placeId,_this.address);
}

@override
String toString() {
  final _this = this as SavedPlace;
  return 'SavedPlace(name: ${_this.name}, lat: ${_this.lat}, lng: ${_this.lng}, id: ${_this.id}, kind: ${_this.kind}, tone: ${_this.tone}, placeId: ${_this.placeId}, address: ${_this.address})';
}


}

/// @nodoc
abstract mixin class $SavedPlaceCopyWith<$Res>  {
  factory $SavedPlaceCopyWith(SavedPlace value, $Res Function(SavedPlace) _then) = _$SavedPlaceCopyWithImpl;
@useResult
$Res call({
 String name, double lat, double lng, int? id, PlaceKind kind, PlaceTone tone, String? placeId, String address
});




}
/// @nodoc
class _$SavedPlaceCopyWithImpl<$Res>
    implements $SavedPlaceCopyWith<$Res> {
  _$SavedPlaceCopyWithImpl(this._self, this._then);

  final SavedPlace _self;
  final $Res Function(SavedPlace) _then;

/// Create a copy of SavedPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? lat = null,Object? lng = null,Object? id = freezed,Object? kind = null,Object? tone = null,Object? placeId = freezed,Object? address = null,}) {
  return _then(SavedPlace(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PlaceKind,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as PlaceTone,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedPlace].
extension SavedPlacePatterns on SavedPlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedPlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedPlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedPlace value)  $default,){
final _that = this;
switch (_that) {
case _SavedPlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedPlace value)?  $default,){
final _that = this;
switch (_that) {
case _SavedPlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  double lat,  double lng,  int? id,  PlaceKind kind,  PlaceTone tone,  String? placeId,  String address)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedPlace() when $default != null:
return $default(_that.name,_that.lat,_that.lng,_that.id,_that.kind,_that.tone,_that.placeId,_that.address);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  double lat,  double lng,  int? id,  PlaceKind kind,  PlaceTone tone,  String? placeId,  String address)  $default,) {final _that = this;
switch (_that) {
case _SavedPlace():
return $default(_that.name,_that.lat,_that.lng,_that.id,_that.kind,_that.tone,_that.placeId,_that.address);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  double lat,  double lng,  int? id,  PlaceKind kind,  PlaceTone tone,  String? placeId,  String address)?  $default,) {final _that = this;
switch (_that) {
case _SavedPlace() when $default != null:
return $default(_that.name,_that.lat,_that.lng,_that.id,_that.kind,_that.tone,_that.placeId,_that.address);case _:
  return null;

}
}

}

/// @nodoc


class _SavedPlace implements SavedPlace {
  const _SavedPlace({required this.name, required this.lat, required this.lng, this.id, this.kind = PlaceKind.favourite, this.tone = PlaceTone.pink, this.placeId, this.address = ''});
  

@override final  String name;
@override final  double lat;
@override final  double lng;
/// Null until stored.
@override final  int? id;
@override@JsonKey() final  PlaceKind kind;
@override@JsonKey() final  PlaceTone tone;
/// Provider place id, when the place came from search.
@override final  String? placeId;
@override@JsonKey() final  String address;

/// Create a copy of SavedPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedPlaceCopyWith<_SavedPlace> get copyWith => __$SavedPlaceCopyWithImpl<_SavedPlace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlace&&(identical(other.name, name) || other.name == name)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.address, address) || other.address == address));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,lat,lng,id,kind,tone,placeId,address);
}

@override
String toString() {
    return 'SavedPlace(name: $name, lat: $lat, lng: $lng, id: $id, kind: $kind, tone: $tone, placeId: $placeId, address: $address)';
}


}

/// @nodoc
abstract mixin class _$SavedPlaceCopyWith<$Res> implements $SavedPlaceCopyWith<$Res> {
  factory _$SavedPlaceCopyWith(_SavedPlace value, $Res Function(_SavedPlace) _then) = __$SavedPlaceCopyWithImpl;
@override @useResult
$Res call({
 String name, double lat, double lng, int? id, PlaceKind kind, PlaceTone tone, String? placeId, String address
});




}
/// @nodoc
class __$SavedPlaceCopyWithImpl<$Res>
    implements _$SavedPlaceCopyWith<$Res> {
  __$SavedPlaceCopyWithImpl(this._self, this._then);

  final _SavedPlace _self;
  final $Res Function(_SavedPlace) _then;

/// Create a copy of SavedPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? lat = null,Object? lng = null,Object? id = freezed,Object? kind = null,Object? tone = null,Object? placeId = freezed,Object? address = null,}) {
  return _then(_SavedPlace(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PlaceKind,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as PlaceTone,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
