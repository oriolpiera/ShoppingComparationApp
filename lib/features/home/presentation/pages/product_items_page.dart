import 'package:flutter/material.dart';

import '../../../../core/normalization/unit_normalization.dart';
import '../../../../core/presentation/active_status_filter.dart';
import '../../../../core/scanner/mobile_scanner_port.dart';
import '../../../../l10n/l10n.dart';
import '../../../persistence/domain/entities/product_family.dart';
import '../../../persistence/domain/entities/product_item.dart';
import '../../../persistence/domain/repositories/price_record_repository.dart';
import '../../../persistence/domain/repositories/product_family_repository.dart';
import '../../../persistence/domain/repositories/product_item_repository.dart';
import '../../../persistence/domain/repositories/supermarket_repository.dart';
import '../../../products/application/family_lookup.dart';
import '../../../products/data/open_food_facts_name_prefill_service.dart';
import '../../../products/data/open_prices_price_prefill_service.dart';
import '../../../products/domain/validation/product_item_validation.dart';
import '../../../products/presentation/barcode_matches_page.dart';
import '../../../products/presentation/product_item_capture_form_support.dart';
import '../../../persistence/domain/entities/supermarket.dart';
import '../product_family_details_action.dart';
import 'product_item_details_page.dart';

class ProductItemsPage extends StatefulWidget {
  ProductItemsPage({
    super.key,
    required this.productItemRepository,
    required this.productFamilyRepository,
    required this.supermarketRepository,
    required this.priceRecordRepository,
    OpenFoodFactsNamePrefillService? namePrefillService,
    OpenPricesPricePrefillService? pricePrefillService,
  })  : namePrefillService =
            namePrefillService ?? OpenFoodFactsNamePrefillService(),
        pricePrefillService =
            pricePrefillService ?? OpenPricesPricePrefillService();

  final ProductItemRepository productItemRepository;
  final ProductFamilyRepository productFamilyRepository;
  final SupermarketRepository supermarketRepository;
  final PriceRecordRepository priceRecordRepository;
  final OpenFoodFactsNamePrefillService namePrefillService;
  final OpenPricesPricePrefillService pricePrefillService;

  @override
  State<ProductItemsPage> createState() => _ProductItemsPageState();
}

class _ProductItemsPageState extends State<ProductItemsPage> {
  final _queryController = TextEditingController();
  late Future<_ProductContext> _future;
  ActiveStatusFilter _activeFilter = ActiveStatusFilter.active;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<_ProductContext> _load() async {
    final items = await widget.productItemRepository.getProductItems(
      onlyCurrentPrice: true,
    );
    final families = await widget.productFamilyRepository.getProductFamilies(
      onlyActive: true,
    );
    final supermarkets = await widget.supermarketRepository.getSupermarkets(
      onlyActive: true,
    );
    final lastUsedSupermarketId =
        await widget.supermarketRepository.getLastUsedSupermarketId();
    return _ProductContext(
      items,
      families,
      supermarkets,
      lastUsedSupermarketId,
    );
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _openScanFlow() async {
    final scanned = await MobileScannerPort(context).scanBarcode();
    final barcode = (scanned ?? '').trim();

    if (!mounted) return;

    if (barcode.isEmpty) {
      final manual = await _askManualBarcode();
      if (!mounted || manual == null || manual.trim().isEmpty) return;
      await _openBarcodeMatches(manual.trim());
      return;
    }

    await _openBarcodeMatches(barcode);
  }

  Future<String?> _askManualBarcode() {
    final controller = TextEditingController();
    final l10n = context.l10n;
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.enterBarcode),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.barcode),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.search),
          ),
        ],
      ),
    );
  }

  Future<void> _openBarcodeMatches(String barcode) async {
    final action = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BarcodeMatchesPage(
          priceRecordRepository: widget.priceRecordRepository,
          productFamilyRepository: widget.productFamilyRepository,
          supermarketRepository: widget.supermarketRepository,
          barcode: barcode,
          namePrefillService: widget.namePrefillService,
          pricePrefillService: widget.pricePrefillService,
        ),
      ),
    );
    if (action == true) {
      _refresh();
    }
  }

  Future<void> _openFreshCaptureFlow() async {
    final data = await _future;
    if (!mounted) return;
    await _openForm(null, data, defaultFreshCapture: true);
  }

  RichText _buildMetricsText(BuildContext context, ProductItem item) {
    final unitType = normalizeUnitTypeForDisplay(item.unitType);
    final colorScheme = Theme.of(context).colorScheme;

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        children: [
          TextSpan(
            text: '€${item.price.toStringAsFixed(2)}',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: ' · ${item.quantity} $unitType',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w400,
            ),
          ),
          TextSpan(
            text: ' · ${item.pricePerQuantity.toStringAsFixed(2)} €/$unitType',
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateAdded(BuildContext context, DateTime dateTime) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatShortDate(dateTime);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(dateTime),
      alwaysUse24HourFormat: true,
    );
    return '$date $time';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.products),
        actions: [
          IconButton(
            onPressed: _openScanFlow,
            tooltip: l10n.scanBarcode,
            icon: const Icon(Icons.qr_code_scanner_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _queryController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                labelText: l10n.search,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          ActiveStatusFilterBar(
            value: _activeFilter,
            onChanged: (value) {
              setState(() {
                _activeFilter = value;
              });
            },
          ),
          Expanded(
            child: FutureBuilder<_ProductContext>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(l10n.errorWithMessage('${snapshot.error}')),
                  );
                }

                final data = snapshot.data;
                if (data == null) {
                  return Center(child: Text(l10n.noData));
                }

                final familyNameById = {
                  for (final family in data.families)
                    if (family.id != null) family.id!: family.name,
                };
                final supermarketNameById = {
                  for (final supermarket in data.supermarkets)
                    if (supermarket.id != null)
                      supermarket.id!: supermarket.name,
                };

                final query = _queryController.text.toLowerCase().trim();
                final filtered = data.items
                    .where((i) => _activeFilter.matches(i.isActive))
                    .map(
                      (i) => (
                        item: i,
                        familyName: familyNameById[i.productFamilyId] ??
                            l10n.unknownFamily,
                      ),
                    )
                    .where(
                      (entry) =>
                          query.isEmpty ||
                          entry.item.name.toLowerCase().contains(query) ||
                          entry.familyName.toLowerCase().contains(query),
                    )
                    .toList()
                  ..sort((a, b) {
                    final byFamily = a.familyName.toLowerCase().compareTo(
                          b.familyName.toLowerCase(),
                        );
                    if (byFamily != 0) return byFamily;
                    return a.item.name.toLowerCase().compareTo(
                          b.item.name.toLowerCase(),
                        );
                  });

                if (filtered.isEmpty) {
                  return Center(child: Text(l10n.noProducts));
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    final item = entry.item;
                    final supermarketName =
                        supermarketNameById[item.supermarketId] ??
                            l10n.unknownSupermarket;

                    return ListTile(
                      dense: true,
                      title: Text(entry.familyName),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${item.name} · $supermarketName'),
                          _buildMetricsText(context, item),
                        ],
                      ),
                      onTap: () async {
                        final action = await Navigator.of(context)
                            .push<ProductItemDetailsAction>(
                          MaterialPageRoute(
                            builder: (_) => ProductItemDetailsPage(
                              item: item,
                              familyName: entry.familyName,
                              supermarketName: supermarketName,
                              formattedDateAdded: _formatDateAdded(
                                context,
                                item.dateAdded,
                              ),
                              productItemRepository:
                                  widget.productItemRepository,
                              pricePrefillService: widget.pricePrefillService,
                            ),
                          ),
                        );

                        if (!mounted) return;

                        if (action == ProductItemDetailsAction.edit) {
                          await _openForm(item, data);
                        } else if (action == ProductItemDetailsAction.delete) {
                          await widget.productItemRepository.saveProductItem(
                            ProductItem(
                              id: item.id,
                              name: item.name,
                              isActive: false,
                              productFamilyId: item.productFamilyId,
                              supermarketId: item.supermarketId,
                              price: item.price,
                              quantity: item.quantity,
                              unitType: item.unitType,
                              pricePerQuantity: item.pricePerQuantity,
                              dateAdded: item.dateAdded,
                              isCurrentPrice: item.isCurrentPrice,
                              barcode: item.barcode,
                            ),
                          );
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.productDeleted),
                            ),
                          );
                        }

                        _refresh();
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FloatingActionButton.small(
              heroTag: 'manualBarcode',
              onPressed: () async {
                final manual = await _askManualBarcode();
                if (!mounted || manual == null || manual.trim().isEmpty) {
                  return;
                }
                await _openBarcodeMatches(manual.trim());
              },
              child: const Icon(Icons.tag),
            ),
          ),
          FloatingActionButton.extended(
            heroTag: 'addFreshProductItem',
            onPressed: _openFreshCaptureFlow,
            icon: const Icon(Icons.add),
            label: Text(l10n.fresh),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(
    ProductItem? item,
    _ProductContext data, {
    bool defaultFreshCapture = false,
  }) async {
    final l10n = context.l10n;
    if (data.supermarkets.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.needAtLeastOneSupermarketFirst)),
        );
      }
      return;
    }

    final familyById = {
      for (final family in data.families)
        if (family.id != null) family.id!: family,
    };

    final nameController = TextEditingController(text: item?.name ?? '');
    final priceController = TextEditingController(
      text: item == null ? '' : item.price.toString(),
    );
    final quantityController = TextEditingController(
      text: item == null ? '' : item.quantity.toString(),
    );
    var unitType = normalizeUnitTypeForDisplay(item?.unitType ?? 'kg');
    var isFreshCapture = item == null && defaultFreshCapture;
    final familyController = TextEditingController(
      text: item == null ? '' : (familyById[item.productFamilyId]?.name ?? ''),
    );

    final activeMarketIds =
        data.supermarkets.where((s) => s.id != null).map((s) => s.id!).toSet();
    final fallbackMarketId = data.supermarkets.first.id!;
    var supermarketId = item?.supermarketId ??
        ((data.lastUsedSupermarketId != null &&
                activeMarketIds.contains(data.lastUsedSupermarketId))
            ? data.lastUsedSupermarketId!
            : fallbackMarketId);

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            item == null
                ? (isFreshCapture ? l10n.addFreshProduct : l10n.addProduct)
                : l10n.editProduct,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item == null)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: isFreshCapture,
                    title: Text(l10n.freshProduct),
                    subtitle: Text(l10n.freshProductSubtitle),
                    onChanged: (value) {
                      setDialogState(() => isFreshCapture = value);
                    },
                  ),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: l10n.name),
                ),
                buildFamilyAutocompleteField(
                  familyController: familyController,
                  families: data.families,
                ),
                DropdownButtonFormField<int>(
                  initialValue: supermarketId,
                  decoration: InputDecoration(labelText: l10n.supermarket),
                  items: data.supermarkets
                      .map(
                        (s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text(s.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => supermarketId = value);
                    }
                  },
                ),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.price),
                ),
                TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.quantity),
                ),
                DropdownButtonFormField<String>(
                  initialValue: unitType,
                  decoration: InputDecoration(labelText: l10n.unitType),
                  items: [
                    const DropdownMenuItem(value: 'kg', child: Text('kg')),
                    const DropdownMenuItem(value: 'L', child: Text('L')),
                    DropdownMenuItem(value: 'unit', child: Text(l10n.unit)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => unitType = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );

    final name = nameController.text.trim();
    final familyName = familyController.text.trim();
    final price = double.tryParse(priceController.text.trim());
    final quantity = double.tryParse(quantityController.text.trim());
    if (save == true &&
        name.isNotEmpty &&
        familyName.isNotEmpty &&
        price != null &&
        price > 0 &&
        quantity != null &&
        quantity > 0) {
      final refreshedFamilies =
          await widget.productFamilyRepository.getProductFamilies(
        onlyActive: true,
      );
      final existingFamily = findExistingFamilyByName(
        families: refreshedFamilies,
        familyName: familyName,
      );
      final selectedFamily = existingFamily ?? ProductFamily(name: familyName);
      final familyError = validateItemForFamily(
        family: selectedFamily,
        quantity: quantity,
        unitType: unitType,
      );
      if (familyError != null) {
        if (mounted) {
          showValidationSnackBar(
            context,
            localizeAppMessage(context.l10n, familyError),
          );
        }
        return;
      }

      final storedUnitType = normalizeUnitTypeForStorage(unitType);

      if (item == null) {
        final capturePurchaseMode = isFreshCapture
            ? (normalizeUnitTypeForComparison(storedUnitType) == 'unit'
                ? 'piece'
                : 'weighted')
            : null;
        final familyId = existingFamily?.id ??
            await widget.productFamilyRepository
                .resolveProductFamilyIdByName(familyName);
        await widget.productItemRepository.saveQuickProductItem(
          productName: name,
          familyId: familyId,
          supermarketId: supermarketId,
          price: price,
          quantity: quantity,
          unitType: storedUnitType,
          purchaseMode: capturePurchaseMode,
        );
      } else {
        final resolvedFamilyId = existingFamily?.id ??
            await widget.productFamilyRepository
                .resolveProductFamilyIdByName(familyName);
        await widget.productItemRepository.saveProductItem(
          ProductItem(
            id: item.id,
            name: name,
            isActive: item.isActive,
            productFamilyId: resolvedFamilyId,
            supermarketId: supermarketId,
            price: price,
            quantity: quantity,
            unitType: storedUnitType,
            pricePerQuantity: quantity == 0 ? 0 : price / quantity,
            packageQuantityAmount: quantity,
            packageQuantityUnit: storedUnitType,
            normalizedMeasurementUnit: normalizeUnitTypeForComparison(
              storedUnitType,
            ),
            dateAdded: item.dateAdded,
            isCurrentPrice: true,
            barcode: item.barcode,
          ),
        );
      }
      _refresh();
    }
  }
}

class _ProductContext {
  const _ProductContext(
    this.items,
    this.families,
    this.supermarkets,
    this.lastUsedSupermarketId,
  );

  final List<ProductItem> items;
  final List<ProductFamily> families;
  final List<Supermarket> supermarkets;
  final int? lastUsedSupermarketId;
}
