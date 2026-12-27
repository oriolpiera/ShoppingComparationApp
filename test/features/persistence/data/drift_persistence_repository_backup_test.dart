import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/core/database/drift_database.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish.dart';
import 'package:shopping_comparation_app/features/dishes/domain/entities/dish_ingredient.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_plan.dart';
import 'package:shopping_comparation_app/features/meal_plans/domain/entities/meal_slot.dart';
import 'package:shopping_comparation_app/features/persistence/data/repositories/drift_persistence_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/external_price_observation.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/external_store_mapping.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/shopping_list_entry.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/supermarket.dart';

void main() {
  late AppDriftDatabase db;
  late DriftPersistenceRepository repository;

  setUp(() {
    db = AppDriftDatabase.forTesting(NativeDatabase.memory());
    repository = DriftPersistenceRepository.fromDatabase(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'exports and reimports backup scope with price history intact',
    () async {
      final supermarketId =
          await repository.supermarketRepository.saveSupermarket(
        Supermarket(name: 'Market', address: 'Street 1', isActive: true),
      );
      final familyId =
          await repository.productFamilyRepository.saveProductFamily(
        const ProductFamily(
          name: 'Rice',
          shoppingUnit: 'kilogram',
          purchaseMode: 'packaged',
        ),
      );

      await repository.priceRecordRepository.saveProductItem(
        ProductItem(
          name: 'Rice bag',
          productFamilyId: familyId,
          supermarketId: supermarketId,
          price: 2.4,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 2.4,
          packageQuantityAmount: 1,
          packageQuantityUnit: 'kg',
          normalizedMeasurementUnit: 'kg',
          dateAdded: DateTime(2026, 1, 1),
        ),
      );
      await repository.priceRecordRepository.saveProductItem(
        ProductItem(
          name: 'Rice bag',
          productFamilyId: familyId,
          supermarketId: supermarketId,
          price: 2.8,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 2.8,
          packageQuantityAmount: 1,
          packageQuantityUnit: 'kg',
          normalizedMeasurementUnit: 'kg',
          dateAdded: DateTime(2026, 2, 1),
        ),
      );
      await repository.shoppingListRepository.saveShoppingNeedEntry(
        ShoppingListEntry(productFamilyId: familyId, quantity: 3),
      );

      final backupJson = await repository.backupRepository.exportBackupJson();
      final backupMap = jsonDecode(backupJson) as Map<String, dynamic>;

      expect(backupMap['schemaVersion'], 2);
      expect((backupMap['supermarkets'] as List).length, 1);
      expect((backupMap['productFamilies'] as List).length, 1);
      expect((backupMap['catalogProducts'] as List).length, 1);
      expect((backupMap['priceRecords'] as List).length, 2);
      expect((backupMap['shoppingListEntries'] as List).length, 1);
      for (final key in [
        'dishes',
        'dishIngredients',
        'mealPlans',
        'mealSlots',
        'plannedMeals',
      ]) {
        expect(backupMap[key], isEmpty, reason: '$key should be present in v2');
      }

      await repository.backupRepository.importBackupJson(backupJson);

      final supermarkets = await repository.supermarketRepository
          .getSupermarkets(onlyActive: false);
      final families = await repository.productFamilyRepository
          .getProductFamilies(onlyActive: false);
      final items = await repository.priceRecordRepository.getProductItems(
        onlyCurrentPrice: false,
      );
      final shoppingList =
          await repository.shoppingListRepository.getShoppingNeedEntries();

      expect(supermarkets.single.name, 'Market');
      expect(families.single.name, 'Rice');
      expect(items, hasLength(2));
      expect(items.where((item) => item.isCurrentPrice), hasLength(1));
      expect(items.map((item) => item.price), containsAll(<double>[2.4, 2.8]));
      expect(shoppingList.single.quantity, 3);
    },
  );

  test('preserves inactive dish and meal plan flags across backup import',
      () async {
    final familyId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishId = await repository.dishRepository.saveDish(
      Dish(
        name: 'Inactive bread',
        baseServings: 2,
        isActive: false,
        ingredients: [DishIngredient(productFamilyId: familyId, quantity: 1)],
      ),
    );
    final planId = await repository.mealPlanRepository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        isActive: false,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    expect(dishId, greaterThan(0));
    expect(planId, greaterThan(0));

    final backupJson = await repository.backupRepository.exportBackupJson();
    final backupMap = jsonDecode(backupJson) as Map<String, dynamic>;
    expect(
      ((backupMap['dishes'] as List).single as Map)['isActive'],
      isFalse,
    );
    expect(
      ((backupMap['mealPlans'] as List).single as Map)['isActive'],
      isFalse,
    );

    await repository.backupRepository.importBackupJson(backupJson);

    final dishes = await repository.dishRepository.getDishes();
    final plans = await repository.mealPlanRepository.getMealPlans();
    expect(dishes.single.isActive, isFalse);
    expect(plans.single.isActive, isFalse);
  });

  test('rejects backup payloads with broken references', () async {
    const invalidJson = '''
{
  "schemaVersion": 2,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": [
    {"id": 1, "productFamilyId": 999, "quantity": 2}
  ]
}
''';

    expect(
      () => repository.backupRepository.importBackupJson(invalidJson),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'keeps external mappings and observations not included in backup',
    () async {
      final supermarketId = await repository.supermarketRepository
          .saveSupermarket(Supermarket(name: 'Market', isActive: true));
      final familyId = await repository.productFamilyRepository
          .saveProductFamily(const ProductFamily(name: 'Rice'));

      await repository.externalObservationRepository.saveExternalStoreMapping(
        ExternalStoreMapping(
          externalStoreId: 'store-1',
          externalStoreName: 'OpenPrices Market',
          supermarketId: supermarketId,
        ),
      );
      await repository.externalObservationRepository
          .saveExternalPriceObservation(
        ExternalPriceObservation(
          openPricesId: 'obs-1',
          productName: 'Rice bag',
          familyName: 'Rice',
          externalStoreId: 'store-1',
          externalStoreName: 'OpenPrices Market',
          price: 2.3,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 2.3,
          observedAt: DateTime(2026, 1, 1),
        ),
      );

      await repository.priceRecordRepository.saveProductItem(
        ProductItem(
          name: 'Rice bag',
          productFamilyId: familyId,
          supermarketId: supermarketId,
          price: 2.4,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 2.4,
          packageQuantityAmount: 1,
          packageQuantityUnit: 'kg',
          normalizedMeasurementUnit: 'kg',
          dateAdded: DateTime(2026, 1, 1),
        ),
      );

      final backupJson = await repository.backupRepository.exportBackupJson();

      await repository.backupRepository.importBackupJson(backupJson);

      final mappings = await repository.externalObservationRepository
          .getExternalStoreMappings();
      final observations = await repository.externalObservationRepository
          .getExternalPriceObservations();

      expect(mappings, hasLength(1));
      expect(mappings.single.externalStoreId, 'store-1');
      expect(observations, hasLength(1));
      expect(observations.single.openPricesId, 'obs-1');
    },
  );

  test('exports and reimports dishes with valid ingredient links', () async {
    final supermarketId = await repository.supermarketRepository
        .saveSupermarket(Supermarket(name: 'Market', isActive: true));
    final flourId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(
        name: 'Flour',
        shoppingUnit: 'kilogram',
        purchaseMode: 'packaged',
      ),
    );
    final milkId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(
        name: 'Milk',
        shoppingUnit: 'liter',
        purchaseMode: 'packaged',
      ),
    );
    expect(supermarketId, greaterThan(0));

    final dishId = await repository.dishRepository.saveDish(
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

    final backupJson = await repository.backupRepository.exportBackupJson();
    final backupMap = jsonDecode(backupJson) as Map<String, dynamic>;
    expect((backupMap['dishes'] as List), hasLength(1));
    expect((backupMap['dishIngredients'] as List), hasLength(2));

    await repository.dishRepository.deleteDish(dishId);

    await repository.backupRepository.importBackupJson(backupJson);

    final dishes = await repository.dishRepository.getDishes();
    final families = await repository.productFamilyRepository
        .getProductFamilies(onlyActive: false);
    final familyIds = families.map((family) => family.id).toSet();

    expect(dishes, hasLength(1));
    final dish = dishes.single;
    expect(dish.name, 'Pancakes');
    expect(dish.baseServings, 3);
    expect(dish.ingredients, hasLength(2));
    expect(
      dish.ingredients.every(
        (ingredient) => familyIds.contains(ingredient.productFamilyId),
      ),
      isTrue,
    );
    expect(
      dish.ingredients.map((ingredient) => ingredient.productFamilyId).toSet(),
      {flourId, milkId},
    );
  });

  test(
    'importing a legacy backup without dishes clears dish links safely',
    () async {
      final flourId =
          await repository.productFamilyRepository.saveProductFamily(
        const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
      );
      await repository.dishRepository.saveDish(
        Dish(
          name: 'Bread',
          baseServings: 2,
          ingredients: [DishIngredient(productFamilyId: flourId, quantity: 1)],
        ),
      );

      final backupJson = await repository.backupRepository.exportBackupJson();
      final legacyMap = jsonDecode(backupJson) as Map<String, dynamic>
        ..['schemaVersion'] = 1
        ..remove('dishes')
        ..remove('dishIngredients')
        ..remove('mealPlans')
        ..remove('mealSlots')
        ..remove('plannedMeals');

      await repository.backupRepository.importBackupJson(jsonEncode(legacyMap));

      expect(await repository.dishRepository.getDishes(), isEmpty);
      expect(
        await repository.productFamilyRepository.getProductFamilies(
          onlyActive: false,
        ),
        hasLength(1),
      );
    },
  );

  test('rejects backup payloads with invalid dish data', () async {
    Map<String, dynamic> basePayload() => {
          'schemaVersion': 2,
          'exportedAt': '2026-06-04T00:00:00.000Z',
          'supermarkets': <Object>[],
          'productFamilies': [
            {
              'id': 1,
              'name': 'Flour',
              'isActive': true,
              'shoppingUnit': 'kilogram',
              'purchaseMode': 'packaged',
            },
          ],
          'catalogProducts': <Object>[],
          'priceRecords': <Object>[],
          'shoppingListEntries': <Object>[],
          'dishes': [
            {'id': 1, 'name': 'Soup', 'baseServings': 2},
          ],
          'dishIngredients': [
            {'id': 1, 'dishId': 1, 'productFamilyId': 1, 'quantity': 1},
          ],
          'mealPlans': <Object>[],
          'mealSlots': <Object>[],
          'plannedMeals': <Object>[],
        };

    final noIngredients = basePayload()..['dishIngredients'] = <Object>[];
    await expectLater(
      repository.backupRepository.importBackupJson(jsonEncode(noIngredients)),
      throwsA(isA<FormatException>()),
      reason: 'dish without ingredients should be rejected',
    );

    final fractionalServings = basePayload();
    ((fractionalServings['dishes'] as List).first
        as Map<String, dynamic>)['baseServings'] = 1.5;
    await expectLater(
      repository.backupRepository.importBackupJson(
        jsonEncode(fractionalServings),
      ),
      throwsA(isA<FormatException>()),
      reason: 'fractional base servings should be rejected',
    );

    final missingFamilyUnit = basePayload();
    ((missingFamilyUnit['productFamilies'] as List).first
            as Map<String, dynamic>)
        .remove('shoppingUnit');
    await expectLater(
      repository.backupRepository.importBackupJson(
        jsonEncode(missingFamilyUnit),
      ),
      throwsA(isA<FormatException>()),
      reason: 'ingredient family without Shopping Unit should be rejected',
    );
  });

  test('exports and reimports meal plans, slots, and planned meals', () async {
    final flourId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishId = await repository.dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [DishIngredient(productFamilyId: flourId, quantity: 0.5)],
      ),
    );
    final planId = await repository.mealPlanRepository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 3, 1),
        durationDays: 14,
        householdServings: 4,
        mealSlots: const [
          MealSlot(name: 'Lunch'),
          MealSlot(name: 'Dinner'),
        ],
      ),
    );
    final plan = await repository.mealPlanRepository.getMealPlanById(planId);
    final lunchId = plan!.mealSlots[0].id!;
    final dinnerId = plan.mealSlots[1].id!;
    await repository.mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: lunchId,
      dayIndex: 0,
      dishId: dishId,
    );
    await repository.mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: dinnerId,
      dayIndex: 1,
      dishId: dishId,
    );

    final backupJson = await repository.backupRepository.exportBackupJson();
    final backupMap = jsonDecode(backupJson) as Map<String, dynamic>;
    expect((backupMap['mealPlans'] as List), hasLength(1));
    expect((backupMap['mealSlots'] as List), hasLength(2));
    expect((backupMap['plannedMeals'] as List), hasLength(2));

    await repository.mealPlanRepository.deleteMealPlan(planId);
    expect(
      (await repository.mealPlanRepository.getMealPlans()).single.isActive,
      isFalse,
    );

    await repository.backupRepository.importBackupJson(backupJson);

    final restoredPlans = await repository.mealPlanRepository.getMealPlans();
    expect(restoredPlans, hasLength(1));
    final restored = restoredPlans.single;
    expect(restored.isActive, isTrue);
    expect(restored.startDate, DateTime(2026, 3, 1));
    expect(restored.durationDays, 14);
    expect(restored.householdServings, 4);
    expect(restored.mealSlots.map((slot) => slot.name), ['Lunch', 'Dinner']);
    expect(restored.plannedMeals, hasLength(2));
    expect(
      restored.plannedMeals.every((meal) => meal.dishId == dishId),
      isTrue,
    );
  });

  test('exporting menu planning data produces schema version 2', () async {
    final flourId = await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    final dishId = await repository.dishRepository.saveDish(
      Dish(
        name: 'Bread',
        baseServings: 2,
        ingredients: [DishIngredient(productFamilyId: flourId, quantity: 0.5)],
      ),
    );
    final planId = await repository.mealPlanRepository.saveMealPlan(
      MealPlan(
        startDate: DateTime(2026, 1, 1),
        durationDays: 7,
        householdServings: 2,
        mealSlots: const [MealSlot(name: 'Lunch')],
      ),
    );
    final plan = await repository.mealPlanRepository.getMealPlanById(planId);
    await repository.mealPlanRepository.assignPlannedMeal(
      mealPlanId: planId,
      mealSlotId: plan!.mealSlots.single.id!,
      dayIndex: 0,
      dishId: dishId,
    );

    final backupJson = await repository.backupRepository.exportBackupJson();
    final backupMap = jsonDecode(backupJson) as Map<String, dynamic>;
    expect(backupMap['schemaVersion'], 2);
    expect(backupMap['dishes'], hasLength(1));
    expect(backupMap['dishIngredients'], hasLength(1));
    expect(backupMap['mealPlans'], hasLength(1));
    expect(backupMap['mealSlots'], hasLength(1));
    expect(backupMap['plannedMeals'], hasLength(1));

    await repository.mealPlanRepository.deleteMealPlan(planId);
    await repository.dishRepository.deleteDish(dishId);
    await repository.backupRepository.importBackupJson(backupJson);

    expect(await repository.dishRepository.getDishes(), hasLength(1));
    final restoredPlans = await repository.mealPlanRepository.getMealPlans();
    expect(restoredPlans, hasLength(1));
    expect(restoredPlans.single.mealSlots.single.name, 'Lunch');
    expect(restoredPlans.single.plannedMeals.single.dishId, dishId);
  });

  test(
    'imports a version 1 backup and leaves menu planning data empty',
    () async {
      final flourId =
          await repository.productFamilyRepository.saveProductFamily(
        const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
      );
      await repository.dishRepository.saveDish(
        Dish(
          name: 'Bread',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: flourId, quantity: 0.5),
          ],
        ),
      );
      await repository.mealPlanRepository.saveMealPlan(
        MealPlan(
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [MealSlot(name: 'Lunch')],
        ),
      );

      const legacyJson = '''
{
  "schemaVersion": 1,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [
    {"id": 1, "name": "Market", "address": null, "isActive": true}
  ],
  "productFamilies": [
    {
      "id": 1,
      "name": "Rice",
      "isActive": true,
      "shoppingUnit": "kilogram",
      "purchaseMode": "packaged"
    }
  ],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": [],
  "dishes": [
    {"id": 99, "name": "Should be ignored", "baseServings": 2}
  ]
}
''';

      await repository.backupRepository.importBackupJson(legacyJson);

      expect(await repository.dishRepository.getDishes(), isEmpty);
      expect(await repository.mealPlanRepository.getMealPlans(), isEmpty);
      final supermarkets = await repository.supermarketRepository
          .getSupermarkets(onlyActive: false);
      final families = await repository.productFamilyRepository
          .getProductFamilies(onlyActive: false);
      expect(supermarkets.single.name, 'Market');
      expect(families.single.name, 'Rice');
    },
  );

  test(
    'rejects unsupported backup schema versions without changing data',
    () async {
      final supermarketId =
          await repository.supermarketRepository.saveSupermarket(
        Supermarket(name: 'Existing Market', isActive: true),
      );
      const unsupportedJson = '''
{
  "schemaVersion": 3,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": []
}
''';

      await expectLater(
        repository.backupRepository.importBackupJson(unsupportedJson),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('Unsupported backup schema version: 3'),
          ),
        ),
      );

      final supermarkets = await repository.supermarketRepository
          .getSupermarkets(onlyActive: false);
      expect(supermarkets.single.id, supermarketId);
      expect(supermarkets.single.name, 'Existing Market');
    },
  );

  test('rejects malformed backups without changing existing data', () async {
    final supermarketId = await repository.supermarketRepository
        .saveSupermarket(Supermarket(name: 'Existing Market', isActive: true));

    await expectLater(
      repository.backupRepository.importBackupJson('not json'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      repository.backupRepository.importBackupJson('[]'),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      repository.backupRepository.importBackupJson('''
{
  "schemaVersion": 2,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": []
}
'''),
      throwsA(isA<FormatException>()),
    );

    final supermarkets = await repository.supermarketRepository.getSupermarkets(
      onlyActive: false,
    );
    expect(supermarkets.single.id, supermarketId);
  });

  test('rejects fractional schema versions without changing data', () async {
    final supermarketId = await repository.supermarketRepository
        .saveSupermarket(Supermarket(name: 'Existing Market', isActive: true));
    const invalidJson = '''
{
  "schemaVersion": 2.5,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": []
}
''';

    await expectLater(
      repository.backupRepository.importBackupJson(invalidJson),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('schemaVersion'),
        ),
      ),
    );

    final supermarkets = await repository.supermarketRepository.getSupermarkets(
      onlyActive: false,
    );
    expect(supermarkets.single.id, supermarketId);
    expect(supermarkets.single.name, 'Existing Market');
  });

  test('rejects fractional record IDs without changing data', () async {
    final supermarketId = await repository.supermarketRepository
        .saveSupermarket(Supermarket(name: 'Existing Market', isActive: true));
    const invalidJson = '''
{
  "schemaVersion": 2,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [
    {"id": 1.5, "name": "Imported Market", "address": null, "isActive": true}
  ],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": []
}
''';

    await expectLater(
      repository.backupRepository.importBackupJson(invalidJson),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('"id" to be an integer'),
        ),
      ),
    );

    final supermarkets = await repository.supermarketRepository.getSupermarkets(
      onlyActive: false,
    );
    expect(supermarkets.single.id, supermarketId);
    expect(supermarkets.single.name, 'Existing Market');
  });

  test(
    'rejects duplicate catalog identity keys without changing data',
    () async {
      final supermarketId =
          await repository.supermarketRepository.saveSupermarket(
        Supermarket(name: 'Existing Market', isActive: true),
      );
      final familyId =
          await repository.productFamilyRepository.saveProductFamily(
        const ProductFamily(
          name: 'Existing Family',
          shoppingUnit: 'kilogram',
        ),
      );
      const invalidJson = '''
{
  "schemaVersion": 2,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [
    {
      "id": 1,
      "name": "Rice",
      "isActive": true,
      "shoppingUnit": "kilogram",
      "purchaseMode": "packaged"
    }
  ],
  "catalogProducts": [
    {
      "id": 1,
      "name": "Rice A",
      "isActive": true,
      "productFamilyId": 1,
      "barcode": null,
      "packageQuantityAmount": 1.0,
      "packageQuantityUnit": "kg",
      "normalizedMeasurementUnit": "kg",
      "identityKey": "duplicate-key"
    },
    {
      "id": 2,
      "name": "Rice B",
      "isActive": true,
      "productFamilyId": 1,
      "barcode": null,
      "packageQuantityAmount": 1.0,
      "packageQuantityUnit": "kg",
      "normalizedMeasurementUnit": "kg",
      "identityKey": "duplicate-key"
    }
  ],
  "priceRecords": [],
  "shoppingListEntries": []
}
''';

      await expectLater(
        repository.backupRepository.importBackupJson(invalidJson),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('Duplicate value "duplicate-key"'),
          ),
        ),
      );

      final supermarkets = await repository.supermarketRepository
          .getSupermarkets(onlyActive: false);
      final families = await repository.productFamilyRepository
          .getProductFamilies(onlyActive: false);
      expect(supermarkets.single.id, supermarketId);
      expect(supermarkets.single.name, 'Existing Market');
      expect(families.single.id, familyId);
      expect(families.single.name, 'Existing Family');
    },
  );

  test('rejects invalid references without partially replacing data', () async {
    final supermarketId = await repository.supermarketRepository
        .saveSupermarket(Supermarket(name: 'Existing Market', isActive: true));
    await repository.productFamilyRepository.saveProductFamily(
      const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
    );
    const invalidJson = '''
{
  "schemaVersion": 2,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [
    {
      "id": 1,
      "name": "Flour",
      "isActive": true,
      "shoppingUnit": "kilogram",
      "purchaseMode": "packaged"
    }
  ],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": [
    {"id": 1, "productFamilyId": 999, "quantity": 2}
  ],
  "dishes": [],
  "dishIngredients": [],
  "mealPlans": [],
  "mealSlots": [],
  "plannedMeals": []
}
''';

    await expectLater(
      repository.backupRepository.importBackupJson(invalidJson),
      throwsA(isA<FormatException>()),
    );

    final supermarkets = await repository.supermarketRepository.getSupermarkets(
      onlyActive: false,
    );
    final families = await repository.productFamilyRepository
        .getProductFamilies(onlyActive: false);
    expect(supermarkets.single.id, supermarketId);
    expect(supermarkets.single.name, 'Existing Market');
    expect(families.single.name, 'Flour');
  });

  test(
    'importing a legacy backup without meal plans clears meal plans safely',
    () async {
      final flourId =
          await repository.productFamilyRepository.saveProductFamily(
        const ProductFamily(name: 'Flour', shoppingUnit: 'kilogram'),
      );
      await repository.dishRepository.saveDish(
        Dish(
          name: 'Bread',
          baseServings: 2,
          ingredients: [
            DishIngredient(productFamilyId: flourId, quantity: 0.5),
          ],
        ),
      );
      await repository.mealPlanRepository.saveMealPlan(
        MealPlan(
          startDate: DateTime(2026, 1, 1),
          durationDays: 7,
          householdServings: 2,
          mealSlots: const [MealSlot(name: 'Lunch')],
        ),
      );

      final backupJson = await repository.backupRepository.exportBackupJson();
      final legacyMap = jsonDecode(backupJson) as Map<String, dynamic>
        ..['schemaVersion'] = 1
        ..remove('dishes')
        ..remove('dishIngredients')
        ..remove('mealPlans')
        ..remove('mealSlots')
        ..remove('plannedMeals');

      await repository.backupRepository.importBackupJson(jsonEncode(legacyMap));

      expect(await repository.mealPlanRepository.getMealPlans(), isEmpty);
      expect(await repository.dishRepository.getDishes(), isEmpty);
    },
  );

  test(
    'rejects backup payloads with slotless plans or duplicate slot names',
    () async {
      Map<String, dynamic> basePayload() => {
            'schemaVersion': 2,
            'exportedAt': '2026-06-04T00:00:00.000Z',
            'supermarkets': <Object>[],
            'productFamilies': [
              {
                'id': 1,
                'name': 'Flour',
                'isActive': true,
                'shoppingUnit': 'kilogram',
                'purchaseMode': 'packaged',
              },
            ],
            'catalogProducts': <Object>[],
            'priceRecords': <Object>[],
            'shoppingListEntries': <Object>[],
            'dishes': [
              {'id': 1, 'name': 'Bread', 'baseServings': 2},
            ],
            'dishIngredients': [
              {'id': 1, 'dishId': 1, 'productFamilyId': 1, 'quantity': 1},
            ],
            'mealPlans': [
              {
                'id': 1,
                'startDate': '2026-01-01T00:00:00.000',
                'durationDays': 7,
                'householdServings': 2,
              },
            ],
            'mealSlots': [
              {'id': 1, 'mealPlanId': 1, 'name': 'Lunch', 'sortOrder': 0},
            ],
            'plannedMeals': <Object>[],
          };

      final slotless = basePayload()..['mealSlots'] = <Object>[];
      await expectLater(
        repository.backupRepository.importBackupJson(jsonEncode(slotless)),
        throwsA(isA<FormatException>()),
        reason: 'meal plan without meal slots should be rejected',
      );

      final duplicateNames = basePayload();
      duplicateNames['mealSlots'] = [
        {'id': 1, 'mealPlanId': 1, 'name': 'Lunch', 'sortOrder': 0},
        {'id': 2, 'mealPlanId': 1, 'name': ' lunch ', 'sortOrder': 1},
      ];
      await expectLater(
        repository.backupRepository.importBackupJson(
          jsonEncode(duplicateNames),
        ),
        throwsA(isA<FormatException>()),
        reason:
            'duplicate trimmed case-insensitive slot names should be rejected',
      );

      expect(await repository.mealPlanRepository.getMealPlans(), isEmpty);
    },
  );

  test('rejects backup payloads with invalid meal plan data', () async {
    const invalidJson = '''
{
  "schemaVersion": 2,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [
    {
      "id": 1,
      "name": "Flour",
      "isActive": true,
      "shoppingUnit": "kilogram",
      "purchaseMode": "packaged"
    }
  ],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": [],
  "dishes": [
    {"id": 1, "name": "Bread", "baseServings": 2}
  ],
  "dishIngredients": [
    {"id": 1, "dishId": 1, "productFamilyId": 1, "quantity": 1}
  ],
  "mealPlans": [
    {
      "id": 1,
      "startDate": "2026-01-01T00:00:00.000",
      "durationDays": 10,
      "householdServings": 2
    }
  ],
  "mealSlots": [
    {"id": 1, "mealPlanId": 1, "name": "Lunch", "sortOrder": 0}
  ],
  "plannedMeals": []
}
''';

    await expectLater(
      repository.backupRepository.importBackupJson(invalidJson),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'rejects backup payloads with dish ingredients referencing missing data',
    () async {
      const invalidJson = '''
{
  "schemaVersion": 2,
  "exportedAt": "2026-06-04T00:00:00.000Z",
  "supermarkets": [],
  "productFamilies": [],
  "catalogProducts": [],
  "priceRecords": [],
  "shoppingListEntries": [],
  "dishes": [
    {"id": 1, "name": "Soup", "baseServings": 2}
  ],
  "dishIngredients": [
    {"id": 1, "dishId": 1, "productFamilyId": 999, "quantity": 1}
  ]
}
''';

      await expectLater(
        repository.backupRepository.importBackupJson(invalidJson),
        throwsA(isA<FormatException>()),
      );
    },
  );
}
