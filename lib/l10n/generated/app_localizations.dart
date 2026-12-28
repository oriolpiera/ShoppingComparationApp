import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Price Comparator'**
  String get appTitle;

  /// No description provided for @shoppingComparator.
  ///
  /// In en, this message translates to:
  /// **'Shopping Comparator'**
  String get shoppingComparator;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @moreSection.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreSection;

  /// No description provided for @openNavigationMenu.
  ///
  /// In en, this message translates to:
  /// **'Open navigation menu'**
  String get openNavigationMenu;

  /// No description provided for @supermarkets.
  ///
  /// In en, this message translates to:
  /// **'Supermarkets'**
  String get supermarkets;

  /// No description provided for @productFamilies.
  ///
  /// In en, this message translates to:
  /// **'Product families'**
  String get productFamilies;

  /// No description provided for @dishes.
  ///
  /// In en, this message translates to:
  /// **'Dishes'**
  String get dishes;

  /// No description provided for @mealPlans.
  ///
  /// In en, this message translates to:
  /// **'Meal plans'**
  String get mealPlans;

  /// No description provided for @shoppingList.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get shoppingList;

  /// No description provided for @productItems.
  ///
  /// In en, this message translates to:
  /// **'Product items'**
  String get productItems;

  /// No description provided for @dataBackup.
  ///
  /// In en, this message translates to:
  /// **'Data backup'**
  String get dataBackup;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @errorWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorWithMessage(String error);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @supermarket.
  ///
  /// In en, this message translates to:
  /// **'Supermarket'**
  String get supermarket;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'unit'**
  String get unit;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @productFamily.
  ///
  /// In en, this message translates to:
  /// **'Product family'**
  String get productFamily;

  /// No description provided for @unitType.
  ///
  /// In en, this message translates to:
  /// **'Unit type'**
  String get unitType;

  /// No description provided for @unknownFamily.
  ///
  /// In en, this message translates to:
  /// **'Unknown family'**
  String get unknownFamily;

  /// No description provided for @unknownSupermarket.
  ///
  /// In en, this message translates to:
  /// **'Unknown supermarket'**
  String get unknownSupermarket;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noSupermarkets.
  ///
  /// In en, this message translates to:
  /// **'No supermarkets'**
  String get noSupermarkets;

  /// No description provided for @supermarketDeleted.
  ///
  /// In en, this message translates to:
  /// **'Supermarket deleted'**
  String get supermarketDeleted;

  /// No description provided for @addSupermarket.
  ///
  /// In en, this message translates to:
  /// **'Add supermarket'**
  String get addSupermarket;

  /// No description provided for @editSupermarket.
  ///
  /// In en, this message translates to:
  /// **'Edit supermarket'**
  String get editSupermarket;

  /// No description provided for @supermarketDetails.
  ///
  /// In en, this message translates to:
  /// **'Supermarket details'**
  String get supermarketDetails;

  /// No description provided for @deleteSupermarketTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete supermarket?'**
  String get deleteSupermarketTitle;

  /// No description provided for @deleteSupermarketBody.
  ///
  /// In en, this message translates to:
  /// **'This will mark the supermarket as inactive.'**
  String get deleteSupermarketBody;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @noProductFamilies.
  ///
  /// In en, this message translates to:
  /// **'No product families'**
  String get noProductFamilies;

  /// No description provided for @productFamilyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product family deleted'**
  String get productFamilyDeleted;

  /// No description provided for @productFamilyAndItemsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product family and active Product Items deleted'**
  String get productFamilyAndItemsDeleted;

  /// No description provided for @addProductFamily.
  ///
  /// In en, this message translates to:
  /// **'Add product family'**
  String get addProductFamily;

  /// No description provided for @editProductFamily.
  ///
  /// In en, this message translates to:
  /// **'Edit product family'**
  String get editProductFamily;

  /// No description provided for @shoppingUnit.
  ///
  /// In en, this message translates to:
  /// **'Shopping unit'**
  String get shoppingUnit;

  /// No description provided for @purchaseMode.
  ///
  /// In en, this message translates to:
  /// **'Purchase mode'**
  String get purchaseMode;

  /// No description provided for @weighted.
  ///
  /// In en, this message translates to:
  /// **'weighted'**
  String get weighted;

  /// No description provided for @packaged.
  ///
  /// In en, this message translates to:
  /// **'packaged'**
  String get packaged;

  /// No description provided for @piece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get piece;

  /// No description provided for @familiesAddedToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 family added to shopping list.} other{{count} families added to shopping list.}}'**
  String familiesAddedToShoppingList(int count);

  /// No description provided for @familiesAlreadyOnShoppingList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 family already on shopping list and skipped.} other{{count} families already on shopping list and skipped.}}'**
  String familiesAlreadyOnShoppingList(int count);

  /// No description provided for @familiesAddedAndSkipped.
  ///
  /// In en, this message translates to:
  /// **'{addedCount, plural, =1{1 family added,} other{{addedCount} families added,}} {skippedCount, plural, =1{1 family already on list.} other{{skippedCount} families already on list.}}'**
  String familiesAddedAndSkipped(int addedCount, int skippedCount);

  /// No description provided for @addFamilyToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Add family to shopping list'**
  String get addFamilyToShoppingList;

  /// No description provided for @deleteItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete items?'**
  String get deleteItemsTitle;

  /// No description provided for @deleteItemsBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 item from shopping list?} other{Delete {count} items from shopping list?}}'**
  String deleteItemsBody(int count);

  /// No description provided for @uncheck.
  ///
  /// In en, this message translates to:
  /// **'Uncheck'**
  String get uncheck;

  /// No description provided for @uncheckItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Uncheck items?'**
  String get uncheckItemsTitle;

  /// No description provided for @uncheckItemsBody.
  ///
  /// In en, this message translates to:
  /// **'Reset bought status for items in {supermarket}?'**
  String uncheckItemsBody(String supermarket);

  /// No description provided for @inactiveFamily.
  ///
  /// In en, this message translates to:
  /// **'Inactive family'**
  String get inactiveFamily;

  /// No description provided for @pendingBestProductItem.
  ///
  /// In en, this message translates to:
  /// **'Pending best product item'**
  String get pendingBestProductItem;

  /// No description provided for @shoppingRowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · €/u {unitPrice} · est. €{estimatedCost}'**
  String shoppingRowSubtitle(
    String name,
    String unitPrice,
    String estimatedCost,
  );

  /// No description provided for @noShoppingItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No shopping items yet'**
  String get noShoppingItemsYet;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total: €{total}'**
  String estimatedTotal(String total);

  /// No description provided for @pendingInactive.
  ///
  /// In en, this message translates to:
  /// **'Pending / inactive'**
  String get pendingInactive;

  /// No description provided for @enterBarcode.
  ///
  /// In en, this message translates to:
  /// **'Enter barcode'**
  String get enterBarcode;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanBarcode;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products'**
  String get noProducts;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get productDeleted;

  /// No description provided for @fresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get fresh;

  /// No description provided for @addFreshProduct.
  ///
  /// In en, this message translates to:
  /// **'Add fresh product'**
  String get addFreshProduct;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// No description provided for @freshProduct.
  ///
  /// In en, this message translates to:
  /// **'Fresh product'**
  String get freshProduct;

  /// No description provided for @freshProductSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No barcode required. New kg/L families use weighted semantics.'**
  String get freshProductSubtitle;

  /// No description provided for @needAtLeastOneSupermarketFirst.
  ///
  /// In en, this message translates to:
  /// **'Need at least one supermarket first'**
  String get needAtLeastOneSupermarketFirst;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get productDetails;

  /// No description provided for @pricePerQuantity.
  ///
  /// In en, this message translates to:
  /// **'Price per quantity'**
  String get pricePerQuantity;

  /// No description provided for @dateAdded.
  ///
  /// In en, this message translates to:
  /// **'Date added'**
  String get dateAdded;

  /// No description provided for @currentPrice.
  ///
  /// In en, this message translates to:
  /// **'Current price'**
  String get currentPrice;

  /// No description provided for @onlyCurrentPrices.
  ///
  /// In en, this message translates to:
  /// **'Only current prices'**
  String get onlyCurrentPrices;

  /// No description provided for @historical.
  ///
  /// In en, this message translates to:
  /// **'Historical'**
  String get historical;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete product?'**
  String get deleteProductTitle;

  /// No description provided for @deleteProductBody.
  ///
  /// In en, this message translates to:
  /// **'This will mark the product as inactive.'**
  String get deleteProductBody;

  /// No description provided for @couldNotOpenOffPage.
  ///
  /// In en, this message translates to:
  /// **'Could not open Open Food Facts page'**
  String get couldNotOpenOffPage;

  /// No description provided for @editProductItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Product Item'**
  String get editProductItem;

  /// No description provided for @addToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get addToShoppingList;

  /// No description provided for @addedToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Added to shopping list'**
  String get addedToShoppingList;

  /// No description provided for @couldNotAddToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Could not add to shopping list'**
  String get couldNotAddToShoppingList;

  /// No description provided for @productFamilyDetails.
  ///
  /// In en, this message translates to:
  /// **'Product family details'**
  String get productFamilyDetails;

  /// No description provided for @currentActiveItemsCount.
  ///
  /// In en, this message translates to:
  /// **'Current active items count'**
  String get currentActiveItemsCount;

  /// No description provided for @bestUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Best unit price'**
  String get bestUnitPrice;

  /// No description provided for @productItemsComparison.
  ///
  /// In en, this message translates to:
  /// **'Product Items comparison'**
  String get productItemsComparison;

  /// No description provided for @noCurrentActiveProductItems.
  ///
  /// In en, this message translates to:
  /// **'No current active Product Items'**
  String get noCurrentActiveProductItems;

  /// No description provided for @inactiveSupermarket.
  ///
  /// In en, this message translates to:
  /// **'inactive supermarket'**
  String get inactiveSupermarket;

  /// No description provided for @deleteProductFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete product family?'**
  String get deleteProductFamilyTitle;

  /// No description provided for @deleteFamilyWithActiveItemsBody.
  ///
  /// In en, this message translates to:
  /// **'This family has {count} active Product Items. Inactivating it may hide it from active family lists.'**
  String deleteFamilyWithActiveItemsBody(int count);

  /// No description provided for @chooseProductItemsAction.
  ///
  /// In en, this message translates to:
  /// **'Choose Product Items action'**
  String get chooseProductItemsAction;

  /// No description provided for @chooseActiveItemsActionBody.
  ///
  /// In en, this message translates to:
  /// **'Choose what to do with active Product Items.'**
  String get chooseActiveItemsActionBody;

  /// No description provided for @keepActiveItems.
  ///
  /// In en, this message translates to:
  /// **'Keep active items'**
  String get keepActiveItems;

  /// No description provided for @inactivateAllActiveItems.
  ///
  /// In en, this message translates to:
  /// **'Inactivate all active items'**
  String get inactivateAllActiveItems;

  /// No description provided for @deleteFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'This will mark the product family as inactive.'**
  String get deleteFamilyBody;

  /// No description provided for @suggestionsFrom3Chars.
  ///
  /// In en, this message translates to:
  /// **'Suggestions from 3 chars'**
  String get suggestionsFrom3Chars;

  /// No description provided for @priceDifferentCountry.
  ///
  /// In en, this message translates to:
  /// **'Price is from a different country ({country}). Not pre-filling.'**
  String priceDifferentCountry(String country);

  /// No description provided for @priceUnknownSupermarket.
  ///
  /// In en, this message translates to:
  /// **'Price is from an unknown supermarket ({store}). Not pre-filling.'**
  String priceUnknownSupermarket(String store);

  /// No description provided for @needAtLeastOneActiveSupermarket.
  ///
  /// In en, this message translates to:
  /// **'Need at least one active supermarket first.'**
  String get needAtLeastOneActiveSupermarket;

  /// No description provided for @offFound.
  ///
  /// In en, this message translates to:
  /// **'Open Food Facts found:'**
  String get offFound;

  /// No description provided for @suggestedFamily.
  ///
  /// In en, this message translates to:
  /// **'Suggested family'**
  String get suggestedFamily;

  /// No description provided for @priceOpenPrices.
  ///
  /// In en, this message translates to:
  /// **'Price (OpenPrices)'**
  String get priceOpenPrices;

  /// No description provided for @fetchPriceOpenPrices.
  ///
  /// In en, this message translates to:
  /// **'Get price from OpenPrices'**
  String get fetchPriceOpenPrices;

  /// No description provided for @noOpenPricesPriceFound.
  ///
  /// In en, this message translates to:
  /// **'No OpenPrices price found.'**
  String get noOpenPricesPriceFound;

  /// No description provided for @priceDifferentSupermarket.
  ///
  /// In en, this message translates to:
  /// **'Price is from another supermarket ({store}). Not using it.'**
  String priceDifferentSupermarket(String store);

  /// No description provided for @couldNotSaveOpenPricesPrice.
  ///
  /// In en, this message translates to:
  /// **'Could not save the OpenPrices price.'**
  String get couldNotSaveOpenPricesPrice;

  /// No description provided for @barcodeMatches.
  ///
  /// In en, this message translates to:
  /// **'Barcode matches: {barcode}'**
  String barcodeMatches(String barcode);

  /// No description provided for @createProductItem.
  ///
  /// In en, this message translates to:
  /// **'Create Product Item'**
  String get createProductItem;

  /// No description provided for @rescan.
  ///
  /// In en, this message translates to:
  /// **'Re-scan'**
  String get rescan;

  /// No description provided for @noCurrentItemsForBarcode.
  ///
  /// In en, this message translates to:
  /// **'No current active Product Items for this barcode.'**
  String get noCurrentItemsForBarcode;

  /// No description provided for @matchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'€{price} · {quantity} {unit} · {unitPrice} €/{unit}'**
  String matchSubtitle(
    String price,
    String quantity,
    String unit,
    String unitPrice,
  );

  /// No description provided for @pleaseFillAllRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields.'**
  String get pleaseFillAllRequiredFields;

  /// No description provided for @suggestedFromOffHelper.
  ///
  /// In en, this message translates to:
  /// **'Suggested from Open Food Facts. Please confirm or edit.'**
  String get suggestedFromOffHelper;

  /// No description provided for @noIngredients.
  ///
  /// In en, this message translates to:
  /// **'No ingredients'**
  String get noIngredients;

  /// No description provided for @addDish.
  ///
  /// In en, this message translates to:
  /// **'Add dish'**
  String get addDish;

  /// No description provided for @editDish.
  ///
  /// In en, this message translates to:
  /// **'Edit dish'**
  String get editDish;

  /// No description provided for @noDishesYet.
  ///
  /// In en, this message translates to:
  /// **'No dishes yet'**
  String get noDishesYet;

  /// No description provided for @dishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Base servings: {servings} · {ingredients}'**
  String dishSubtitle(int servings, String ingredients);

  /// No description provided for @deleteDishTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete dish?'**
  String get deleteDishTitle;

  /// No description provided for @deleteDishBody.
  ///
  /// In en, this message translates to:
  /// **'This will mark the dish as inactive.'**
  String get deleteDishBody;

  /// No description provided for @couldNotSaveDish.
  ///
  /// In en, this message translates to:
  /// **'Could not save dish. Please try again.'**
  String get couldNotSaveDish;

  /// No description provided for @couldNotDeleteDish.
  ///
  /// In en, this message translates to:
  /// **'Could not delete dish. Please try again.'**
  String get couldNotDeleteDish;

  /// No description provided for @baseServings.
  ///
  /// In en, this message translates to:
  /// **'Base servings'**
  String get baseServings;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredients;

  /// No description provided for @noIngredientsYet.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet. Add at least one ingredient.'**
  String get noIngredientsYet;

  /// No description provided for @addIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get addIngredient;

  /// No description provided for @selectProductFamily.
  ///
  /// In en, this message translates to:
  /// **'Select product family'**
  String get selectProductFamily;

  /// No description provided for @removeIngredient.
  ///
  /// In en, this message translates to:
  /// **'Remove ingredient'**
  String get removeIngredient;

  /// No description provided for @familyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Family name is required.'**
  String get familyNameRequired;

  /// No description provided for @couldNotCreateProductFamily.
  ///
  /// In en, this message translates to:
  /// **'Could not create product family. Please try again.'**
  String get couldNotCreateProductFamily;

  /// No description provided for @missingShoppingUnitInFamily.
  ///
  /// In en, this message translates to:
  /// **'{name} (missing Shopping Unit)'**
  String missingShoppingUnitInFamily(String name);

  /// No description provided for @noActiveProductFamiliesYet.
  ///
  /// In en, this message translates to:
  /// **'No active product families yet.'**
  String get noActiveProductFamiliesYet;

  /// No description provided for @createNewFamily.
  ///
  /// In en, this message translates to:
  /// **'Create new family'**
  String get createNewFamily;

  /// No description provided for @newFamilyName.
  ///
  /// In en, this message translates to:
  /// **'New family name'**
  String get newFamilyName;

  /// No description provided for @createFamily.
  ///
  /// In en, this message translates to:
  /// **'Create family'**
  String get createFamily;

  /// No description provided for @addMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Add meal plan'**
  String get addMealPlan;

  /// No description provided for @editMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit meal plan'**
  String get editMealPlan;

  /// No description provided for @couldNotLoadMealPlans.
  ///
  /// In en, this message translates to:
  /// **'Could not load meal plans. Please try again.'**
  String get couldNotLoadMealPlans;

  /// No description provided for @noMealPlansYet.
  ///
  /// In en, this message translates to:
  /// **'No meal plans yet'**
  String get noMealPlansYet;

  /// No description provided for @mealPlanListTitle.
  ///
  /// In en, this message translates to:
  /// **'{days}-day meal plan'**
  String mealPlanListTitle(int days);

  /// No description provided for @mealPlanListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Starts {date} · Household servings: {servings} · {slots}'**
  String mealPlanListSubtitle(String date, int servings, String slots);

  /// No description provided for @mealPlanActions.
  ///
  /// In en, this message translates to:
  /// **'Meal plan actions'**
  String get mealPlanActions;

  /// No description provided for @copyPlan.
  ///
  /// In en, this message translates to:
  /// **'Copy plan'**
  String get copyPlan;

  /// No description provided for @extendPlan.
  ///
  /// In en, this message translates to:
  /// **'Extend plan'**
  String get extendPlan;

  /// No description provided for @mealPlan.
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get mealPlan;

  /// No description provided for @copyMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Copy meal plan'**
  String get copyMealPlan;

  /// No description provided for @extendMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Extend meal plan'**
  String get extendMealPlan;

  /// No description provided for @couldNotLoadMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not load meal plan. Please try again.'**
  String get couldNotLoadMealPlan;

  /// No description provided for @mealPlanNotFound.
  ///
  /// In en, this message translates to:
  /// **'Meal plan not found'**
  String get mealPlanNotFound;

  /// No description provided for @startsDate.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String startsDate(String date);

  /// No description provided for @householdServingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Household servings: {servings}'**
  String householdServingsLabel(int servings);

  /// No description provided for @mealSlotsLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal slots: {slots}'**
  String mealSlotsLabel(String slots);

  /// No description provided for @generateShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Generate shopping list'**
  String get generateShoppingList;

  /// No description provided for @dayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {day} · {date}'**
  String dayLabel(int day, String date);

  /// No description provided for @noMeal.
  ///
  /// In en, this message translates to:
  /// **'No meal'**
  String get noMeal;

  /// No description provided for @unknownDish.
  ///
  /// In en, this message translates to:
  /// **'Unknown dish'**
  String get unknownDish;

  /// No description provided for @removeDish.
  ///
  /// In en, this message translates to:
  /// **'Remove dish'**
  String get removeDish;

  /// No description provided for @assignDish.
  ///
  /// In en, this message translates to:
  /// **'Assign dish'**
  String get assignDish;

  /// No description provided for @noDishesYetAddFirst.
  ///
  /// In en, this message translates to:
  /// **'No dishes yet. Add a dish first.'**
  String get noDishesYetAddFirst;

  /// No description provided for @couldNotUpdateMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not update meal plan. Please try again.'**
  String get couldNotUpdateMealPlan;

  /// No description provided for @couldNotCopyMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not copy meal plan. Please try again.'**
  String get couldNotCopyMealPlan;

  /// No description provided for @couldNotExtendMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not extend meal plan. Please try again.'**
  String get couldNotExtendMealPlan;

  /// No description provided for @couldNotGenerateShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Could not generate shopping list. Please try again.'**
  String get couldNotGenerateShoppingList;

  /// No description provided for @dishLabelWithScale.
  ///
  /// In en, this message translates to:
  /// **'{name} · ×{scale}'**
  String dishLabelWithScale(String name, String scale);

  /// No description provided for @deleteMealPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete meal plan?'**
  String get deleteMealPlanTitle;

  /// No description provided for @deleteMealPlanBody.
  ///
  /// In en, this message translates to:
  /// **'This will mark the meal plan as inactive.'**
  String get deleteMealPlanBody;

  /// No description provided for @couldNotSaveMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not save meal plan. Please try again.'**
  String get couldNotSaveMealPlan;

  /// No description provided for @couldNotDeleteMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Could not delete meal plan. Please try again.'**
  String get couldNotDeleteMealPlan;

  /// No description provided for @selectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select start date'**
  String get selectStartDate;

  /// No description provided for @startDateWithDate.
  ///
  /// In en, this message translates to:
  /// **'Start date: {date}'**
  String startDateWithDate(String date);

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String daysCount(int days);

  /// No description provided for @householdServings.
  ///
  /// In en, this message translates to:
  /// **'Household servings'**
  String get householdServings;

  /// No description provided for @mealSlots.
  ///
  /// In en, this message translates to:
  /// **'Meal slots'**
  String get mealSlots;

  /// No description provided for @noMealSlotsYet.
  ///
  /// In en, this message translates to:
  /// **'No meal slots yet. Add at least one meal slot.'**
  String get noMealSlotsYet;

  /// No description provided for @addSlot.
  ///
  /// In en, this message translates to:
  /// **'Add slot'**
  String get addSlot;

  /// No description provided for @mealSlotName.
  ///
  /// In en, this message translates to:
  /// **'Meal slot name'**
  String get mealSlotName;

  /// No description provided for @removeMealSlot.
  ///
  /// In en, this message translates to:
  /// **'Remove meal slot'**
  String get removeMealSlot;

  /// No description provided for @defaultLunchSlot.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get defaultLunchSlot;

  /// No description provided for @defaultDinnerSlot.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get defaultDinnerSlot;

  /// No description provided for @mealPlanCopiedTo.
  ///
  /// In en, this message translates to:
  /// **'Meal plan copied to {date}.'**
  String mealPlanCopiedTo(String date);

  /// No description provided for @maxMealPlanDuration.
  ///
  /// In en, this message translates to:
  /// **'Meal plan is already at the maximum 30-day duration.'**
  String get maxMealPlanDuration;

  /// No description provided for @extendToDays.
  ///
  /// In en, this message translates to:
  /// **'Extend to {target} days (+{extra} days)'**
  String extendToDays(int target, int extra);

  /// No description provided for @mealPlanExtendedToDays.
  ///
  /// In en, this message translates to:
  /// **'Meal plan extended to {days} days.'**
  String mealPlanExtendedToDays(int days);

  /// No description provided for @noShoppingNeedsGenerated.
  ///
  /// In en, this message translates to:
  /// **'No shopping needs could be generated from this meal plan.'**
  String get noShoppingNeedsGenerated;

  /// No description provided for @quantitiesWillBeAdded.
  ///
  /// In en, this message translates to:
  /// **'These quantities will be added to your existing shopping list:'**
  String get quantitiesWillBeAdded;

  /// No description provided for @addsShoppingQuantity.
  ///
  /// In en, this message translates to:
  /// **'Adds {quantity} {unit}'**
  String addsShoppingQuantity(int quantity, String unit);

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @noMealSlotsSummary.
  ///
  /// In en, this message translates to:
  /// **'No meal slots'**
  String get noMealSlotsSummary;

  /// No description provided for @backupExportDescription.
  ///
  /// In en, this message translates to:
  /// **'Export your saved supermarkets, product families, products, price history, and shopping list as JSON. The backup is shared as a `.json` file you can save or send to another app.'**
  String get backupExportDescription;

  /// No description provided for @shareBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Share backup file'**
  String get shareBackupFile;

  /// No description provided for @copyJsonToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy JSON to clipboard'**
  String get copyJsonToClipboard;

  /// No description provided for @backupImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick a previously exported backup file from your device, or paste its contents below. Any file can be selected; the app validates the content and shows an error if it isn\'t a recognized backup. Importing replaces the backed-up supermarkets, product families, products, price history, and shopping list.'**
  String get backupImportDescription;

  /// No description provided for @pickBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Pick backup file'**
  String get pickBackupFile;

  /// No description provided for @orPasteJsonContents.
  ///
  /// In en, this message translates to:
  /// **'Or paste the JSON contents:'**
  String get orPasteJsonContents;

  /// No description provided for @backupJson.
  ///
  /// In en, this message translates to:
  /// **'Backup JSON'**
  String get backupJson;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importData;

  /// No description provided for @backupImportWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning: importing replaces the backed-up saved data in this app, including dishes. Legacy backups without dish data clear saved dishes. Other stored data not included in backups is kept as-is. This cannot be undone.'**
  String get backupImportWarning;

  /// No description provided for @backupFileReadyToShare.
  ///
  /// In en, this message translates to:
  /// **'Backup file ready to share'**
  String get backupFileReadyToShare;

  /// No description provided for @backupJsonCopied.
  ///
  /// In en, this message translates to:
  /// **'Backup JSON copied to clipboard'**
  String get backupJsonCopied;

  /// No description provided for @pasteBackupBeforeImport.
  ///
  /// In en, this message translates to:
  /// **'Paste a backup JSON before importing'**
  String get pasteBackupBeforeImport;

  /// No description provided for @backupImportedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Backup imported successfully'**
  String get backupImportedSuccessfully;

  /// No description provided for @replaceCurrentDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current data?'**
  String get replaceCurrentDataTitle;

  /// No description provided for @replaceCurrentDataBody.
  ///
  /// In en, this message translates to:
  /// **'Importing a backup replaces the current supermarkets, product families, saved products, price history, shopping list, and dishes included in the backup file. Legacy backups without dish data clear saved dishes. Other stored data remains unchanged.'**
  String get replaceCurrentDataBody;

  /// No description provided for @replaceData.
  ///
  /// In en, this message translates to:
  /// **'Replace data'**
  String get replaceData;

  /// No description provided for @invalidBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file: {message}'**
  String invalidBackupFile(String message);

  /// No description provided for @backupActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup action failed: {error}'**
  String backupActionFailed(String error);

  /// No description provided for @backupShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the backup file. Try again or use Copy JSON.'**
  String get backupShareFailed;

  /// No description provided for @backupReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected backup file. Try again or paste the JSON manually.'**
  String get backupReadFailed;

  /// No description provided for @validationWeightedModeIncompatibleWithPieceUnit.
  ///
  /// In en, this message translates to:
  /// **'Weighted mode is incompatible with piece shopping unit.'**
  String get validationWeightedModeIncompatibleWithPieceUnit;

  /// No description provided for @validationPieceModeRequiresPieceUnit.
  ///
  /// In en, this message translates to:
  /// **'Piece mode requires piece shopping unit.'**
  String get validationPieceModeRequiresPieceUnit;

  /// No description provided for @validationPackageQuantityPositive.
  ///
  /// In en, this message translates to:
  /// **'Package quantity must be greater than zero.'**
  String get validationPackageQuantityPositive;

  /// No description provided for @validationShoppingUnitIncompatibleWithPackageUnit.
  ///
  /// In en, this message translates to:
  /// **'Shopping unit and package measurement unit are incompatible.'**
  String get validationShoppingUnitIncompatibleWithPackageUnit;

  /// No description provided for @validationDishNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Dish name is required.'**
  String get validationDishNameRequired;

  /// No description provided for @validationDishBaseServingsPositive.
  ///
  /// In en, this message translates to:
  /// **'Base servings must be a positive whole number.'**
  String get validationDishBaseServingsPositive;

  /// No description provided for @validationDishAtLeastOneIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient.'**
  String get validationDishAtLeastOneIngredient;

  /// No description provided for @validationDishSelectFamilyForEveryIngredient.
  ///
  /// In en, this message translates to:
  /// **'Select a product family for every ingredient.'**
  String get validationDishSelectFamilyForEveryIngredient;

  /// No description provided for @validationDishIngredientQuantityPositive.
  ///
  /// In en, this message translates to:
  /// **'Ingredient quantity must be greater than zero.'**
  String get validationDishIngredientQuantityPositive;

  /// No description provided for @validationDishSelectFamilyWithShoppingUnit.
  ///
  /// In en, this message translates to:
  /// **'Select a product family with a Shopping Unit for every ingredient.'**
  String get validationDishSelectFamilyWithShoppingUnit;

  /// No description provided for @validationMealPlanStartDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Start date is required.'**
  String get validationMealPlanStartDateRequired;

  /// No description provided for @validationMealPlanDurationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Duration must be 7, 14, or 30 days.'**
  String get validationMealPlanDurationInvalid;

  /// No description provided for @validationMealPlanHouseholdServingsPositive.
  ///
  /// In en, this message translates to:
  /// **'Household servings must be a positive whole number.'**
  String get validationMealPlanHouseholdServingsPositive;

  /// No description provided for @validationMealPlanAtLeastOneSlot.
  ///
  /// In en, this message translates to:
  /// **'Add at least one meal slot.'**
  String get validationMealPlanAtLeastOneSlot;

  /// No description provided for @validationMealPlanSlotNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Meal slot name is required.'**
  String get validationMealPlanSlotNameRequired;

  /// No description provided for @validationMealPlanSlotNamesUnique.
  ///
  /// In en, this message translates to:
  /// **'Meal slot names must be unique.'**
  String get validationMealPlanSlotNamesUnique;

  /// No description provided for @validationMealPlanExtensionMinimumDays.
  ///
  /// In en, this message translates to:
  /// **'Extend a meal plan by at least 7 days.'**
  String get validationMealPlanExtensionMinimumDays;

  /// No description provided for @warningShoppingPreviewHouseholdServingsPositive.
  ///
  /// In en, this message translates to:
  /// **'Meal plan household servings must be greater than zero.'**
  String get warningShoppingPreviewHouseholdServingsPositive;

  /// No description provided for @warningShoppingPreviewMissingFamily.
  ///
  /// In en, this message translates to:
  /// **'Skipped missing product family #{familyId} used by {dishName}.'**
  String warningShoppingPreviewMissingFamily(int familyId, String dishName);

  /// No description provided for @warningShoppingPreviewInactiveFamily.
  ///
  /// In en, this message translates to:
  /// **'Skipped inactive product family \"{name}\".'**
  String warningShoppingPreviewInactiveFamily(String name);

  /// No description provided for @warningShoppingPreviewInactiveDish.
  ///
  /// In en, this message translates to:
  /// **'Skipped inactive dish \"{name}\".'**
  String warningShoppingPreviewInactiveDish(String name);

  /// No description provided for @warningShoppingPreviewMissingDish.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Skipped missing dish #{dishId} for 1 planned meal.} other{Skipped missing dish #{dishId} for {count} planned meals.}}'**
  String warningShoppingPreviewMissingDish(int dishId, int count);

  /// No description provided for @warningShoppingPreviewInvalidDishServings.
  ///
  /// In en, this message translates to:
  /// **'Skipped dish \"{name}\" with invalid base servings.'**
  String warningShoppingPreviewInvalidDishServings(String name);

  /// No description provided for @scannedPriceBarcodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Barcode is required.'**
  String get scannedPriceBarcodeRequired;

  /// No description provided for @scannedPriceAlreadyCurrent.
  ///
  /// In en, this message translates to:
  /// **'Price already current in this supermarket. No new price record created.'**
  String get scannedPriceAlreadyCurrent;

  /// No description provided for @scannedPriceNewCurrent.
  ///
  /// In en, this message translates to:
  /// **'New current price registered.'**
  String get scannedPriceNewCurrent;

  /// No description provided for @updateCurrentPrice.
  ///
  /// In en, this message translates to:
  /// **'Update current price'**
  String get updateCurrentPrice;

  /// No description provided for @priceMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Price must be greater than zero.'**
  String get priceMustBePositive;

  /// No description provided for @priceRecordWillBeCreated.
  ///
  /// In en, this message translates to:
  /// **'A new Price Record will be saved with the current date.'**
  String get priceRecordWillBeCreated;

  /// No description provided for @couldNotSavePrice.
  ///
  /// In en, this message translates to:
  /// **'Could not save price. Please try again.'**
  String get couldNotSavePrice;

  /// No description provided for @scanLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan shelf label'**
  String get scanLabel;

  /// No description provided for @labelCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Shelf label'**
  String get labelCaptureTitle;

  /// No description provided for @labelCaptureHint.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the shelf label. Keep the text inside the frame and avoid glare.'**
  String get labelCaptureHint;

  /// No description provided for @takeLabelPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takeLabelPhoto;

  /// No description provided for @chooseLabelPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseLabelPhoto;

  /// No description provided for @labelProcessing.
  ///
  /// In en, this message translates to:
  /// **'Reading label...'**
  String get labelProcessing;

  /// No description provided for @reviewLabelCapture.
  ///
  /// In en, this message translates to:
  /// **'Review shelf label'**
  String get reviewLabelCapture;

  /// No description provided for @labelScanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Shelf label scanning is not available on this platform.'**
  String get labelScanUnsupported;

  /// No description provided for @labelScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the shelf label. Try again.'**
  String get labelScanFailed;

  /// No description provided for @labelSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the product. Try again.'**
  String get labelSaveFailed;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakePhoto;

  /// No description provided for @recognizedText.
  ///
  /// In en, this message translates to:
  /// **'Recognized text'**
  String get recognizedText;

  /// No description provided for @noTextRecognized.
  ///
  /// In en, this message translates to:
  /// **'No text recognized.'**
  String get noTextRecognized;

  /// No description provided for @detectedPrices.
  ///
  /// In en, this message translates to:
  /// **'Detected prices'**
  String get detectedPrices;

  /// No description provided for @labelPhoto.
  ///
  /// In en, this message translates to:
  /// **'Shelf label photo'**
  String get labelPhoto;

  /// No description provided for @printedUnitPriceSummary.
  ///
  /// In en, this message translates to:
  /// **'Printed unit price: {value}'**
  String printedUnitPriceSummary(String value);

  /// No description provided for @labelWarningNoText.
  ///
  /// In en, this message translates to:
  /// **'No text was recognized. Enter the fields manually or retake the photo.'**
  String get labelWarningNoText;

  /// No description provided for @labelWarningMissingName.
  ///
  /// In en, this message translates to:
  /// **'No product name detected. Enter it manually.'**
  String get labelWarningMissingName;

  /// No description provided for @labelWarningMissingPrice.
  ///
  /// In en, this message translates to:
  /// **'No price detected. Enter it manually.'**
  String get labelWarningMissingPrice;

  /// No description provided for @labelWarningAmbiguousPrice.
  ///
  /// In en, this message translates to:
  /// **'Multiple prices detected. Check the price.'**
  String get labelWarningAmbiguousPrice;

  /// No description provided for @labelWarningMissingQuantity.
  ///
  /// In en, this message translates to:
  /// **'No package quantity detected. Enter it manually.'**
  String get labelWarningMissingQuantity;

  /// No description provided for @labelWarningMultipack.
  ///
  /// In en, this message translates to:
  /// **'Multipack detected. Enter the total package quantity.'**
  String get labelWarningMultipack;

  /// No description provided for @labelWarningUnitPriceMismatch.
  ///
  /// In en, this message translates to:
  /// **'Printed unit price ({value}) differs from the calculated price per unit.'**
  String labelWarningUnitPriceMismatch(String value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ca', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
