import 'meal_slot.dart';
import 'planned_meal.dart';

class MealPlan {
  const MealPlan({
    this.id,
    this.startDate,
    required this.durationDays,
    required this.householdServings,
    this.isActive = true,
    this.mealSlots = const [],
    this.plannedMeals = const [],
  });

  final int? id;
  final DateTime? startDate;
  final int durationDays;
  final int householdServings;
  final bool isActive;
  final List<MealSlot> mealSlots;
  final List<PlannedMeal> plannedMeals;

  DateTime? dateForDay(int dayIndex) {
    final start = startDate;
    if (start == null || dayIndex < 0 || dayIndex >= durationDays) {
      return null;
    }
    return DateTime(start.year, start.month, start.day + dayIndex);
  }

  MealSlot? slotById(int mealSlotId) {
    for (final slot in mealSlots) {
      if (slot.id == mealSlotId) return slot;
    }
    return null;
  }

  PlannedMeal? plannedMealFor(
      {required int dayIndex, required int mealSlotId}) {
    for (final plannedMeal in plannedMeals) {
      if (plannedMeal.dayIndex == dayIndex &&
          plannedMeal.mealSlotId == mealSlotId) {
        return plannedMeal;
      }
    }
    return null;
  }
}
