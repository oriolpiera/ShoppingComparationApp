// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Price Comparator';

  @override
  String get shoppingComparator => 'Shopping Comparator';

  @override
  String get home => 'Home';

  @override
  String get moreSection => 'More';

  @override
  String get openNavigationMenu => 'Open navigation menu';

  @override
  String get supermarkets => 'Supermarkets';

  @override
  String get productFamilies => 'Product families';

  @override
  String get dishes => 'Dishes';

  @override
  String get mealPlans => 'Meal plans';

  @override
  String get shoppingList => 'Shopping list';

  @override
  String get productItems => 'Product items';

  @override
  String get dataBackup => 'Data backup';

  @override
  String get products => 'Products';

  @override
  String errorWithMessage(String error) {
    return 'Error: $error';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get search => 'Search';

  @override
  String get name => 'Name';

  @override
  String get address => 'Address';

  @override
  String get quantity => 'Quantity';

  @override
  String get price => 'Price';

  @override
  String get supermarket => 'Supermarket';

  @override
  String get barcode => 'Barcode';

  @override
  String get unit => 'unit';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get select => 'Select';

  @override
  String get family => 'Family';

  @override
  String get productFamily => 'Product family';

  @override
  String get unitType => 'Unit type';

  @override
  String get unknownFamily => 'Unknown family';

  @override
  String get unknownSupermarket => 'Unknown supermarket';

  @override
  String get product => 'Product';

  @override
  String get brand => 'Brand';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get all => 'All';

  @override
  String get retry => 'Retry';

  @override
  String get noSupermarkets => 'No supermarkets';

  @override
  String get supermarketDeleted => 'Supermarket deleted';

  @override
  String get addSupermarket => 'Add supermarket';

  @override
  String get editSupermarket => 'Edit supermarket';

  @override
  String get supermarketDetails => 'Supermarket details';

  @override
  String get deleteSupermarketTitle => 'Delete supermarket?';

  @override
  String get deleteSupermarketBody =>
      'This will mark the supermarket as inactive.';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get noProductFamilies => 'No product families';

  @override
  String get productFamilyDeleted => 'Product family deleted';

  @override
  String get productFamilyAndItemsDeleted =>
      'Product family and active Product Items deleted';

  @override
  String get addProductFamily => 'Add product family';

  @override
  String get editProductFamily => 'Edit product family';

  @override
  String get shoppingUnit => 'Shopping unit';

  @override
  String get purchaseMode => 'Purchase mode';

  @override
  String get weighted => 'weighted';

  @override
  String get packaged => 'packaged';

  @override
  String get piece => 'piece';

  @override
  String familiesAddedToShoppingList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count families added to shopping list.',
      one: '1 family added to shopping list.',
    );
    return '$_temp0';
  }

  @override
  String familiesAlreadyOnShoppingList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count families already on shopping list and skipped.',
      one: '1 family already on shopping list and skipped.',
    );
    return '$_temp0';
  }

  @override
  String familiesAddedAndSkipped(int addedCount, int skippedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      addedCount,
      locale: localeName,
      other: '$addedCount families added,',
      one: '1 family added,',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skippedCount,
      locale: localeName,
      other: '$skippedCount families already on list.',
      one: '1 family already on list.',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get addFamilyToShoppingList => 'Add family to shopping list';

  @override
  String get deleteItemsTitle => 'Delete items?';

  @override
  String deleteItemsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count items from shopping list?',
      one: 'Delete 1 item from shopping list?',
    );
    return '$_temp0';
  }

  @override
  String get uncheck => 'Uncheck';

  @override
  String get uncheckItemsTitle => 'Uncheck items?';

  @override
  String uncheckItemsBody(String supermarket) {
    return 'Reset bought status for items in $supermarket?';
  }

  @override
  String get inactiveFamily => 'Inactive family';

  @override
  String get pendingBestProductItem => 'Pending best product item';

  @override
  String shoppingRowSubtitle(
    String name,
    String unitPrice,
    String estimatedCost,
  ) {
    return '$name · €/u $unitPrice · est. €$estimatedCost';
  }

  @override
  String get noShoppingItemsYet => 'No shopping items yet';

  @override
  String estimatedTotal(String total) {
    return 'Estimated total: €$total';
  }

  @override
  String get pendingInactive => 'Pending / inactive';

  @override
  String get enterBarcode => 'Enter barcode';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get noData => 'No data';

  @override
  String get noProducts => 'No products';

  @override
  String get productDeleted => 'Product deleted';

  @override
  String get fresh => 'Fresh';

  @override
  String get addFreshProduct => 'Add fresh product';

  @override
  String get addProduct => 'Add product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get freshProduct => 'Fresh product';

  @override
  String get freshProductSubtitle =>
      'No barcode required. New kg/L families use weighted semantics.';

  @override
  String get needAtLeastOneSupermarketFirst =>
      'Need at least one supermarket first';

  @override
  String get productDetails => 'Product details';

  @override
  String get pricePerQuantity => 'Price per quantity';

  @override
  String get dateAdded => 'Date added';

  @override
  String get currentPrice => 'Current price';

  @override
  String get onlyCurrentPrices => 'Only current prices';

  @override
  String get historical => 'Historical';

  @override
  String get deleteProductTitle => 'Delete product?';

  @override
  String get deleteProductBody => 'This will mark the product as inactive.';

  @override
  String get couldNotOpenOffPage => 'Could not open Open Food Facts page';

  @override
  String get editProductItem => 'Edit Product Item';

  @override
  String get addToShoppingList => 'Add to shopping list';

  @override
  String get addedToShoppingList => 'Added to shopping list';

  @override
  String get couldNotAddToShoppingList => 'Could not add to shopping list';

  @override
  String get productFamilyDetails => 'Product family details';

  @override
  String get currentActiveItemsCount => 'Current active items count';

  @override
  String get bestUnitPrice => 'Best unit price';

  @override
  String get productItemsComparison => 'Product Items comparison';

  @override
  String get noCurrentActiveProductItems => 'No current active Product Items';

  @override
  String get inactiveSupermarket => 'inactive supermarket';

  @override
  String get deleteProductFamilyTitle => 'Delete product family?';

  @override
  String deleteFamilyWithActiveItemsBody(int count) {
    return 'This family has $count active Product Items. Inactivating it may hide it from active family lists.';
  }

  @override
  String get chooseProductItemsAction => 'Choose Product Items action';

  @override
  String get chooseActiveItemsActionBody =>
      'Choose what to do with active Product Items.';

  @override
  String get keepActiveItems => 'Keep active items';

  @override
  String get inactivateAllActiveItems => 'Inactivate all active items';

  @override
  String get deleteFamilyBody =>
      'This will mark the product family as inactive.';

  @override
  String get suggestionsFrom3Chars => 'Suggestions from 3 chars';

  @override
  String priceDifferentCountry(String country) {
    return 'Price is from a different country ($country). Not pre-filling.';
  }

  @override
  String priceUnknownSupermarket(String store) {
    return 'Price is from an unknown supermarket ($store). Not pre-filling.';
  }

  @override
  String get needAtLeastOneActiveSupermarket =>
      'Need at least one active supermarket first.';

  @override
  String get offFound => 'Open Food Facts found:';

  @override
  String get suggestedFamily => 'Suggested family';

  @override
  String get priceOpenPrices => 'Price (OpenPrices)';

  @override
  String get fetchPriceOpenPrices => 'Get price from OpenPrices';

  @override
  String get noOpenPricesPriceFound => 'No OpenPrices price found.';

  @override
  String priceDifferentSupermarket(String store) {
    return 'Price is from another supermarket ($store). Not using it.';
  }

  @override
  String get couldNotSaveOpenPricesPrice =>
      'Could not save the OpenPrices price.';

  @override
  String barcodeMatches(String barcode) {
    return 'Barcode matches: $barcode';
  }

  @override
  String get createProductItem => 'Create Product Item';

  @override
  String get rescan => 'Re-scan';

  @override
  String get noCurrentItemsForBarcode =>
      'No current active Product Items for this barcode.';

  @override
  String matchSubtitle(
    String price,
    String quantity,
    String unit,
    String unitPrice,
  ) {
    return '€$price · $quantity $unit · $unitPrice €/$unit';
  }

  @override
  String get pleaseFillAllRequiredFields =>
      'Please fill in all required fields.';

  @override
  String get suggestedFromOffHelper =>
      'Suggested from Open Food Facts. Please confirm or edit.';

  @override
  String get noIngredients => 'No ingredients';

  @override
  String get addDish => 'Add dish';

  @override
  String get editDish => 'Edit dish';

  @override
  String get noDishesYet => 'No dishes yet';

  @override
  String dishSubtitle(int servings, String ingredients) {
    return 'Base servings: $servings · $ingredients';
  }

  @override
  String get deleteDishTitle => 'Delete dish?';

  @override
  String get deleteDishBody => 'This will mark the dish as inactive.';

  @override
  String get couldNotSaveDish => 'Could not save dish. Please try again.';

  @override
  String get couldNotDeleteDish => 'Could not delete dish. Please try again.';

  @override
  String get baseServings => 'Base servings';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get noIngredientsYet =>
      'No ingredients yet. Add at least one ingredient.';

  @override
  String get addIngredient => 'Add ingredient';

  @override
  String get selectProductFamily => 'Select product family';

  @override
  String get removeIngredient => 'Remove ingredient';

  @override
  String get familyNameRequired => 'Family name is required.';

  @override
  String get couldNotCreateProductFamily =>
      'Could not create product family. Please try again.';

  @override
  String missingShoppingUnitInFamily(String name) {
    return '$name (missing Shopping Unit)';
  }

  @override
  String get noActiveProductFamiliesYet => 'No active product families yet.';

  @override
  String get createNewFamily => 'Create new family';

  @override
  String get newFamilyName => 'New family name';

  @override
  String get createFamily => 'Create family';

  @override
  String get addMealPlan => 'Add meal plan';

  @override
  String get editMealPlan => 'Edit meal plan';

  @override
  String get couldNotLoadMealPlans =>
      'Could not load meal plans. Please try again.';

  @override
  String get noMealPlansYet => 'No meal plans yet';

  @override
  String mealPlanListTitle(int days) {
    return '$days-day meal plan';
  }

  @override
  String mealPlanListSubtitle(String date, int servings, String slots) {
    return 'Starts $date · Household servings: $servings · $slots';
  }

  @override
  String get mealPlanActions => 'Meal plan actions';

  @override
  String get copyPlan => 'Copy plan';

  @override
  String get extendPlan => 'Extend plan';

  @override
  String get mealPlan => 'Meal plan';

  @override
  String get copyMealPlan => 'Copy meal plan';

  @override
  String get extendMealPlan => 'Extend meal plan';

  @override
  String get couldNotLoadMealPlan =>
      'Could not load meal plan. Please try again.';

  @override
  String get mealPlanNotFound => 'Meal plan not found';

  @override
  String startsDate(String date) {
    return 'Starts $date';
  }

  @override
  String householdServingsLabel(int servings) {
    return 'Household servings: $servings';
  }

  @override
  String mealSlotsLabel(String slots) {
    return 'Meal slots: $slots';
  }

  @override
  String get generateShoppingList => 'Generate shopping list';

  @override
  String dayLabel(int day, String date) {
    return 'Day $day · $date';
  }

  @override
  String get noMeal => 'No meal';

  @override
  String get unknownDish => 'Unknown dish';

  @override
  String get removeDish => 'Remove dish';

  @override
  String get assignDish => 'Assign dish';

  @override
  String get noDishesYetAddFirst => 'No dishes yet. Add a dish first.';

  @override
  String get couldNotUpdateMealPlan =>
      'Could not update meal plan. Please try again.';

  @override
  String get couldNotCopyMealPlan =>
      'Could not copy meal plan. Please try again.';

  @override
  String get couldNotExtendMealPlan =>
      'Could not extend meal plan. Please try again.';

  @override
  String get couldNotGenerateShoppingList =>
      'Could not generate shopping list. Please try again.';

  @override
  String dishLabelWithScale(String name, String scale) {
    return '$name · ×$scale';
  }

  @override
  String get deleteMealPlanTitle => 'Delete meal plan?';

  @override
  String get deleteMealPlanBody => 'This will mark the meal plan as inactive.';

  @override
  String get couldNotSaveMealPlan =>
      'Could not save meal plan. Please try again.';

  @override
  String get couldNotDeleteMealPlan =>
      'Could not delete meal plan. Please try again.';

  @override
  String get selectStartDate => 'Select start date';

  @override
  String startDateWithDate(String date) {
    return 'Start date: $date';
  }

  @override
  String get duration => 'Duration';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get householdServings => 'Household servings';

  @override
  String get mealSlots => 'Meal slots';

  @override
  String get noMealSlotsYet => 'No meal slots yet. Add at least one meal slot.';

  @override
  String get addSlot => 'Add slot';

  @override
  String get mealSlotName => 'Meal slot name';

  @override
  String get removeMealSlot => 'Remove meal slot';

  @override
  String get defaultLunchSlot => 'Lunch';

  @override
  String get defaultDinnerSlot => 'Dinner';

  @override
  String mealPlanCopiedTo(String date) {
    return 'Meal plan copied to $date.';
  }

  @override
  String get maxMealPlanDuration =>
      'Meal plan is already at the maximum 30-day duration.';

  @override
  String extendToDays(int target, int extra) {
    return 'Extend to $target days (+$extra days)';
  }

  @override
  String mealPlanExtendedToDays(int days) {
    return 'Meal plan extended to $days days.';
  }

  @override
  String get noShoppingNeedsGenerated =>
      'No shopping needs could be generated from this meal plan.';

  @override
  String get quantitiesWillBeAdded =>
      'These quantities will be added to your existing shopping list:';

  @override
  String addsShoppingQuantity(int quantity, String unit) {
    return 'Adds $quantity $unit';
  }

  @override
  String get notSet => 'Not set';

  @override
  String get noMealSlotsSummary => 'No meal slots';

  @override
  String get backupExportDescription =>
      'Export your saved supermarkets, product families, products, price history, and shopping list as JSON. The backup is shared as a `.json` file you can save or send to another app.';

  @override
  String get shareBackupFile => 'Share backup file';

  @override
  String get copyJsonToClipboard => 'Copy JSON to clipboard';

  @override
  String get backupImportDescription =>
      'Pick a previously exported backup file from your device, or paste its contents below. Any file can be selected; the app validates the content and shows an error if it isn\'t a recognized backup. Importing replaces the backed-up supermarkets, product families, products, price history, and shopping list.';

  @override
  String get pickBackupFile => 'Pick backup file';

  @override
  String get orPasteJsonContents => 'Or paste the JSON contents:';

  @override
  String get backupJson => 'Backup JSON';

  @override
  String get importData => 'Import data';

  @override
  String get backupImportWarning =>
      'Warning: importing replaces the backed-up saved data in this app, including dishes. Legacy backups without dish data clear saved dishes. Other stored data not included in backups is kept as-is. This cannot be undone.';

  @override
  String get backupFileReadyToShare => 'Backup file ready to share';

  @override
  String get backupJsonCopied => 'Backup JSON copied to clipboard';

  @override
  String get pasteBackupBeforeImport => 'Paste a backup JSON before importing';

  @override
  String get backupImportedSuccessfully => 'Backup imported successfully';

  @override
  String get replaceCurrentDataTitle => 'Replace current data?';

  @override
  String get replaceCurrentDataBody =>
      'Importing a backup replaces the current supermarkets, product families, saved products, price history, shopping list, and dishes included in the backup file. Legacy backups without dish data clear saved dishes. Other stored data remains unchanged.';

  @override
  String get replaceData => 'Replace data';

  @override
  String invalidBackupFile(String message) {
    return 'Invalid backup file: $message';
  }

  @override
  String backupActionFailed(String error) {
    return 'Backup action failed: $error';
  }

  @override
  String get backupShareFailed =>
      'Could not share the backup file. Try again or use Copy JSON.';

  @override
  String get backupReadFailed =>
      'Could not read the selected backup file. Try again or paste the JSON manually.';

  @override
  String get validationWeightedModeIncompatibleWithPieceUnit =>
      'Weighted mode is incompatible with piece shopping unit.';

  @override
  String get validationPieceModeRequiresPieceUnit =>
      'Piece mode requires piece shopping unit.';

  @override
  String get validationPackageQuantityPositive =>
      'Package quantity must be greater than zero.';

  @override
  String get validationShoppingUnitIncompatibleWithPackageUnit =>
      'Shopping unit and package measurement unit are incompatible.';

  @override
  String get validationDishNameRequired => 'Dish name is required.';

  @override
  String get validationDishBaseServingsPositive =>
      'Base servings must be a positive whole number.';

  @override
  String get validationDishAtLeastOneIngredient =>
      'Add at least one ingredient.';

  @override
  String get validationDishSelectFamilyForEveryIngredient =>
      'Select a product family for every ingredient.';

  @override
  String get validationDishIngredientQuantityPositive =>
      'Ingredient quantity must be greater than zero.';

  @override
  String get validationDishSelectFamilyWithShoppingUnit =>
      'Select a product family with a Shopping Unit for every ingredient.';

  @override
  String get validationMealPlanStartDateRequired => 'Start date is required.';

  @override
  String get validationMealPlanDurationInvalid =>
      'Duration must be 7, 14, or 30 days.';

  @override
  String get validationMealPlanHouseholdServingsPositive =>
      'Household servings must be a positive whole number.';

  @override
  String get validationMealPlanAtLeastOneSlot => 'Add at least one meal slot.';

  @override
  String get validationMealPlanSlotNameRequired =>
      'Meal slot name is required.';

  @override
  String get validationMealPlanSlotNamesUnique =>
      'Meal slot names must be unique.';

  @override
  String get validationMealPlanExtensionMinimumDays =>
      'Extend a meal plan by at least 7 days.';

  @override
  String get warningShoppingPreviewHouseholdServingsPositive =>
      'Meal plan household servings must be greater than zero.';

  @override
  String warningShoppingPreviewMissingFamily(int familyId, String dishName) {
    return 'Skipped missing product family #$familyId used by $dishName.';
  }

  @override
  String warningShoppingPreviewInactiveFamily(String name) {
    return 'Skipped inactive product family \"$name\".';
  }

  @override
  String warningShoppingPreviewInactiveDish(String name) {
    return 'Skipped inactive dish \"$name\".';
  }

  @override
  String warningShoppingPreviewMissingDish(int dishId, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skipped missing dish #$dishId for $count planned meals.',
      one: 'Skipped missing dish #$dishId for 1 planned meal.',
    );
    return '$_temp0';
  }

  @override
  String warningShoppingPreviewInvalidDishServings(String name) {
    return 'Skipped dish \"$name\" with invalid base servings.';
  }

  @override
  String get scannedPriceBarcodeRequired => 'Barcode is required.';

  @override
  String get scannedPriceAlreadyCurrent =>
      'Price already current in this supermarket. No new price record created.';

  @override
  String get scannedPriceNewCurrent => 'New current price registered.';

  @override
  String get updateCurrentPrice => 'Update current price';

  @override
  String get priceMustBePositive => 'Price must be greater than zero.';

  @override
  String get priceRecordWillBeCreated =>
      'A new Price Record will be saved with the current date.';

  @override
  String get couldNotSavePrice => 'Could not save price. Please try again.';

  @override
  String get scanLabel => 'Scan shelf label';

  @override
  String get labelCaptureTitle => 'Shelf label';

  @override
  String get labelCaptureHint =>
      'Take a clear photo of the shelf label. Keep the text inside the frame and avoid glare.';

  @override
  String get takeLabelPhoto => 'Take photo';

  @override
  String get chooseLabelPhoto => 'Choose from gallery';

  @override
  String get labelProcessing => 'Reading label...';

  @override
  String get reviewLabelCapture => 'Review shelf label';

  @override
  String get labelScanUnsupported =>
      'Shelf label scanning is not available on this platform.';

  @override
  String get labelScanFailed => 'Could not read the shelf label. Try again.';

  @override
  String get labelSaveFailed => 'Could not save the product. Try again.';

  @override
  String get retakePhoto => 'Retake';

  @override
  String get recognizedText => 'Recognized text';

  @override
  String get noTextRecognized => 'No text recognized.';

  @override
  String get detectedPrices => 'Detected prices';

  @override
  String get labelPhoto => 'Shelf label photo';

  @override
  String printedUnitPriceSummary(String value) {
    return 'Printed unit price: $value';
  }

  @override
  String get labelWarningNoText =>
      'No text was recognized. Enter the fields manually or retake the photo.';

  @override
  String get labelWarningMissingName =>
      'No product name detected. Enter it manually.';

  @override
  String get labelWarningMissingPrice =>
      'No price detected. Enter it manually.';

  @override
  String get labelWarningAmbiguousPrice =>
      'Multiple prices detected. Check the price.';

  @override
  String get labelWarningMissingQuantity =>
      'No package quantity detected. Enter it manually.';

  @override
  String get labelWarningMultipack =>
      'Multipack detected. Enter the total package quantity.';

  @override
  String labelWarningUnitPriceMismatch(String value) {
    return 'Printed unit price ($value) differs from the calculated price per unit.';
  }
}
