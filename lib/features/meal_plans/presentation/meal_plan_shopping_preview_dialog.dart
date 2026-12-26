import 'package:flutter/material.dart';

import '../../dishes/presentation/dish_presentation_helpers.dart';
import '../domain/shopping_generation/meal_plan_shopping_generator.dart';
import 'meal_plan_presentation_helpers.dart';

class MealPlanShoppingPreviewDialog extends StatelessWidget {
  const MealPlanShoppingPreviewDialog({super.key, required this.preview});

  final MealPlanShoppingPreview preview;

  @override
  Widget build(BuildContext context) {
    final items = preview.items;
    return AlertDialog(
      title: const Text('Generate shopping list'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (items.isEmpty)
                const Text(
                  'No shopping needs could be generated from this meal plan.',
                )
              else ...[
                const Text(
                  'These quantities will be added to your existing shopping '
                  'list:',
                ),
                const SizedBox(height: 8),
                for (final item in items) _buildItemRow(item),
              ],
              if (preview.warnings.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final warning in preview.warnings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_outlined, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(warning)),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: items.isEmpty ? null : () => Navigator.pop(context, true),
          child: const Text('Add to shopping list'),
        ),
      ],
    );
  }

  Widget _buildItemRow(MealPlanShoppingItem item) {
    final unit = formatShoppingUnitLabel(item.shoppingUnit);
    final requiredLabel =
        '${formatMealPlanQuantity(item.requiredQuantity)} $unit';
    final roundedUp = item.shoppingListQuantity != item.requiredQuantity;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(item.productFamilyName),
      subtitle:
          roundedUp ? Text('Adds ${item.shoppingListQuantity} $unit') : null,
      trailing: Text(requiredLabel),
    );
  }
}
