// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_assistant_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceAssistantResult {

 String get transcript; VoiceCommand get command;/// Sonradan söylenen düzeltmeler ve cevaplar ("hayır, 8 çerçeve").
 List<String> get corrections;/// Aynı cümlede söylenen sonraki komutlar; bu açılınca sırada bekler.
 List<VoiceUtterance> get pending;/// Telefon anlamadı, internetle anlaşıldı; arıcı daha dikkatli bakar.
 bool get online;/// Komutun kovanı; seçilene kadar null.
 Hive? get hive;/// Kovan belli değilse seçenekler (aynı numara birden çok arılıkta ya
/// da numara söylenmedi).
 List<Hive> get hiveOptions;/// Söylenen numarada kovan yok.
 bool get hiveMissing;/// Yeni kovanın ya da görevin arılığı.
 String? get apiaryId;/// Yeni kovanın arılığı belli değilse seçenekler.
 List<Apiary> get apiaryOptions;
/// Create a copy of VoiceAssistantResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceAssistantResultCopyWith<VoiceAssistantResult> get copyWith => _$VoiceAssistantResultCopyWithImpl<VoiceAssistantResult>(this as VoiceAssistantResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VoiceAssistantResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceAssistantResult&&(identical(other.transcript, _this.transcript) || other.transcript == _this.transcript)&&(identical(other.command, _this.command) || other.command == _this.command)&&const DeepCollectionEquality().equals(other.corrections, _this.corrections)&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.hive, _this.hive) || other.hive == _this.hive)&&const DeepCollectionEquality().equals(other.hiveOptions, _this.hiveOptions)&&(identical(other.hiveMissing, _this.hiveMissing) || other.hiveMissing == _this.hiveMissing)&&(identical(other.apiaryId, _this.apiaryId) || other.apiaryId == _this.apiaryId)&&const DeepCollectionEquality().equals(other.apiaryOptions, _this.apiaryOptions));
}


@override
int get hashCode {
  final _this = this as VoiceAssistantResult;
  return Object.hash(runtimeType,_this.transcript,_this.command,const DeepCollectionEquality().hash(_this.corrections),const DeepCollectionEquality().hash(_this.pending),_this.online,_this.hive,const DeepCollectionEquality().hash(_this.hiveOptions),_this.hiveMissing,_this.apiaryId,const DeepCollectionEquality().hash(_this.apiaryOptions));
}

@override
String toString() {
  final _this = this as VoiceAssistantResult;
  return 'VoiceAssistantResult(transcript: ${_this.transcript}, command: ${_this.command}, corrections: ${_this.corrections}, pending: ${_this.pending}, online: ${_this.online}, hive: ${_this.hive}, hiveOptions: ${_this.hiveOptions}, hiveMissing: ${_this.hiveMissing}, apiaryId: ${_this.apiaryId}, apiaryOptions: ${_this.apiaryOptions})';
}


}

/// @nodoc
abstract mixin class $VoiceAssistantResultCopyWith<$Res>  {
  factory $VoiceAssistantResultCopyWith(VoiceAssistantResult value, $Res Function(VoiceAssistantResult) _then) = _$VoiceAssistantResultCopyWithImpl;
@useResult
$Res call({
 String transcript, VoiceCommand command, List<String> corrections, List<VoiceUtterance> pending, bool online, Hive? hive, List<Hive> hiveOptions, bool hiveMissing, String? apiaryId, List<Apiary> apiaryOptions
});


$HiveCopyWith<$Res>? get hive;

}
/// @nodoc
class _$VoiceAssistantResultCopyWithImpl<$Res>
    implements $VoiceAssistantResultCopyWith<$Res> {
  _$VoiceAssistantResultCopyWithImpl(this._self, this._then);

  final VoiceAssistantResult _self;
  final $Res Function(VoiceAssistantResult) _then;

/// Create a copy of VoiceAssistantResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transcript = null,Object? command = null,Object? corrections = null,Object? pending = null,Object? online = null,Object? hive = freezed,Object? hiveOptions = null,Object? hiveMissing = null,Object? apiaryId = freezed,Object? apiaryOptions = null,}) {
  return _then(VoiceAssistantResult(
transcript: null == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as VoiceCommand,corrections: null == corrections ? _self.corrections : corrections // ignore: cast_nullable_to_non_nullable
as List<String>,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as List<VoiceUtterance>,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,hive: freezed == hive ? _self.hive : hive // ignore: cast_nullable_to_non_nullable
as Hive?,hiveOptions: null == hiveOptions ? _self.hiveOptions : hiveOptions // ignore: cast_nullable_to_non_nullable
as List<Hive>,hiveMissing: null == hiveMissing ? _self.hiveMissing : hiveMissing // ignore: cast_nullable_to_non_nullable
as bool,apiaryId: freezed == apiaryId ? _self.apiaryId : apiaryId // ignore: cast_nullable_to_non_nullable
as String?,apiaryOptions: null == apiaryOptions ? _self.apiaryOptions : apiaryOptions // ignore: cast_nullable_to_non_nullable
as List<Apiary>,
  ));
}
/// Create a copy of VoiceAssistantResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HiveCopyWith<$Res>? get hive {
    if (_self.hive == null) {
    return null;
  }

  return $HiveCopyWith<$Res>(_self.hive!, (value) {
    return _then(_self.copyWith(hive: value));
  });
}
}


/// Adds pattern-matching-related methods to [VoiceAssistantResult].
extension VoiceAssistantResultPatterns on VoiceAssistantResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceAssistantResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceAssistantResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceAssistantResult value)  $default,){
final _that = this;
switch (_that) {
case _VoiceAssistantResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceAssistantResult value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceAssistantResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String transcript,  VoiceCommand command,  List<String> corrections,  List<VoiceUtterance> pending,  bool online,  Hive? hive,  List<Hive> hiveOptions,  bool hiveMissing,  String? apiaryId,  List<Apiary> apiaryOptions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceAssistantResult() when $default != null:
return $default(_that.transcript,_that.command,_that.corrections,_that.pending,_that.online,_that.hive,_that.hiveOptions,_that.hiveMissing,_that.apiaryId,_that.apiaryOptions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String transcript,  VoiceCommand command,  List<String> corrections,  List<VoiceUtterance> pending,  bool online,  Hive? hive,  List<Hive> hiveOptions,  bool hiveMissing,  String? apiaryId,  List<Apiary> apiaryOptions)  $default,) {final _that = this;
switch (_that) {
case _VoiceAssistantResult():
return $default(_that.transcript,_that.command,_that.corrections,_that.pending,_that.online,_that.hive,_that.hiveOptions,_that.hiveMissing,_that.apiaryId,_that.apiaryOptions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String transcript,  VoiceCommand command,  List<String> corrections,  List<VoiceUtterance> pending,  bool online,  Hive? hive,  List<Hive> hiveOptions,  bool hiveMissing,  String? apiaryId,  List<Apiary> apiaryOptions)?  $default,) {final _that = this;
switch (_that) {
case _VoiceAssistantResult() when $default != null:
return $default(_that.transcript,_that.command,_that.corrections,_that.pending,_that.online,_that.hive,_that.hiveOptions,_that.hiveMissing,_that.apiaryId,_that.apiaryOptions);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceAssistantResult implements VoiceAssistantResult {
  const _VoiceAssistantResult({required this.transcript, required this.command,  List<String> corrections = const <String>[],  List<VoiceUtterance> pending = const <VoiceUtterance>[], this.online = false, this.hive,  List<Hive> hiveOptions = const <Hive>[], this.hiveMissing = false, this.apiaryId,  List<Apiary> apiaryOptions = const <Apiary>[]}): _corrections = corrections,_pending = pending,_hiveOptions = hiveOptions,_apiaryOptions = apiaryOptions;
  

@override final  String transcript;
@override final  VoiceCommand command;
/// Sonradan söylenen düzeltmeler ve cevaplar ("hayır, 8 çerçeve").
 final  List<String> _corrections;
/// Sonradan söylenen düzeltmeler ve cevaplar ("hayır, 8 çerçeve").
@override@JsonKey() List<String> get corrections {
  if (_corrections is EqualUnmodifiableListView) return _corrections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_corrections);
}

/// Aynı cümlede söylenen sonraki komutlar; bu açılınca sırada bekler.
 final  List<VoiceUtterance> _pending;
/// Aynı cümlede söylenen sonraki komutlar; bu açılınca sırada bekler.
@override@JsonKey() List<VoiceUtterance> get pending {
  if (_pending is EqualUnmodifiableListView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pending);
}

/// Telefon anlamadı, internetle anlaşıldı; arıcı daha dikkatli bakar.
@override@JsonKey() final  bool online;
/// Komutun kovanı; seçilene kadar null.
@override final  Hive? hive;
/// Kovan belli değilse seçenekler (aynı numara birden çok arılıkta ya
/// da numara söylenmedi).
 final  List<Hive> _hiveOptions;
/// Kovan belli değilse seçenekler (aynı numara birden çok arılıkta ya
/// da numara söylenmedi).
@override@JsonKey() List<Hive> get hiveOptions {
  if (_hiveOptions is EqualUnmodifiableListView) return _hiveOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hiveOptions);
}

/// Söylenen numarada kovan yok.
@override@JsonKey() final  bool hiveMissing;
/// Yeni kovanın ya da görevin arılığı.
@override final  String? apiaryId;
/// Yeni kovanın arılığı belli değilse seçenekler.
 final  List<Apiary> _apiaryOptions;
/// Yeni kovanın arılığı belli değilse seçenekler.
@override@JsonKey() List<Apiary> get apiaryOptions {
  if (_apiaryOptions is EqualUnmodifiableListView) return _apiaryOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_apiaryOptions);
}


/// Create a copy of VoiceAssistantResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceAssistantResultCopyWith<_VoiceAssistantResult> get copyWith => __$VoiceAssistantResultCopyWithImpl<_VoiceAssistantResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceAssistantResult&&(identical(other.transcript, transcript) || other.transcript == transcript)&&(identical(other.command, command) || other.command == command)&&const DeepCollectionEquality().equals(other.corrections, _corrections)&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.online, online) || other.online == online)&&(identical(other.hive, hive) || other.hive == hive)&&const DeepCollectionEquality().equals(other.hiveOptions, _hiveOptions)&&(identical(other.hiveMissing, hiveMissing) || other.hiveMissing == hiveMissing)&&(identical(other.apiaryId, apiaryId) || other.apiaryId == apiaryId)&&const DeepCollectionEquality().equals(other.apiaryOptions, _apiaryOptions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,transcript,command,const DeepCollectionEquality().hash(_corrections),const DeepCollectionEquality().hash(_pending),online,hive,const DeepCollectionEquality().hash(_hiveOptions),hiveMissing,apiaryId,const DeepCollectionEquality().hash(_apiaryOptions));
}

@override
String toString() {
    return 'VoiceAssistantResult(transcript: $transcript, command: $command, corrections: $corrections, pending: $pending, online: $online, hive: $hive, hiveOptions: $hiveOptions, hiveMissing: $hiveMissing, apiaryId: $apiaryId, apiaryOptions: $apiaryOptions)';
}


}

/// @nodoc
abstract mixin class _$VoiceAssistantResultCopyWith<$Res> implements $VoiceAssistantResultCopyWith<$Res> {
  factory _$VoiceAssistantResultCopyWith(_VoiceAssistantResult value, $Res Function(_VoiceAssistantResult) _then) = __$VoiceAssistantResultCopyWithImpl;
@override @useResult
$Res call({
 String transcript, VoiceCommand command, List<String> corrections, List<VoiceUtterance> pending, bool online, Hive? hive, List<Hive> hiveOptions, bool hiveMissing, String? apiaryId, List<Apiary> apiaryOptions
});


@override $HiveCopyWith<$Res>? get hive;

}
/// @nodoc
class __$VoiceAssistantResultCopyWithImpl<$Res>
    implements _$VoiceAssistantResultCopyWith<$Res> {
  __$VoiceAssistantResultCopyWithImpl(this._self, this._then);

  final _VoiceAssistantResult _self;
  final $Res Function(_VoiceAssistantResult) _then;

/// Create a copy of VoiceAssistantResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transcript = null,Object? command = null,Object? corrections = null,Object? pending = null,Object? online = null,Object? hive = freezed,Object? hiveOptions = null,Object? hiveMissing = null,Object? apiaryId = freezed,Object? apiaryOptions = null,}) {
  return _then(_VoiceAssistantResult(
transcript: null == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as VoiceCommand,corrections: null == corrections ? _self._corrections : corrections // ignore: cast_nullable_to_non_nullable
as List<String>,pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as List<VoiceUtterance>,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,hive: freezed == hive ? _self.hive : hive // ignore: cast_nullable_to_non_nullable
as Hive?,hiveOptions: null == hiveOptions ? _self._hiveOptions : hiveOptions // ignore: cast_nullable_to_non_nullable
as List<Hive>,hiveMissing: null == hiveMissing ? _self.hiveMissing : hiveMissing // ignore: cast_nullable_to_non_nullable
as bool,apiaryId: freezed == apiaryId ? _self.apiaryId : apiaryId // ignore: cast_nullable_to_non_nullable
as String?,apiaryOptions: null == apiaryOptions ? _self._apiaryOptions : apiaryOptions // ignore: cast_nullable_to_non_nullable
as List<Apiary>,
  ));
}

/// Create a copy of VoiceAssistantResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HiveCopyWith<$Res>? get hive {
    if (_self.hive == null) {
    return null;
  }

  return $HiveCopyWith<$Res>(_self.hive!, (value) {
    return _then(_self.copyWith(hive: value));
  });
}
}

// dart format on
