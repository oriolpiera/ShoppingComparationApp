import 'package:drift/drift.dart';

import '../../../../core/database/dao/persistence_dao.dart';
import '../../../../core/database/drift_database.dart';
import '../../domain/entities/meal_plan.dart';
import '../../domain/entities/meal_slot.dart';
import '../../domain/entities/planned_meal.dart';
import '../../domain/operations/meal_plan_copy_extend.dart';
import '../../domain/repositories/meal_plan_repository.dart';
import '../../domain/validation/meal_plan_validation.dart';

class DriftMealPlanRepository implements MealPlanRepository {
  final PersistenceDao dao;

  DriftMealPlanRepository(this.dao);

  @override
  Future<List<MealPlan>> getMealPlans() async {
    final planRows = await dao.getMealPlans();
    final slotRows = await dao.getMealSlots();
    final plannedMealRows = await dao.getPlannedMeals();

    final slotsByPlanId = <int, List<MealSlotTableData>>{};
    for (final row in slotRows) {
      slotsByPlanId.putIfAbsent(row.mealPlanId, () => []).add(row);
    }
    final mealsByPlanId = <int, List<PlannedMealTableData>>{};
    for (final row in plannedMealRows) {
      mealsByPlanId.putIfAbsent(row.mealPlanId, () => []).add(row);
    }

    return planRows
        .map(
          (row) => _toDomain(
            row,
            slotsByPlanId[row.id] ?? const [],
            mealsByPlanId[row.id] ?? const [],
          ),
        )
        .toList();
  }

  @override
  Future<MealPlan?> getMealPlanById(int mealPlanId) async {
    final planRow = await dao.getMealPlanById(mealPlanId);
    if (planRow == null) return null;
    final slotRows = await dao.getMealSlots(mealPlanId: mealPlanId);
    final plannedMealRows = await dao.getPlannedMeals(mealPlanId: mealPlanId);
    return _toDomain(planRow, slotRows, plannedMealRows);
  }

  @override
  Future<int> saveMealPlan(MealPlan plan) async {
    final errors = validateMealPlan(plan);
    if (errors.isNotEmpty) {
      throw ArgumentError(errors.join(' '));
    }
    final startDate = plan.startDate!;
    final normalizedStartDate =
        DateTime(startDate.year, startDate.month, startDate.day);

    return dao.db.transaction(() async {
      final int mealPlanId;
      if (plan.id == null) {
        mealPlanId = await dao.saveMealPlan(
          MealPlanTableCompanion(
            startDate: Value(normalizedStartDate),
            durationDays: Value(plan.durationDays),
            householdServings: Value(plan.householdServings),
            actiu: Value(plan.isActive),
          ),
        );
      } else {
        mealPlanId = plan.id!;
        await dao.saveMealPlan(
          MealPlanTableCompanion(
            id: Value(mealPlanId),
            startDate: Value(normalizedStartDate),
            durationDays: Value(plan.durationDays),
            householdServings: Value(plan.householdServings),
            actiu: Value(plan.isActive),
          ),
        );
      }

      final existingSlots = plan.id == null
          ? const <MealSlotTableData>[]
          : await dao.getMealSlots(mealPlanId: mealPlanId);
      final existingSlotIds = existingSlots.map((slot) => slot.id).toSet();
      final retainedSlotIds = <int>{};

      for (var index = 0; index < plan.mealSlots.length; index++) {
        final slot = plan.mealSlots[index];
        final existingSlotId =
            slot.id != null && existingSlotIds.contains(slot.id)
                ? slot.id
                : null;
        final insertedSlotId = await dao.saveMealSlot(
          MealSlotTableCompanion(
            id: existingSlotId == null
                ? const Value.absent()
                : Value(existingSlotId),
            mealPlanId: Value(mealPlanId),
            name: Value(slot.name.trim()),
            sortOrder: Value(index),
          ),
        );
        retainedSlotIds.add(existingSlotId ?? insertedSlotId);
      }

      for (final existingSlot in existingSlots) {
        if (retainedSlotIds.contains(existingSlot.id)) continue;
        await dao.deletePlannedMealsBySlotId(existingSlot.id);
        await dao.deleteMealSlotById(existingSlot.id);
      }

      await dao.deletePlannedMealsOutsideDuration(
        mealPlanId,
        plan.durationDays,
      );

      return mealPlanId;
    });
  }

  @override
  Future<int> copyMealPlan({
    required int sourceMealPlanId,
    required DateTime newStartDate,
  }) async {
    return dao.db.transaction(() async {
      final source = await getMealPlanById(sourceMealPlanId);
      if (source == null) {
        throw ArgumentError('Meal plan $sourceMealPlanId does not exist.');
      }
      final errors = validateMealPlanCopy(
        source: source,
        newStartDate: newStartDate,
      );
      if (errors.isNotEmpty) {
        throw ArgumentError(errors.join(' '));
      }

      final copy = buildCopiedMealPlan(
        source: source,
        newStartDate: newStartDate,
      );
      final newPlanId = await dao.saveMealPlan(
        MealPlanTableCompanion(
          startDate: Value(copy.plan.startDate!),
          durationDays: Value(copy.plan.durationDays),
          householdServings: Value(copy.plan.householdServings),
          actiu: const Value(true),
        ),
      );

      final newSlotIds = <int>[];
      for (final slot in copy.plan.mealSlots) {
        final slotId = await dao.saveMealSlot(
          MealSlotTableCompanion(
            mealPlanId: Value(newPlanId),
            name: Value(slot.name),
            sortOrder: Value(slot.sortOrder),
          ),
        );
        newSlotIds.add(slotId);
      }

      for (final plannedMeal in copy.plannedMeals) {
        await dao.savePlannedMeal(
          PlannedMealTableCompanion(
            mealPlanId: Value(newPlanId),
            mealSlotId: Value(newSlotIds[plannedMeal.mealSlotIndex]),
            dayIndex: Value(plannedMeal.dayIndex),
            dishId: Value(plannedMeal.dishId),
          ),
        );
      }

      return newPlanId;
    });
  }

  @override
  Future<void> extendMealPlan({
    required int mealPlanId,
    required int extensionDays,
  }) async {
    await dao.db.transaction(() async {
      final source = await getMealPlanById(mealPlanId);
      if (source == null) {
        throw ArgumentError('Meal plan $mealPlanId does not exist.');
      }
      final errors = validateMealPlanExtension(
        source: source,
        extensionDays: extensionDays,
      );
      if (errors.isNotEmpty) {
        throw ArgumentError(errors.join(' '));
      }

      final extended = buildExtendedMealPlan(
        source,
        extensionDays: extensionDays,
      );
      await dao.saveMealPlan(
        MealPlanTableCompanion(
          id: Value(mealPlanId),
          startDate: Value(extended.startDate!),
          durationDays: Value(extended.durationDays),
          householdServings: Value(extended.householdServings),
          actiu: Value(source.isActive),
        ),
      );
    });
  }

  @override
  Future<void> deleteMealPlan(int mealPlanId) async {
    await dao.setMealPlanActive(mealPlanId, false);
  }

  @override
  Future<void> assignPlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
    required int dishId,
  }) async {
    final planRow = await dao.getMealPlanById(mealPlanId);
    if (planRow == null) {
      throw ArgumentError('Meal plan $mealPlanId does not exist.');
    }
    if (dayIndex < 0 || dayIndex >= planRow.durationDays) {
      throw ArgumentError(
        'Day index $dayIndex is outside the meal plan duration.',
      );
    }
    final slotRows = await dao.getMealSlots(mealPlanId: mealPlanId);
    if (!slotRows.any((slot) => slot.id == mealSlotId)) {
      throw ArgumentError(
        'Meal slot $mealSlotId does not belong to meal plan $mealPlanId.',
      );
    }
    final dishRow = await dao.db.customSelect(
      'SELECT id FROM dish WHERE id = ? LIMIT 1;',
      variables: [Variable.withInt(dishId)],
    ).getSingleOrNull();
    if (dishRow == null) {
      throw ArgumentError('Dish $dishId does not exist.');
    }

    final existing = await dao.getPlannedMealBySlotAndDay(
      mealSlotId,
      dayIndex,
    );
    await dao.savePlannedMeal(
      PlannedMealTableCompanion(
        id: existing == null ? const Value.absent() : Value(existing.id),
        mealPlanId: Value(mealPlanId),
        mealSlotId: Value(mealSlotId),
        dayIndex: Value(dayIndex),
        dishId: Value(dishId),
      ),
    );
  }

  @override
  Future<void> removePlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
  }) async {
    final planRow = await dao.getMealPlanById(mealPlanId);
    if (planRow == null) {
      throw ArgumentError('Meal plan $mealPlanId does not exist.');
    }
    final slotRows = await dao.getMealSlots(mealPlanId: mealPlanId);
    if (!slotRows.any((slot) => slot.id == mealSlotId)) {
      throw ArgumentError(
        'Meal slot $mealSlotId does not belong to meal plan $mealPlanId.',
      );
    }
    await dao.deletePlannedMealBySlotAndDay(mealSlotId, dayIndex);
  }

  MealPlan _toDomain(
    MealPlanTableData row,
    List<MealSlotTableData> slotRows,
    List<PlannedMealTableData> plannedMealRows,
  ) {
    final sortedSlots = List<MealSlotTableData>.of(slotRows)
      ..sort((a, b) {
        final byOrder = a.sortOrder.compareTo(b.sortOrder);
        if (byOrder != 0) return byOrder;
        return a.id.compareTo(b.id);
      });
    final sortedMeals = List<PlannedMealTableData>.of(plannedMealRows)
      ..sort((a, b) {
        final byDay = a.dayIndex.compareTo(b.dayIndex);
        if (byDay != 0) return byDay;
        return a.mealSlotId.compareTo(b.mealSlotId);
      });

    return MealPlan(
      id: row.id,
      startDate: row.startDate,
      durationDays: row.durationDays,
      householdServings: row.householdServings,
      isActive: row.actiu,
      mealSlots: sortedSlots
          .map(
            (slot) => MealSlot(
              id: slot.id,
              name: slot.name,
              sortOrder: slot.sortOrder,
            ),
          )
          .toList(),
      plannedMeals: sortedMeals
          .map(
            (meal) => PlannedMeal(
              id: meal.id,
              dayIndex: meal.dayIndex,
              mealSlotId: meal.mealSlotId,
              dishId: meal.dishId,
            ),
          )
          .toList(),
    );
  }
}
