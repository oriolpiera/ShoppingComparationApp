import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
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
  final l10n = context.l10n;
  final errors = validateMealPlanCopy(
    source: source,
    newStartDate: newStartDate,
  );
  if (errors.isNotEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          errors.map((error) => localizeAppMessage(l10n, error)).join(' '),
        ),
      ),
    );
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
          context.l10n.mealPlanCopiedTo(
            formatMealPlanDate(newStartDate, context.l10n),
          ),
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
      SnackBar(
        content: Text(context.l10n.couldNotCopyMealPlan),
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

  final l10n = context.l10n;
  final targets = allowedMealPlanExtensionTargets(source);
  if (targets.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.maxMealPlanDuration)),
    );
    return false;
  }

  final selectedTarget = await showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(context.l10n.extendMealPlan),
      children: [
        for (final target in targets)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, target),
            child: Text(
              context.l10n.extendToDays(target, target - source.durationDays),
            ),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          errors
              .map((error) => localizeAppMessage(context.l10n, error))
              .join(' '),
        ),
      ),
    );
    return false;
  }

  try {
    await mealPlanRepository.extendMealPlan(
      mealPlanId: planId,
      extensionDays: extensionDays,
    );
    if (!context.mounted) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.mealPlanExtendedToDays(selectedTarget)),
      ),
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
      SnackBar(
        content: Text(context.l10n.couldNotExtendMealPlan),
      ),
    );
    return false;
  }
}
