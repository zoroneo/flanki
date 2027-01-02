import 'package:json_annotation/json_annotation.dart';

import 'grammar_enums.dart';
import 'grammar_exercise.dart';
import 'grammar_trap.dart';

part 'grammar_unit.g.dart';

@JsonSerializable()
class GrammarContrastAspectData {
  @JsonKey(defaultValue: '')
  final String title;
  @JsonKey(defaultValue: '')
  final String subtitle;
  @JsonKey(defaultValue: '')
  final String nature;
  @JsonKey(defaultValue: '')
  final String example;
  final String? exampleAudioUrl;
  @JsonKey(defaultValue: '')
  final String meaning;

  const GrammarContrastAspectData({
    required this.title,
    required this.subtitle,
    required this.nature,
    required this.example,
    this.exampleAudioUrl,
    required this.meaning,
  });

  factory GrammarContrastAspectData.fromJson(Map<String, dynamic> json) =>
      _$GrammarContrastAspectDataFromJson(json);

  Map<String, dynamic> toJson() => _$GrammarContrastAspectDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GrammarContrastPair {
  @JsonKey(defaultValue: '')
  final String label;
  final GrammarContrastAspectData left;
  final GrammarContrastAspectData right;

  const GrammarContrastPair({
    this.label = '',
    required this.left,
    required this.right,
  });

  factory GrammarContrastPair.fromJson(Map<String, dynamic> json) =>
      _$GrammarContrastPairFromJson(json);

  Map<String, dynamic> toJson() => _$GrammarContrastPairToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GrammarContrastData {
  final GrammarContrastAspectData left;
  final GrammarContrastAspectData right;
  @JsonKey(defaultValue: [])
  final List<GrammarContrastPair> pairs;

  const GrammarContrastData({
    required this.left,
    required this.right,
    this.pairs = const [],
  });

  List<GrammarContrastPair> get resolvedPairs => pairs.isNotEmpty
      ? pairs
      : [GrammarContrastPair(label: '', left: left, right: right)];

  factory GrammarContrastData.fromJson(Map<String, dynamic> json) =>
      _$GrammarContrastDataFromJson(json);

  Map<String, dynamic> toJson() => _$GrammarContrastDataToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GrammarMicroLesson {
  @JsonKey(defaultValue: '')
  final String id;
  @JsonKey(defaultValue: '')
  final String title;
  @JsonKey(defaultValue: '')
  final String summary;
  @JsonKey(defaultValue: '')
  final String example;
  final String? exampleAudioUrl;
  @JsonKey(defaultValue: '')
  final String exampleBreakdown;
  @JsonKey(defaultValue: '')
  final String tip;
  @JsonKey(defaultValue: [])
  final List<String> exerciseIds;

  const GrammarMicroLesson({
    required this.id,
    required this.title,
    required this.summary,
    this.example = '',
    this.exampleAudioUrl,
    this.exampleBreakdown = '',
    this.tip = '',
    this.exerciseIds = const [],
  });

  factory GrammarMicroLesson.fromJson(Map<String, dynamic> json) =>
      _$GrammarMicroLessonFromJson(json);

  Map<String, dynamic> toJson() => _$GrammarMicroLessonToJson(this);
}

@JsonSerializable(explicitToJson: true)
class GrammarUnit {
  @JsonKey(defaultValue: '')
  final String unitId;
  @JsonKey(defaultValue: '')
  final String title;
  @JsonKey(unknownEnumValue: GrammarCategory.tenses)
  final GrammarCategory category;
  @JsonKey(unknownEnumValue: GrammarLevel.foundation)
  final GrammarLevel level;
  @JsonKey(
    defaultValue: GrammarUnitKind.lesson,
    unknownEnumValue: GrammarUnitKind.lesson,
  )
  final GrammarUnitKind kind;
  @JsonKey(defaultValue: '')
  final String coreConcept;
  final GrammarContrastData? contrastMatrix;
  @JsonKey(defaultValue: {})
  final Map<String, String> formulas;
  @JsonKey(defaultValue: [])
  final List<GrammarTrap> commonTraps;
  @JsonKey(defaultValue: [])
  final List<GrammarMicroLesson> microLessons;
  @JsonKey(defaultValue: [])
  final List<GrammarExercise> exercises;

  @JsonKey(readValue: GrammarUnit._readExtraGuides, includeToJson: false)
  final Map<String, String> extraGuides;

  static Object? _readExtraGuides(Map json, String key) {
    const baseKeys = {
      'unitId',
      'title',
      'category',
      'level',
      'kind',
      'coreConcept',
      'contrastMatrix',
      'formulas',
      'commonTraps',
      'microLessons',
      'exercises',
    };
    final extraGuides = <String, String>{};
    json.forEach((k, v) {
      if (!baseKeys.contains(k) && v is String) {
        extraGuides[k.toString()] = v;
      }
    });
    return extraGuides;
  }

  const GrammarUnit({
    required this.unitId,
    required this.title,
    required this.category,
    required this.level,
    this.kind = GrammarUnitKind.lesson,
    required this.coreConcept,
    this.contrastMatrix,
    required this.formulas,
    required this.commonTraps,
    this.microLessons = const [],
    required this.exercises,
    this.extraGuides = const {},
  });

  List<GrammarExercise> exercisesForLesson(GrammarMicroLesson lesson) {
    final byId = {for (final ex in exercises) ex.id: ex};
    return [
      for (final id in lesson.exerciseIds)
        if (byId[id] != null) byId[id]!,
    ];
  }

  bool get isReferenceOnly => kind == GrammarUnitKind.reference;

  List<GrammarExercise> get choiceExercises =>
      exercises.where((e) => e.type == GrammarExerciseType.choice).toList();

  List<GrammarExercise> get errorIdExercises =>
      exercises.where((e) => e.type == GrammarExerciseType.errorId).toList();

  List<GrammarExercise> get clozeExercises =>
      exercises.where((e) => e.type == GrammarExerciseType.cloze).toList();

  List<GrammarExercise> get listeningExercises =>
      exercises.where((e) => e.type == GrammarExerciseType.listening).toList();

  int get totalExercises => exercises.length;

  factory GrammarUnit.fromJson(Map<String, dynamic> json) =>
      _$GrammarUnitFromJson(json);

  Map<String, dynamic> toJson() =>
      _$GrammarUnitToJson(this)..addAll(extraGuides);
}
