import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('migrates schema v8 to v9 adding active flags with active defaults',
      () async {
    final file =
        File('${Directory.systemTemp.path}/drift_migration_v9_test.sqlite');
    if (file.existsSync()) file.deleteSync();

    AppDriftDatabase? db;
    addTearDown(() async {
      await db?.close();
      if (file.existsSync()) file.deleteSync();
    });

    final setupDb = sqlite3.open(file.path);
    setupDb.execute('''
      CREATE TABLE dish (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        base_servings INTEGER NOT NULL
      );
    ''');
    setupDb.execute('''
      CREATE TABLE dish_ingredient (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        dish_id INTEGER NOT NULL REFERENCES dish (id),
        product_family_id INTEGER NOT NULL,
        quantity REAL NOT NULL
      );
    ''');
    setupDb.execute('''
      CREATE TABLE meal_plan (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        start_date INTEGER NOT NULL,
        duration_days INTEGER NOT NULL,
        household_servings INTEGER NOT NULL
      );
    ''');
    setupDb.execute(
      "INSERT INTO dish (id, nom, base_servings) VALUES (1, 'Bread', 2);",
    );
    setupDb.execute('''
      INSERT INTO meal_plan (id, start_date, duration_days, household_servings)
      VALUES (1, 1735689600000, 7, 2);
    ''');
    setupDb.execute('PRAGMA user_version = 8;');
    setupDb.close();

    db = AppDriftDatabase.forTesting(NativeDatabase(file));

    final version = await db.customSelect('PRAGMA user_version;').getSingle();
    expect(version.read<int>('user_version'), 9);

    final dishes =
        await db.customSelect('SELECT nom, actiu FROM dish ORDER BY id;').get();
    expect(dishes.single.data['nom'], 'Bread');
    expect(dishes.single.data['actiu'], 1);

    final plans = await db
        .customSelect(
          'SELECT duration_days, actiu FROM meal_plan ORDER BY id;',
        )
        .get();
    expect(plans.single.data['duration_days'], 7);
    expect(plans.single.data['actiu'], 1);
  });

  test('migrates partially upgraded v8 database without duplicate columns',
      () async {
    final file = File(
      '${Directory.systemTemp.path}/drift_migration_v9_partial_test.sqlite',
    );
    if (file.existsSync()) file.deleteSync();

    AppDriftDatabase? db;
    addTearDown(() async {
      await db?.close();
      if (file.existsSync()) file.deleteSync();
    });

    final setupDb = sqlite3.open(file.path);
    setupDb.execute('''
      CREATE TABLE dish (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        base_servings INTEGER NOT NULL,
        actiu INTEGER NOT NULL DEFAULT 1
      );
    ''');
    setupDb.execute('''
      CREATE TABLE meal_plan (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        start_date INTEGER NOT NULL,
        duration_days INTEGER NOT NULL,
        household_servings INTEGER NOT NULL
      );
    ''');
    setupDb.execute(
      "INSERT INTO dish (id, nom, base_servings) VALUES (1, 'Bread', 2);",
    );
    setupDb.execute('''
      INSERT INTO meal_plan (id, start_date, duration_days, household_servings)
      VALUES (1, 1735689600000, 7, 2);
    ''');
    setupDb.execute('PRAGMA user_version = 8;');
    setupDb.close();

    db = AppDriftDatabase.forTesting(NativeDatabase(file));

    final version = await db.customSelect('PRAGMA user_version;').getSingle();
    expect(version.read<int>('user_version'), 9);

    final dishColumns = await db
        .customSelect('PRAGMA table_info(dish);')
        .get()
        .then((rows) => rows.map((row) => row.read<String>('name')).toSet());
    final planColumns = await db
        .customSelect('PRAGMA table_info(meal_plan);')
        .get()
        .then((rows) => rows.map((row) => row.read<String>('name')).toSet());
    expect(dishColumns, contains('actiu'));
    expect(planColumns, contains('actiu'));
  });
}
