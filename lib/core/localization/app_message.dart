/// Locale-independent codes for user-facing messages produced by domain,
/// data, and application layers.
///
/// Presentation code translates these codes with `AppLocalizations` so the
/// domain stays independent from Flutter UI and active locale.
enum AppMessageCode {
  weightedModeIncompatibleWithPieceUnit,
  pieceModeRequiresPieceUnit,
  packageQuantityPositive,
  shoppingUnitIncompatibleWithPackageUnit,
  dishNameRequired,
  dishBaseServingsPositive,
  dishAtLeastOneIngredient,
  dishSelectFamilyForEveryIngredient,
  dishIngredientQuantityPositive,
  dishSelectFamilyWithShoppingUnit,
  mealPlanStartDateRequired,
  mealPlanDurationInvalid,
  mealPlanHouseholdServingsPositive,
  mealPlanAtLeastOneSlot,
  mealPlanSlotNameRequired,
  mealPlanSlotNamesUnique,
  mealPlanExtensionMinimumDays,
  shoppingPreviewHouseholdServingsPositive,
  shoppingPreviewMissingFamily,
  shoppingPreviewInactiveFamily,
  shoppingPreviewInactiveDish,
  shoppingPreviewMissingDish,
  shoppingPreviewInvalidDishServings,
  scannedPriceBarcodeRequired,
  scannedPriceAlreadyCurrent,
  scannedPriceNewCurrent,
  backupShareFailed,
  backupImportReadFailed,
}

class AppMessage {
  const AppMessage(this.code, [this.args = const {}]);

  final AppMessageCode code;
  final Map<String, Object?> args;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppMessage || other.code != code) return false;
    if (other.args.length != args.length) return false;
    for (final entry in args.entries) {
      if (!other.args.containsKey(entry.key) ||
          other.args[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        code,
        Object.hashAllUnordered(
          args.entries.map((entry) => Object.hash(entry.key, entry.value)),
        ),
      );

  @override
  String toString() => args.isEmpty
      ? 'AppMessage(${code.name})'
      : 'AppMessage(${code.name}, $args)';
}
