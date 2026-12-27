import 'package:flutter/widgets.dart';

import '../core/localization/app_message.dart';
import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// Supported locales in fallback order.
///
/// English must stay first so unsupported device languages resolve to English
/// instead of the alphabetically first generated locale.
const supportedAppLocales = <Locale>[Locale('en'), Locale('ca')];

/// Localization access that falls back to English when no delegate is
/// installed (for example, isolated widget tests that build a bare
/// `MaterialApp`).
extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      lookupAppLocalizations(const Locale('en'));
}

String localizeAppMessage(AppLocalizations l10n, AppMessage message) {
  switch (message.code) {
    case AppMessageCode.weightedModeIncompatibleWithPieceUnit:
      return l10n.validationWeightedModeIncompatibleWithPieceUnit;
    case AppMessageCode.pieceModeRequiresPieceUnit:
      return l10n.validationPieceModeRequiresPieceUnit;
    case AppMessageCode.packageQuantityPositive:
      return l10n.validationPackageQuantityPositive;
    case AppMessageCode.shoppingUnitIncompatibleWithPackageUnit:
      return l10n.validationShoppingUnitIncompatibleWithPackageUnit;
    case AppMessageCode.dishNameRequired:
      return l10n.validationDishNameRequired;
    case AppMessageCode.dishBaseServingsPositive:
      return l10n.validationDishBaseServingsPositive;
    case AppMessageCode.dishAtLeastOneIngredient:
      return l10n.validationDishAtLeastOneIngredient;
    case AppMessageCode.dishSelectFamilyForEveryIngredient:
      return l10n.validationDishSelectFamilyForEveryIngredient;
    case AppMessageCode.dishIngredientQuantityPositive:
      return l10n.validationDishIngredientQuantityPositive;
    case AppMessageCode.dishSelectFamilyWithShoppingUnit:
      return l10n.validationDishSelectFamilyWithShoppingUnit;
    case AppMessageCode.mealPlanStartDateRequired:
      return l10n.validationMealPlanStartDateRequired;
    case AppMessageCode.mealPlanDurationInvalid:
      return l10n.validationMealPlanDurationInvalid;
    case AppMessageCode.mealPlanHouseholdServingsPositive:
      return l10n.validationMealPlanHouseholdServingsPositive;
    case AppMessageCode.mealPlanAtLeastOneSlot:
      return l10n.validationMealPlanAtLeastOneSlot;
    case AppMessageCode.mealPlanSlotNameRequired:
      return l10n.validationMealPlanSlotNameRequired;
    case AppMessageCode.mealPlanSlotNamesUnique:
      return l10n.validationMealPlanSlotNamesUnique;
    case AppMessageCode.mealPlanExtensionMinimumDays:
      return l10n.validationMealPlanExtensionMinimumDays;
    case AppMessageCode.shoppingPreviewHouseholdServingsPositive:
      return l10n.warningShoppingPreviewHouseholdServingsPositive;
    case AppMessageCode.shoppingPreviewMissingFamily:
      return l10n.warningShoppingPreviewMissingFamily(
        message.args['familyId']! as int,
        message.args['dishName']! as String,
      );
    case AppMessageCode.shoppingPreviewInactiveFamily:
      return l10n.warningShoppingPreviewInactiveFamily(
        message.args['name']! as String,
      );
    case AppMessageCode.shoppingPreviewInactiveDish:
      return l10n.warningShoppingPreviewInactiveDish(
        message.args['name']! as String,
      );
    case AppMessageCode.shoppingPreviewMissingDish:
      return l10n.warningShoppingPreviewMissingDish(
        message.args['dishId']! as int,
        message.args['count']! as int,
      );
    case AppMessageCode.shoppingPreviewInvalidDishServings:
      return l10n.warningShoppingPreviewInvalidDishServings(
        message.args['name']! as String,
      );
    case AppMessageCode.scannedPriceBarcodeRequired:
      return l10n.scannedPriceBarcodeRequired;
    case AppMessageCode.scannedPriceAlreadyCurrent:
      return l10n.scannedPriceAlreadyCurrent;
    case AppMessageCode.scannedPriceNewCurrent:
      return l10n.scannedPriceNewCurrent;
    case AppMessageCode.backupShareFailed:
      return l10n.backupShareFailed;
    case AppMessageCode.backupImportReadFailed:
      return l10n.backupReadFailed;
  }
}
