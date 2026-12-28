import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/home/presentation/pages/product_items_page.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/barcode_match_result.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/scanned_price_registration_result.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/supermarket.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/price_record_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_item_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/supermarket_repository.dart';

void main() {
  testWidgets('filters product items by active status with active default', (
    tester,
  ) async {
    final repository = _ProductsRepository(
      items: [
        ProductItem(
          id: 1,
          name: 'Active apples',
          productFamilyId: 1,
          supermarketId: 1,
          price: 2,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 2,
          dateAdded: DateTime(2026, 1, 2),
        ),
        ProductItem(
          id: 2,
          name: 'Old bread',
          isActive: false,
          productFamilyId: 1,
          supermarketId: 1,
          price: 1,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 1,
          dateAdded: DateTime(2026, 1, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Active apples'), findsOneWidget);
    expect(find.textContaining('Old bread'), findsNothing);

    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Active apples'), findsNothing);
    expect(find.textContaining('Old bread'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Active apples'), findsOneWidget);
    expect(find.textContaining('Old bread'), findsOneWidget);
  });

  testWidgets('editing an inactive product item keeps it inactive', (
    tester,
  ) async {
    final repository = _ProductsRepository(
      items: [
        ProductItem(
          id: 2,
          name: 'Old bread',
          isActive: false,
          productFamilyId: 1,
          supermarketId: 1,
          price: 1,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 1,
          dateAdded: DateTime(2026, 1, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Old bread'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.lastSavedItem, isNotNull);
    expect(repository.lastSavedItem!.isActive, isFalse);
  });

  testWidgets('hides historical prices by default and reloads when toggled', (
    tester,
  ) async {
    final repository = _ProductsRepository(
      items: [
        ProductItem(
          id: 1,
          name: 'Active apples',
          productFamilyId: 1,
          supermarketId: 1,
          price: 2,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 2,
          dateAdded: DateTime(2026, 1, 2),
        ),
        ProductItem(
          id: 2,
          name: 'Historical pears',
          isCurrentPrice: false,
          productFamilyId: 1,
          supermarketId: 1,
          price: 3,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 3,
          dateAdded: DateTime(2026, 1, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.onlyCurrentPriceRequests, [true]);
    expect(find.textContaining('Active apples'), findsOneWidget);
    expect(find.textContaining('Historical pears'), findsNothing);
    expect(find.text('Historical'), findsNothing);

    await tester.tap(find.text('Only current prices'));
    await tester.pumpAndSettle();

    expect(repository.onlyCurrentPriceRequests, [true, false]);
    expect(find.textContaining('Active apples'), findsOneWidget);
    expect(find.textContaining('Historical pears'), findsOneWidget);
    expect(find.text('Historical'), findsOneWidget);

    await tester.tap(find.text('Only current prices'));
    await tester.pumpAndSettle();

    expect(repository.onlyCurrentPriceRequests, [true, false, true]);
    expect(find.textContaining('Historical pears'), findsNothing);
    expect(find.text('Historical'), findsNothing);
  });

  testWidgets('search composes with the current price filter', (tester) async {
    final repository = _ProductsRepository(
      items: [
        ProductItem(
          id: 1,
          name: 'Active apples',
          productFamilyId: 1,
          supermarketId: 1,
          price: 2,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 2,
          dateAdded: DateTime(2026, 1, 2),
        ),
        ProductItem(
          id: 2,
          name: 'Historical pears',
          isCurrentPrice: false,
          productFamilyId: 1,
          supermarketId: 1,
          price: 3,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 3,
          dateAdded: DateTime(2026, 1, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Search'),
      'Historical pears',
    );
    await tester.pump();
    expect(find.text('No products'), findsOneWidget);

    await tester.tap(find.text('Only current prices'));
    await tester.pumpAndSettle();
    expect(find.text('Historical pears · Market'), findsOneWidget);

    await tester.tap(find.text('Only current prices'));
    await tester.pumpAndSettle();
    expect(find.text('No products'), findsOneWidget);
  });

  testWidgets('current price filter composes with active status filter', (
    tester,
  ) async {
    final repository = _ProductsRepository(
      items: [
        ProductItem(
          id: 1,
          name: 'Historical pears',
          isCurrentPrice: false,
          productFamilyId: 1,
          supermarketId: 1,
          price: 3,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 3,
          dateAdded: DateTime(2026, 1, 1),
        ),
        ProductItem(
          id: 2,
          name: 'Deleted historical bread',
          isActive: false,
          isCurrentPrice: false,
          productFamilyId: 1,
          supermarketId: 1,
          price: 1,
          quantity: 1,
          unitType: 'kg',
          pricePerQuantity: 1,
          dateAdded: DateTime(2026, 1, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Only current prices'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Historical pears'), findsOneWidget);
    expect(find.textContaining('Deleted historical bread'), findsNothing);

    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Historical pears'), findsNothing);
    expect(find.textContaining('Deleted historical bread'), findsOneWidget);
  });
}

class _ProductsRepository
    implements
        ProductItemRepository,
        ProductFamilyRepository,
        SupermarketRepository,
        PriceRecordRepository {
  _ProductsRepository({required this.items});

  final List<ProductItem> items;
  final List<bool> onlyCurrentPriceRequests = [];
  ProductItem? lastSavedItem;

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async {
    onlyCurrentPriceRequests.add(onlyCurrentPrice);
    return onlyCurrentPrice
        ? items.where((item) => item.isCurrentPrice).toList()
        : List<ProductItem>.of(items);
  }

  @override
  Future<int> saveProductItem(ProductItem item) async {
    lastSavedItem = item;
    return item.id ?? 0;
  }

  @override
  Future<int> saveQuickProductItem({
    required String productName,
    required int familyId,
    required int supermarketId,
    required double price,
    required double quantity,
    required String unitType,
    String? purchaseMode,
    String? barcode,
  }) async =>
      0;

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async =>
      const [
        ProductFamily(
          id: 1,
          name: 'Bakery',
          shoppingUnit: 'kilogram',
          purchaseMode: 'packaged',
        ),
      ];

  @override
  Future<int> saveProductFamily(ProductFamily family) async => 1;

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() async => const [];

  @override
  Future<List<Supermarket>> getSupermarkets({bool onlyActive = true}) async =>
      const [Supermarket(id: 1, name: 'Market')];

  @override
  Future<int> saveSupermarket(Supermarket supermarket) async => 1;

  @override
  Future<int?> getLastUsedSupermarketId() async => 1;

  @override
  Future<List<BarcodeMatchResult>> findCurrentActiveByBarcode(
    String barcode,
  ) async =>
      const [];

  @override
  Future<ScannedPriceRegistrationResult> registerScannedPrice({
    required String barcode,
    required String productName,
    required int familyId,
    required int supermarketId,
    required double price,
    required double quantity,
    required String unitType,
  }) async =>
      const ScannedPriceRegistrationResult(
        created: false,
        outcome: ScannedPriceRegistrationOutcome.barcodeRequired,
      );

  @override
  Future<ScannedPriceRegistrationResult> registerPriceForCatalogProduct({
    required int catalogProductId,
    required int supermarketId,
    required double price,
  }) async =>
      const ScannedPriceRegistrationResult(
        created: false,
        outcome: ScannedPriceRegistrationOutcome.alreadyCurrent,
      );
}
