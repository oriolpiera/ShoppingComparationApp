import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/home/presentation/pages/product_items_page.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/barcode_match_result.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/scanned_price_registration_result.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_item_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/price_record_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/supermarket_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/supermarket.dart';

void main() {
  testWidgets('fresh capture uses weighted semantics by default for kg items', (
    tester,
  ) async {
    final repository = _CapturingRepo();

    await tester.pumpWidget(MaterialApp(
      home: ProductItemsPage(
        productItemRepository: repository,
        productFamilyRepository: repository,
        supermarketRepository: repository,
        priceRecordRepository: repository,
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Fresh'));
    await tester.pumpAndSettle();

    expect(find.text('Add fresh product'), findsOneWidget);
    expect(
      find.widgetWithText(SwitchListTile, 'Fresh product'),
      findsOneWidget,
    );

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Tomatoes');
    await tester.enterText(
      find.widgetWithText(TextField, 'Family'),
      'Tomatoes',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Price'), '2.75');
    await tester.enterText(find.widgetWithText(TextField, 'Quantity'), '1.1');

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.lastQuickCapture, isNotNull);
    expect(repository.lastQuickCapture!.barcode, isNull);
    expect(repository.lastQuickCapture!.purchaseMode, 'weighted');
    expect(repository.lastQuickCapture!.unitType, 'kg');
  });
}

class _QuickCaptureCall {
  const _QuickCaptureCall({
    required this.productName,
    required this.familyId,
    required this.supermarketId,
    required this.price,
    required this.quantity,
    required this.unitType,
    required this.purchaseMode,
    required this.barcode,
  });

  final String productName;
  final int familyId;
  final int supermarketId;
  final double price;
  final double quantity;
  final String unitType;
  final String? purchaseMode;
  final String? barcode;
}

class _CapturingRepo
    implements
        ProductItemRepository,
        ProductFamilyRepository,
        SupermarketRepository,
        PriceRecordRepository {
  _QuickCaptureCall? lastQuickCapture;

  @override
  Future<List<BarcodeMatchResult>> findCurrentActiveByBarcode(
    String barcode,
  ) async =>
      [];

  @override
  Future<int?> getLastUsedSupermarketId() async => 1;

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async =>
      const [];

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() async => const [];

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async =>
      [];

  @override
  Future<List<Supermarket>> getSupermarkets({bool onlyActive = true}) async => [
        Supermarket(id: 1, name: 'Market'),
      ];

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

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<int> saveProductItem(ProductItem item) async => 1;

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
  }) async {
    lastQuickCapture = _QuickCaptureCall(
      productName: productName,
      familyId: familyId,
      supermarketId: supermarketId,
      price: price,
      quantity: quantity,
      unitType: unitType,
      purchaseMode: purchaseMode,
      barcode: barcode,
    );
    return 1;
  }

  @override
  Future<int> saveProductFamily(ProductFamily family) async => 1;

  @override
  Future<int> saveSupermarket(Supermarket supermarket) async => 1;
}
