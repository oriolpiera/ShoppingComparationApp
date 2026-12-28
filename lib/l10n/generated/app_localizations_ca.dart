// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'Comparador de preus';

  @override
  String get shoppingComparator => 'Comparador de la compra';

  @override
  String get home => 'Inici';

  @override
  String get moreSection => 'Més';

  @override
  String get openNavigationMenu => 'Obre el menú de navegació';

  @override
  String get supermarkets => 'Supermercats';

  @override
  String get productFamilies => 'Famílies de productes';

  @override
  String get dishes => 'Plats';

  @override
  String get mealPlans => 'Plans de menjars';

  @override
  String get shoppingList => 'Llista de la compra';

  @override
  String get productItems => 'Productes';

  @override
  String get dataBackup => 'Còpia de seguretat';

  @override
  String get products => 'Productes';

  @override
  String errorWithMessage(String error) {
    return 'Error: $error';
  }

  @override
  String get cancel => 'Cancel·la';

  @override
  String get save => 'Desa';

  @override
  String get delete => 'Elimina';

  @override
  String get add => 'Afegeix';

  @override
  String get search => 'Cerca';

  @override
  String get name => 'Nom';

  @override
  String get address => 'Adreça';

  @override
  String get quantity => 'Quantitat';

  @override
  String get price => 'Preu';

  @override
  String get supermarket => 'Supermercat';

  @override
  String get barcode => 'Codi de barres';

  @override
  String get unit => 'unitat';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get select => 'Selecciona';

  @override
  String get family => 'Família';

  @override
  String get productFamily => 'Família de productes';

  @override
  String get unitType => 'Tipus d\'unitat';

  @override
  String get unknownFamily => 'Família desconeguda';

  @override
  String get unknownSupermarket => 'Supermercat desconegut';

  @override
  String get product => 'Producte';

  @override
  String get brand => 'Marca';

  @override
  String get active => 'Actiu';

  @override
  String get inactive => 'Inactiu';

  @override
  String get all => 'Tots';

  @override
  String get retry => 'Torna-ho a provar';

  @override
  String get noSupermarkets => 'No hi ha supermercats';

  @override
  String get supermarketDeleted => 'Supermercat eliminat';

  @override
  String get addSupermarket => 'Afegeix un supermercat';

  @override
  String get editSupermarket => 'Edita el supermercat';

  @override
  String get supermarketDetails => 'Detalls del supermercat';

  @override
  String get deleteSupermarketTitle => 'Eliminar el supermercat?';

  @override
  String get deleteSupermarketBody =>
      'Això marcarà el supermercat com a inactiu.';

  @override
  String selectedCount(int count) {
    return '$count seleccionats';
  }

  @override
  String get noProductFamilies => 'No hi ha famílies de productes';

  @override
  String get productFamilyDeleted => 'Família de productes eliminada';

  @override
  String get productFamilyAndItemsDeleted =>
      'Família de productes i productes actius eliminats';

  @override
  String get addProductFamily => 'Afegeix una família de productes';

  @override
  String get editProductFamily => 'Edita la família de productes';

  @override
  String get shoppingUnit => 'Unitat de compra';

  @override
  String get purchaseMode => 'Mode de compra';

  @override
  String get weighted => 'pesat';

  @override
  String get packaged => 'envasat';

  @override
  String get piece => 'peça';

  @override
  String familiesAddedToShoppingList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S\'han afegit $count famílies a la llista de la compra.',
      one: 'S\'ha afegit 1 família a la llista de la compra.',
    );
    return '$_temp0';
  }

  @override
  String familiesAlreadyOnShoppingList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count famílies ja eren a la llista de la compra i s\'han omès.',
      one: '1 família ja era a la llista de la compra i s\'ha omès.',
    );
    return '$_temp0';
  }

  @override
  String familiesAddedAndSkipped(int addedCount, int skippedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      addedCount,
      locale: localeName,
      other: 'S\'han afegit $addedCount famílies,',
      one: 'S\'ha afegit 1 família,',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skippedCount,
      locale: localeName,
      other: '$skippedCount famílies ja eren a la llista.',
      one: '1 família ja era a la llista.',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get addFamilyToShoppingList =>
      'Afegeix una família a la llista de la compra';

  @override
  String get deleteItemsTitle => 'Eliminar els elements?';

  @override
  String deleteItemsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminar $count elements de la llista de la compra?',
      one: 'Eliminar 1 element de la llista de la compra?',
    );
    return '$_temp0';
  }

  @override
  String get uncheck => 'Desmarca';

  @override
  String get uncheckItemsTitle => 'Desmarcar els elements?';

  @override
  String uncheckItemsBody(String supermarket) {
    return 'Restablir l\'estat de comprat dels elements de $supermarket?';
  }

  @override
  String get inactiveFamily => 'Família inactiva';

  @override
  String get pendingBestProductItem => 'Pendent del millor producte';

  @override
  String shoppingRowSubtitle(
    String name,
    String unitPrice,
    String estimatedCost,
  ) {
    return '$name · €/u $unitPrice · est. €$estimatedCost';
  }

  @override
  String get noShoppingItemsYet =>
      'Encara no hi ha elements a la llista de la compra';

  @override
  String estimatedTotal(String total) {
    return 'Total estimat: €$total';
  }

  @override
  String get pendingInactive => 'Pendents / inactius';

  @override
  String get enterBarcode => 'Introdueix el codi de barres';

  @override
  String get scanBarcode => 'Escaneja el codi de barres';

  @override
  String get noData => 'No hi ha dades';

  @override
  String get noProducts => 'No hi ha productes';

  @override
  String get productDeleted => 'Producte eliminat';

  @override
  String get fresh => 'Fresc';

  @override
  String get addFreshProduct => 'Afegeix un producte fresc';

  @override
  String get addProduct => 'Afegeix un producte';

  @override
  String get editProduct => 'Edita el producte';

  @override
  String get freshProduct => 'Producte fresc';

  @override
  String get freshProductSubtitle =>
      'No cal codi de barres. Les famílies noves en kg/L fan servir el mode de pes.';

  @override
  String get needAtLeastOneSupermarketFirst =>
      'Primer cal com a mínim un supermercat';

  @override
  String get productDetails => 'Detalls del producte';

  @override
  String get pricePerQuantity => 'Preu per quantitat';

  @override
  String get dateAdded => 'Data d\'alta';

  @override
  String get currentPrice => 'Preu actual';

  @override
  String get onlyCurrentPrices => 'Només preus actuals';

  @override
  String get historical => 'Històric';

  @override
  String get deleteProductTitle => 'Eliminar el producte?';

  @override
  String get deleteProductBody => 'Això marcarà el producte com a inactiu.';

  @override
  String get couldNotOpenOffPage =>
      'No s\'ha pogut obrir la pàgina d\'Open Food Facts';

  @override
  String get editProductItem => 'Edita el producte';

  @override
  String get addToShoppingList => 'Afegeix a la llista de la compra';

  @override
  String get addedToShoppingList => 'Afegit a la llista de la compra';

  @override
  String get couldNotAddToShoppingList =>
      'No s\'ha pogut afegir a la llista de la compra';

  @override
  String get productFamilyDetails => 'Detalls de la família de productes';

  @override
  String get currentActiveItemsCount => 'Nombre de productes actius actuals';

  @override
  String get bestUnitPrice => 'Millor preu unitari';

  @override
  String get productItemsComparison => 'Comparació de productes';

  @override
  String get noCurrentActiveProductItems => 'No hi ha productes actius actuals';

  @override
  String get inactiveSupermarket => 'supermercat inactiu';

  @override
  String get deleteProductFamilyTitle => 'Eliminar la família de productes?';

  @override
  String deleteFamilyWithActiveItemsBody(int count) {
    return 'Aquesta família té $count productes actius. Si la inactives, pot desaparèixer de les llistes de famílies actives.';
  }

  @override
  String get chooseProductItemsAction => 'Tria l\'acció per als productes';

  @override
  String get chooseActiveItemsActionBody =>
      'Tria què vols fer amb els productes actius.';

  @override
  String get keepActiveItems => 'Mantén els productes actius';

  @override
  String get inactivateAllActiveItems => 'Inactiva tots els productes actius';

  @override
  String get deleteFamilyBody =>
      'Això marcarà la família de productes com a inactiva.';

  @override
  String get suggestionsFrom3Chars => 'Suggeriments a partir de 3 caràcters';

  @override
  String priceDifferentCountry(String country) {
    return 'El preu és d\'un altre país ($country). No es preomplirà.';
  }

  @override
  String priceUnknownSupermarket(String store) {
    return 'El preu és d\'un supermercat desconegut ($store). No es preomplirà.';
  }

  @override
  String get needAtLeastOneActiveSupermarket =>
      'Primer cal com a mínim un supermercat actiu.';

  @override
  String get offFound => 'Open Food Facts ha trobat:';

  @override
  String get suggestedFamily => 'Família suggerida';

  @override
  String get priceOpenPrices => 'Preu (OpenPrices)';

  @override
  String get fetchPriceOpenPrices => 'Obtén el preu d\'OpenPrices';

  @override
  String get noOpenPricesPriceFound => 'No s\'ha trobat cap preu a OpenPrices.';

  @override
  String priceDifferentSupermarket(String store) {
    return 'El preu és d\'un altre supermercat ($store). No es farà servir.';
  }

  @override
  String get couldNotSaveOpenPricesPrice =>
      'No s\'ha pogut desar el preu d\'OpenPrices.';

  @override
  String barcodeMatches(String barcode) {
    return 'Coincidències del codi de barres: $barcode';
  }

  @override
  String get createProductItem => 'Crea un producte';

  @override
  String get rescan => 'Torna a escanejar';

  @override
  String get noCurrentItemsForBarcode =>
      'No hi ha productes actius actuals per a aquest codi de barres.';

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
      'Introdueix tots els camps obligatoris.';

  @override
  String get suggestedFromOffHelper =>
      'Suggeriment d\'Open Food Facts. Confirma-ho o edita-ho.';

  @override
  String get noIngredients => 'Sense ingredients';

  @override
  String get addDish => 'Afegeix un plat';

  @override
  String get editDish => 'Edita el plat';

  @override
  String get noDishesYet => 'Encara no hi ha plats';

  @override
  String dishSubtitle(int servings, String ingredients) {
    return 'Racions base: $servings · $ingredients';
  }

  @override
  String get deleteDishTitle => 'Eliminar el plat?';

  @override
  String get deleteDishBody => 'Això marcarà el plat com a inactiu.';

  @override
  String get couldNotSaveDish =>
      'No s\'ha pogut desar el plat. Torna-ho a provar.';

  @override
  String get couldNotDeleteDish =>
      'No s\'ha pogut eliminar el plat. Torna-ho a provar.';

  @override
  String get baseServings => 'Racions base';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get noIngredientsYet =>
      'Encara no hi ha ingredients. Afegeix-ne com a mínim un.';

  @override
  String get addIngredient => 'Afegeix un ingredient';

  @override
  String get selectProductFamily => 'Selecciona una família de productes';

  @override
  String get removeIngredient => 'Elimina l\'ingredient';

  @override
  String get familyNameRequired => 'El nom de la família és obligatori.';

  @override
  String get couldNotCreateProductFamily =>
      'No s\'ha pogut crear la família de productes. Torna-ho a provar.';

  @override
  String missingShoppingUnitInFamily(String name) {
    return '$name (sense unitat de compra)';
  }

  @override
  String get noActiveProductFamiliesYet =>
      'Encara no hi ha famílies de productes actives.';

  @override
  String get createNewFamily => 'Crea una família nova';

  @override
  String get newFamilyName => 'Nom de la família nova';

  @override
  String get createFamily => 'Crea la família';

  @override
  String get addMealPlan => 'Afegeix un pla de menjars';

  @override
  String get editMealPlan => 'Edita el pla de menjars';

  @override
  String get couldNotLoadMealPlans =>
      'No s\'han pogut carregar els plans de menjars. Torna-ho a provar.';

  @override
  String get noMealPlansYet => 'Encara no hi ha plans de menjars';

  @override
  String mealPlanListTitle(int days) {
    return 'Pla de menjars de $days dies';
  }

  @override
  String mealPlanListSubtitle(String date, int servings, String slots) {
    return 'Comença el $date · Racions per a la llar: $servings · $slots';
  }

  @override
  String get mealPlanActions => 'Accions del pla de menjars';

  @override
  String get copyPlan => 'Copia el pla';

  @override
  String get extendPlan => 'Amplia el pla';

  @override
  String get mealPlan => 'Pla de menjars';

  @override
  String get copyMealPlan => 'Copia el pla de menjars';

  @override
  String get extendMealPlan => 'Amplia el pla de menjars';

  @override
  String get couldNotLoadMealPlan =>
      'No s\'ha pogut carregar el pla de menjars. Torna-ho a provar.';

  @override
  String get mealPlanNotFound => 'No s\'ha trobat el pla de menjars';

  @override
  String startsDate(String date) {
    return 'Comença el $date';
  }

  @override
  String householdServingsLabel(int servings) {
    return 'Racions per a la llar: $servings';
  }

  @override
  String mealSlotsLabel(String slots) {
    return 'Franges d\'àpat: $slots';
  }

  @override
  String get generateShoppingList => 'Genera la llista de la compra';

  @override
  String dayLabel(int day, String date) {
    return 'Dia $day · $date';
  }

  @override
  String get noMeal => 'Sense menjar';

  @override
  String get unknownDish => 'Plat desconegut';

  @override
  String get removeDish => 'Elimina el plat';

  @override
  String get assignDish => 'Assigna un plat';

  @override
  String get noDishesYetAddFirst =>
      'Encara no hi ha plats. Afegeix-ne un primer.';

  @override
  String get couldNotUpdateMealPlan =>
      'No s\'ha pogut actualitzar el pla de menjars. Torna-ho a provar.';

  @override
  String get couldNotCopyMealPlan =>
      'No s\'ha pogut copiar el pla de menjars. Torna-ho a provar.';

  @override
  String get couldNotExtendMealPlan =>
      'No s\'ha pogut ampliar el pla de menjars. Torna-ho a provar.';

  @override
  String get couldNotGenerateShoppingList =>
      'No s\'ha pogut generar la llista de la compra. Torna-ho a provar.';

  @override
  String dishLabelWithScale(String name, String scale) {
    return '$name · ×$scale';
  }

  @override
  String get deleteMealPlanTitle => 'Eliminar el pla de menjars?';

  @override
  String get deleteMealPlanBody =>
      'Això marcarà el pla de menjars com a inactiu.';

  @override
  String get couldNotSaveMealPlan =>
      'No s\'ha pogut desar el pla de menjars. Torna-ho a provar.';

  @override
  String get couldNotDeleteMealPlan =>
      'No s\'ha pogut eliminar el pla de menjars. Torna-ho a provar.';

  @override
  String get selectStartDate => 'Selecciona la data d\'inici';

  @override
  String startDateWithDate(String date) {
    return 'Data d\'inici: $date';
  }

  @override
  String get duration => 'Durada';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get householdServings => 'Racions per a la llar';

  @override
  String get mealSlots => 'Franges d\'àpat';

  @override
  String get noMealSlotsYet =>
      'Encara no hi ha franges d\'àpat. Afegeix-ne com a mínim una.';

  @override
  String get addSlot => 'Afegeix una franja';

  @override
  String get mealSlotName => 'Nom de la franja d\'àpat';

  @override
  String get removeMealSlot => 'Elimina la franja d\'àpat';

  @override
  String get defaultLunchSlot => 'Dinar';

  @override
  String get defaultDinnerSlot => 'Sopar';

  @override
  String mealPlanCopiedTo(String date) {
    return 'Pla de menjars copiat a $date.';
  }

  @override
  String get maxMealPlanDuration =>
      'El pla de menjars ja té la durada màxima de 30 dies.';

  @override
  String extendToDays(int target, int extra) {
    return 'Amplia fins a $target dies (+$extra dies)';
  }

  @override
  String mealPlanExtendedToDays(int days) {
    return 'Pla de menjars ampliat a $days dies.';
  }

  @override
  String get noShoppingNeedsGenerated =>
      'No s\'han pogut generar necessitats de compra a partir d\'aquest pla de menjars.';

  @override
  String get quantitiesWillBeAdded =>
      'Aquestes quantitats s\'afegiran a la teva llista de la compra actual:';

  @override
  String addsShoppingQuantity(int quantity, String unit) {
    return 'Afegeix $quantity $unit';
  }

  @override
  String get notSet => 'No establert';

  @override
  String get noMealSlotsSummary => 'Sense franges d\'àpat';

  @override
  String get backupExportDescription =>
      'Exporta els supermercats, les famílies de productes, els productes, l\'historial de preus i la llista de la compra desats en format JSON. La còpia de seguretat es comparteix com a fitxer `.json` que pots desar o enviar a una altra aplicació.';

  @override
  String get shareBackupFile => 'Comparteix el fitxer de còpia de seguretat';

  @override
  String get copyJsonToClipboard => 'Copia el JSON al porta-retalls';

  @override
  String get backupImportDescription =>
      'Tria un fitxer de còpia de seguretat exportat anteriorment del dispositiu o enganxa\'n el contingut a continuació. Es pot seleccionar qualsevol fitxer; l\'aplicació valida el contingut i mostra un error si no és una còpia de seguretat reconeguda. Importar-lo substitueix els supermercats, les famílies de productes, els productes, l\'historial de preus i la llista de la compra de la còpia.';

  @override
  String get pickBackupFile => 'Tria un fitxer de còpia de seguretat';

  @override
  String get orPasteJsonContents => 'O enganxa\'n el contingut JSON:';

  @override
  String get backupJson => 'JSON de la còpia de seguretat';

  @override
  String get importData => 'Importa les dades';

  @override
  String get backupImportWarning =>
      'Avís: importar substitueix les dades desades incloses a la còpia de seguretat, també els plats. Les còpies antigues sense dades de plats esborren els plats desats. La resta de dades desades que no formen part de la còpia es mantenen tal com són. Això no es pot desfer.';

  @override
  String get backupFileReadyToShare =>
      'Fitxer de còpia de seguretat llest per compartir';

  @override
  String get backupJsonCopied =>
      'JSON de la còpia de seguretat copiat al porta-retalls';

  @override
  String get pasteBackupBeforeImport =>
      'Enganxa un JSON de còpia de seguretat abans d\'importar-lo';

  @override
  String get backupImportedSuccessfully =>
      'Còpia de seguretat importada correctament';

  @override
  String get replaceCurrentDataTitle => 'Substituir les dades actuals?';

  @override
  String get replaceCurrentDataBody =>
      'Importar una còpia de seguretat substitueix els supermercats, les famílies de productes, els productes desats, l\'historial de preus, la llista de la compra i els plats inclosos al fitxer. Les còpies antigues sense dades de plats esborren els plats desats. La resta de dades desades no canvien.';

  @override
  String get replaceData => 'Substitueix les dades';

  @override
  String invalidBackupFile(String message) {
    return 'Fitxer de còpia de seguretat no vàlid: $message';
  }

  @override
  String backupActionFailed(String error) {
    return 'L\'acció de còpia de seguretat ha fallat: $error';
  }

  @override
  String get backupShareFailed =>
      'No s\'ha pogut compartir el fitxer de còpia de seguretat. Torna-ho a provar o fes servir Copia el JSON.';

  @override
  String get backupReadFailed =>
      'No s\'ha pogut llegir el fitxer de còpia de seguretat seleccionat. Torna-ho a provar o enganxa el JSON manualment.';

  @override
  String get validationWeightedModeIncompatibleWithPieceUnit =>
      'El mode pesat no és compatible amb la unitat de compra peça.';

  @override
  String get validationPieceModeRequiresPieceUnit =>
      'El mode peça requereix la unitat de compra peça.';

  @override
  String get validationPackageQuantityPositive =>
      'La quantitat del paquet ha de ser més gran que zero.';

  @override
  String get validationShoppingUnitIncompatibleWithPackageUnit =>
      'La unitat de compra i la unitat de mesura del paquet no són compatibles.';

  @override
  String get validationDishNameRequired => 'El nom del plat és obligatori.';

  @override
  String get validationDishBaseServingsPositive =>
      'Les racions base han de ser un nombre enter positiu.';

  @override
  String get validationDishAtLeastOneIngredient =>
      'Afegeix com a mínim un ingredient.';

  @override
  String get validationDishSelectFamilyForEveryIngredient =>
      'Selecciona una família de productes per a cada ingredient.';

  @override
  String get validationDishIngredientQuantityPositive =>
      'La quantitat de l\'ingredient ha de ser més gran que zero.';

  @override
  String get validationDishSelectFamilyWithShoppingUnit =>
      'Selecciona una família de productes amb unitat de compra per a cada ingredient.';

  @override
  String get validationMealPlanStartDateRequired =>
      'La data d\'inici és obligatòria.';

  @override
  String get validationMealPlanDurationInvalid =>
      'La durada ha de ser de 7, 14 o 30 dies.';

  @override
  String get validationMealPlanHouseholdServingsPositive =>
      'Les racions per a la llar han de ser un nombre enter positiu.';

  @override
  String get validationMealPlanAtLeastOneSlot =>
      'Afegeix com a mínim una franja d\'àpat.';

  @override
  String get validationMealPlanSlotNameRequired =>
      'El nom de la franja d\'àpat és obligatori.';

  @override
  String get validationMealPlanSlotNamesUnique =>
      'Els noms de les franges d\'àpat han de ser únics.';

  @override
  String get validationMealPlanExtensionMinimumDays =>
      'Amplia un pla de menjars com a mínim 7 dies.';

  @override
  String get warningShoppingPreviewHouseholdServingsPositive =>
      'Les racions per a la llar del pla de menjars han de ser més grans que zero.';

  @override
  String warningShoppingPreviewMissingFamily(int familyId, String dishName) {
    return 'S\'ha omès la família de productes #$familyId, que no existeix, usada per $dishName.';
  }

  @override
  String warningShoppingPreviewInactiveFamily(String name) {
    return 'S\'ha omès la família de productes inactiva \"$name\".';
  }

  @override
  String warningShoppingPreviewInactiveDish(String name) {
    return 'S\'ha omès el plat inactiu \"$name\".';
  }

  @override
  String warningShoppingPreviewMissingDish(int dishId, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'S\'ha omès el plat #$dishId, que no existeix, per a $count menjars planificats.',
      one:
          'S\'ha omès el plat #$dishId, que no existeix, per a 1 menjar planificat.',
    );
    return '$_temp0';
  }

  @override
  String warningShoppingPreviewInvalidDishServings(String name) {
    return 'S\'ha omès el plat \"$name\" amb racions base no vàlides.';
  }

  @override
  String get scannedPriceBarcodeRequired => 'El codi de barres és obligatori.';

  @override
  String get scannedPriceAlreadyCurrent =>
      'El preu ja és l\'actual en aquest supermercat. No s\'ha creat cap registre de preu nou.';

  @override
  String get scannedPriceNewCurrent => 'S\'ha registrat un preu actual nou.';

  @override
  String get updateCurrentPrice => 'Actualitza el preu actual';

  @override
  String get priceMustBePositive => 'El preu ha de ser més gran que zero.';

  @override
  String get priceRecordWillBeCreated =>
      'Es desarà un registre de preu nou amb la data actual.';

  @override
  String get couldNotSavePrice =>
      'No s\'ha pogut desar el preu. Torna-ho a provar.';

  @override
  String get scanLabel => 'Escaneja l\'etiqueta del preu';

  @override
  String get labelCaptureTitle => 'Etiqueta del preu';

  @override
  String get labelCaptureHint =>
      'Fes una foto clara de l\'etiqueta del preu. Mantén el text dins del marc i evita els reflexos.';

  @override
  String get takeLabelPhoto => 'Fes una foto';

  @override
  String get chooseLabelPhoto => 'Tria de la galeria';

  @override
  String get labelProcessing => 'Llegint l\'etiqueta...';

  @override
  String get reviewLabelCapture => 'Revisa l\'etiqueta del preu';

  @override
  String get labelScanUnsupported =>
      'L\'escaneig d\'etiquetes del preu no està disponible en aquesta plataforma.';

  @override
  String get labelScanFailed =>
      'No s\'ha pogut llegir l\'etiqueta del preu. Torna-ho a provar.';

  @override
  String get labelSaveFailed =>
      'No s\'ha pogut desar el producte. Torna-ho a provar.';

  @override
  String get retakePhoto => 'Torna a fer la foto';

  @override
  String get recognizedText => 'Text reconegut';

  @override
  String get noTextRecognized => 'No s\'ha reconegut cap text.';

  @override
  String get detectedPrices => 'Preus detectats';

  @override
  String get labelPhoto => 'Foto de l\'etiqueta del preu';

  @override
  String printedUnitPriceSummary(String value) {
    return 'Preu unitari imprès: $value';
  }

  @override
  String get labelWarningNoText =>
      'No s\'ha reconegut cap text. Introdueix els camps manualment o torna a fer la foto.';

  @override
  String get labelWarningMissingName =>
      'No s\'ha detectat el nom del producte. Introdueix-lo manualment.';

  @override
  String get labelWarningMissingPrice =>
      'No s\'ha detectat cap preu. Introdueix-lo manualment.';

  @override
  String get labelWarningAmbiguousPrice =>
      'S\'han detectat diversos preus. Comprova\'n el preu.';

  @override
  String get labelWarningMissingQuantity =>
      'No s\'ha detectat la quantitat del paquet. Introdueix-la manualment.';

  @override
  String get labelWarningMultipack =>
      'S\'ha detectat un multipack. Introdueix la quantitat total del paquet.';

  @override
  String labelWarningUnitPriceMismatch(String value) {
    return 'El preu unitari imprès ($value) no coincideix amb el preu per unitat calculat.';
  }
}
