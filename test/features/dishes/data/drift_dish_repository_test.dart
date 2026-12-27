import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:shopping_comparation_app/core/database/dao/persistence_dao.dart';
import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:shopping_comparation_app/features/dishes/data/repositories/drift_dish_repository.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/persistence/data/repositories/drift_product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';

void main() {
  test('creates schema v7 dish tables on a fresh database', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('dish', 'dish_ingredient') ORDER BY name;",
        )
        .get();

    expect(
      rows.map((row) => row.read<String>('name')).toList(),
      ['dish', 'dish_ingredient'],
    );
  });

  test('migrates schema v6 to v7 preserving data and enabling dishes',
      () async {
    final file = File(
      '${Directory.systemTemp.path}/drift_migration_v7_test.sqlite',
    );
    if (file.existsSync()) file.deleteSync();

    AppDriftDatabase? db;
    addTearDown(() async {
      await db?.close();
      if (file.existsSync()) file.deleteSync();
    });

    final setupDb = sqlite3.open(file.path);
    setupDb.execute('''
      CREATE TABLE product_family (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        actiu INTEGER NOT NULL DEFAULT 1,
        shopping_unit TEXT,
        purchase_mode TEXT
      );
    ''');
    setupDb.execute(
      "INSERT INTO product_family (id, nom, actiu, shopping_unit, purchase_mode) VALUES (1, 'Flour', 1, 'kilogram', 'packaged');",
    );
    setupDb.execute('PRAGMA user_version = 6;');
    setupDb.close();

    db = AppDriftDatabase.forTesting(NativeDatabase(file));
    final repository = DriftDishRepository(PersistenceDao(db));

    final familyRows = await db
        .customSelect('SELECT nom FROM product_family ORDER BY id;')
        .get();
    expect(familyRows.single.read<String>('nom'), 'Flour');

    await repository.saveDish(
      const Dish(
        name: 'Bread',
        baseServings: 4,
        ingredients: [
          DishIngredient(productFamilyId: 1, quantity: 2),
        ],
      ),
    );

    final dishes = await repository.getDishes();
    expect(dishes, hasLength(1));
    expect(dishes.single.name, 'Bread');
    expect(dishes.single.ingredients.single.productFamilyId, 1);
  });

  test('persists dishes and ingredients across database restarts', () async {
    final file = File(
      '${Directory.systemTemp.path}/drift_dish_repository_restart.sqlite',
    );
    if (file.existsSync()) file.deleteSync();

    var db = AppDriftDatabase.forTesting(NativeDatabase(file));
    addTearDown(() async {
      await db.close();
      if (file.existsSync()) file.deleteSync();
    });

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final milkId = await families.saveProductFamily(
      const ProductFamily(name: 'Milk', shoppingUnit: 'liter'),
    );

    final repository = DriftDishRepository(PersistenceDao(db));
    final dishId = await repository.saveDish(
      Dish(
        name: 'Pancakes',
        baseServings: 3,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.25),
          DishIngredient(productFamilyId: milkId, quantity: 0.5),
        ],
      ),
    );
    expect(dishId, greaterThan(0));

    await db.close();
    db = AppDriftDatabase.forTesting(NativeDatabase(file));

    final reopenedRepository = DriftDishRepository(PersistenceDao(db));
    final dishes = await reopenedRepository.getDishes();

    expect(dishes, hasLength(1));
    final dish = dishes.single;
    expect(dish.name, 'Pancakes');
    expect(dish.baseServings, 3);
    expect(dish.ingredients, hasLength(2));
    expect(dish.ingredients[0].productFamilyId, flourId);
    expect(dish.ingredients[0].quantity, 0.25);
    expect(dish.ingredients[1].productFamilyId, milkId);
    expect(dish.ingredients[1].quantity, 0.5);
  });

  test('updates a dish and replaces its ingredients', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final sugarId = await families.saveProductFamily(
      const ProductFamily(name: 'Sugar', shoppingUnit: 'kilogram'),
    );

    final repository = DriftDishRepository(PersistenceDao(db));
    final dishId = await repository.saveDish(
      Dish(
        name: 'Cake',
        baseServings: 6,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 1),
        ],
      ),
    );

    await repository.saveDish(
      Dish(
        id: dishId,
        name: 'Chocolate cake',
        baseServings: 8,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 2),
          DishIngredient(productFamilyId: sugarId, quantity: 0.5),
        ],
      ),
    );

    final dishes = await repository.getDishes();
    expect(dishes, hasLength(1));
    final dish = dishes.single;
    expect(dish.id, dishId);
    expect(dish.name, 'Chocolate cake');
    expect(dish.baseServings, 8);
    expect(dish.ingredients, hasLength(2));
    expect(
      dish.ingredients.map((i) => i.productFamilyId).toSet(),
      {flourId, sugarId},
    );
  });

  test('edits earlier dish without replacing another dish ingredients',
      () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final sugarId = await families.saveProductFamily(
      const ProductFamily(name: 'Sugar', shoppingUnit: 'kilogram'),
    );
    final milkId = await families.saveProductFamily(
      const ProductFamily(name: 'Milk', shoppingUnit: 'liter'),
    );

    final repository = DriftDishRepository(PersistenceDao(db));
    final soupId = await repository.saveDish(
      Dish(
        name: 'Soup',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 1),
        ],
      ),
    );
    final cakeId = await repository.saveDish(
      Dish(
        name: 'Cake',
        baseServings: 4,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 2),
          DishIngredient(productFamilyId: sugarId, quantity: 1),
        ],
      ),
    );

    await repository.saveDish(
      Dish(
        id: soupId,
        name: 'Tomato soup',
        baseServings: 3,
        ingredients: [
          DishIngredient(productFamilyId: milkId, quantity: 0.75),
        ],
      ),
    );

    final dishes = await repository.getDishes();
    expect(dishes, hasLength(2));
    final soup = dishes.singleWhere((dish) => dish.id == soupId);
    final cake = dishes.singleWhere((dish) => dish.id == cakeId);

    expect(soup.name, 'Tomato soup');
    expect(soup.baseServings, 3);
    expect(soup.ingredients, hasLength(1));
    expect(soup.ingredients.single.productFamilyId, milkId);
    expect(soup.ingredients.single.quantity, 0.75);

    expect(cake.name, 'Cake');
    expect(cake.ingredients, hasLength(2));
    expect(
      cake.ingredients.map((i) => i.productFamilyId).toSet(),
      {flourId, sugarId},
    );
  });

  test('rejects invalid dishes before writing to the database', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final repository = DriftDishRepository(PersistenceDao(db));

    await expectLater(
      repository.saveDish(const Dish(name: '', baseServings: 0)),
      throwsArgumentError,
    );
    expect(await repository.getDishes(), isEmpty);
  });

  test('rejects dishes whose family has no confirmed Shopping Unit', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final familyId = await families.saveProductFamily(
      const ProductFamily(name: 'Mystery'),
    );

    final repository = DriftDishRepository(PersistenceDao(db));

    await expectLater(
      repository.saveDish(
        Dish(
          name: 'Stew',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: familyId, quantity: 1),
          ],
        ),
      ),
      throwsArgumentError,
    );
    expect(await repository.getDishes(), isEmpty);
  });

  test('deactivates a dish and keeps its ingredients', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );

    final repository = DriftDishRepository(PersistenceDao(db));
    final dishId = await repository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 1,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );

    await repository.deleteDish(dishId);

    final dishes = await repository.getDishes();
    expect(dishes, hasLength(1));
    expect(dishes.single.id, dishId);
    expect(dishes.single.isActive, isFalse);
    final ingredientRows = await PersistenceDao(db).getDishIngredients();
    expect(ingredientRows, hasLength(1));
  });

  test('persists and updates dish active status', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final repository = DriftDishRepository(PersistenceDao(db));
    final dishId = await repository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 1,
        isActive: false,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );

    var dish = (await repository.getDishes()).single;
    expect(dish.isActive, isFalse);

    await repository.saveDish(
      Dish(
        id: dishId,
        name: dish.name,
        baseServings: dish.baseServings,
        isActive: true,
        ingredients: dish.ingredients,
      ),
    );

    dish = (await repository.getDishes()).single;
    expect(dish.isActive, isTrue);
  });
}
