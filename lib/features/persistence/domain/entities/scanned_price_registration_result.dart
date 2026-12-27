import 'catalog_product.dart';
import 'price_record.dart';

enum ScannedPriceRegistrationOutcome {
  barcodeRequired,
  alreadyCurrent,
  newCurrent,
}

class ScannedPriceRegistrationResult {
  const ScannedPriceRegistrationResult({
    required this.created,
    required this.outcome,
    this.catalogProduct,
    this.priceRecord,
  });

  final bool created;
  final ScannedPriceRegistrationOutcome outcome;
  final CatalogProduct? catalogProduct;
  final PriceRecord? priceRecord;
}
