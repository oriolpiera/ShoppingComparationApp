import '../../../../core/localization/app_message.dart';
import '../entities/meal_plan.dart';

const supportedMealPlanDurations = [7, 14, 30];

List<AppMessage> validateMealPlan(MealPlan plan) {
  final errors = <AppMessage>[];

  if (plan.startDate == null) {
    errors.add(const AppMessage(AppMessageCode.mealPlanStartDateRequired));
  }

  if (!supportedMealPlanDurations.contains(plan.durationDays)) {
    errors.add(const AppMessage(AppMessageCode.mealPlanDurationInvalid));
  }

  if (plan.householdServings <= 0) {
    errors.add(
      const AppMessage(AppMessageCode.mealPlanHouseholdServingsPositive),
    );
  }

  if (plan.mealSlots.isEmpty) {
    errors.add(const AppMessage(AppMessageCode.mealPlanAtLeastOneSlot));
  }

  if (plan.mealSlots.any((slot) => slot.name.trim().isEmpty)) {
    errors.add(const AppMessage(AppMessageCode.mealPlanSlotNameRequired));
  }

  final normalizedSlotNames = plan.mealSlots
      .map((slot) => slot.name.trim().toLowerCase())
      .where((name) => name.isNotEmpty)
      .toList();
  if (normalizedSlotNames.toSet().length != normalizedSlotNames.length) {
    errors.add(const AppMessage(AppMessageCode.mealPlanSlotNamesUnique));
  }

  return errors;
}

bool isValidMealPlan(MealPlan plan) => validateMealPlan(plan).isEmpty;
