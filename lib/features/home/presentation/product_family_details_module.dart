import 'package:flutter/material.dart';

import '../../../app/navigation/app_navigation_drawer.dart';
import '../../../core/normalization/unit_normalization.dart';
import '../../../l10n/l10n.dart';
import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/entities/product_item.dart';
import '../../persistence/domain/repositories/product_item_repository.dart';
import '../../persistence/domain/repositories/shopping_list_repository.dart';
import '../../persistence/domain/repositories/supermarket_repository.dart';
import '../../products/data/open_prices_price_prefill_service.dart';
import '../../products/presentation/product_item_capture_form_support.dart';
import '../application/product_family_comparison_module.dart';
import '../application/product_family_details_controller.dart';
import '../application/product_family_details_data.dart';
import 'pages/product_item_details_page.dart';
import 'product_family_details_action.dart';
import 'product_family_presentation_helpers.dart';

class ProductFamilyDetailsPage extends StatefulWidget {
  const ProductFamilyDetailsPage({
    super.key,
    required this.item,
    required this.productItemRepository,
    required this.supermarketRepository,
    required this.shoppingListRepository,
    this.pricePrefillService,
  });

  final ProductFamily item;
  final ProductItemRepository productItemRepository;
  final SupermarketRepository supermarketRepository;
  final ShoppingListRepository shoppingListRepository;
  final OpenPricesPricePrefillService? pricePrefillService;

  @override
  State<ProductFamilyDetailsPage> createState() =>
      _ProductFamilyDetailsPageState();
}

class _ProductFamilyDetailsPageState extends State<ProductFamilyDetailsPage> {
  late Future<ProductFamilyDetailsData> _future;
  late ProductFamilyDetailsController _controller;
  late final OpenPricesPricePrefillService _pricePrefillService;

  @override
  void initState() {
    super.initState();
    _pricePrefillService =
        widget.pricePrefillService ?? OpenPricesPricePrefillService();
    _controller = ProductFamilyDetailsController(
      productItemRepository: widget.productItemRepository,
      supermarketRepository: widget.supermarketRepository,
      family: widget.item,
    );
    _future = _controller.loadData();
  }

  Future<void> _openItemDetails(
    ProductItem item,
    String familyName,
    String supermarketName,
  ) async {
    final action = await Navigator.of(context).push<ProductItemDetailsAction>(
      MaterialPageRoute(
        builder: (_) => ProductItemDetailsPage(
          item: item,
          familyName: familyName,
          supermarketName: supermarketName,
          formattedDateAdded: _formatDateAdded(context, item.dateAdded),
          productItemRepository: widget.productItemRepository,
          pricePrefillService: _pricePrefillService,
        ),
      ),
    );

    if (!mounted) return;

    if (action == ProductItemDetailsAction.edit) {
      await _editProductItem(item);
    } else if (action == ProductItemDetailsAction.delete) {
      await _controller.inactivateItem(item);
    } else if (action != ProductItemDetailsAction.priceUpdated) {
      return;
    }

    setState(() {
      _future = _controller.loadData();
    });
  }

  Future<void> _editProductItem(ProductItem item) async {
    final l10n = context.l10n;
    final nameController = TextEditingController(text: item.name);
    final priceController = TextEditingController(text: item.price.toString());
    final quantityController = TextEditingController(
      text: item.quantity.toString(),
    );
    var unitType = normalizeUnitTypeForDisplay(item.unitType);

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.editProductItem),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: l10n.name),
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
    final price = double.tryParse(priceController.text.trim());
    final quantity = double.tryParse(quantityController.text.trim());

    if (save == true &&
        name.isNotEmpty &&
        price != null &&
        price > 0 &&
        quantity != null &&
        quantity > 0) {
      final error = await _controller.saveEditedItem(
        original: item,
        name: name,
        price: price,
        quantity: quantity,
        unitType: unitType,
      );

      if (error != null && mounted) {
        showValidationSnackBar(
          context,
          localizeAppMessage(context.l10n, error),
        );
        return;
      }
    }
  }

  Future<void> _addFamilyToShoppingList() async {
    final familyId = widget.item.id;
    if (familyId == null) return;

    final l10n = context.l10n;
    final quantityController = TextEditingController(text: '1');
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.addToShoppingList),
        content: TextField(
          controller: quantityController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: context.l10n.quantity),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.add),
          ),
        ],
      ),
    );

    final quantity = int.tryParse(quantityController.text.trim());
    if (shouldSave == true && quantity != null && quantity > 0) {
      try {
        await widget.shoppingListRepository.addOrIncrementShoppingNeedEntry(
          productFamilyId: familyId,
          quantity: quantity,
        );
        final entries = await widget.shoppingListRepository
            .getShoppingNeedEntries();
        final exists = entries.any(
          (entry) => entry.productFamilyId == familyId,
        );
        if (!mounted) return;
        if (exists) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.addedToShoppingList)));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.couldNotAddToShoppingList)),
          );
        }
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.couldNotAddToShoppingList)));
      }
    }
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
      drawer: appNavigationDrawer(context),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
        title: Text(l10n.productFamilyDetails),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                Navigator.pop(context, ProductFamilyDetailsAction.edit),
          ),
          const AppNavigationMenuButton(),
        ],
      ),
      body: FutureBuilder<ProductFamilyDetailsData>(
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

          final data =
              snapshot.data ?? const ProductFamilyDetailsData([], {}, 0);
          final comparisonView = buildProductFamilyComparisonView(
            items: data.items,
            supermarketById: data.supermarketById,
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DetailRow(label: l10n.name, value: widget.item.name),
              DetailRow(
                label: l10n.active,
                value: widget.item.isActive ? l10n.yes : l10n.no,
              ),
              DetailRow(
                label: l10n.currentActiveItemsCount,
                value: '${comparisonView.items.length}',
              ),
              DetailRow(
                label: l10n.bestUnitPrice,
                value: comparisonView.bestUnitPrice == null
                    ? '—'
                    : comparisonView.bestUnitPrice!.toStringAsFixed(2),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.productItemsComparison,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (comparisonView.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l10n.noCurrentActiveProductItems),
                )
              else
                ...comparisonView.items.map((comparisonItem) {
                  final productItem = comparisonItem.productItem;
                  final supermarketName =
                      comparisonItem.supermarketName ?? l10n.unknownSupermarket;
                  final unitType = normalizeUnitTypeForDisplay(
                    productItem.unitType,
                  );

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$supermarketName · ${productItem.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (comparisonItem.hasInactiveSupermarket)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              l10n.inactiveSupermarket,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(
                      '€${productItem.price.toStringAsFixed(2)} · ${productItem.quantity} $unitType · ${productItem.pricePerQuantity.toStringAsFixed(2)} €/$unitType',
                    ),
                    onTap: () => _openItemDetails(
                      productItem,
                      widget.item.name,
                      supermarketName,
                    ),
                  );
                }),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _addFamilyToShoppingList,
                icon: const Icon(Icons.playlist_add),
                label: Text(l10n.addToShoppingList),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final activeCount = data.activeItemCount;
                  if (activeCount > 0) {
                    final shouldDelete = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(context.l10n.deleteProductFamilyTitle),
                        content: Text(
                          context.l10n.deleteFamilyWithActiveItemsBody(
                            activeCount,
                          ),
                        ),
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

                    if (shouldDelete != true || !context.mounted) return;

                    final action = await showDialog<ProductFamilyDetailsAction>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(context.l10n.chooseProductItemsAction),
                        content: Text(context.l10n.chooseActiveItemsActionBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(context.l10n.cancel),
                          ),
                          FilledButton.tonal(
                            onPressed: () => Navigator.pop(
                              context,
                              ProductFamilyDetailsAction.deleteKeepItems,
                            ),
                            child: Text(context.l10n.keepActiveItems),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(
                              context,
                              ProductFamilyDetailsAction
                                  .deleteAndInactivateItems,
                            ),
                            child: Text(context.l10n.inactivateAllActiveItems),
                          ),
                        ],
                      ),
                    );

                    if (action == null || !context.mounted) return;
                    Navigator.pop(context, action);
                    return;
                  }

                  final shouldDelete = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(context.l10n.deleteProductFamilyTitle),
                      content: Text(context.l10n.deleteFamilyBody),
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
                    Navigator.pop(
                      context,
                      ProductFamilyDetailsAction.deleteKeepItems,
                    );
                  }
                },
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.delete),
              ),
            ],
          );
        },
      ),
    );
  }
}
