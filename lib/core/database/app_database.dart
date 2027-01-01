import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../config/app_config.dart';
import '../models/card.dart';

part 'app_database.g.dart';

class Decks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  IntColumn get dueCount => integer().withDefault(const Constant(0))();
  IntColumn get newCount => integer().withDefault(const Constant(0))();
  IntColumn get totalCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastStudied => dateTime().nullable()();

  // Sync Metadata
  TextColumn get updatedAtHlc => text().withDefault(const Constant(''))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  BoolColumn get isSyncEnabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class Cards extends Table {
  TextColumn get id => text()();
  TextColumn get deckId =>
      text().references(Decks, #id, onDelete: KeyAction.cascade)();
  TextColumn get front => text()();
  TextColumn get back => text()();
  TextColumn get hint => text().nullable()();
  TextColumn get noteType => text().withDefault(const Constant('basic'))();
  IntColumn get flag => integer().withDefault(const Constant(0))();
  BoolColumn get isSuspended => boolean().withDefault(const Constant(false))();
  BoolColumn get isBuried => boolean().withDefault(const Constant(false))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  RealColumn get stability => real().withDefault(const Constant(0.0))();
  RealColumn get difficulty => real().withDefault(const Constant(0.0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  DateTimeColumn get due => dateTime().nullable()();
  DateTimeColumn get lastStudied => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();

  // Sync Metadata
  TextColumn get updatedAtHlc => text().withDefault(const Constant(''))();
  TextColumn get contentUpdatedAtHlc =>
      text().withDefault(const Constant(''))();
  TextColumn get schedulingUpdatedAtHlc =>
      text().withDefault(const Constant(''))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardId =>
      text().references(Cards, #id, onDelete: KeyAction.cascade)();
  IntColumn get rating => integer()();
  DateTimeColumn get reviewTime => dateTime()();
  IntColumn get scheduledDays => integer().withDefault(const Constant(0))();
  IntColumn get elapsedDays => integer().withDefault(const Constant(0))();

  // Sync Idempotency Key
  TextColumn get clientLogId => text().nullable()();
}

class GrammarProgressEntries extends Table {
  TextColumn get unitId => text()();
  TextColumn get exerciseId => text()();
  RealColumn get stability => real().withDefault(const Constant(0.0))();
  RealColumn get difficulty => real().withDefault(const Constant(0.0))();
  DateTimeColumn get due => dateTime().nullable()();
  DateTimeColumn get lastStudied => dateTime().nullable()();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  IntColumn get state => intEnum<CardState>().withDefault(const Constant(0))();
  BoolColumn get isGhost => boolean().withDefault(const Constant(false))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get lastUserAnswer => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  // Sync Metadata
  TextColumn get updatedAtHlc => text().withDefault(const Constant(''))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {unitId, exerciseId};
}

/// Transactional Outbox for local mutations waiting to be synced to cloud.
class SyncOutbox extends Table {
  TextColumn get id => text()(); // Mutation UUID
  TextColumn get entityType =>
      text()(); // 'deck', 'card', 'review_log', 'grammar_progress'
  TextColumn get entityId => text()();
  TextColumn get operation => text()(); // 'UPSERT', 'DELETE'
  TextColumn get payloadJson => text()();
  TextColumn get hlc => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Sync Cursors tracking the last acknowledged server HLC per entity table.
class SyncCursors extends Table {
  TextColumn get entityType => text()();
  TextColumn get lastServerHlc => text().withDefault(const Constant(''))();
  DateTimeColumn get lastSyncedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {entityType};
}

/// Local cached catalog of Exam Papers.
class ExamPapers extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant('JLPT'))();
  TextColumn get level => text().withDefault(const Constant('N3'))();
  IntColumn get durationMinutes => integer().withDefault(const Constant(60))();
  IntColumn get totalQuestions => integer().withDefault(const Constant(40))();
  IntColumn get passingScore => integer().withDefault(const Constant(60))();
  TextColumn get iconName => text().withDefault(const Constant('file-text'))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  BoolColumn get isPublished => boolean().withDefault(const Constant(true))();
  BoolColumn get isDownloaded => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Sections within an Exam Paper.
class ExamSections extends Table {
  TextColumn get id => text()();
  TextColumn get examId =>
      text().references(ExamPapers, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get sectionType => text().withDefault(const Constant('general'))();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  TextColumn get instruction => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Detailed questions belonging to an Exam Section.
class ExamQuestions extends Table {
  TextColumn get id => text()();
  TextColumn get examId =>
      text().references(ExamPapers, #id, onDelete: KeyAction.cascade)();
  TextColumn get sectionId =>
      text().references(ExamSections, #id, onDelete: KeyAction.cascade)();
  IntColumn get questionNumber => integer().withDefault(const Constant(1))();
  TextColumn get questionText => text()();
  TextColumn get contextPassage => text().nullable()();
  TextColumn get audioUrl => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get grammarUnitId => text().nullable()();
  TextColumn get grammarLessonId => text().nullable()();
  TextColumn get optionsJson => text().withDefault(const Constant('[]'))();
  TextColumn get correctAnswer => text()();
  TextColumn get explanation => text().withDefault(const Constant(''))();
  IntColumn get points => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Personal Exam Submission record synchronized with Supabase.
class ExamSubmissions extends Table {
  TextColumn get id => text()();
  TextColumn get examId =>
      text().references(ExamPapers, #id, onDelete: KeyAction.cascade)();
  IntColumn get score => integer().withDefault(const Constant(0))();
  IntColumn get totalCorrect => integer().withDefault(const Constant(0))();
  IntColumn get totalQuestions => integer().withDefault(const Constant(0))();
  IntColumn get durationSeconds => integer().withDefault(const Constant(0))();
  TextColumn get answersJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get submittedAt =>
      dateTime().withDefault(currentDateAndTime)();

  // Sync Metadata
  TextColumn get updatedAtHlc => text().withDefault(const Constant(''))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Personal Wrong Question Notebook for reviewing mistakes across exams.
class WrongQuestionNotebook extends Table {
  TextColumn get id => text()();
  TextColumn get examId => text()();
  TextColumn get questionId => text()();
  TextColumn get userAnswer => text()();
  TextColumn get explanation => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get status =>
      text().withDefault(const Constant('new'))(); // new, reviewing, mastered
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  // Sync Metadata
  TextColumn get updatedAtHlc => text().withDefault(const Constant(''))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local registry of User Media files (images, audio) tracked for Supabase Storage sync.
class UserMedia extends Table {
  TextColumn get filename => text()();
  TextColumn get hashSha256 => text().withDefault(const Constant(''))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  TextColumn get mimeType =>
      text().withDefault(const Constant('application/octet-stream'))();
  BoolColumn get isUploaded => boolean().withDefault(const Constant(false))();

  // Sync Metadata
  TextColumn get updatedAtHlc => text().withDefault(const Constant(''))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {filename};
}

@DriftDatabase(
  tables: [
    Decks,
    Cards,
    ReviewLogs,
    GrammarProgressEntries,
    SyncOutbox,
    SyncCursors,
    ExamPapers,
    ExamSections,
    ExamQuestions,
    ExamSubmissions,
    WrongQuestionNotebook,
    UserMedia,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e])
    : super(e ?? driftDatabase(name: AppConfig.databaseName));

  @override
  int get schemaVersion => AppConfig.currentDatabaseSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _createTableIfMissing(m, grammarProgressEntries);
      }
      if (from < 3) {
        await _createTableIfMissing(m, syncOutbox);
        await _createTableIfMissing(m, syncCursors);
        await _addColumnIfMissing(m, decks, decks.updatedAtHlc);
        await _addColumnIfMissing(m, decks, decks.isDeleted);
        await _addColumnIfMissing(m, cards, cards.updatedAtHlc);
        await _addColumnIfMissing(m, cards, cards.isDeleted);
        await _addColumnIfMissing(m, reviewLogs, reviewLogs.clientLogId);
        await _addColumnIfMissing(
          m,
          grammarProgressEntries,
          grammarProgressEntries.updatedAtHlc,
        );
        await _addColumnIfMissing(
          m,
          grammarProgressEntries,
          grammarProgressEntries.isDeleted,
        );
      }
      if (from < 4) {
        await _createTableIfMissing(m, examPapers);
        await _createTableIfMissing(m, examSections);
        await _createTableIfMissing(m, examQuestions);
        await _createTableIfMissing(m, examSubmissions);
        await _createTableIfMissing(m, wrongQuestionNotebook);
      }
      if (from < 5) {
        await _createTableIfMissing(m, userMedia);
      }
      if (from < 6) {
        await _addColumnIfMissing(m, decks, decks.isSyncEnabled);
      }
      if (from < 7) {
        await _addColumnIfMissing(m, examQuestions, examQuestions.imageUrl);
      }
      if (from < 8) {
        await _addColumnIfMissing(m, cards, cards.contentUpdatedAtHlc);
        await _addColumnIfMissing(m, cards, cards.schedulingUpdatedAtHlc);
      }
      if (from < 9) {
        await _addColumnIfMissing(
          m,
          examQuestions,
          examQuestions.grammarUnitId,
        );
        await _addColumnIfMissing(
          m,
          examQuestions,
          examQuestions.grammarLessonId,
        );
      }
    },
  );

  Future<void> _createTableIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
  ) async {
    final rows = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(table.actualTableName)],
    ).get();
    if (rows.isEmpty) {
      await m.createTable(table);
    }
  }

  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn column,
  ) async {
    final cols = await customSelect(
      'PRAGMA table_info("${table.actualTableName}")',
    ).get();
    final exists = cols.any((row) => row.read<String>('name') == column.$name);
    if (!exists) {
      await m.addColumn(table, column);
    }
  }
}
