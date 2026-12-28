import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_comparation_app/core/localization/app_message.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_family.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/product_item.dart';
import 'package:shopping_comparation_app/features/persistence/domain/entities/supermarket.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_family_repository.dart';
import 'package:shopping_comparation_app/features/persistence/domain/repositories/product_item_repository.dart';
import 'package:shopping_comparation_app/features/products/application/product_item_capture_module.dart';

void main() {
  group('buildDefaults', () {
    test('returns null when there are no active supermarkets', () {
      final repository = _FakeRepository();
      final module = ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      );

      final defaults = module.buildDefaults(
        item: null,
        families: const [],
        supermarkets: const [],
      );

      expect(defaults, isNull);
    });

    test('builds edit defaults from item and family name', () {
      final repository = _FakeRepository();
      final module = ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      );
      final item = _item(
        id: 7,
        productFamilyId: 2,
        supermarketId: 9,
        unitType: 'l',
      );

      final defaults = module.buildDefaults(
        item: item,
        families: const [ProductFamily(id: 2, name: 'Lácteos')],
        supermarkets: const [
          Supermarket(id: 1, name: 'First'),
          Supermarket(id: 9, name: 'Second'),
        ],
        lastUsedSupermarketId: 1,
        defaultFreshCapture: true,
      );

      expect(defaults, isNotNull);
      expect(defaults!.name, 'Milk');
      expect(defaults.familyName, 'Lácteos');
      expect(defaults.priceText, '1.5');
      expect(defaults.quantityText, '1.0');
      expect(defaults.unitType, 'L');
      expect(defaults.supermarketId, 9);
      expect(defaults.isFreshCapture, isFalse);
    });

    test('prefers active last used supermarket for new items', () {
      final repository = _FakeRepository();
      final module = ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      );

      final defaults = module.buildDefaults(
        item: null,
        families: const [],
        supermarkets: const [
          Supermarket(id: 1, name: 'First'),
          Supermarket(id: 2, name: 'Last used'),
        ],
        lastUsedSupermarketId: 2,
        defaultFreshCapture: true,
      );

      expect(defaults, isNotNull);
      expect(defaults!.supermarketId, 2);
      expect(defaults.unitType, 'kg');
      expect(defaults.name, isEmpty);
      expect(defaults.familyName, isEmpty);
      expect(defaults.priceText, isEmpty);
      expect(defaults.quantityText, isEmpty);
      expect(defaults.isFreshCapture, isTrue);
    });

    test(
      'falls back to first active supermarket when last used is missing',
      () {
        final repository = _FakeRepository();
        final module = ProductItemCaptureModule(
          productItemRepository: repository,
          productFamilyRepository: repository,
        );

        final defaults = module.buildDefaults(
          item: null,
          families: const [],
          supermarkets: const [
            Supermarket(id: 1, name: 'First'),
            Supermarket(id: 2, name: 'Second'),
          ],
          lastUsedSupermarketId: 99,
        );

        expect(defaults, isNotNull);
        expect(defaults!.supermarketId, 1);
        expect(defaults.isFreshCapture, isFalse);
      },
    );
  });

  group('save', () {
    test(
      'returns invalidInput without repository calls for incomplete form',
      () async {
        final repository = _FakeRepository();
        final module = ProductItemCaptureModule(
          productItemRepository: repository,
          productFamilyRepository: repository,
        );

        final invalidCases = [
          const ProductItemCaptureSubmission(
            name: ' ',
            familyName: 'Family',
            priceText: '1',
            quantityText: '1',
            unitType: 'kg',
            supermarketId: 1,
          ),
          const ProductItemCaptureSubmission(
            name: 'Item',
            familyName: '',
            priceText: '1',
            quantityText: '1',
            unitType: 'kg',
            supermarketId: 1,
          ),
          const ProductItemCaptureSubmission(
            name: 'Item',
            familyName: 'Family',
            priceText: 'abc',
            quantityText: '1',
            unitType: 'kg',
            supermarketId: 1,
          ),
          const ProductItemCaptureSubmission(
            name: 'Item',
            familyName: 'Family',
            priceText: '0',
            quantityText: '1',
            unitType: 'kg',
            supermarketId: 1,
          ),
          const ProductItemCaptureSubmission(
            name: 'Item',
            familyName: 'Family',
            priceText: '1',
            quantityText: '0',
            unitType: 'kg',
            supermarketId: 1,
          ),
        ];

        for (final submission in invalidCases) {
          final result = await module.save(item: null, submission: submission);

          expect(result.outcome, ProductItemCaptureOutcome.invalidInput);
          expect(result.message, isNull);
        }
        expect(repository.getFamiliesCalls, 0);
        expect(repository.savedItems, isEmpty);
        expect(repository.quickCaptures, isEmpty);
      },
    );

    test('returns invalidInput for non-finite price or quantity', () async {
      final repository = _FakeRepository();
      final module = ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      );

      final nonFiniteCases = [
        const ProductItemCaptureSubmission(
          name: 'Item',
          familyName: 'Family',
          priceText: 'NaN',
          quantityText: '1',
          unitType: 'kg',
          supermarketId: 1,
        ),
        const ProductItemCaptureSubmission(
          name: 'Item',
          familyName: 'Family',
          priceText: '1',
          quantityText: 'NaN',
          unitType: 'kg',
          supermarketId: 1,
        ),
        const ProductItemCaptureSubmission(
          name: 'Item',
          familyName: 'Family',
          priceText: 'Infinity',
          quantityText: '1',
          unitType: 'kg',
          supermarketId: 1,
        ),
        const ProductItemCaptureSubmission(
          name: 'Item',
          familyName: 'Family',
          priceText: '1',
          quantityText: 'Infinity',
          unitType: 'kg',
          supermarketId: 1,
        ),
      ];

      for (final submission in nonFiniteCases) {
        final result = await module.save(item: null, submission: submission);

        expect(result.outcome, ProductItemCaptureOutcome.invalidInput);
      }
      expect(repository.getFamiliesCalls, 0);
      expect(repository.savedItems, isEmpty);
      expect(repository.quickCaptures, isEmpty);
    });

    test('returns family validation error and does not save', () async {
      final repository = _FakeRepository(
        families: const [
          ProductFamily(
            id: 1,
            name: 'Milk',
            shoppingUnit: 'piece',
            purchaseMode: 'packaged',
          ),
        ],
      );
      final module = ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      );

      final result = await module.save(
        item: null,
        submission: const ProductItemCaptureSubmission(
          name: 'Milk',
          familyName: 'Milk',
          priceText: '1.5',
          quantityText: '1',
          unitType: 'kg',
          supermarketId: 1,
        ),
      );

      expect(result.outcome, ProductItemCaptureOutcome.validationFailed);
      expect(
        result.message,
        const AppMessage(
          AppMessageCode.shoppingUnitIncompatibleWithPackageUnit,
        ),
      );
      expect(repository.resolvedFamilyNames, isEmpty);
      expect(repository.savedItems, isEmpty);
      expect(repository.quickCaptures, isEmpty);
    });

    test('creates fresh quick capture with resolved new family', () async {
      final repository = _FakeRepository(resolvedFamilyId: 9);
      final module = ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      );

      final result = await module.save(
        item: null,
        submission: const ProductItemCaptureSubmission(
          name: ' Tomatoes ',
          familyName: ' Veggies ',
          priceText: ' 2.75 ',
          quantityText: ' 1.1 ',
          unitType: 'kg',
          supermarketId: 4,
          isFreshCapture: true,
        ),
      );

      expect(result.outcome, ProductItemCaptureOutcome.saved);
      expect(repository.lastOnlyActiveFamilies, isTrue);
      expect(repository.resolvedFamilyNames, ['Veggies']);
      expect(repository.quickCaptures, hasLength(1));
      final capture = repository.quickCaptures.single;
      expect(capture.productName, 'Tomatoes');
      expect(capture.familyId, 9);
      expect(capture.supermarketId, 4);
      expect(capture.price, 2.75);
      expect(capture.quantity, 1.1);
      expect(capture.unitType, 'kg');
      expect(capture.purchaseMode, 'weighted');
      expect(capture.barcode, isNull);
      expect(repository.savedItems, isEmpty);
    });

    test(
      'saves millilitre capture for a new family without shopping unit',
      () async {
        final repository = _FakeRepository(resolvedFamilyId: 11);
        final module = ProductItemCaptureModule(
          productItemRepository: repository,
          productFamilyRepository: repository,
        );

        final result = await module.save(
          item: null,
          submission: const ProductItemCaptureSubmission(
            name: 'Water',
            familyName: 'Drinks',
            priceText: '0.80',
            quantityText: '330',
            unitType: 'ml',
            supermarketId: 1,
          ),
        );

        expect(result.outcome, ProductItemCaptureOutcome.saved);
        expect(repository.quickCaptures, hasLength(1));
        final capture = repository.quickCaptures.single;
        expect(capture.unitType, 'ml');
        expect(capture.purchaseMode, isNull);
      },
    );

    test(
      'reuses existing normalized family and omits purchase mode for non-fresh capture',
      () async {
        final repository = _FakeRepository(
          families: const [
            ProductFamily(
              id: 5,
              name: 'Lácteos',
              shoppingUnit: 'liter',
              purchaseMode: 'packaged',
            ),
          ],
        );
        final module = ProductItemCaptureModule(
          productItemRepository: repository,
          productFamilyRepository: repository,
        );

        final result = await module.save(
          item: null,
          submission: const ProductItemCaptureSubmission(
            name: 'Milk',
            familyName: 'lacteos',
            priceText: '1.5',
            quantityText: '1',
            unitType: 'l',
            supermarketId: 2,
          ),
        );

        expect(result.outcome, ProductItemCaptureOutcome.saved);
        expect(repository.resolvedFamilyNames, isEmpty);
        final capture = repository.quickCaptures.single;
        expect(capture.familyId, 5);
        expect(capture.unitType, 'L');
        expect(capture.purchaseMode, isNull);
      },
    );

    test('uses piece purchase mode for fresh unit capture', () async {
      final repository = _FakeRepository(
        families: const [
          ProductFamily(
            id: 3,
            name: 'Eggs',
            shoppingUnit: 'piece',
            purchaseMode: 'piece',
          ),
        ],
      );
      final module = ProductItemCaptureModule(
        productItemRepository: repository,
        productFamilyRepository: repository,
      );

      final result = await module.save(
        item: null,
        submission: const ProductItemCaptureSubmission(
          name: 'Eggs',
          familyName: 'Eggs',
          priceText: '3',
          quantityText: '12',
          unitType: 'unit',
          supermarketId: 1,
          isFreshCapture: true,
        ),
      );

      expect(result.outcome, ProductItemCaptureOutcome.saved);
      expect(repository.quickCaptures.single.purchaseMode, 'piece');
    });

    test(
      'preserves edit payload behavior and existing item metadata',
      () async {
        final repository = _FakeRepository(
          families: const [
            ProductFamily(
              id: 5,
              name: 'Lácteos',
              shoppingUnit: 'liter',
              purchaseMode: 'packaged',
            ),
          ],
        );
        final module = ProductItemCaptureModule(
          productItemRepository: repository,
          productFamilyRepository: repository,
        );
        final original = _item(
          id: 7,
          productFamilyId: 1,
          supermarketId: 1,
          unitType: 'kg',
          barcode: '123456',
          isActive: false,
        );

        final result = await module.save(
          item: original,
          submission: const ProductItemCaptureSubmission(
            name: ' Whole Milk ',
            familyName: 'lacteos',
            priceText: '2',
            quantityText: '2',
            unitType: 'l',
            supermarketId: 2,
            isFreshCapture: true,
          ),
        );

        expect(result.outcome, ProductItemCaptureOutcome.saved);
        expect(repository.quickCaptures, isEmpty);
        expect(repository.resolvedFamilyNames, isEmpty);
        final saved = repository.savedItems.single;
        expect(saved.id, 7);
        expect(saved.name, 'Whole Milk');
        expect(saved.isActive, isFalse);
        expect(saved.productFamilyId, 5);
        expect(saved.supermarketId, 2);
        expect(saved.price, 2);
        expect(saved.quantity, 2);
        expect(saved.unitType, 'L');
        expect(saved.pricePerQuantity, 1);
        expect(saved.packageQuantityAmount, 2);
        expect(saved.packageQuantityUnit, 'L');
        expect(saved.normalizedMeasurementUnit, 'l');
        expect(saved.dateAdded, original.dateAdded);
        expect(saved.isCurrentPrice, isTrue);
        expect(saved.barcode, '123456');
      },
    );
  });
}

ProductItem _item({
  int? id,
  required int productFamilyId,
  required int supermarketId,
  required String unitType,
  String? barcode,
  bool isActive = true,
}) {
  return ProductItem(
    id: id,
    name: 'Milk',
    isActive: isActive,
    productFamilyId: productFamilyId,
    supermarketId: supermarketId,
    price: 1.5,
    quantity: 1,
    unitType: unitType,
    pricePerQuantity: 1.5,
    dateAdded: DateTime(2026, 1, 2),
    barcode: barcode,
  );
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
  _FakeRepository({this.families = const [], this.resolvedFamilyId = 1});

  final List<ProductFamily> families;
  final int resolvedFamilyId;
  final List<ProductItem> savedItems = [];
  final List<_QuickCapture> quickCaptures = [];
  final List<String> resolvedFamilyNames = [];
  int getFamiliesCalls = 0;
  bool? lastOnlyActiveFamilies;

  @override
  Future<List<ProductFamily>> getProductFamilies({
    bool onlyActive = true,
  }) async {
    getFamiliesCalls++;
    lastOnlyActiveFamilies = onlyActive;
    return families;
  }

  @override
  Future<int> resolveProductFamilyIdByName(String familyName) async {
    resolvedFamilyNames.add(familyName);
    return resolvedFamilyId;
  }

  @override
  Future<int?> findProductFamilyIdByName(String familyName) async => null;

  @override
  Future<List<ProductFamily>> getActiveShoppingFamilies() async => families;

  @override
  Future<int> saveProductFamily(ProductFamily family) async => 1;

  @override
  Future<List<ProductItem>> getProductItems({
    int? productFamilyId,
    int? supermarketId,
    bool onlyCurrentPrice = true,
  }) async => const [];

  @override
  Future<int> saveProductItem(ProductItem item) async {
    savedItems.add(item);
    return 1;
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
}
