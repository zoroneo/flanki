import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;
import 'package:flanki/core/config/app_config.dart';
import 'package:flanki/core/database/app_database.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('flanki_migration_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  List<String> getTableNames(sql.Database rawDb) {
    final rows = rawDb.select(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    return rows.map((r) => r['name'] as String).toList();
  }

  List<String> getColumnNames(sql.Database rawDb, String table) {
    final rows = rawDb.select('PRAGMA table_info("$table")');
    return rows.map((r) => r['name'] as String).toList();
  }

  test(
    'upgrades from schema v1 to v7 without duplicate column errors',
    () async {
      final dbFile = File('${tempDir.path}/v1.sqlite');
      final raw = sql.sqlite3.open(dbFile.path);
      raw.execute('''
      CREATE TABLE decks (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        due_count INTEGER NOT NULL DEFAULT 0,
        new_count INTEGER NOT NULL DEFAULT 0,
        total_count INTEGER NOT NULL DEFAULT 0,
        last_studied INTEGER NULL
      );
      CREATE TABLE cards (
        id TEXT NOT NULL PRIMARY KEY,
        deck_id TEXT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
        front TEXT NOT NULL,
        back TEXT NOT NULL,
        hint TEXT NULL,
        note_type TEXT NOT NULL DEFAULT 'basic',
        flag INTEGER NOT NULL DEFAULT 0,
        is_suspended INTEGER NOT NULL DEFAULT 0,
        is_buried INTEGER NOT NULL DEFAULT 0,
        tags TEXT NOT NULL DEFAULT '',
        interval_days INTEGER NOT NULL DEFAULT 0,
        stability REAL NOT NULL DEFAULT 0.0,
        difficulty REAL NOT NULL DEFAULT 0.0,
        reps INTEGER NOT NULL DEFAULT 0,
        lapses INTEGER NOT NULL DEFAULT 0,
        due INTEGER NULL,
        last_studied INTEGER NULL,
        created_at INTEGER NULL
      );
      CREATE TABLE review_logs (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        card_id TEXT NOT NULL REFERENCES cards(id) ON DELETE CASCADE,
        rating INTEGER NOT NULL,
        review_time INTEGER NOT NULL,
        scheduled_days INTEGER NOT NULL DEFAULT 0,
        elapsed_days INTEGER NOT NULL DEFAULT 0
      );
      INSERT INTO decks (id, title, description) VALUES ('d1', 'Deck 1', 'Desc');
      PRAGMA user_version = 1;
    ''');
      raw.close();

      final appDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(appDb.close);

      final decks = await appDb.select(appDb.decks).get();
      expect(decks.length, 1);
      expect(decks.first.id, 'd1');
      expect(decks.first.isSyncEnabled, isTrue);

      await appDb.close();

      final verify = sql.sqlite3.open(dbFile.path);
      addTearDown(verify.close);
      expect(
        verify.select('PRAGMA user_version').first['user_version'],
        AppConfig.currentDatabaseSchemaVersion,
      );
      expect(
        getTableNames(verify),
        containsAll([
          'grammar_progress_entries',
          'sync_outbox',
          'sync_cursors',
          'exam_papers',
          'exam_sections',
          'exam_questions',
          'exam_submissions',
          'wrong_question_notebook',
          'user_media',
        ]),
      );
      expect(getColumnNames(verify, 'exam_questions'), contains('image_url'));
      expect(
        getColumnNames(verify, 'grammar_progress_entries'),
        containsAll(['updated_at_hlc', 'is_deleted']),
      );
    },
  );

  test('upgrades from schema v2 to v7 without crashing on exam_questions.image_url', () async {
    final dbFile = File('${tempDir.path}/v2.sqlite');
    final raw = sql.sqlite3.open(dbFile.path);
    raw.execute('''
      CREATE TABLE decks (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        due_count INTEGER NOT NULL DEFAULT 0,
        new_count INTEGER NOT NULL DEFAULT 0,
        total_count INTEGER NOT NULL DEFAULT 0,
        last_studied INTEGER NULL
      );
      CREATE TABLE cards (
        id TEXT NOT NULL PRIMARY KEY,
        deck_id TEXT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
        front TEXT NOT NULL,
        back TEXT NOT NULL,
        hint TEXT NULL,
        note_type TEXT NOT NULL DEFAULT 'basic',
        flag INTEGER NOT NULL DEFAULT 0,
        is_suspended INTEGER NOT NULL DEFAULT 0,
        is_buried INTEGER NOT NULL DEFAULT 0,
        tags TEXT NOT NULL DEFAULT '',
        interval_days INTEGER NOT NULL DEFAULT 0,
        stability REAL NOT NULL DEFAULT 0.0,
        difficulty REAL NOT NULL DEFAULT 0.0,
        reps INTEGER NOT NULL DEFAULT 0,
        lapses INTEGER NOT NULL DEFAULT 0,
        due INTEGER NULL,
        last_studied INTEGER NULL,
        created_at INTEGER NULL
      );
      CREATE TABLE review_logs (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        card_id TEXT NOT NULL REFERENCES cards(id) ON DELETE CASCADE,
        rating INTEGER NOT NULL,
        review_time INTEGER NOT NULL,
        scheduled_days INTEGER NOT NULL DEFAULT 0,
        elapsed_days INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE grammar_progress_entries (
        unit_id TEXT NOT NULL,
        exercise_id TEXT NOT NULL,
        stability REAL NOT NULL DEFAULT 0.0,
        difficulty REAL NOT NULL DEFAULT 0.0,
        due INTEGER NULL,
        last_studied INTEGER NULL,
        reps INTEGER NOT NULL DEFAULT 0,
        lapses INTEGER NOT NULL DEFAULT 0,
        state INTEGER NOT NULL DEFAULT 0,
        is_ghost INTEGER NOT NULL DEFAULT 0,
        is_completed INTEGER NOT NULL DEFAULT 0,
        last_user_answer TEXT NULL,
        updated_at INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (unit_id, exercise_id)
      );
      PRAGMA user_version = 2;
    ''');
    raw.close();

    final appDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(appDb.close);

    final questions = await appDb.select(appDb.examQuestions).get();
    expect(questions, isEmpty);

    await appDb.close();

    final verify = sql.sqlite3.open(dbFile.path);
    addTearDown(verify.close);
    expect(
      verify.select('PRAGMA user_version').first['user_version'],
      AppConfig.currentDatabaseSchemaVersion,
    );
    expect(getColumnNames(verify, 'exam_questions'), contains('image_url'));
    expect(
      getColumnNames(verify, 'decks'),
      containsAll(['updated_at_hlc', 'is_deleted', 'is_sync_enabled']),
    );
  });

  test('recovers half-migrated DB stuck at user_version=2 with v7 schema and preserves data', () async {
    final dbFile = File('${tempDir.path}/stuck_v2.sqlite');

    // Create a clean v7 database with existing data, then rewind user_version to 2
    // to reproduce the exact broken state left by failed v2 -> v7 migrations.
    final seedDb = AppDatabase(NativeDatabase(dbFile));
    await seedDb
        .into(seedDb.decks)
        .insert(
          DecksCompanion.insert(
            id: 'deck-keep',
            title: 'TOEIC 600',
            description: 'Preserved deck',
          ),
        );
    await seedDb.close();

    final raw = sql.sqlite3.open(dbFile.path);
    raw.execute('PRAGMA user_version = 2;');
    raw.close();

    final recoveredDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(recoveredDb.close);

    final decks = await recoveredDb.select(recoveredDb.decks).get();
    expect(decks.length, 1);
    expect(decks.first.id, 'deck-keep');
    expect(decks.first.title, 'TOEIC 600');

    await recoveredDb.close();

    final verify = sql.sqlite3.open(dbFile.path);
    addTearDown(verify.close);
    expect(
      verify.select('PRAGMA user_version').first['user_version'],
      AppConfig.currentDatabaseSchemaVersion,
    );
  });
}
