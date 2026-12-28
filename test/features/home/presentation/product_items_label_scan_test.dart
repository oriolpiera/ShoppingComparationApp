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
import 'package:shopping_comparation_app/features/products/application/label_capture_service.dart';
import 'package:shopping_comparation_app/features/products/domain/label_capture/label_photo_source.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_ocr_port.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_ocr_result.dart';

void main() {
  testWidgets(
    'opens label capture from product items and saves reviewed data',
    (tester) async {
      final repository = _ProductsRepository();
      final service = LabelCaptureService(
        photoSource: _FakePhotoSource(paths: ['/tmp/label.jpg']),
        ocrPort: _FakeOcrPort(
          results: const [
            LabelOcrResult(
              lines: [
                RecognizedLabelLine(text: 'LECHE ENTERA'),
                RecognizedLabelLine(text: '1 L'),
                RecognizedLabelLine(text: '1,45 €'),
              ],
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ProductItemsPage(
            productItemRepository: repository,
            productFamilyRepository: repository,
            supermarketRepository: repository,
            priceRecordRepository: repository,
            labelCaptureService: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Scan shelf label'));
      await tester.pumpAndSettle();
      expect(find.text('Shelf label'), findsOneWidget);

      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();
      expect(find.text('Review shelf label'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Family'), 'Dairy');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(repository.getProductItemsCalls, greaterThanOrEqualTo(2));
      expect(repository.lastQuickCapture, isNotNull);
      expect(repository.lastQuickCapture!.productName, 'LECHE ENTERA');
      expect(repository.lastQuickCapture!.price, 1.45);
      expect(repository.lastQuickCapture!.quantity, 1);
      expect(repository.lastQuickCapture!.unitType, 'L');
    },
  );

  testWidgets('shows unsupported message when label scanning is unavailable', (
    tester,
  ) async {
    final repository = _ProductsRepository();
    final service = LabelCaptureService(
      photoSource: _FakePhotoSource(supported: false),
      ocrPort: _FakeOcrPort(supported: true),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductItemsPage(
          productItemRepository: repository,
          productFamilyRepository: repository,
          supermarketRepository: repository,
          priceRecordRepository: repository,
          labelCaptureService: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Scan shelf label'));
    await tester.pumpAndSettle();

    expect(
      find.text('Shelf label scanning is not available on this platform.'),
      findsOneWidget,
    );
    expect(find.text('Shelf label'), findsNothing);
  });
}

class _FakePhotoSource implements LabelPhotoSource {
  _FakePhotoSource({List<String> paths = const [], this.supported = true})
    : paths = List.of(paths);

  final List<String> paths;
  final bool supported;

  @override
  bool get isSupported => supported;

  @override
  Future<String?> pickPhoto(LabelPhotoSourceType sourceType) async {
    if (paths.isEmpty) return null;
    return paths.removeAt(0);
  }

  @override
  Future<void> deletePhoto(String imagePath) async {}
}

class _FakeOcrPort implements LabelOcrPort {
  _FakeOcrPort({List<LabelOcrResult> results = const [], this.supported = true})
    : results = List.of(results);

  final List<LabelOcrResult> results;
  final bool supported;

  @override
  bool get isSupported => supported;

  @override
  Future<LabelOcrResult> recognizeImage(String imagePath) async {
    if (results.isEmpty) return const LabelOcrResult.empty();
    return results.removeAt(0);
  }
}

class _QuickCapture {
  const _QuickCapture({
    required this.productName,
    required this.price,
    required this.quantity,
    required this.unitType,
  });

  final String productName;
  final double price;
  final double quantity;
  final String unitType;
}

class _ProductsRepository
    implements
        ProductItemRepository,
        ProductFamilyRepository,
        SupermarketRepository,
        PriceRecordRepository {
  int getProductItemsCalls = 0;
  _QuickCapture? lastQuickCapture;

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async {
    getProductItemsCalls++;
    return const [];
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
  }) async {
    lastQuickCapture = _QuickCapture(
      productName: productName,
      price: price,
      quantity: quantity,
      unitType: unitType,
    );
    return 1;
  }

  @override
  Future<int> saveProductItem(ProductItem item) async => 1;

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async => const [
    ProductFamily(
      id: 1,
      name: 'Dairy',
      shoppingUnit: 'liter',
      purchaseMode: 'packaged',
    ),
  ];

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() async => const [];

  @override
  Future<int> saveProductFamily(ProductFamily family) async => 1;

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async => 1;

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
  ) async => const [];

  @override
  Future<ScannedPriceRegistrationResult> registerScannedPrice({
    required String barcode,
    required String productName,
    required int familyId,
    required int supermarketId,
    required double price,
    required double quantity,
    required String unitType,
  }) async => const ScannedPriceRegistrationResult(
    created: false,
    outcome: ScannedPriceRegistrationOutcome.barcodeRequired,
  );

  @override
  Future<ScannedPriceRegistrationResult> registerPriceForCatalogProduct({
    required int catalogProductId,
    required int supermarketId,
    required double price,
  }) async => const ScannedPriceRegistrationResult(
    created: false,
    outcome: ScannedPriceRegistrationOutcome.alreadyCurrent,
  );
}
