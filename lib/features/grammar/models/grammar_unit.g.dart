// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grammar_unit.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GrammarContrastAspectData _$GrammarContrastAspectDataFromJson(
  Map<String, dynamic> json,
) => GrammarContrastAspectData(
  title: json['title'] as String? ?? '',
  subtitle: json['subtitle'] as String? ?? '',
  nature: json['nature'] as String? ?? '',
  example: json['example'] as String? ?? '',
  exampleAudioUrl: json['exampleAudioUrl'] as String?,
  meaning: json['meaning'] as String? ?? '',
);

Map<String, dynamic> _$GrammarContrastAspectDataToJson(
  GrammarContrastAspectData instance,
) => <String, dynamic>{
  'title': instance.title,
  'subtitle': instance.subtitle,
  'nature': instance.nature,
  'example': instance.example,
  'exampleAudioUrl': instance.exampleAudioUrl,
  'meaning': instance.meaning,
};

GrammarContrastPair _$GrammarContrastPairFromJson(Map<String, dynamic> json) =>
    GrammarContrastPair(
      label: json['label'] as String? ?? '',
      left: GrammarContrastAspectData.fromJson(
        json['left'] as Map<String, dynamic>,
      ),
      right: GrammarContrastAspectData.fromJson(
        json['right'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$GrammarContrastPairToJson(
  GrammarContrastPair instance,
) => <String, dynamic>{
  'label': instance.label,
  'left': instance.left.toJson(),
  'right': instance.right.toJson(),
};

GrammarContrastData _$GrammarContrastDataFromJson(Map<String, dynamic> json) =>
    GrammarContrastData(
      left: GrammarContrastAspectData.fromJson(
        json['left'] as Map<String, dynamic>,
      ),
      right: GrammarContrastAspectData.fromJson(
        json['right'] as Map<String, dynamic>,
      ),
      pairs:
          (json['pairs'] as List<dynamic>?)
              ?.map(
                (e) => GrammarContrastPair.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );

Map<String, dynamic> _$GrammarContrastDataToJson(
  GrammarContrastData instance,
) => <String, dynamic>{
  'left': instance.left.toJson(),
  'right': instance.right.toJson(),
  'pairs': instance.pairs.map((e) => e.toJson()).toList(),
};

GrammarMicroLesson _$GrammarMicroLessonFromJson(Map<String, dynamic> json) =>
    GrammarMicroLesson(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      example: json['example'] as String? ?? '',
      exampleAudioUrl: json['exampleAudioUrl'] as String?,
      exampleBreakdown: json['exampleBreakdown'] as String? ?? '',
      tip: json['tip'] as String? ?? '',
      exerciseIds:
          (json['exerciseIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );

Map<String, dynamic> _$GrammarMicroLessonToJson(GrammarMicroLesson instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'summary': instance.summary,
      'example': instance.example,
      'exampleAudioUrl': instance.exampleAudioUrl,
      'exampleBreakdown': instance.exampleBreakdown,
      'tip': instance.tip,
      'exerciseIds': instance.exerciseIds,
    };

GrammarUnit _$GrammarUnitFromJson(Map<String, dynamic> json) => GrammarUnit(
  unitId: json['unitId'] as String? ?? '',
  title: json['title'] as String? ?? '',
  category: $enumDecode(
    _$GrammarCategoryEnumMap,
    json['category'],
    unknownValue: GrammarCategory.tenses,
  ),
  level: $enumDecode(
    _$GrammarLevelEnumMap,
    json['level'],
    unknownValue: GrammarLevel.foundation,
  ),
  kind:
      $enumDecodeNullable(
        _$GrammarUnitKindEnumMap,
        json['kind'],
        unknownValue: GrammarUnitKind.lesson,
      ) ??
      GrammarUnitKind.lesson,
  coreConcept: json['coreConcept'] as String? ?? '',
  contrastMatrix: json['contrastMatrix'] == null
      ? null
      : GrammarContrastData.fromJson(
          json['contrastMatrix'] as Map<String, dynamic>,
        ),
  formulas:
      (json['formulas'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      {},
  commonTraps:
      (json['commonTraps'] as List<dynamic>?)
          ?.map((e) => GrammarTrap.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  microLessons:
      (json['microLessons'] as List<dynamic>?)
          ?.map((e) => GrammarMicroLesson.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  exercises:
      (json['exercises'] as List<dynamic>?)
          ?.map((e) => GrammarExercise.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  extraGuides:
      (GrammarUnit._readExtraGuides(
        json,
        'extraGuides',
      ) as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as String)) ??
      const {},
);

Map<String, dynamic> _$GrammarUnitToJson(GrammarUnit instance) =>
    <String, dynamic>{
      'unitId': instance.unitId,
      'title': instance.title,
      'category': _$GrammarCategoryEnumMap[instance.category]!,
      'level': _$GrammarLevelEnumMap[instance.level]!,
      'kind': _$GrammarUnitKindEnumMap[instance.kind]!,
      'coreConcept': instance.coreConcept,
      'contrastMatrix': instance.contrastMatrix?.toJson(),
      'formulas': instance.formulas,
      'commonTraps': instance.commonTraps.map((e) => e.toJson()).toList(),
      'microLessons': instance.microLessons.map((e) => e.toJson()).toList(),
      'exercises': instance.exercises.map((e) => e.toJson()).toList(),
    };

const _$GrammarCategoryEnumMap = {
  GrammarCategory.tenses: 'tenses',
  GrammarCategory.voice: 'voice',
  GrammarCategory.modals: 'modals',
  GrammarCategory.conditionals: 'conditionals',
  GrammarCategory.subjunctive: 'subjunctive',
  GrammarCategory.clauses: 'clauses',
  GrammarCategory.inversion: 'inversion',
  GrammarCategory.verbForms: 'verb_forms',
  GrammarCategory.conjunctions: 'conjunctions',
  GrammarCategory.subjectVerbAgreement: 'subject_verb_agreement',
  GrammarCategory.comparisons: 'comparisons',
  GrammarCategory.articles: 'articles',
  GrammarCategory.determiners: 'determiners',
  GrammarCategory.pronouns: 'pronouns',
  GrammarCategory.prepositions: 'prepositions',
  GrammarCategory.adjectivesAdverbs: 'adjectives_adverbs',
  GrammarCategory.nounClauses: 'noun_clauses',
  GrammarCategory.sentenceStructure: 'sentence_structure',
  GrammarCategory.causativeVerbs: 'causative_verbs',
  GrammarCategory.phrasalVerbs: 'phrasal_verbs',
  GrammarCategory.questions: 'questions',
  GrammarCategory.emphasis: 'emphasis',
  GrammarCategory.parallelStructure: 'parallel_structure',
  GrammarCategory.participles: 'participles',
  GrammarCategory.wordFormation: 'word_formation',
  GrammarCategory.collocations: 'collocations',
  GrammarCategory.capstone: 'capstone',
};

const _$GrammarLevelEnumMap = {
  GrammarLevel.foundation: 1,
  GrammarLevel.intermediate: 2,
  GrammarLevel.advanced: 3,
};

const _$GrammarUnitKindEnumMap = {
  GrammarUnitKind.lesson: 'lesson',
  GrammarUnitKind.listening: 'listening',
  GrammarUnitKind.reference: 'reference',
};
