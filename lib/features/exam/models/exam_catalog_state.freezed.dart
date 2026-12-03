// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'exam_catalog_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExamCatalogState {

 bool get isLoading; List<ExamPaperModel> get papers; ExamCategory? get selectedCategory; String? get selectedLevel; String get searchQuery; Map<String, int> get latestScores; int get unresolvedWrongCount; Set<String> get downloadingIds; String? get error;
/// Create a copy of ExamCatalogState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExamCatalogStateCopyWith<ExamCatalogState> get copyWith => _$ExamCatalogStateCopyWithImpl<ExamCatalogState>(this as ExamCatalogState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExamCatalogState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExamCatalogState&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&const DeepCollectionEquality().equals(other.papers, _this.papers)&&(identical(other.selectedCategory, _this.selectedCategory) || other.selectedCategory == _this.selectedCategory)&&(identical(other.selectedLevel, _this.selectedLevel) || other.selectedLevel == _this.selectedLevel)&&(identical(other.searchQuery, _this.searchQuery) || other.searchQuery == _this.searchQuery)&&const DeepCollectionEquality().equals(other.latestScores, _this.latestScores)&&(identical(other.unresolvedWrongCount, _this.unresolvedWrongCount) || other.unresolvedWrongCount == _this.unresolvedWrongCount)&&const DeepCollectionEquality().equals(other.downloadingIds, _this.downloadingIds)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as ExamCatalogState;
  return Object.hash(runtimeType,_this.isLoading,const DeepCollectionEquality().hash(_this.papers),_this.selectedCategory,_this.selectedLevel,_this.searchQuery,const DeepCollectionEquality().hash(_this.latestScores),_this.unresolvedWrongCount,const DeepCollectionEquality().hash(_this.downloadingIds),_this.error);
}

@override
String toString() {
  final _this = this as ExamCatalogState;
  return 'ExamCatalogState(isLoading: ${_this.isLoading}, papers: ${_this.papers}, selectedCategory: ${_this.selectedCategory}, selectedLevel: ${_this.selectedLevel}, searchQuery: ${_this.searchQuery}, latestScores: ${_this.latestScores}, unresolvedWrongCount: ${_this.unresolvedWrongCount}, downloadingIds: ${_this.downloadingIds}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $ExamCatalogStateCopyWith<$Res>  {
  factory $ExamCatalogStateCopyWith(ExamCatalogState value, $Res Function(ExamCatalogState) _then) = _$ExamCatalogStateCopyWithImpl;
@useResult
$Res call({
 bool isLoading, List<ExamPaperModel> papers, ExamCategory? selectedCategory, String? selectedLevel, String searchQuery, Map<String, int> latestScores, int unresolvedWrongCount, Set<String> downloadingIds, String? error
});




}
/// @nodoc
class _$ExamCatalogStateCopyWithImpl<$Res>
    implements $ExamCatalogStateCopyWith<$Res> {
  _$ExamCatalogStateCopyWithImpl(this._self, this._then);

  final ExamCatalogState _self;
  final $Res Function(ExamCatalogState) _then;

/// Create a copy of ExamCatalogState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isLoading = null,Object? papers = null,Object? selectedCategory = freezed,Object? selectedLevel = freezed,Object? searchQuery = null,Object? latestScores = null,Object? unresolvedWrongCount = null,Object? downloadingIds = null,Object? error = freezed,}) {
  return _then(ExamCatalogState(
isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,papers: null == papers ? _self.papers : papers // ignore: cast_nullable_to_non_nullable
as List<ExamPaperModel>,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as ExamCategory?,selectedLevel: freezed == selectedLevel ? _self.selectedLevel : selectedLevel // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,latestScores: null == latestScores ? _self.latestScores : latestScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>,unresolvedWrongCount: null == unresolvedWrongCount ? _self.unresolvedWrongCount : unresolvedWrongCount // ignore: cast_nullable_to_non_nullable
as int,downloadingIds: null == downloadingIds ? _self.downloadingIds : downloadingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExamCatalogState].
extension ExamCatalogStatePatterns on ExamCatalogState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExamCatalogState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExamCatalogState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExamCatalogState value)  $default,){
final _that = this;
switch (_that) {
case _ExamCatalogState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExamCatalogState value)?  $default,){
final _that = this;
switch (_that) {
case _ExamCatalogState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool isLoading,  List<ExamPaperModel> papers,  ExamCategory? selectedCategory,  String? selectedLevel,  String searchQuery,  Map<String, int> latestScores,  int unresolvedWrongCount,  Set<String> downloadingIds,  String? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExamCatalogState() when $default != null:
return $default(_that.isLoading,_that.papers,_that.selectedCategory,_that.selectedLevel,_that.searchQuery,_that.latestScores,_that.unresolvedWrongCount,_that.downloadingIds,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool isLoading,  List<ExamPaperModel> papers,  ExamCategory? selectedCategory,  String? selectedLevel,  String searchQuery,  Map<String, int> latestScores,  int unresolvedWrongCount,  Set<String> downloadingIds,  String? error)  $default,) {final _that = this;
switch (_that) {
case _ExamCatalogState():
return $default(_that.isLoading,_that.papers,_that.selectedCategory,_that.selectedLevel,_that.searchQuery,_that.latestScores,_that.unresolvedWrongCount,_that.downloadingIds,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool isLoading,  List<ExamPaperModel> papers,  ExamCategory? selectedCategory,  String? selectedLevel,  String searchQuery,  Map<String, int> latestScores,  int unresolvedWrongCount,  Set<String> downloadingIds,  String? error)?  $default,) {final _that = this;
switch (_that) {
case _ExamCatalogState() when $default != null:
return $default(_that.isLoading,_that.papers,_that.selectedCategory,_that.selectedLevel,_that.searchQuery,_that.latestScores,_that.unresolvedWrongCount,_that.downloadingIds,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _ExamCatalogState extends ExamCatalogState {
  const _ExamCatalogState({this.isLoading = false,  List<ExamPaperModel> papers = const [], this.selectedCategory, this.selectedLevel, this.searchQuery = '',  Map<String, int> latestScores = const {}, this.unresolvedWrongCount = 0,  Set<String> downloadingIds = const {}, this.error}): _papers = papers,_latestScores = latestScores,_downloadingIds = downloadingIds,super._();
  

@override@JsonKey() final  bool isLoading;
 final  List<ExamPaperModel> _papers;
@override@JsonKey() List<ExamPaperModel> get papers {
  if (_papers is EqualUnmodifiableListView) return _papers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_papers);
}

@override final  ExamCategory? selectedCategory;
@override final  String? selectedLevel;
@override@JsonKey() final  String searchQuery;
 final  Map<String, int> _latestScores;
@override@JsonKey() Map<String, int> get latestScores {
  if (_latestScores is EqualUnmodifiableMapView) return _latestScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_latestScores);
}

@override@JsonKey() final  int unresolvedWrongCount;
 final  Set<String> _downloadingIds;
@override@JsonKey() Set<String> get downloadingIds {
  if (_downloadingIds is EqualUnmodifiableSetView) return _downloadingIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_downloadingIds);
}

@override final  String? error;

/// Create a copy of ExamCatalogState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExamCatalogStateCopyWith<_ExamCatalogState> get copyWith => __$ExamCatalogStateCopyWithImpl<_ExamCatalogState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExamCatalogState&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&const DeepCollectionEquality().equals(other.papers, _papers)&&(identical(other.selectedCategory, selectedCategory) || other.selectedCategory == selectedCategory)&&(identical(other.selectedLevel, selectedLevel) || other.selectedLevel == selectedLevel)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&const DeepCollectionEquality().equals(other.latestScores, _latestScores)&&(identical(other.unresolvedWrongCount, unresolvedWrongCount) || other.unresolvedWrongCount == unresolvedWrongCount)&&const DeepCollectionEquality().equals(other.downloadingIds, _downloadingIds)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isLoading,const DeepCollectionEquality().hash(_papers),selectedCategory,selectedLevel,searchQuery,const DeepCollectionEquality().hash(_latestScores),unresolvedWrongCount,const DeepCollectionEquality().hash(_downloadingIds),error);
}

@override
String toString() {
    return 'ExamCatalogState(isLoading: $isLoading, papers: $papers, selectedCategory: $selectedCategory, selectedLevel: $selectedLevel, searchQuery: $searchQuery, latestScores: $latestScores, unresolvedWrongCount: $unresolvedWrongCount, downloadingIds: $downloadingIds, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ExamCatalogStateCopyWith<$Res> implements $ExamCatalogStateCopyWith<$Res> {
  factory _$ExamCatalogStateCopyWith(_ExamCatalogState value, $Res Function(_ExamCatalogState) _then) = __$ExamCatalogStateCopyWithImpl;
@override @useResult
$Res call({
 bool isLoading, List<ExamPaperModel> papers, ExamCategory? selectedCategory, String? selectedLevel, String searchQuery, Map<String, int> latestScores, int unresolvedWrongCount, Set<String> downloadingIds, String? error
});




}
/// @nodoc
class __$ExamCatalogStateCopyWithImpl<$Res>
    implements _$ExamCatalogStateCopyWith<$Res> {
  __$ExamCatalogStateCopyWithImpl(this._self, this._then);

  final _ExamCatalogState _self;
  final $Res Function(_ExamCatalogState) _then;

/// Create a copy of ExamCatalogState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isLoading = null,Object? papers = null,Object? selectedCategory = freezed,Object? selectedLevel = freezed,Object? searchQuery = null,Object? latestScores = null,Object? unresolvedWrongCount = null,Object? downloadingIds = null,Object? error = freezed,}) {
  return _then(_ExamCatalogState(
isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,papers: null == papers ? _self._papers : papers // ignore: cast_nullable_to_non_nullable
as List<ExamPaperModel>,selectedCategory: freezed == selectedCategory ? _self.selectedCategory : selectedCategory // ignore: cast_nullable_to_non_nullable
as ExamCategory?,selectedLevel: freezed == selectedLevel ? _self.selectedLevel : selectedLevel // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,latestScores: null == latestScores ? _self._latestScores : latestScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>,unresolvedWrongCount: null == unresolvedWrongCount ? _self.unresolvedWrongCount : unresolvedWrongCount // ignore: cast_nullable_to_non_nullable
as int,downloadingIds: null == downloadingIds ? _self._downloadingIds : downloadingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
