import 'package:drift/drift.dart';

import '../drift_database.dart';

class PersistenceDao {
  final AppDriftDatabase db;

  PersistenceDao(this.db);

  Future<List<SupermarketTableData>> getSupermarkets({
    bool onlyActive = true,
  }) {
    final query = db.select(db.supermarketTable)
      ..orderBy([(t) => OrderingTerm.asc(t.nom)]);

    if (onlyActive) {
      query.where((t) => t.actiu.equals(true));
    }

    return query.get();
  }

  Future<int> saveSupermarket(SupermarketTableCompanion companion) {
    return db.into(db.supermarketTable).insertOnConflictUpdate(companion);
  }

  Future<List<ProductFamilyTableData>> getProductFamilies({
    bool onlyActive = true,
  }) {
    final query = db.select(db.productFamilyTable)
      ..orderBy([(t) => OrderingTerm.asc(t.nom)]);

    if (onlyActive) {
      query.where((t) => t.actiu.equals(true));
    }

    return query.get();
  }

  Future<int> saveProductFamily(ProductFamilyTableCompanion companion) {
    return db.into(db.productFamilyTable).insertOnConflictUpdate(companion);
  }

  Future<List<ProductItemTableData>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) {
    final query = db.select(db.productItemTable)
      ..orderBy([(t) => OrderingTerm.desc(t.dateAdded)]);

    if (productFamilyId != null) {
      query.where((t) => t.productFamilyId.equals(productFamilyId));
    }
    if (supermarketId != null) {
      query.where((t) => t.supermarketId.equals(supermarketId));
    }
    if (onlyCurrentPrice) {
      query.where((t) => t.isCurrentPrice.equals(true));
    }

    return query.get();
  }

  Future<int> saveProductItem(ProductItemTableCompanion companion) {
    return db.into(db.productItemTable).insertOnConflictUpdate(companion);
  }

  Future<List<ExternalStoreMappingTableData>> getExternalStoreMappings() {
    return (db.select(db.externalStoreMappingTable)
          ..orderBy([(t) => OrderingTerm.asc(t.externalStoreName)]))
        .get();
  }

  Future<int> saveExternalStoreMapping(
    ExternalStoreMappingTableCompanion companion,
  ) {
    return db
        .into(db.externalStoreMappingTable)
        .insertOnConflictUpdate(companion);
  }

  Future<ExternalStoreMappingTableData?> getExternalStoreMappingByExternalId(
    String externalStoreId,
  ) {
    return (db.select(db.externalStoreMappingTable)
          ..where((t) => t.externalStoreId.equals(externalStoreId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<ExternalPriceObservationTableData>>
      getExternalPriceObservations() {
    return (db.select(db.externalPriceObservationTable)
          ..orderBy([(t) => OrderingTerm.desc(t.observedAt)]))
        .get();
  }

  Future<ExternalPriceObservationTableData?> getExternalPriceObservationById(
    int observationId,
  ) {
    return (db.select(db.externalPriceObservationTable)
          ..where((t) => t.id.equals(observationId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<ExternalPriceObservationTableData?>
      getExternalPriceObservationByOpenPricesId(
    String openPricesId,
  ) {
    return (db.select(db.externalPriceObservationTable)
          ..where((t) => t.openPricesId.equals(openPricesId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> saveExternalPriceObservation(
    ExternalPriceObservationTableCompanion companion,
  ) {
    return db
        .into(db.externalPriceObservationTable)
        .insertOnConflictUpdate(companion);
  }

  Future<List<ProductItemTableData>> getCurrentActiveItemsByBarcode(
      String barcode) {
    final query = db.select(db.productItemTable)
      ..where(
        (t) =>
            t.barcode.equals(barcode) &
            t.isCurrentPrice.equals(true) &
            t.actiu.equals(true),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.dateAdded)]);
    return query.get();
  }

  Future<List<ShoppingListTableData>> getShoppingList() {
    return db.select(db.shoppingListTable).get();
  }

  Future<int> saveShoppingListEntry(ShoppingListTableCompanion companion) {
    return db.into(db.shoppingListTable).insertOnConflictUpdate(companion);
  }

  Future<ShoppingListTableData?> getShoppingListEntryByFamily(int familyId) {
    return (db.select(db.shoppingListTable)
          ..where((t) => t.productFamilyId.equals(familyId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> deleteShoppingListEntriesByIds(List<int> ids) async {
    if (ids.isEmpty) return;
    await (db.delete(db.shoppingListTable)..where((t) => t.id.isIn(ids))).go();
  }

  Future<List<DishTableData>> getDishes() {
    return (db.select(db.dishTable)..orderBy([(t) => OrderingTerm.asc(t.nom)]))
        .get();
  }

  Future<int> saveDish(DishTableCompanion companion) {
    return db.into(db.dishTable).insertOnConflictUpdate(companion);
  }

  Future<void> setDishActive(int dishId, bool isActive) async {
    await (db.update(db.dishTable)..where((t) => t.id.equals(dishId))).write(
      DishTableCompanion(actiu: Value(isActive)),
    );
  }

  Future<List<DishIngredientTableData>> getDishIngredients({int? dishId}) {
    final query = db.select(db.dishIngredientTable)
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    if (dishId != null) {
      query.where((t) => t.dishId.equals(dishId));
    }
    return query.get();
  }

  Future<int> saveDishIngredient(DishIngredientTableCompanion companion) {
    return db.into(db.dishIngredientTable).insertOnConflictUpdate(companion);
  }

  Future<void> deleteDishIngredientsByDishId(int dishId) async {
    await (db.delete(db.dishIngredientTable)
          ..where((t) => t.dishId.equals(dishId)))
        .go();
  }

  Future<void> deleteDishById(int dishId) async {
    await (db.delete(db.dishTable)..where((t) => t.id.equals(dishId))).go();
  }

  Future<List<MealPlanTableData>> getMealPlans() {
    return (db.select(db.mealPlanTable)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<MealPlanTableData?> getMealPlanById(int mealPlanId) {
    return (db.select(db.mealPlanTable)
          ..where((t) => t.id.equals(mealPlanId))
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> saveMealPlan(MealPlanTableCompanion companion) {
    return db.into(db.mealPlanTable).insertOnConflictUpdate(companion);
  }

  Future<void> setMealPlanActive(int mealPlanId, bool isActive) async {
    await (db.update(db.mealPlanTable)..where((t) => t.id.equals(mealPlanId)))
        .write(MealPlanTableCompanion(actiu: Value(isActive)));
  }

  Future<void> deleteMealPlanById(int mealPlanId) async {
    await (db.delete(db.mealPlanTable)..where((t) => t.id.equals(mealPlanId)))
        .go();
  }

  Future<List<MealSlotTableData>> getMealSlots({int? mealPlanId}) {
    final query = db.select(db.mealSlotTable)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.id),
      ]);
    if (mealPlanId != null) {
      query.where((t) => t.mealPlanId.equals(mealPlanId));
    }
    return query.get();
  }

  Future<int> saveMealSlot(MealSlotTableCompanion companion) {
    return db.into(db.mealSlotTable).insertOnConflictUpdate(companion);
  }

  Future<void> deleteMealSlotById(int mealSlotId) async {
    await (db.delete(db.mealSlotTable)..where((t) => t.id.equals(mealSlotId)))
        .go();
  }

  Future<void> deleteMealSlotsByMealPlanId(int mealPlanId) async {
    await (db.delete(db.mealSlotTable)
          ..where((t) => t.mealPlanId.equals(mealPlanId)))
        .go();
  }

  Future<List<PlannedMealTableData>> getPlannedMeals({
    int? mealPlanId,
    int? mealSlotId,
  }) {
    final query = db.select(db.plannedMealTable)
      ..orderBy([
        (t) => OrderingTerm.asc(t.dayIndex),
        (t) => OrderingTerm.asc(t.mealSlotId),
      ]);
    if (mealPlanId != null) {
      query.where((t) => t.mealPlanId.equals(mealPlanId));
    }
    if (mealSlotId != null) {
      query.where((t) => t.mealSlotId.equals(mealSlotId));
    }
    return query.get();
  }

  Future<PlannedMealTableData?> getPlannedMealBySlotAndDay(
    int mealSlotId,
    int dayIndex,
  ) {
    return (db.select(db.plannedMealTable)
          ..where(
            (t) =>
                t.mealSlotId.equals(mealSlotId) & t.dayIndex.equals(dayIndex),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> savePlannedMeal(PlannedMealTableCompanion companion) {
    return db.into(db.plannedMealTable).insertOnConflictUpdate(companion);
  }

  Future<void> deletePlannedMealBySlotAndDay(
    int mealSlotId,
    int dayIndex,
  ) async {
    await (db.delete(db.plannedMealTable)
          ..where(
            (t) =>
                t.mealSlotId.equals(mealSlotId) & t.dayIndex.equals(dayIndex),
          ))
        .go();
  }

  Future<void> deletePlannedMealsBySlotId(int mealSlotId) async {
    await (db.delete(db.plannedMealTable)
          ..where((t) => t.mealSlotId.equals(mealSlotId)))
        .go();
  }

  Future<void> deletePlannedMealsByMealPlanId(int mealPlanId) async {
    await (db.delete(db.plannedMealTable)
          ..where((t) => t.mealPlanId.equals(mealPlanId)))
        .go();
  }

  Future<void> deletePlannedMealsByDishId(int dishId) async {
    await (db.delete(db.plannedMealTable)
          ..where((t) => t.dishId.equals(dishId)))
        .go();
  }

  Future<void> deletePlannedMealsOutsideDuration(
    int mealPlanId,
    int durationDays,
  ) async {
    await (db.delete(db.plannedMealTable)
          ..where(
            (t) =>
                t.mealPlanId.equals(mealPlanId) &
                t.dayIndex.isBiggerOrEqualValue(durationDays),
          ))
        .go();
  }
}
