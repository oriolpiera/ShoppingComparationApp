import 'package:drift/drift.dart';

import '../../../../core/database/dao/persistence_dao.dart';
import '../../../../core/database/drift_database.dart';
import '../backup/app_data_backup.dart';
import '../../domain/repositories/backup_repository.dart';

class DriftBackupRepository implements BackupRepository {
  final PersistenceDao dao;

  DriftBackupRepository(this.dao);

  @override
  Future<String> exportBackupJson() async {
    final payload = await _buildBackupPayload();
    return payload.toJsonString();
  }

  @override
  Future<void> importBackupJson(String jsonPayload) async {
    final payload = AppDataBackup.fromJsonString(jsonPayload);

    await dao.db.transaction(() async {
      await _clearBackupScope();
      await _restoreBackupPayload(payload);
    });
  }

  Future<AppDataBackup> _buildBackupPayload() async {
    final supermarketRows = await dao.db.select(dao.db.supermarketTable).get();
    final familyRows = await dao.db.select(dao.db.productFamilyTable).get();
    final catalogProductRows =
        await dao.db.select(dao.db.catalogProductTable).get();
    final priceRecordRows = await dao.db.select(dao.db.priceRecordTable).get();
    final shoppingListRows =
        await dao.db.select(dao.db.shoppingListTable).get();
    final dishRows = await dao.db.select(dao.db.dishTable).get();
    final dishIngredientRows =
        await dao.db.select(dao.db.dishIngredientTable).get();
    final mealPlanRows = await dao.db.select(dao.db.mealPlanTable).get();
    final mealSlotRows = await dao.db.select(dao.db.mealSlotTable).get();
    final plannedMealRows = await dao.db.select(dao.db.plannedMealTable).get();

    return AppDataBackup(
      schemaVersion: AppDataBackup.currentSchemaVersion,
      exportedAt: DateTime.now().toUtc(),
      supermarkets: supermarketRows
          .map(
            (row) => BackupSupermarket(
              id: row.id,
              name: row.nom,
              address: row.adreca,
              isActive: row.actiu,
            ),
          )
          .toList(),
      productFamilies: familyRows
          .map(
            (row) => BackupProductFamily(
              id: row.id,
              name: row.nom,
              isActive: row.actiu,
              shoppingUnit: row.shoppingUnit,
              purchaseMode: row.purchaseMode,
            ),
          )
          .toList(),
      catalogProducts: catalogProductRows
          .map(
            (row) => BackupCatalogProduct(
              id: row.id,
              name: row.nom,
              isActive: row.actiu,
              productFamilyId: row.productFamilyId,
              barcode: row.barcode,
              packageQuantityAmount: row.packageQuantityAmount,
              packageQuantityUnit: row.packageQuantityUnit,
              normalizedMeasurementUnit: row.normalizedMeasurementUnit,
              identityKey: row.identityKey,
            ),
          )
          .toList(),
      priceRecords: priceRecordRows
          .map(
            (row) => BackupPriceRecord(
              id: row.id,
              catalogProductId: row.catalogProductId,
              supermarketId: row.supermarketId,
              price: row.price,
              observedAt: row.observedAt,
              isActive: row.actiu,
            ),
          )
          .toList(),
      shoppingListEntries: shoppingListRows
          .map(
            (row) => BackupShoppingListEntry(
              id: row.id,
              productFamilyId: row.productFamilyId,
              quantity: row.quantity,
            ),
          )
          .toList(),
      dishes: dishRows
          .map(
            (row) => BackupDish(
              id: row.id,
              name: row.nom,
              baseServings: row.baseServings,
              isActive: row.actiu,
            ),
          )
          .toList(),
      dishIngredients: dishIngredientRows
          .map(
            (row) => BackupDishIngredient(
              id: row.id,
              dishId: row.dishId,
              productFamilyId: row.productFamilyId,
              quantity: row.quantity,
            ),
          )
          .toList(),
      mealPlans: mealPlanRows
          .map(
            (row) => BackupMealPlan(
              id: row.id,
              startDate: row.startDate,
              durationDays: row.durationDays,
              householdServings: row.householdServings,
              isActive: row.actiu,
            ),
          )
          .toList(),
      mealSlots: mealSlotRows
          .map(
            (row) => BackupMealSlot(
              id: row.id,
              mealPlanId: row.mealPlanId,
              name: row.name,
              sortOrder: row.sortOrder,
            ),
          )
          .toList(),
      plannedMeals: plannedMealRows
          .map(
            (row) => BackupPlannedMeal(
              id: row.id,
              mealPlanId: row.mealPlanId,
              mealSlotId: row.mealSlotId,
              dayIndex: row.dayIndex,
              dishId: row.dishId,
            ),
          )
          .toList(),
    );
  }

  Future<void> _clearBackupScope() async {
    await dao.db.customStatement('PRAGMA foreign_keys = OFF;');
    try {
      await dao.db.batch((batch) {
        batch.deleteAll(dao.db.plannedMealTable);
        batch.deleteAll(dao.db.mealSlotTable);
        batch.deleteAll(dao.db.mealPlanTable);
        batch.deleteAll(dao.db.dishIngredientTable);
        batch.deleteAll(dao.db.dishTable);
        batch.deleteAll(dao.db.shoppingListTable);
        batch.deleteAll(dao.db.priceRecordTable);
        batch.deleteAll(dao.db.catalogProductTable);
        batch.deleteAll(dao.db.productItemTable);
        batch.deleteAll(dao.db.productFamilyTable);
        batch.deleteAll(dao.db.supermarketTable);
      });
    } finally {
      await dao.db.customStatement('PRAGMA foreign_keys = ON;');
    }
  }

  Future<void> _restoreBackupPayload(AppDataBackup payload) async {
    await dao.db.batch((batch) {
      batch.insertAll(
        dao.db.supermarketTable,
        payload.supermarkets
            .map(
              (row) => SupermarketTableCompanion(
                id: Value(row.id),
                nom: Value(row.name),
                adreca: Value(row.address),
                actiu: Value(row.isActive),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.productFamilyTable,
        payload.productFamilies
            .map(
              (row) => ProductFamilyTableCompanion(
                id: Value(row.id),
                nom: Value(row.name),
                actiu: Value(row.isActive),
                shoppingUnit: Value(row.shoppingUnit),
                purchaseMode: Value(row.purchaseMode),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.catalogProductTable,
        payload.catalogProducts
            .map(
              (row) => CatalogProductTableCompanion(
                id: Value(row.id),
                nom: Value(row.name),
                actiu: Value(row.isActive),
                productFamilyId: Value(row.productFamilyId),
                barcode: Value(row.barcode),
                packageQuantityAmount: Value(row.packageQuantityAmount),
                packageQuantityUnit: Value(row.packageQuantityUnit),
                normalizedMeasurementUnit: Value(row.normalizedMeasurementUnit),
                identityKey: Value(row.identityKey),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.priceRecordTable,
        payload.priceRecords
            .map(
              (row) => PriceRecordTableCompanion(
                id: Value(row.id),
                catalogProductId: Value(row.catalogProductId),
                supermarketId: Value(row.supermarketId),
                price: Value(row.price),
                observedAt: Value(row.observedAt),
                actiu: Value(row.isActive),
                externalObservationId: const Value.absent(),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.shoppingListTable,
        payload.shoppingListEntries
            .map(
              (row) => ShoppingListTableCompanion(
                id: Value(row.id),
                productFamilyId: Value(row.productFamilyId),
                quantity: Value(row.quantity),
                productItemId: const Value.absent(),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.dishTable,
        payload.dishes
            .map(
              (row) => DishTableCompanion(
                id: Value(row.id),
                nom: Value(row.name),
                baseServings: Value(row.baseServings),
                actiu: Value(row.isActive),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.dishIngredientTable,
        payload.dishIngredients
            .map(
              (row) => DishIngredientTableCompanion(
                id: Value(row.id),
                dishId: Value(row.dishId),
                productFamilyId: Value(row.productFamilyId),
                quantity: Value(row.quantity),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.mealPlanTable,
        payload.mealPlans
            .map(
              (row) => MealPlanTableCompanion(
                id: Value(row.id),
                startDate: Value(row.startDate),
                durationDays: Value(row.durationDays),
                householdServings: Value(row.householdServings),
                actiu: Value(row.isActive),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.mealSlotTable,
        payload.mealSlots
            .map(
              (row) => MealSlotTableCompanion(
                id: Value(row.id),
                mealPlanId: Value(row.mealPlanId),
                name: Value(row.name),
                sortOrder: Value(row.sortOrder),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        dao.db.plannedMealTable,
        payload.plannedMeals
            .map(
              (row) => PlannedMealTableCompanion(
                id: Value(row.id),
                mealPlanId: Value(row.mealPlanId),
                mealSlotId: Value(row.mealSlotId),
                dayIndex: Value(row.dayIndex),
                dishId: Value(row.dishId),
              ),
            )
            .toList(),
      );
    });
  }
}
