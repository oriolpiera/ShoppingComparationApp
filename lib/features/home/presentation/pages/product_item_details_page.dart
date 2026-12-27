import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/l10n.dart';
import '../../../persistence/domain/entities/product_item.dart';
import '../../../persistence/domain/repositories/product_item_repository.dart';
import '../../../products/data/open_prices_price_prefill_service.dart';
import '../../../products/domain/open_prices_price_validation.dart';
import '../product_family_details_action.dart';
import '../product_family_presentation_helpers.dart';

/// Maps the device locale to the appropriate Open Food Facts subdomain.
///
/// Falls back to `world` for locales without a dedicated subdomain.
String _offSubdomain(Locale locale) {
  switch (locale.languageCode) {
    case 'ca':
      return 'es-ca';
    case 'es':
      return 'es';
    case 'eu':
      return 'es-eu';
    case 'gl':
      return 'es-gl';
    case 'fr':
      return 'fr';
    case 'de':
      return 'de';
    case 'it':
      return 'it';
    case 'nl':
      return 'nl';
    case 'pt':
      return 'pt';
    case 'pl':
      return 'pl';
    default:
      return 'world';
  }
}

class ProductItemDetailsPage extends StatefulWidget {
  const ProductItemDetailsPage({
    super.key,
    required this.item,
    required this.familyName,
    required this.supermarketName,
    required this.formattedDateAdded,
    required this.productItemRepository,
    required this.pricePrefillService,
  });

  final ProductItem item;
  final String familyName;
  final String supermarketName;
  final String formattedDateAdded;
  final ProductItemRepository productItemRepository;
  final OpenPricesPricePrefillService pricePrefillService;

  @override
  State<ProductItemDetailsPage> createState() => _ProductItemDetailsPageState();
}

class _ProductItemDetailsPageState extends State<ProductItemDetailsPage> {
  bool _isFetchingPrice = false;

  String _yesNo(AppLocalizations l10n, bool value) =>
      value ? l10n.yes : l10n.no;

  Future<void> _fetchAndCreateLocalPrice() async {
    final barcode = widget.item.barcode?.trim();
    if (barcode == null || barcode.isEmpty) return;

    setState(() => _isFetchingPrice = true);
    final prefill =
        await widget.pricePrefillService.tryGetPricePrefillByBarcode(barcode);
    if (!mounted) return;

    final l10n = context.l10n;
    if (prefill == null || prefill.price <= 0) {
      setState(() => _isFetchingPrice = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noOpenPricesPriceFound)),
      );
      return;
    }

    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    final failure = validateOpenPricesPrice(
      priceStoreName: prefill.storeName,
      priceCountryCode: prefill.countryCode,
      userCountryCode: locale.countryCode,
      expectedSupermarketNames: [widget.supermarketName],
    );
    if (failure != null) {
      setState(() => _isFetchingPrice = false);
      final message = switch (failure.issue) {
        OpenPricesPriceValidationIssue.differentCountry =>
          l10n.priceDifferentCountry(failure.value),
        OpenPricesPriceValidationIssue.storeMismatch =>
          l10n.priceDifferentSupermarket(failure.value),
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    if (prefill.price == widget.item.price) {
      setState(() => _isFetchingPrice = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.scannedPriceAlreadyCurrent)),
      );
      return;
    }

    final quantity = widget.item.quantity;
    final updatedItem = ProductItem(
      name: widget.item.name,
      isActive: widget.item.isActive,
      productFamilyId: widget.item.productFamilyId,
      supermarketId: widget.item.supermarketId,
      price: prefill.price,
      quantity: quantity,
      unitType: widget.item.unitType,
      pricePerQuantity: quantity == 0 ? 0 : prefill.price / quantity,
      dateAdded: DateTime.now(),
      isCurrentPrice: true,
      barcode: widget.item.barcode,
      packageQuantityAmount: widget.item.packageQuantityAmount,
      packageQuantityUnit: widget.item.packageQuantityUnit,
      normalizedMeasurementUnit: widget.item.normalizedMeasurementUnit,
    );

    try {
      await widget.productItemRepository.saveProductItem(updatedItem);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isFetchingPrice = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldNotSaveOpenPricesPrice)),
      );
      return;
    }
    if (!mounted) return;

    setState(() => _isFetchingPrice = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.scannedPriceNewCurrent)),
    );
    final route = ModalRoute.of(context);
    if (route != null && route.isCurrent) {
      Navigator.pop(context, ProductItemDetailsAction.priceUpdated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = widget.item;
    final barcode = item.barcode?.trim();
    final hasBarcode = barcode != null && barcode.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productDetails),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _isFetchingPrice
                ? null
                : () => Navigator.pop(context, ProductItemDetailsAction.edit),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DetailRow(label: l10n.name, value: item.name),
          DetailRow(label: l10n.family, value: widget.familyName),
          DetailRow(
            label: l10n.supermarket,
            value: widget.supermarketName,
          ),
          DetailRow(
            label: l10n.price,
            value: '€${item.price.toStringAsFixed(2)}',
          ),
          DetailRow(label: l10n.quantity, value: item.quantity.toString()),
          DetailRow(label: l10n.unitType, value: item.unitType),
          DetailRow(
            label: l10n.pricePerQuantity,
            value: item.pricePerQuantity.toStringAsFixed(2),
          ),
          DetailRow(
            label: l10n.dateAdded,
            value: widget.formattedDateAdded,
          ),
          DetailRow(
            label: l10n.active,
            value: _yesNo(l10n, item.isActive),
          ),
          DetailRow(
            label: l10n.currentPrice,
            value: _yesNo(l10n, item.isCurrentPrice),
          ),
          _barcodeRow(context),
          if (hasBarcode) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isFetchingPrice ? null : _fetchAndCreateLocalPrice,
              icon: _isFetchingPrice
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_download_outlined),
              label: Text(l10n.fetchPriceOpenPrices),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: _isFetchingPrice
                ? null
                : () async {
                    final shouldDelete = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(context.l10n.deleteProductTitle),
                        content: Text(context.l10n.deleteProductBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(context.l10n.cancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(context.l10n.delete),
                          ),
                        ],
                      ),
                    );

                    if (shouldDelete == true && context.mounted) {
                      Navigator.pop(context, ProductItemDetailsAction.delete);
                    }
                  },
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  Widget _barcodeRow(BuildContext context) {
    final barcode = widget.item.barcode;
    final l10n = context.l10n;

    if (barcode == null || barcode.trim().isEmpty) {
      return DetailRow(label: l10n.barcode, value: '—');
    }

    final locale = Localizations.localeOf(context);
    final uri = Uri.https(
      '${_offSubdomain(locale)}.openfoodfacts.org',
      '/product/$barcode',
    );
    final theme = Theme.of(context);

    return DetailRow(
      label: l10n.barcode,
      value: barcode,
      widgetValue: GestureDetector(
        onTap: () async {
          try {
            final launched = await launchUrl(
              uri,
              mode: LaunchMode.externalApplication,
            );
            if (!launched && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.couldNotOpenOffPage),
                ),
              );
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.couldNotOpenOffPage),
                ),
              );
            }
          }
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.public, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              barcode,
              style: TextStyle(
                color: theme.colorScheme.primary,
                decoration: TextDecoration.underline,
                decorationColor: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
