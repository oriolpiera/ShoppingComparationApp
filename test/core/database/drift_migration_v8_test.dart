import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'migrates schema v6 to latest preserving data and adding menu tables',
    () async {
      final file = _tempDbFile('drift_migration_v8_from_v6_test.sqlite');
      AppDriftDatabase? db;
      addTearDown(() async {
        await db?.close();
        if (file.existsSync()) file.deleteSync();
      });

      final setupDb = sqlite3.open(file.path);
      _createPreMenuSchema(setupDb);
      _seedPreMenuData(setupDb);
      setupDb.execute('PRAGMA user_version = 6;');
      setupDb.close();

      db = AppDriftDatabase.forTesting(NativeDatabase(file));

      final tableNames = await _tableNames(db);
      expect(tableNames, containsAll(_menuPlanningTables));
      await _expectSeededPreMenuDataPreserved(db);
      expect(await _userVersion(db), 9);

      await db.customStatement(
        "INSERT INTO dish (id, nom, base_servings) VALUES (1, 'Soup', 2);",
      );
      await db.customStatement('''
      INSERT INTO dish_ingredient (id, dish_id, product_family_id, quantity)
      VALUES (1, 1, 1, 0.5);
    ''');
      await db.customStatement('''
      INSERT INTO meal_plan (
        id, start_date, duration_days, household_servings
      ) VALUES (1, 1735689600000, 7, 2);
    ''');
      await db.customStatement('''
      INSERT INTO meal_slot (id, meal_plan_id, name, sort_order)
      VALUES (1, 1, 'Lunch', 0);
    ''');
      await db.customStatement('''
      INSERT INTO planned_meal (
        id, meal_plan_id, meal_slot_id, day_index, dish_id
      ) VALUES (1, 1, 1, 0, 1);
    ''');

      final plannedMealCount = await db
          .customSelect('SELECT COUNT(*) AS count FROM planned_meal;')
          .getSingle();
      expect(plannedMealCount.read<int>('count'), 1);
    },
  );

  test(
    'migrates schema v7 to latest preserving dishes while adding plans',
    () async {
      final file = _tempDbFile('drift_migration_v8_from_v7_test.sqlite');
      AppDriftDatabase? db;
      addTearDown(() async {
        await db?.close();
        if (file.existsSync()) file.deleteSync();
      });

      final setupDb = sqlite3.open(file.path);
      _createPreMenuSchema(setupDb);
      _seedPreMenuData(setupDb);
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
        product_family_id INTEGER NOT NULL REFERENCES product_family (id),
        quantity REAL NOT NULL
      );
    ''');
      setupDb.execute(
        "INSERT INTO dish (id, nom, base_servings) VALUES (1, 'Bread', 2);",
      );
      setupDb.execute('''
      INSERT INTO dish_ingredient (id, dish_id, product_family_id, quantity)
      VALUES (1, 1, 1, 0.5);
    ''');
      setupDb.execute('PRAGMA user_version = 7;');
      setupDb.close();

      db = AppDriftDatabase.forTesting(NativeDatabase(file));

      final tableNames = await _tableNames(db);
      expect(tableNames, containsAll(_menuPlanningTables));
      await _expectSeededPreMenuDataPreserved(db);

      final dishes = await db
          .customSelect('SELECT nom, base_servings FROM dish ORDER BY id;')
          .get();
      expect(dishes, hasLength(1));
      expect(dishes.single.data['nom'], 'Bread');
      expect(dishes.single.data['base_servings'], 2);

      final ingredients = await db
          .customSelect(
            'SELECT dish_id, product_family_id, quantity FROM dish_ingredient;',
          )
          .get();
      expect(ingredients, hasLength(1));
      expect(ingredients.single.data['quantity'], 0.5);

      await db.customStatement('''
      INSERT INTO meal_plan (
        id, start_date, duration_days, household_servings
      ) VALUES (1, 1735689600000, 7, 2);
    ''');
      await db.customStatement('''
      INSERT INTO meal_slot (id, meal_plan_id, name, sort_order)
      VALUES (1, 1, 'Lunch', 0);
    ''');
      await db.customStatement('''
      INSERT INTO planned_meal (
        id, meal_plan_id, meal_slot_id, day_index, dish_id
      ) VALUES (1, 1, 1, 0, 1);
    ''');
      final planned = await db
          .customSelect('SELECT dish_id FROM planned_meal WHERE id = 1;')
          .getSingle();
      expect(planned.data['dish_id'], 1);
    },
  );
}

const _menuPlanningTables = [
  'dish',
  'dish_ingredient',
  'meal_plan',
  'meal_slot',
  'planned_meal',
];

File _tempDbFile(String name) {
  final file = File('${Directory.systemTemp.path}/$name');
  if (file.existsSync()) file.deleteSync();
  return file;
}

void _createPreMenuSchema(Database db) {
  db.execute('''
    CREATE TABLE product_family (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      nom TEXT NOT NULL,
      actiu INTEGER NOT NULL DEFAULT 1,
      shopping_unit TEXT,
      purchase_mode TEXT
    );
  ''');
  db.execute('''
    CREATE TABLE supermarket (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      nom TEXT NOT NULL,
      adreca TEXT NULL,
      actiu INTEGER NOT NULL DEFAULT 1
    );
  ''');
  db.execute('''
    CREATE TABLE product_item (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      nom TEXT NOT NULL,
      actiu INTEGER NOT NULL DEFAULT 1,
      product_family_id INTEGER NOT NULL,
      supermarket_id INTEGER NOT NULL,
      price REAL NOT NULL,
      quantity REAL NOT NULL,
      unit_type TEXT NOT NULL,
      price_per_quantity REAL NOT NULL,
      package_quantity_amount REAL,
      package_quantity_unit TEXT,
      normalized_measurement_unit TEXT,
      date_added INTEGER NOT NULL,
      is_current_price INTEGER NOT NULL DEFAULT 1,
      barcode TEXT NULL,
      external_observation_id INTEGER NULL
    );
  ''');
  db.execute('''
    CREATE TABLE catalog_product (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      nom TEXT NOT NULL,
      actiu INTEGER NOT NULL DEFAULT 1,
      product_family_id INTEGER NOT NULL REFERENCES product_family (id),
      barcode TEXT NULL,
      package_quantity_amount REAL NULL,
      package_quantity_unit TEXT NULL,
      normalized_measurement_unit TEXT NULL,
      identity_key TEXT NOT NULL UNIQUE
    );
  ''');
  db.execute('''
    CREATE TABLE price_record (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      catalog_product_id INTEGER NOT NULL REFERENCES catalog_product (id),
      supermarket_id INTEGER NOT NULL REFERENCES supermarket (id),
      price REAL NOT NULL,
      observed_at INTEGER NOT NULL,
      actiu INTEGER NOT NULL DEFAULT 1,
      external_observation_id INTEGER NULL
    );
  ''');
  db.execute('''
    CREATE TABLE external_price_observation (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      open_prices_id TEXT NOT NULL UNIQUE,
      product_name TEXT NOT NULL,
      family_name TEXT NOT NULL,
      external_store_id TEXT NOT NULL,
      external_store_name TEXT NOT NULL,
      price REAL NOT NULL,
      quantity REAL NOT NULL,
      unit_type TEXT NOT NULL,
      price_per_quantity REAL NOT NULL,
      observed_at INTEGER NOT NULL,
      review_status TEXT NOT NULL DEFAULT 'unreviewed',
      local_product_item_id INTEGER NULL,
      local_price_record_id INTEGER NULL
    );
  ''');
  db.execute('''
    CREATE TABLE external_store_mapping (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      external_store_id TEXT NOT NULL UNIQUE,
      external_store_name TEXT NOT NULL,
      supermarket_id INTEGER NOT NULL REFERENCES supermarket (id)
    );
  ''');
  db.execute('''
    CREATE TABLE shopping_list (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      product_family_id INTEGER NOT NULL REFERENCES product_family (id),
      quantity INTEGER NOT NULL,
      product_item_id INTEGER NULL REFERENCES product_item (id)
    );
  ''');
}

void _seedPreMenuData(Database db) {
  db.execute('''
    INSERT INTO supermarket (id, nom, adreca, actiu)
    VALUES (1, 'Market', 'Street 1', 1);
  ''');
  db.execute('''
    INSERT INTO product_family (
      id, nom, actiu, shopping_unit, purchase_mode
    ) VALUES (1, 'Rice', 1, 'kilogram', 'packaged');
  ''');
  db.execute('''
    INSERT INTO product_item (
      id, nom, actiu, product_family_id, supermarket_id, price, quantity,
      unit_type, price_per_quantity, package_quantity_amount,
      package_quantity_unit, normalized_measurement_unit, date_added,
      is_current_price, barcode, external_observation_id
    ) VALUES (
      1, 'Legacy Rice', 1, 1, 1, 2.4, 1.0,
      'kg', 2.4, 1.0,
      'kg', 'kg', 1735689600000,
      1, 'RICE-1', NULL
    );
  ''');
  db.execute('''
    INSERT INTO catalog_product (
      id, nom, actiu, product_family_id, barcode, package_quantity_amount,
      package_quantity_unit, normalized_measurement_unit, identity_key
    ) VALUES (
      1, 'Rice bag', 1, 1, 'RICE-1', 1.0,
      'kg', 'kg', 'rice-key'
    );
  ''');
  db.execute('''
    INSERT INTO price_record (
      id, catalog_product_id, supermarket_id, price, observed_at, actiu,
      external_observation_id
    ) VALUES (1, 1, 1, 2.4, 1735689600000, 1, NULL);
  ''');
  db.execute('''
    INSERT INTO external_price_observation (
      id, open_prices_id, product_name, family_name, external_store_id,
      external_store_name, price, quantity, unit_type, price_per_quantity,
      observed_at, review_status, local_product_item_id, local_price_record_id
    ) VALUES (
      1, 'op-1', 'Rice bag', 'Rice', 'store-1',
      'OpenPrices Market', 2.3, 1.0, 'kg', 2.3,
      1735689600000, 'accepted', NULL, 1
    );
  ''');
  db.execute('''
    INSERT INTO external_store_mapping (
      id, external_store_id, external_store_name, supermarket_id
    ) VALUES (1, 'store-1', 'OpenPrices Market', 1);
  ''');
  db.execute('''
    INSERT INTO shopping_list (
      id, product_family_id, quantity, product_item_id
    ) VALUES (1, 1, 3, NULL);
  ''');
}

Future<Set<String>> _tableNames(AppDriftDatabase db) async {
  final tables = await db
      .customSelect("SELECT name FROM sqlite_master WHERE type='table';")
      .get();
  return tables.map((row) => row.read<String>('name')).toSet();
}

Future<int> _userVersion(AppDriftDatabase db) async {
  final row = await db.customSelect('PRAGMA user_version;').getSingle();
  return row.read<int>('user_version');
}

Future<void> _expectSeededPreMenuDataPreserved(AppDriftDatabase db) async {
  final supermarket = await db
      .customSelect('SELECT nom, adreca, actiu FROM supermarket WHERE id = 1;')
      .getSingle();
  expect(supermarket.data['nom'], 'Market');
  expect(supermarket.data['adreca'], 'Street 1');
  expect(supermarket.data['actiu'], 1);

  final family = await db
      .customSelect(
        'SELECT nom, shopping_unit, purchase_mode FROM product_family WHERE id = 1;',
      )
      .getSingle();
  expect(family.data['nom'], 'Rice');
  expect(family.data['shopping_unit'], 'kilogram');
  expect(family.data['purchase_mode'], 'packaged');

  final productItem = await db
      .customSelect(
        'SELECT nom, price, barcode FROM product_item WHERE id = 1;',
      )
      .getSingle();
  expect(productItem.data['nom'], 'Legacy Rice');
  expect(productItem.data['price'], 2.4);
  expect(productItem.data['barcode'], 'RICE-1');

  final catalogProduct = await db
      .customSelect(
        'SELECT nom, identity_key FROM catalog_product WHERE id = 1;',
      )
      .getSingle();
  expect(catalogProduct.data['nom'], 'Rice bag');
  expect(catalogProduct.data['identity_key'], 'rice-key');

  final priceRecord = await db
      .customSelect(
        'SELECT price, catalog_product_id FROM price_record WHERE id = 1;',
      )
      .getSingle();
  expect(priceRecord.data['price'], 2.4);
  expect(priceRecord.data['catalog_product_id'], 1);

  final shoppingList = await db
      .customSelect(
        'SELECT quantity, product_family_id FROM shopping_list WHERE id = 1;',
      )
      .getSingle();
  expect(shoppingList.data['quantity'], 3);
  expect(shoppingList.data['product_family_id'], 1);

  final observation = await db
      .customSelect(
        'SELECT open_prices_id, local_price_record_id FROM external_price_observation WHERE id = 1;',
      )
      .getSingle();
  expect(observation.data['open_prices_id'], 'op-1');
  expect(observation.data['local_price_record_id'], 1);

  final mapping = await db
      .customSelect(
        'SELECT external_store_id, supermarket_id FROM external_store_mapping WHERE id = 1;',
      )
      .getSingle();
  expect(mapping.data['external_store_id'], 'store-1');
  expect(mapping.data['supermarket_id'], 1);
}
