import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../domain/entities/meal_plan.dart';
import '../domain/operations/meal_plan_copy_extend.dart';
import '../domain/repositories/meal_plan_repository.dart';
import 'meal_plan_presentation_helpers.dart';

Future<int?> promptAndCopyMealPlan({
  required BuildContext context,
  required MealPlanRepository mealPlanRepository,
  required MealPlan source,
}) async {
  final sourceId = source.id;
  if (sourceId == null) return null;

  final now = DateTime.now();
  final firstDate = DateTime(1900);
  final lastDate = DateTime(2200);
  var initialDate = source.startDate == null
      ? DateTime(now.year, now.month, now.day)
      : defaultCopyStartDate(source);
  if (initialDate.isBefore(firstDate)) {
    initialDate = firstDate;
  } else if (initialDate.isAfter(lastDate)) {
    initialDate = lastDate;
  }
  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  );
  if (picked == null || !context.mounted) return null;

  final newStartDate = mealPlanDateOnly(picked);
  final errors = validateMealPlanCopy(
    source: source,
    newStartDate: newStartDate,
  );
  if (errors.isNotEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errors.join(' '))));
    return null;
  }

  try {
    final copyId = await mealPlanRepository.copyMealPlan(
      sourceMealPlanId: sourceId,
      newStartDate: newStartDate,
    );
    if (!context.mounted) return copyId;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Meal plan copied to ${formatMealPlanDate(newStartDate)}.',
        ),
      ),
    );
    return copyId;
  } catch (error, stackTrace) {
    developer.log(
      'Failed to copy meal plan',
      name: 'meal_plans',
      error: error,
      stackTrace: stackTrace,
    );
    if (!context.mounted) return null;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not copy meal plan. Please try again.'),
      ),
    );
    return null;
  }
}

Future<bool> promptAndExtendMealPlan({
  required BuildContext context,
  required MealPlanRepository mealPlanRepository,
  required MealPlan source,
}) async {
  final planId = source.id;
  if (planId == null) return false;

  final targets = allowedMealPlanExtensionTargets(source);
  if (targets.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Meal plan is already at the maximum 30-day duration.'),
      ),
    );
    return false;
  }

  final selectedTarget = await showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Extend meal plan'),
      children: [
        for (final target in targets)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, target),
            child: Text(
              'Extend to $target days '
              '(+${target - source.durationDays} days)',
            ),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    ),
  );
  if (selectedTarget == null || !context.mounted) return false;

  final extensionDays = selectedTarget - source.durationDays;
  final errors = validateMealPlanExtension(
    source: source,
    extensionDays: extensionDays,
  );
  if (errors.isNotEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errors.join(' '))));
    return false;
  }

  try {
    await mealPlanRepository.extendMealPlan(
      mealPlanId: planId,
      extensionDays: extensionDays,
    );
    if (!context.mounted) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Meal plan extended to $selectedTarget days.')),
    );
    return true;
  } catch (error, stackTrace) {
    developer.log(
      'Failed to extend meal plan',
      name: 'meal_plans',
      error: error,
      stackTrace: stackTrace,
    );
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not extend meal plan. Please try again.'),
      ),
    );
    return false;
  }
}
