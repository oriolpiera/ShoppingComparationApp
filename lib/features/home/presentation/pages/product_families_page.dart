import 'package:flutter/material.dart';

import '../../../../app/navigation/app_destination.dart';
import '../../../../app/navigation/app_navigation_drawer.dart';
import '../../../../core/normalization/unit_normalization.dart';
import '../../../../l10n/l10n.dart';
import '../../../../core/validation/family_semantics.dart';
import '../../../persistence/domain/entities/product_family.dart';
import '../../../persistence/domain/entities/product_item.dart';
import '../../../persistence/domain/entities/shopping_list_entry.dart';
import '../../../persistence/domain/repositories/product_family_repository.dart';
import '../../../persistence/domain/repositories/product_item_repository.dart';
import '../../../persistence/domain/repositories/shopping_list_repository.dart';
import '../../../persistence/domain/repositories/supermarket_repository.dart';
import '../../../products/data/open_prices_price_prefill_service.dart';
import '../../../products/presentation/product_item_capture_form_support.dart';
import '../product_family_details_action.dart';
import '../product_family_details_module.dart';

class ProductFamiliesPage extends StatefulWidget {
  const ProductFamiliesPage({
    super.key,
    required this.productFamilyRepository,
    required this.productItemRepository,
    required this.supermarketRepository,
    required this.shoppingListRepository,
    this.pricePrefillService,
  });

  final ProductFamilyRepository productFamilyRepository;
  final ProductItemRepository productItemRepository;
  final SupermarketRepository supermarketRepository;
  final ShoppingListRepository shoppingListRepository;
  final OpenPricesPricePrefillService? pricePrefillService;

  @override
  State<ProductFamiliesPage> createState() => _ProductFamiliesPageState();
}

class _ProductFamiliesPageState extends State<ProductFamiliesPage> {
  final _queryController = TextEditingController();
  late Future<_ProductFamiliesViewData> _future;
  final Set<int> _selectedFamilyIds = {};

  bool get _selectionMode => _selectedFamilyIds.isNotEmpty;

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

  Future<_ProductFamiliesViewData> _load() async {
    final families = await widget.productFamilyRepository.getProductFamilies(
      onlyActive: true,
    );
    final shoppingListEntries = await widget.shoppingListRepository
        .getShoppingNeedEntries();
    final shoppingListFamilyIds = shoppingListEntries
        .map((e) => e.productFamilyId)
        .whereType<int>()
        .toSet();

    return _ProductFamiliesViewData(
      families: families,
      shoppingListFamilyIds: shoppingListFamilyIds,
    );
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectedFamilyIds.clear();
    });
  }

  void _toggleSelection(int familyId) {
    setState(() {
      if (_selectedFamilyIds.contains(familyId)) {
        _selectedFamilyIds.remove(familyId);
      } else {
        _selectedFamilyIds.add(familyId);
      }
    });
  }

  Future<void> _addSelectedFamiliesToShoppingList() async {
    if (_selectedFamilyIds.isEmpty) return;
    final l10n = context.l10n;

    final freshEntries = await widget.shoppingListRepository
        .getShoppingNeedEntries();
    final currentlyOnShoppingList = freshEntries
        .map((e) => e.productFamilyId)
        .whereType<int>()
        .toSet();
    int addedCount = 0;
    int skippedCount = 0;

    for (final familyId in Set.of(_selectedFamilyIds)) {
      if (!currentlyOnShoppingList.contains(familyId)) {
        await widget.shoppingListRepository.saveShoppingNeedEntry(
          ShoppingListEntry(productFamilyId: familyId, quantity: 1),
        );
        addedCount++;
      } else {
        skippedCount++;
      }
    }

    if (!mounted) return;

    final String message;
    if (addedCount > 0 && skippedCount == 0) {
      message = l10n.familiesAddedToShoppingList(addedCount);
    } else if (addedCount == 0 && skippedCount > 0) {
      message = l10n.familiesAlreadyOnShoppingList(skippedCount);
    } else {
      message = l10n.familiesAddedAndSkipped(addedCount, skippedCount);
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    _exitSelectionMode();
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      drawer: appNavigationDrawer(
        context,
        currentDestination: AppDestination.productFamilies,
      ),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          _selectionMode
              ? l10n.selectedCount(_selectedFamilyIds.length)
              : l10n.productFamilies,
        ),
        leading: _selectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelectionMode,
              )
            : (Navigator.of(context).canPop() ? const BackButton() : null),
        actions: [
          if (_selectionMode)
            IconButton(
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: _addSelectedFamiliesToShoppingList,
            ),
          const AppNavigationMenuButton(),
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
          Expanded(
            child: FutureBuilder<_ProductFamiliesViewData>(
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

                final data = snapshot.data!;
                final query = _queryController.text.toLowerCase().trim();
                final families = data.families.where((f) {
                  if (query.isEmpty) return true;
                  return f.name.toLowerCase().contains(query);
                }).toList();

                if (families.isEmpty) {
                  return Center(child: Text(l10n.noProductFamilies));
                }

                return ListView.separated(
                  itemCount: families.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = families[index];
                    final familyId = item.id;
                    final isSelected =
                        familyId != null &&
                        _selectedFamilyIds.contains(familyId);

                    return ListTile(
                      dense: true,
                      selected: isSelected,
                      leading: _selectionMode && familyId != null
                          ? Checkbox(
                              value: isSelected,
                              onChanged: (_) => _toggleSelection(familyId),
                            )
                          : null,
                      title: Text(item.name),
                      onLongPress: () {
                        if (familyId != null) {
                          _toggleSelection(familyId);
                        }
                      },
                      onTap: () async {
                        if (_selectionMode) {
                          if (familyId != null) _toggleSelection(familyId);
                          return;
                        }

                        final action = await Navigator.of(context)
                            .push<ProductFamilyDetailsAction>(
                              MaterialPageRoute(
                                builder: (_) => ProductFamilyDetailsPage(
                                  item: item,
                                  productItemRepository:
                                      widget.productItemRepository,
                                  supermarketRepository:
                                      widget.supermarketRepository,
                                  shoppingListRepository:
                                      widget.shoppingListRepository,
                                  pricePrefillService:
                                      widget.pricePrefillService,
                                ),
                              ),
                            );

                        if (!mounted) return;

                        if (action == ProductFamilyDetailsAction.edit) {
                          await _openForm(item);
                        } else if (action ==
                            ProductFamilyDetailsAction.deleteKeepItems) {
                          await widget.productFamilyRepository
                              .saveProductFamily(
                                ProductFamily(
                                  id: item.id,
                                  name: item.name,
                                  isActive: false,
                                  shoppingUnit: item.shoppingUnit,
                                  purchaseMode: item.purchaseMode,
                                ),
                              );
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(l10n.productFamilyDeleted)),
                          );
                        } else if (action ==
                            ProductFamilyDetailsAction
                                .deleteAndInactivateItems) {
                          final allItems = await widget.productItemRepository
                              .getProductItems(
                                productFamilyId: item.id,
                                onlyCurrentPrice: false,
                              );
                          for (final productItem in allItems.where(
                            (p) => p.isActive,
                          )) {
                            await widget.productItemRepository.saveProductItem(
                              ProductItem(
                                id: productItem.id,
                                name: productItem.name,
                                isActive: false,
                                productFamilyId: productItem.productFamilyId,
                                supermarketId: productItem.supermarketId,
                                price: productItem.price,
                                quantity: productItem.quantity,
                                unitType: productItem.unitType,
                                pricePerQuantity: productItem.pricePerQuantity,
                                dateAdded: productItem.dateAdded,
                                isCurrentPrice: productItem.isCurrentPrice,
                                barcode: productItem.barcode,
                              ),
                            );
                          }
                          await widget.productFamilyRepository
                              .saveProductFamily(
                                ProductFamily(
                                  id: item.id,
                                  name: item.name,
                                  isActive: false,
                                  shoppingUnit: item.shoppingUnit,
                                  purchaseMode: item.purchaseMode,
                                ),
                              );
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.productFamilyAndItemsDeleted),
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
      floatingActionButton: _selectionMode
          ? null
          : FloatingActionButton(
              onPressed: () => _openForm(null),
              child: const Icon(Icons.add),
            ),
    );
  }

  Future<void> _openForm(ProductFamily? family) async {
    final l10n = context.l10n;
    final nameController = TextEditingController(text: family?.name ?? '');
    var shoppingUnit = normalizeShoppingUnitForStorage(family?.shoppingUnit);
    var purchaseMode = normalizePurchaseModeForStorage(family?.purchaseMode);

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            family == null ? l10n.addProductFamily : l10n.editProductFamily,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.name),
                autofocus: true,
              ),
              DropdownButtonFormField<String>(
                initialValue: shoppingUnit,
                decoration: InputDecoration(labelText: l10n.shoppingUnit),
                items: [
                  const DropdownMenuItem(value: 'kilogram', child: Text('kg')),
                  const DropdownMenuItem(value: 'liter', child: Text('L')),
                  DropdownMenuItem(value: 'piece', child: Text(l10n.piece)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => shoppingUnit = value);
                  }
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: purchaseMode,
                decoration: InputDecoration(labelText: l10n.purchaseMode),
                items: [
                  DropdownMenuItem(
                    value: 'weighted',
                    child: Text(l10n.weighted),
                  ),
                  DropdownMenuItem(
                    value: 'packaged',
                    child: Text(l10n.packaged),
                  ),
                  DropdownMenuItem(value: 'piece', child: Text(l10n.piece)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => purchaseMode = value);
                  }
                },
              ),
            ],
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

    final nextName = nameController.text.trim();
    if (save == true && nextName.isNotEmpty) {
      final familyError = validateFamilySemantics(
        shoppingUnit: shoppingUnit,
        purchaseMode: purchaseMode,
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

      await widget.productFamilyRepository.saveProductFamily(
        ProductFamily(
          id: family?.id,
          name: nextName,
          isActive: true,
          shoppingUnit: shoppingUnit,
          purchaseMode: purchaseMode,
        ),
      );
      _refresh();
    }
  }
}

class _ProductFamiliesViewData {
  const _ProductFamiliesViewData({
    required this.families,
    required this.shoppingListFamilyIds,
  });

  final List<ProductFamily> families;
  final Set<int> shoppingListFamilyIds;
}
