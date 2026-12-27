import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:shopping_comparation_app/core/database/dao/persistence_dao.dart';
import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:shopping_comparation_app/features/dishes/data/repositories/drift_dish_repository.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/meal_plans/data/repositories/drift_meal_plan_repository.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_slot.dart';
import 'package:shopping_comparation_app/features/persistence/data/repositories/drift_product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';

void main() {
  test('creates schema v8 meal plan tables on a fresh database', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('meal_plan', 'meal_slot', 'planned_meal') ORDER BY name;",
        )
        .get();

    expect(
      rows.map((row) => row.read<String>('name')).toList(),
      ['meal_plan', 'meal_slot', 'planned_meal'],
    );
  });

  test('migrates schema v7 to v8 preserving dishes and enabling meal plans',
      () async {
    final file = File(
      '${Directory.systemTemp.path}/drift_migration_v8_test.sqlite',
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
      "INSERT INTO dish (id, nom, base_servings) VALUES (1, 'Bread', 4);",
    );
    setupDb.execute(
      'INSERT INTO dish_ingredient (id, dish_id, product_family_id, quantity) VALUES (1, 1, 1, 0.5);',
    );
    setupDb.execute('PRAGMA user_version = 7;');
    setupDb.close();

    db = AppDriftDatabase.forTesting(NativeDatabase(file));
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final mealPlanRepository = DriftMealPlanRepository(PersistenceDao(db));

    final dishes = await dishRepository.getDishes();
    expect(dishes, hasLength(1));
    expect(dishes.single.name, 'Bread');

    final planId = await mealPlanRepository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 2, 1),
        durationDays: 7,
        householdServings: 4,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final savedPlan = await mealPlanRepository.getMealPlanById(planId);
    expect(savedPlan, isNotNull);
    expect(savedPlan!.mealSlots.map((slot) => slot.name), ['Lunch', 'Dinner']);

    await mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: savedPlan.mealSlots.first.id!,
      dayIndex: 0,
      dishId: 1,
    );
    final planWithMeal = await mealPlanRepository.getMealPlanById(planId);
    expect(planWithMeal!.plannedMeals, hasLength(1));
    expect(planWithMeal.plannedMeals.single.dishId, 1);
  });

  test('persists meal plans, slots and planned meals across restarts',
      () async {
    final file = File(
      '${Directory.systemTemp.path}/drift_meal_plan_repository_restart.sqlite',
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
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );

    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 14,
        householdServings: 4,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final created = await repository.getMealPlanById(planId);
    final lunchId = created!.mealSlots[0].id!;
    final dinnerId = created.mealSlots[1].id!;
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: dinnerId,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 2,
      dishId: dishId,
    );

    await db.close();
    db = AppDriftDatabase.forTesting(NativeDatabase(file));

    final reopenedRepository = DriftMealPlanRepository(PersistenceDao(db));
    final plans = await reopenedRepository.getMealPlans();

    expect(plans, hasLength(1));
    final plan = plans.single;
    expect(plan.id, planId);
    expect(plan.startDate, DateTime(2026, 1, 1));
    expect(plan.durationDays, 14);
    expect(plan.householdServings, 4);
    expect(plan.mealSlots.map((slot) => slot.name), ['Lunch', 'Dinner']);
    expect(plan.plannedMeals, hasLength(3));
    expect(
      plan.plannedMeals
          .where((meal) => meal.dishId == dishId)
          .map((meal) => '${meal.mealSlotId}:${meal.dayIndex}')
          .toSet(),
      {
        '$lunchId:0',
        '$dinnerId:0',
        '$lunchId:2',
      },
    );
  });

  test('updates plan and configurable slots while preserving valid meals',
      () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );

    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 30,
        householdServings: 2,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final created = await repository.getMealPlanById(planId);
    final lunch = created!.mealSlots[0];
    final dinner = created.mealSlots[1];

    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunch.id!,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: dinner.id!,
      dayIndex: 10,
      dishId: dishId,
    );

    await repository.saveMealPlan(
      MealPlan(
        id: planId,
        startDate: DateTime(2026, 1, 5),
        durationDays: 7,
        householdServings: 6,
        mealSlots: [
          MealSlot(
            id: lunch.id,
            name: 'Brunch',
            sortOrder: 0,
          ),
          const MealSlot(name: 'Breakfast', sortOrder: 1),
        ],
      ),
    );

    final updated = await repository.getMealPlanById(planId);
    expect(updated, isNotNull);
    expect(updated!.startDate, DateTime(2026, 1, 5));
    expect(updated.durationDays, 7);
    expect(updated.householdServings, 6);
    expect(updated.mealSlots.map((slot) => slot.name), ['Brunch', 'Breakfast']);
    expect(updated.mealSlots.first.id, lunch.id);

    // The lunch meal stays attached; the removed dinner slot and the meal on
    // day 10 (now beyond the 7-day duration) are pruned.
    expect(updated.plannedMeals, hasLength(1));
    expect(updated.plannedMeals.single.mealSlotId, lunch.id);
    expect(updated.plannedMeals.single.dayIndex, 0);
    expect(updated.plannedMeals.single.dishId, dishId);

    final mealsOnOldDinner =
        await PersistenceDao(db).getPlannedMeals(mealSlotId: dinner.id!);
    expect(mealsOnOldDinner, isEmpty);
  });

  test('copies a plan with a new start date preserving slots and meals',
      () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );

    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final sourceId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 4,
        mealSlots: const [
          MealSlot(name: 'Brunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final source = await repository.getMealPlanById(sourceId);
    final brunchId = source!.mealSlots[0].id!;
    final dinnerId = source.mealSlots[1].id!;
    await repository.assignPlannedMeal(
      mealPlanId: sourceId,
      mealSlotId: brunchId,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: sourceId,
      mealSlotId: dinnerId,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: sourceId,
      mealSlotId: brunchId,
      dayIndex: 6,
      dishId: dishId,
    );

    final copyId = await repository.copyMealPlan(
      sourceMealPlanId: sourceId,
      newStartDate: DateTime(2026, 2, 1, 18, 30),
    );
    final copy = await repository.getMealPlanById(copyId);

    expect(copyId, isNot(sourceId));
    expect(copy, isNotNull);
    expect(copy!.startDate, DateTime(2026, 2, 1));
    expect(copy.durationDays, 7);
    expect(copy.householdServings, 4);
    expect(copy.mealSlots.map((slot) => slot.name), ['Brunch', 'Dinner']);
    expect(copy.mealSlots.first.id, isNot(brunchId));
    expect(copy.mealSlots.last.id, isNot(dinnerId));
    expect(copy.plannedMeals, hasLength(3));
    expect(
      copy
          .plannedMealFor(dayIndex: 0, mealSlotId: copy.mealSlots[0].id!)
          ?.dishId,
      dishId,
    );
    expect(
      copy
          .plannedMealFor(dayIndex: 0, mealSlotId: copy.mealSlots[1].id!)
          ?.dishId,
      dishId,
    );
    expect(
      copy
          .plannedMealFor(dayIndex: 6, mealSlotId: copy.mealSlots[0].id!)
          ?.dishId,
      dishId,
    );
    expect(copy.plannedMealFor(dayIndex: 1, mealSlotId: copy.mealSlots[0].id!),
        isNull);

    final original = await repository.getMealPlanById(sourceId);
    expect(original!.startDate, DateTime(2026, 1, 1));
    expect(original.plannedMeals, hasLength(3));
  });

  test('extends a plan in place preserving existing days, slots and meals',
      () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );

    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 4,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final original = await repository.getMealPlanById(planId);
    final lunchId = original!.mealSlots[0].id!;
    final dinnerId = original.mealSlots[1].id!;
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: dinnerId,
      dayIndex: 3,
      dishId: dishId,
    );

    await repository.extendMealPlan(mealPlanId: planId, extensionDays: 7);

    final extended = await repository.getMealPlanById(planId);
    expect(extended!.durationDays, 14);
    expect(extended.startDate, DateTime(2026, 1, 1));
    expect(extended.householdServings, 4);
    expect(extended.mealSlots.map((slot) => slot.id), [lunchId, dinnerId]);
    expect(extended.mealSlots.map((slot) => slot.name), ['Lunch', 'Dinner']);
    expect(extended.plannedMeals, hasLength(2));
    expect(extended.plannedMealFor(dayIndex: 0, mealSlotId: lunchId)!.dishId,
        dishId);
    expect(extended.plannedMealFor(dayIndex: 3, mealSlotId: dinnerId)!.dishId,
        dishId);
    expect(extended.plannedMealFor(dayIndex: 10, mealSlotId: lunchId), isNull);
    expect(extended.dateForDay(13), DateTime(2026, 1, 14));

    await repository.extendMealPlan(mealPlanId: planId, extensionDays: 16);
    final maxPlan = await repository.getMealPlanById(planId);
    expect(maxPlan!.durationDays, 30);
    expect(maxPlan.plannedMeals, hasLength(2));
  });

  test('rejects invalid copy and extension requests without writing', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 4,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );

    await expectLater(
      repository.copyMealPlan(
        sourceMealPlanId: 999,
        newStartDate: DateTime(2026, 2, 1),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.extendMealPlan(mealPlanId: 999, extensionDays: 7),
      throwsArgumentError,
    );
    await expectLater(
      repository.extendMealPlan(mealPlanId: planId, extensionDays: 3),
      throwsArgumentError,
    );

    final afterInvalidExtension = await repository.getMealPlanById(planId);
    expect(afterInvalidExtension!.durationDays, 7);

    await repository.extendMealPlan(mealPlanId: planId, extensionDays: 7);
    await expectLater(
      repository.extendMealPlan(mealPlanId: planId, extensionDays: 7),
      throwsArgumentError,
    );
    final afterInvalidTarget = await repository.getMealPlanById(planId);
    expect(afterInvalidTarget!.durationDays, 14);
    expect(await repository.getMealPlans(), hasLength(1));
  });

  test('persists copied and extended plans across restarts', () async {
    final file = File(
      '${Directory.systemTemp.path}/drift_meal_plan_copy_extend_restart.sqlite',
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
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );

    var repository = DriftMealPlanRepository(PersistenceDao(db));
    final sourceId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 4,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    final source = await repository.getMealPlanById(sourceId);
    await repository.assignPlannedMeal(
      mealPlanId: sourceId,
      mealSlotId: source!.mealSlots.single.id!,
      dayIndex: 2,
      dishId: dishId,
    );
    final copyId = await repository.copyMealPlan(
      sourceMealPlanId: sourceId,
      newStartDate: DateTime(2026, 3, 1),
    );
    await repository.extendMealPlan(mealPlanId: copyId, extensionDays: 7);

    await db.close();
    db = AppDriftDatabase.forTesting(NativeDatabase(file));
    repository = DriftMealPlanRepository(PersistenceDao(db));

    final plans = await repository.getMealPlans();
    expect(plans, hasLength(2));
    final copied = await repository.getMealPlanById(copyId);
    expect(copied!.startDate, DateTime(2026, 3, 1));
    expect(copied.durationDays, 14);
    expect(copied.householdServings, 4);
    expect(copied.mealSlots.single.name, 'Lunch');
    expect(copied.plannedMeals, hasLength(1));
    expect(
      copied
          .plannedMealFor(
            dayIndex: 2,
            mealSlotId: copied.mealSlots.single.id!,
          )!
          .dishId,
      dishId,
    );
  });

  test('assigns, changes, repeats and removes planned meals', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final breadId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );
    final soupId = await dishRepository.saveDish(
      Dish(
        name: 'Soup',
        baseServings: 4,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 1),
        ],
      ),
    );

    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 4,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final plan = await repository.getMealPlanById(planId);
    final lunchId = plan!.mealSlots[0].id!;
    final dinnerId = plan.mealSlots[1].id!;

    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 0,
      dishId: breadId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: dinnerId,
      dayIndex: 0,
      dishId: breadId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 1,
      dishId: breadId,
    );
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 0,
      dishId: soupId,
    );

    final afterChange = await repository.getMealPlanById(planId);
    expect(afterChange!.plannedMeals, hasLength(3));
    expect(
      afterChange.plannedMealFor(dayIndex: 0, mealSlotId: lunchId)!.dishId,
      soupId,
    );
    expect(
      afterChange.plannedMeals.where((meal) => meal.dishId == breadId),
      hasLength(2),
    );

    await repository.removePlannedMeal(
      mealPlanId: planId,
      mealSlotId: dinnerId,
      dayIndex: 0,
    );

    final afterRemove = await repository.getMealPlanById(planId);
    expect(afterRemove!.plannedMeals, hasLength(2));
    expect(
      afterRemove.plannedMealFor(dayIndex: 0, mealSlotId: dinnerId),
      isNull,
    );

    await repository.removePlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 0,
    );
    final afterSecondRemove = await repository.getMealPlanById(planId);
    expect(afterSecondRemove!.plannedMeals, hasLength(1));
    expect(afterSecondRemove.plannedMeals.single.dayIndex, 1);
  });

  test('rejects invalid meal plans before writing to the database', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final repository = DriftMealPlanRepository(PersistenceDao(db));

    await expectLater(
      repository.saveMealPlan(
        const MealPlan(
          durationDays: 10,
          householdServings: 0,
          mealSlots: [MealSlot(name: '')],
        ),
      ),
      throwsArgumentError,
    );
    expect(await repository.getMealPlans(), isEmpty);
  });

  test('rejects assigning meals outside plan duration or to foreign slots',
      () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );
    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final firstPlanId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    final secondPlanId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 2, 1),
        durationDays: 7,
        householdServings: 2,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    final firstPlan = await repository.getMealPlanById(firstPlanId);
    final secondPlan = await repository.getMealPlanById(secondPlanId);
    final firstSlotId = firstPlan!.mealSlots.single.id!;
    final secondSlotId = secondPlan!.mealSlots.single.id!;

    await expectLater(
      repository.assignPlannedMeal(
        mealPlanId: firstPlanId,
        mealSlotId: firstSlotId,
        dayIndex: 7,
        dishId: dishId,
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.assignPlannedMeal(
        mealPlanId: firstPlanId,
        mealSlotId: secondSlotId,
        dayIndex: 0,
        dishId: dishId,
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.assignPlannedMeal(
        mealPlanId: firstPlanId,
        mealSlotId: firstSlotId,
        dayIndex: 0,
        dishId: 999,
      ),
      throwsArgumentError,
    );
  });

  test('deactivates a meal plan while preserving slots and planned meals',
      () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );
    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final plan = await repository.getMealPlanById(planId);
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: plan!.mealSlots.first.id!,
      dayIndex: 0,
      dishId: dishId,
    );

    await repository.deleteMealPlan(planId);

    final deactivated = await repository.getMealPlanById(planId);
    expect(deactivated, isNotNull);
    expect(deactivated!.isActive, isFalse);
    expect(deactivated.mealSlots, hasLength(2));
    expect(deactivated.plannedMeals, hasLength(1));
    expect(await repository.getMealPlans(), hasLength(1));
    expect(await PersistenceDao(db).getMealSlots(), hasLength(2));
    expect(await PersistenceDao(db).getPlannedMeals(), hasLength(1));
  });

  test('deactivating a dish keeps its planned meal assignments', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final families = DriftProductFamilyRepository(PersistenceDao(db));
    final flourId = await families.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishRepository = DriftDishRepository(PersistenceDao(db));
    final dishId = await dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [
          DishIngredient(productFamilyId: flourId, quantity: 0.5),
        ],
      ),
    );
    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    final plan = await repository.getMealPlanById(planId);
    await repository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: plan!.mealSlots.single.id!,
      dayIndex: 0,
      dishId: dishId,
    );

    await dishRepository.deleteDish(dishId);

    final updatedPlan = await repository.getMealPlanById(planId);
    expect(updatedPlan!.plannedMeals, hasLength(1));
    final dish = (await dishRepository.getDishes()).single;
    expect(dish.isActive, isFalse);
  });

  test('persists meal plan active status and copies stay active', () async {
    final db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final repository = DriftMealPlanRepository(PersistenceDao(db));
    final planId = await repository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        isActive: false,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    final saved = await repository.getMealPlanById(planId);
    expect(saved!.isActive, isFalse);

    final copyId = await repository.copyMealPlan(
      sourceMealPlanId: planId,
      newStartDate: DateTime(2026, 2, 1),
    );
    final copy = await repository.getMealPlanById(copyId);
    expect(copy!.isActive, isTrue);

    await repository.extendMealPlan(mealPlanId: planId, extensionDays: 7);
    final extended = await repository.getMealPlanById(planId);
    expect(extended!.isActive, isFalse);
  });
}
