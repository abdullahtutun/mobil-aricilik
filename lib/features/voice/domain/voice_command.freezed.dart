// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_command.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceInspection {

 InspectionValues get values; Set<InspectionField> get fields; Set<InspectionField> get cleared; bool get save;
/// Create a copy of VoiceInspection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceInspectionCopyWith<VoiceInspection> get copyWith => _$VoiceInspectionCopyWithImpl<VoiceInspection>(this as VoiceInspection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VoiceInspection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceInspection&&(identical(other.values, _this.values) || other.values == _this.values)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&const DeepCollectionEquality().equals(other.cleared, _this.cleared)&&(identical(other.save, _this.save) || other.save == _this.save));
}


@override
int get hashCode {
  final _this = this as VoiceInspection;
  return Object.hash(runtimeType,_this.values,const DeepCollectionEquality().hash(_this.fields),const DeepCollectionEquality().hash(_this.cleared),_this.save);
}

@override
String toString() {
  final _this = this as VoiceInspection;
  return 'VoiceInspection(values: ${_this.values}, fields: ${_this.fields}, cleared: ${_this.cleared}, save: ${_this.save})';
}


}

/// @nodoc
abstract mixin class $VoiceInspectionCopyWith<$Res>  {
  factory $VoiceInspectionCopyWith(VoiceInspection value, $Res Function(VoiceInspection) _then) = _$VoiceInspectionCopyWithImpl;
@useResult
$Res call({
 InspectionValues values, Set<InspectionField> fields, Set<InspectionField> cleared, bool save
});


$InspectionValuesCopyWith<$Res> get values;

}
/// @nodoc
class _$VoiceInspectionCopyWithImpl<$Res>
    implements $VoiceInspectionCopyWith<$Res> {
  _$VoiceInspectionCopyWithImpl(this._self, this._then);

  final VoiceInspection _self;
  final $Res Function(VoiceInspection) _then;

/// Create a copy of VoiceInspection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? values = null,Object? fields = null,Object? cleared = null,Object? save = null,}) {
  return _then(VoiceInspection(
values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as InspectionValues,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as Set<InspectionField>,cleared: null == cleared ? _self.cleared : cleared // ignore: cast_nullable_to_non_nullable
as Set<InspectionField>,save: null == save ? _self.save : save // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of VoiceInspection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InspectionValuesCopyWith<$Res> get values {
  
  return $InspectionValuesCopyWith<$Res>(_self.values, (value) {
    return _then(_self.copyWith(values: value));
  });
}
}


/// Adds pattern-matching-related methods to [VoiceInspection].
extension VoiceInspectionPatterns on VoiceInspection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceInspection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceInspection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceInspection value)  $default,){
final _that = this;
switch (_that) {
case _VoiceInspection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceInspection value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceInspection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( InspectionValues values,  Set<InspectionField> fields,  Set<InspectionField> cleared,  bool save)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceInspection() when $default != null:
return $default(_that.values,_that.fields,_that.cleared,_that.save);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( InspectionValues values,  Set<InspectionField> fields,  Set<InspectionField> cleared,  bool save)  $default,) {final _that = this;
switch (_that) {
case _VoiceInspection():
return $default(_that.values,_that.fields,_that.cleared,_that.save);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( InspectionValues values,  Set<InspectionField> fields,  Set<InspectionField> cleared,  bool save)?  $default,) {final _that = this;
switch (_that) {
case _VoiceInspection() when $default != null:
return $default(_that.values,_that.fields,_that.cleared,_that.save);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceInspection implements VoiceInspection {
  const _VoiceInspection({this.values = const InspectionValues(),  Set<InspectionField> fields = const <InspectionField>{},  Set<InspectionField> cleared = const <InspectionField>{}, this.save = false}): _fields = fields,_cleared = cleared;
  

@override@JsonKey() final  InspectionValues values;
 final  Set<InspectionField> _fields;
@override@JsonKey() Set<InspectionField> get fields {
  if (_fields is EqualUnmodifiableSetView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_fields);
}

 final  Set<InspectionField> _cleared;
@override@JsonKey() Set<InspectionField> get cleared {
  if (_cleared is EqualUnmodifiableSetView) return _cleared;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_cleared);
}

@override@JsonKey() final  bool save;

/// Create a copy of VoiceInspection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceInspectionCopyWith<_VoiceInspection> get copyWith => __$VoiceInspectionCopyWithImpl<_VoiceInspection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceInspection&&(identical(other.values, values) || other.values == values)&&const DeepCollectionEquality().equals(other.fields, _fields)&&const DeepCollectionEquality().equals(other.cleared, _cleared)&&(identical(other.save, save) || other.save == save));
}


@override
int get hashCode {
    return Object.hash(runtimeType,values,const DeepCollectionEquality().hash(_fields),const DeepCollectionEquality().hash(_cleared),save);
}

@override
String toString() {
    return 'VoiceInspection(values: $values, fields: $fields, cleared: $cleared, save: $save)';
}


}

/// @nodoc
abstract mixin class _$VoiceInspectionCopyWith<$Res> implements $VoiceInspectionCopyWith<$Res> {
  factory _$VoiceInspectionCopyWith(_VoiceInspection value, $Res Function(_VoiceInspection) _then) = __$VoiceInspectionCopyWithImpl;
@override @useResult
$Res call({
 InspectionValues values, Set<InspectionField> fields, Set<InspectionField> cleared, bool save
});


@override $InspectionValuesCopyWith<$Res> get values;

}
/// @nodoc
class __$VoiceInspectionCopyWithImpl<$Res>
    implements _$VoiceInspectionCopyWith<$Res> {
  __$VoiceInspectionCopyWithImpl(this._self, this._then);

  final _VoiceInspection _self;
  final $Res Function(_VoiceInspection) _then;

/// Create a copy of VoiceInspection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? values = null,Object? fields = null,Object? cleared = null,Object? save = null,}) {
  return _then(_VoiceInspection(
values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as InspectionValues,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as Set<InspectionField>,cleared: null == cleared ? _self._cleared : cleared // ignore: cast_nullable_to_non_nullable
as Set<InspectionField>,save: null == save ? _self.save : save // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of VoiceInspection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InspectionValuesCopyWith<$Res> get values {
  
  return $InspectionValuesCopyWith<$Res>(_self.values, (value) {
    return _then(_self.copyWith(values: value));
  });
}
}

// dart format on
