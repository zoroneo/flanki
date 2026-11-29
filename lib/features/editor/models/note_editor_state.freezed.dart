// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_editor_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteEditorState {

 NoteType get noteType; String get selectedDeckId; List<String> get tags; bool get keepDeckAndTags; int get frontCharCount; int get clozeCardCount; List<String> get frontImages; List<String> get frontAudios; List<String> get backImages; List<String> get backAudios; bool get isSaving;
/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditorStateCopyWith<NoteEditorState> get copyWith => _$NoteEditorStateCopyWithImpl<NoteEditorState>(this as NoteEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditorState&&(identical(other.noteType, _this.noteType) || other.noteType == _this.noteType)&&(identical(other.selectedDeckId, _this.selectedDeckId) || other.selectedDeckId == _this.selectedDeckId)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.keepDeckAndTags, _this.keepDeckAndTags) || other.keepDeckAndTags == _this.keepDeckAndTags)&&(identical(other.frontCharCount, _this.frontCharCount) || other.frontCharCount == _this.frontCharCount)&&(identical(other.clozeCardCount, _this.clozeCardCount) || other.clozeCardCount == _this.clozeCardCount)&&const DeepCollectionEquality().equals(other.frontImages, _this.frontImages)&&const DeepCollectionEquality().equals(other.frontAudios, _this.frontAudios)&&const DeepCollectionEquality().equals(other.backImages, _this.backImages)&&const DeepCollectionEquality().equals(other.backAudios, _this.backAudios)&&(identical(other.isSaving, _this.isSaving) || other.isSaving == _this.isSaving));
}


@override
int get hashCode {
  final _this = this as NoteEditorState;
  return Object.hash(runtimeType,_this.noteType,_this.selectedDeckId,const DeepCollectionEquality().hash(_this.tags),_this.keepDeckAndTags,_this.frontCharCount,_this.clozeCardCount,const DeepCollectionEquality().hash(_this.frontImages),const DeepCollectionEquality().hash(_this.frontAudios),const DeepCollectionEquality().hash(_this.backImages),const DeepCollectionEquality().hash(_this.backAudios),_this.isSaving);
}

@override
String toString() {
  final _this = this as NoteEditorState;
  return 'NoteEditorState(noteType: ${_this.noteType}, selectedDeckId: ${_this.selectedDeckId}, tags: ${_this.tags}, keepDeckAndTags: ${_this.keepDeckAndTags}, frontCharCount: ${_this.frontCharCount}, clozeCardCount: ${_this.clozeCardCount}, frontImages: ${_this.frontImages}, frontAudios: ${_this.frontAudios}, backImages: ${_this.backImages}, backAudios: ${_this.backAudios}, isSaving: ${_this.isSaving})';
}


}

/// @nodoc
abstract mixin class $NoteEditorStateCopyWith<$Res>  {
  factory $NoteEditorStateCopyWith(NoteEditorState value, $Res Function(NoteEditorState) _then) = _$NoteEditorStateCopyWithImpl;
@useResult
$Res call({
 NoteType noteType, String selectedDeckId, List<String> tags, bool keepDeckAndTags, int frontCharCount, int clozeCardCount, List<String> frontImages, List<String> frontAudios, List<String> backImages, List<String> backAudios, bool isSaving
});




}
/// @nodoc
class _$NoteEditorStateCopyWithImpl<$Res>
    implements $NoteEditorStateCopyWith<$Res> {
  _$NoteEditorStateCopyWithImpl(this._self, this._then);

  final NoteEditorState _self;
  final $Res Function(NoteEditorState) _then;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? noteType = null,Object? selectedDeckId = null,Object? tags = null,Object? keepDeckAndTags = null,Object? frontCharCount = null,Object? clozeCardCount = null,Object? frontImages = null,Object? frontAudios = null,Object? backImages = null,Object? backAudios = null,Object? isSaving = null,}) {
  return _then(NoteEditorState(
noteType: null == noteType ? _self.noteType : noteType // ignore: cast_nullable_to_non_nullable
as NoteType,selectedDeckId: null == selectedDeckId ? _self.selectedDeckId : selectedDeckId // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,keepDeckAndTags: null == keepDeckAndTags ? _self.keepDeckAndTags : keepDeckAndTags // ignore: cast_nullable_to_non_nullable
as bool,frontCharCount: null == frontCharCount ? _self.frontCharCount : frontCharCount // ignore: cast_nullable_to_non_nullable
as int,clozeCardCount: null == clozeCardCount ? _self.clozeCardCount : clozeCardCount // ignore: cast_nullable_to_non_nullable
as int,frontImages: null == frontImages ? _self.frontImages : frontImages // ignore: cast_nullable_to_non_nullable
as List<String>,frontAudios: null == frontAudios ? _self.frontAudios : frontAudios // ignore: cast_nullable_to_non_nullable
as List<String>,backImages: null == backImages ? _self.backImages : backImages // ignore: cast_nullable_to_non_nullable
as List<String>,backAudios: null == backAudios ? _self.backAudios : backAudios // ignore: cast_nullable_to_non_nullable
as List<String>,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteEditorState].
extension NoteEditorStatePatterns on NoteEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteEditorState value)  $default,){
final _that = this;
switch (_that) {
case _NoteEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _NoteEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoteType noteType,  String selectedDeckId,  List<String> tags,  bool keepDeckAndTags,  int frontCharCount,  int clozeCardCount,  List<String> frontImages,  List<String> frontAudios,  List<String> backImages,  List<String> backAudios,  bool isSaving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteEditorState() when $default != null:
return $default(_that.noteType,_that.selectedDeckId,_that.tags,_that.keepDeckAndTags,_that.frontCharCount,_that.clozeCardCount,_that.frontImages,_that.frontAudios,_that.backImages,_that.backAudios,_that.isSaving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoteType noteType,  String selectedDeckId,  List<String> tags,  bool keepDeckAndTags,  int frontCharCount,  int clozeCardCount,  List<String> frontImages,  List<String> frontAudios,  List<String> backImages,  List<String> backAudios,  bool isSaving)  $default,) {final _that = this;
switch (_that) {
case _NoteEditorState():
return $default(_that.noteType,_that.selectedDeckId,_that.tags,_that.keepDeckAndTags,_that.frontCharCount,_that.clozeCardCount,_that.frontImages,_that.frontAudios,_that.backImages,_that.backAudios,_that.isSaving);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoteType noteType,  String selectedDeckId,  List<String> tags,  bool keepDeckAndTags,  int frontCharCount,  int clozeCardCount,  List<String> frontImages,  List<String> frontAudios,  List<String> backImages,  List<String> backAudios,  bool isSaving)?  $default,) {final _that = this;
switch (_that) {
case _NoteEditorState() when $default != null:
return $default(_that.noteType,_that.selectedDeckId,_that.tags,_that.keepDeckAndTags,_that.frontCharCount,_that.clozeCardCount,_that.frontImages,_that.frontAudios,_that.backImages,_that.backAudios,_that.isSaving);case _:
  return null;

}
}

}

/// @nodoc


class _NoteEditorState extends NoteEditorState {
  const _NoteEditorState({this.noteType = NoteType.basic, this.selectedDeckId = '',  List<String> tags = const [], this.keepDeckAndTags = false, this.frontCharCount = 0, this.clozeCardCount = 0,  List<String> frontImages = const [],  List<String> frontAudios = const [],  List<String> backImages = const [],  List<String> backAudios = const [], this.isSaving = false}): _tags = tags,_frontImages = frontImages,_frontAudios = frontAudios,_backImages = backImages,_backAudios = backAudios,super._();
  

@override@JsonKey() final  NoteType noteType;
@override@JsonKey() final  String selectedDeckId;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool keepDeckAndTags;
@override@JsonKey() final  int frontCharCount;
@override@JsonKey() final  int clozeCardCount;
 final  List<String> _frontImages;
@override@JsonKey() List<String> get frontImages {
  if (_frontImages is EqualUnmodifiableListView) return _frontImages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_frontImages);
}

 final  List<String> _frontAudios;
@override@JsonKey() List<String> get frontAudios {
  if (_frontAudios is EqualUnmodifiableListView) return _frontAudios;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_frontAudios);
}

 final  List<String> _backImages;
@override@JsonKey() List<String> get backImages {
  if (_backImages is EqualUnmodifiableListView) return _backImages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_backImages);
}

 final  List<String> _backAudios;
@override@JsonKey() List<String> get backAudios {
  if (_backAudios is EqualUnmodifiableListView) return _backAudios;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_backAudios);
}

@override@JsonKey() final  bool isSaving;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteEditorStateCopyWith<_NoteEditorState> get copyWith => __$NoteEditorStateCopyWithImpl<_NoteEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteEditorState&&(identical(other.noteType, noteType) || other.noteType == noteType)&&(identical(other.selectedDeckId, selectedDeckId) || other.selectedDeckId == selectedDeckId)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.keepDeckAndTags, keepDeckAndTags) || other.keepDeckAndTags == keepDeckAndTags)&&(identical(other.frontCharCount, frontCharCount) || other.frontCharCount == frontCharCount)&&(identical(other.clozeCardCount, clozeCardCount) || other.clozeCardCount == clozeCardCount)&&const DeepCollectionEquality().equals(other.frontImages, _frontImages)&&const DeepCollectionEquality().equals(other.frontAudios, _frontAudios)&&const DeepCollectionEquality().equals(other.backImages, _backImages)&&const DeepCollectionEquality().equals(other.backAudios, _backAudios)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving));
}


@override
int get hashCode {
    return Object.hash(runtimeType,noteType,selectedDeckId,const DeepCollectionEquality().hash(_tags),keepDeckAndTags,frontCharCount,clozeCardCount,const DeepCollectionEquality().hash(_frontImages),const DeepCollectionEquality().hash(_frontAudios),const DeepCollectionEquality().hash(_backImages),const DeepCollectionEquality().hash(_backAudios),isSaving);
}

@override
String toString() {
    return 'NoteEditorState(noteType: $noteType, selectedDeckId: $selectedDeckId, tags: $tags, keepDeckAndTags: $keepDeckAndTags, frontCharCount: $frontCharCount, clozeCardCount: $clozeCardCount, frontImages: $frontImages, frontAudios: $frontAudios, backImages: $backImages, backAudios: $backAudios, isSaving: $isSaving)';
}


}

/// @nodoc
abstract mixin class _$NoteEditorStateCopyWith<$Res> implements $NoteEditorStateCopyWith<$Res> {
  factory _$NoteEditorStateCopyWith(_NoteEditorState value, $Res Function(_NoteEditorState) _then) = __$NoteEditorStateCopyWithImpl;
@override @useResult
$Res call({
 NoteType noteType, String selectedDeckId, List<String> tags, bool keepDeckAndTags, int frontCharCount, int clozeCardCount, List<String> frontImages, List<String> frontAudios, List<String> backImages, List<String> backAudios, bool isSaving
});




}
/// @nodoc
class __$NoteEditorStateCopyWithImpl<$Res>
    implements _$NoteEditorStateCopyWith<$Res> {
  __$NoteEditorStateCopyWithImpl(this._self, this._then);

  final _NoteEditorState _self;
  final $Res Function(_NoteEditorState) _then;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? noteType = null,Object? selectedDeckId = null,Object? tags = null,Object? keepDeckAndTags = null,Object? frontCharCount = null,Object? clozeCardCount = null,Object? frontImages = null,Object? frontAudios = null,Object? backImages = null,Object? backAudios = null,Object? isSaving = null,}) {
  return _then(_NoteEditorState(
noteType: null == noteType ? _self.noteType : noteType // ignore: cast_nullable_to_non_nullable
as NoteType,selectedDeckId: null == selectedDeckId ? _self.selectedDeckId : selectedDeckId // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,keepDeckAndTags: null == keepDeckAndTags ? _self.keepDeckAndTags : keepDeckAndTags // ignore: cast_nullable_to_non_nullable
as bool,frontCharCount: null == frontCharCount ? _self.frontCharCount : frontCharCount // ignore: cast_nullable_to_non_nullable
as int,clozeCardCount: null == clozeCardCount ? _self.clozeCardCount : clozeCardCount // ignore: cast_nullable_to_non_nullable
as int,frontImages: null == frontImages ? _self._frontImages : frontImages // ignore: cast_nullable_to_non_nullable
as List<String>,frontAudios: null == frontAudios ? _self._frontAudios : frontAudios // ignore: cast_nullable_to_non_nullable
as List<String>,backImages: null == backImages ? _self._backImages : backImages // ignore: cast_nullable_to_non_nullable
as List<String>,backAudios: null == backAudios ? _self._backAudios : backAudios // ignore: cast_nullable_to_non_nullable
as List<String>,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
