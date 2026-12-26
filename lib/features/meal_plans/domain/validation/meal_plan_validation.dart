import '../entities/meal_plan.dart';

const supportedMealPlanDurations = [7, 14, 30];

List<String> validateMealPlan(MealPlan plan) {
  final errors = <String>[];

  if (plan.startDate == null) {
    errors.add('Start date is required.');
  }

  if (!supportedMealPlanDurations.contains(plan.durationDays)) {
    errors.add('Duration must be 7, 14, or 30 days.');
  }

  if (plan.householdServings <= 0) {
    errors.add('Household servings must be a positive whole number.');
  }

  if (plan.mealSlots.isEmpty) {
    errors.add('Add at least one meal slot.');
  }

  if (plan.mealSlots.any((slot) => slot.name.trim().isEmpty)) {
    errors.add('Meal slot name is required.');
  }

  final normalizedSlotNames = plan.mealSlots
      .map((slot) => slot.name.trim().toLowerCase())
      .where((name) => name.isNotEmpty)
      .toList();
  if (normalizedSlotNames.toSet().length != normalizedSlotNames.length) {
    errors.add('Meal slot names must be unique.');
  }

  return errors;
}

bool isValidMealPlan(MealPlan plan) => validateMealPlan(plan).isEmpty;
