import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/supermarket.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_item_repository.dart';
import 'package:shopping_comparation_app/features/products/application/label_capture_service.dart';
import 'package:shopping_comparation_app/features/products/application/product_item_capture_module.dart';
import 'package:shopping_comparation_app/features/products/domain/label_capture/label_photo_source.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_ocr_port.dart';
import 'package:shopping_comparation_app/features/products/domain/label_ocr/label_ocr_result.dart';
import 'package:shopping_comparation_app/features/products/presentation/label_capture_page.dart';

void main() {
  testWidgets(
    'captures a label, prefills fields and saves after confirmation',
    (tester) async {
      final repository = _FakeRepository();
      final photoSource = _FakePhotoSource(paths: ['/tmp/label-1.jpg']);
      final ocrPort = _FakeOcrPort(
        results: const [
          LabelOcrResult(
            lines: [
              RecognizedLabelLine(text: 'LECHE ENTERA HACENDADO'),
              RecognizedLabelLine(text: '1 L'),
              RecognizedLabelLine(text: '1,45 €'),
              RecognizedLabelLine(text: '1,45 €/L'),
            ],
          ),
        ],
      );
      final capturePage = LabelCapturePage(
        captureService: LabelCaptureService(
          photoSource: photoSource,
          ocrPort: ocrPort,
        ),
        captureModule: ProductItemCaptureModule(
          productItemRepository: repository,
          productFamilyRepository: repository,
        ),
        families: repository.families,
        supermarkets: const [Supermarket(id: 1, name: 'Market')],
        lastUsedSupermarketId: 1,
      );

      await _openCapturePage(tester, capturePage);
      expect(find.text('Take photo'), findsOneWidget);

      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();

      expect(find.text('Review shelf label'), findsOneWidget);
      expect(_fieldText(tester, 'Name'), 'LECHE ENTERA HACENDADO');
      expect(_fieldText(tester, 'Price'), '1.45');
      expect(_fieldText(tester, 'Quantity'), '1');
      expect(
        find.textContaining('Printed unit price: 1.45 €/L'),
        findsOneWidget,
      );
      expect(find.text('Recognized text'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Family'), 'Dairy');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(repository.quickCaptures, hasLength(1));
      final capture = repository.quickCaptures.single;
      expect(capture.productName, 'LECHE ENTERA HACENDADO');
      expect(capture.price, 1.45);
      expect(capture.quantity, 1);
      expect(capture.unitType, 'L');
      expect(capture.supermarketId, 1);
      expect(capture.purchaseMode, isNull);
      expect(photoSource.deletedPaths, ['/tmp/label-1.jpg']);
      expect(find.text('open capture'), findsOneWidget);
    },
  );

  testWidgets('uses packaged semantics by default and allows fresh capture', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final capturePage = LabelCapturePage(
      captureService: LabelCaptureService(
        photoSource: _FakePhotoSource(paths: ['/tmp/label-fresh.jpg']),
        ocrPort: _FakeOcrPort(
          results: const [
            LabelOcrResult(
              lines: [
                RecognizedLabelLine(text: 'TOMÀQUETS'),
                RecognizedLabelLine(text: '1 kg'),
                RecognizedLabelLine(text: '2,50 €'),
              ],
            ),
          ],
        ),
      ),
      captureModule: ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      ),
      families: repository.families,
      supermarkets: const [Supermarket(id: 1, name: 'Market')],
      lastUsedSupermarketId: 1,
    );

    await _openCapturePage(tester, capturePage);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    final freshSwitch = find.widgetWithText(SwitchListTile, 'Fresh product');
    expect(tester.widget<SwitchListTile>(freshSwitch).value, isFalse);
    await tester.ensureVisible(freshSwitch);
    await tester.pumpAndSettle();
    await tester.tap(freshSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(freshSwitch).value, isTrue);

    await tester.enterText(find.widgetWithText(TextField, 'Family'), 'Produce');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.quickCaptures.single.purchaseMode, 'weighted');
  });

  testWidgets('shows warnings and lets the user pick an alternate price', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final capturePage = LabelCapturePage(
      captureService: LabelCaptureService(
        photoSource: _FakePhotoSource(paths: ['/tmp/label-2.jpg']),
        ocrPort: _FakeOcrPort(
          results: const [
            LabelOcrResult(
              lines: [
                RecognizedLabelLine(text: 'PASTA ESPAGUETI'),
                RecognizedLabelLine(text: '1,20 €'),
                RecognizedLabelLine(text: '1,50 €'),
              ],
            ),
          ],
        ),
      ),
      captureModule: ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      ),
      families: repository.families,
      supermarkets: const [Supermarket(id: 1, name: 'Market')],
      lastUsedSupermarketId: 1,
    );

    await _openCapturePage(tester, capturePage);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(
      find.text('Multiple prices detected. Check the price.'),
      findsOneWidget,
    );
    expect(find.text('Detected prices'), findsOneWidget);
    expect(find.text('€1.20'), findsOneWidget);
    expect(find.text('€1.50'), findsOneWidget);

    await tester.ensureVisible(find.text('€1.50'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('€1.50'));
    await tester.pump();
    expect(_fieldText(tester, 'Price'), '1.50');
  });

  testWidgets('asks for required fields and keeps the page open when invalid', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final capturePage = LabelCapturePage(
      captureService: LabelCaptureService(
        photoSource: _FakePhotoSource(paths: ['/tmp/label-3.jpg']),
        ocrPort: _FakeOcrPort(
          results: const [
            LabelOcrResult(lines: [RecognizedLabelLine(text: 'LECHE')]),
          ],
        ),
      ),
      captureModule: ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      ),
      families: repository.families,
      supermarkets: const [Supermarket(id: 1, name: 'Market')],
      lastUsedSupermarketId: 1,
    );

    await _openCapturePage(tester, capturePage);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(find.text('No price detected. Enter it manually.'), findsOneWidget);
    expect(
      find.text('No package quantity detected. Enter it manually.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Family'),
      'Vegetables',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();

    expect(find.text('Please fill in all required fields.'), findsOneWidget);
    expect(repository.quickCaptures, isEmpty);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Price'), '1.25');
    await tester.enterText(find.widgetWithText(TextField, 'Quantity'), '1');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.quickCaptures, hasLength(1));
  });

  testWidgets('retake replaces the photo and fields, cancel cleans up photo', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final photoSource = _FakePhotoSource(
      paths: ['/tmp/label-a.jpg', '/tmp/label-b.jpg'],
    );
    final ocrPort = _FakeOcrPort(
      results: const [
        LabelOcrResult(
          lines: [
            RecognizedLabelLine(text: 'LECHE'),
            RecognizedLabelLine(text: '1 L'),
            RecognizedLabelLine(text: '1,45 €'),
          ],
        ),
        LabelOcrResult(
          lines: [
            RecognizedLabelLine(text: 'PASTA'),
            RecognizedLabelLine(text: '500 g'),
            RecognizedLabelLine(text: '1,20 €'),
          ],
        ),
      ],
    );
    final capturePage = LabelCapturePage(
      captureService: LabelCaptureService(
        photoSource: photoSource,
        ocrPort: ocrPort,
      ),
      captureModule: ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      ),
      families: repository.families,
      supermarkets: const [Supermarket(id: 1, name: 'Market')],
      lastUsedSupermarketId: 1,
    );

    await _openCapturePage(tester, capturePage);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 'Name'), 'LECHE');

    await tester.tap(find.widgetWithText(OutlinedButton, 'Retake'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester, 'Name'), 'PASTA');
    expect(_fieldText(tester, 'Quantity'), '500');
    expect(photoSource.deletedPaths, ['/tmp/label-a.jpg']);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(photoSource.deletedPaths, ['/tmp/label-a.jpg', '/tmp/label-b.jpg']);
    expect(find.text('open capture'), findsOneWidget);
  });

  testWidgets('restores review controls and keeps fields when save fails', (
    tester,
  ) async {
    final repository = _FakeRepository(saveError: StateError('db failed'));
    final capturePage = LabelCapturePage(
      captureService: LabelCaptureService(
        photoSource: _FakePhotoSource(paths: ['/tmp/label-save-fail.jpg']),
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
      ),
      captureModule: ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      ),
      families: repository.families,
      supermarkets: const [Supermarket(id: 1, name: 'Market')],
      lastUsedSupermarketId: 1,
    );

    await _openCapturePage(tester, capturePage);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Family'), 'Dairy');

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save the product. Try again.'), findsOneWidget);
    expect(find.text('Review shelf label'), findsOneWidget);
    expect(_fieldText(tester, 'Name'), 'LECHE ENTERA');
    expect(_fieldText(tester, 'Price'), '1.45');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNotNull,
    );

    repository.saveError = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.quickCaptures, hasLength(1));
  });

  testWidgets('blocks back navigation while save is in progress', (
    tester,
  ) async {
    final saveBlocker = Completer<void>();
    final repository = _FakeRepository(saveCompleter: saveBlocker);
    final capturePage = LabelCapturePage(
      captureService: LabelCaptureService(
        photoSource: _FakePhotoSource(paths: ['/tmp/label-saving.jpg']),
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
      ),
      captureModule: ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      ),
      families: repository.families,
      supermarkets: const [Supermarket(id: 1, name: 'Market')],
      lastUsedSupermarketId: 1,
    );

    await _openCapturePage(tester, capturePage);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Family'), 'Dairy');

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();

    expect(find.text('Review shelf label'), findsOneWidget);
    expect(repository.quickCaptures, isEmpty);

    saveBlocker.complete();
    await tester.pumpAndSettle();

    expect(repository.quickCaptures, hasLength(1));
    expect(find.text('open capture'), findsOneWidget);
  });

  testWidgets('shows a friendly error and stays on capture when OCR fails', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final photoSource = _FakePhotoSource(paths: ['/tmp/label-fail.jpg']);
    final capturePage = LabelCapturePage(
      captureService: LabelCaptureService(
        photoSource: photoSource,
        ocrPort: _FakeOcrPort(error: StateError('ocr failed')),
      ),
      captureModule: ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      ),
      families: repository.families,
      supermarkets: const [Supermarket(id: 1, name: 'Market')],
      lastUsedSupermarketId: 1,
    );

    await _openCapturePage(tester, capturePage);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not read the shelf label. Try again.'),
      findsOneWidget,
    );
    expect(find.text('Take photo'), findsOneWidget);
    expect(photoSource.deletedPaths, ['/tmp/label-fail.jpg']);
  });
}

Future<void> _openCapturePage(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(
                context,
              ).push<bool>(MaterialPageRoute(builder: (_) => page)),
              child: const Text('open capture'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open capture'));
  await tester.pumpAndSettle();
}

String _fieldText(WidgetTester tester, String label) {
  final field = tester.widget<TextField>(find.widgetWithText(TextField, label));
  return field.controller!.text;
}

class _FakePhotoSource implements LabelPhotoSource {
  _FakePhotoSource({List<String> paths = const []}) : paths = List.of(paths);

  final List<String> paths;
  final List<String> deletedPaths = [];

  @override
  bool get isSupported => true;

  @override
  Future<String?> pickPhoto(LabelPhotoSourceType sourceType) async {
    if (paths.isEmpty) return null;
    return paths.removeAt(0);
  }

  @override
  Future<void> deletePhoto(String imagePath) async {
    deletedPaths.add(imagePath);
  }
}

class _FakeOcrPort implements LabelOcrPort {
  _FakeOcrPort({List<LabelOcrResult> results = const [], this.error})
    : results = List.of(results);

  final List<LabelOcrResult> results;
  final Object? error;

  @override
  bool get isSupported => true;

  @override
  Future<LabelOcrResult> recognizeImage(String imagePath) async {
    if (error != null) throw error!;
    if (results.isEmpty) return const LabelOcrResult.empty();
    return results.removeAt(0);
  }
}

class _QuickCapture {
  const _QuickCapture({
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

class _FakeRepository
    implements ProductItemRepository, ProductFamilyRepository {
  _FakeRepository({this.saveError, this.saveCompleter});

  Object? saveError;
  final Completer<void>? saveCompleter;

  final List<ProductFamily> families = const [
    ProductFamily(
      id: 1,
      name: 'Dairy',
      shoppingUnit: 'liter',
      purchaseMode: 'packaged',
    ),
  ];
  final List<_QuickCapture> quickCaptures = [];

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async => families;

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() async => families;

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async => 1;

  @override
  Future<int> saveProductFamily(ProductFamily family) async => 1;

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
    if (saveCompleter != null) {
      await saveCompleter!.future;
    }
    if (saveError != null) throw saveError!;
    quickCaptures.add(
      _QuickCapture(
        productName: productName,
        familyId: familyId,
        supermarketId: supermarketId,
        price: price,
        quantity: quantity,
        unitType: unitType,
        purchaseMode: purchaseMode,
        barcode: barcode,
      ),
    );
    return 1;
  }

  @override
  Future<int> saveProductItem(ProductItem item) async => 1;

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async => const [];
}
