import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../dishes/presentation/dish_presentation_helpers.dart';
import '../domain/shopping_generation/meal_plan_shopping_generator.dart';
import 'meal_plan_presentation_helpers.dart';

class MealPlanShoppingPreviewDialog extends StatelessWidget {
  const MealPlanShoppingPreviewDialog({super.key, required this.preview});

  final MealPlanShoppingPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = preview.items;
    return AlertDialog(
      title: Text(l10n.generateShoppingList),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (items.isEmpty)
                Text(l10n.noShoppingNeedsGenerated)
              else ...[
                Text(l10n.quantitiesWillBeAdded),
                const SizedBox(height: 8),
                for (final item in items) _buildItemRow(l10n, item),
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
                        Expanded(
                          child: Text(localizeAppMessage(l10n, warning)),
                        ),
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
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: items.isEmpty ? null : () => Navigator.pop(context, true),
          child: Text(l10n.addToShoppingList),
        ),
      ],
    );
  }

  Widget _buildItemRow(AppLocalizations l10n, MealPlanShoppingItem item) {
    final unit = formatShoppingUnitLabel(item.shoppingUnit, l10n);
    final requiredLabel =
        '${formatMealPlanQuantity(item.requiredQuantity)} $unit';
    final roundedUp = item.shoppingListQuantity != item.requiredQuantity;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(item.productFamilyName),
      subtitle: roundedUp
          ? Text(l10n.addsShoppingQuantity(item.shoppingListQuantity, unit))
          : null,
      trailing: Text(requiredLabel),
    );
  }
}
