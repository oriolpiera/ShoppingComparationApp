import '../entities/meal_plan.dart';

abstract class MealPlanRepository {
  Future<List<MealPlan>> getMealPlans();

  Future<MealPlan?> getMealPlanById(int mealPlanId);

  Future<int> saveMealPlan(MealPlan plan);

  Future<int> copyMealPlan({
    required int sourceMealPlanId,
    required DateTime newStartDate,
  });

  Future<void> extendMealPlan({
    required int mealPlanId,
    required int extensionDays,
  });

  Future<void> deleteMealPlan(int mealPlanId);

  Future<void> assignPlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
    required int dishId,
  });

  Future<void> removePlannedMeal({
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
  });
}
