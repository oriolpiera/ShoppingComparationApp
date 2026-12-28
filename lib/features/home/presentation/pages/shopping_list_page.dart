import 'package:flutter/material.dart';

import '../../../../app/navigation/app_destination.dart';
import '../../../../app/navigation/app_navigation_drawer.dart';
import '../../../../l10n/l10n.dart';
import '../../../persistence/domain/entities/product_family.dart';
import '../../../persistence/domain/entities/product_item.dart';
import '../../../persistence/domain/entities/shopping_list_entry.dart';
import '../../../persistence/domain/repositories/product_family_repository.dart';
import '../../../persistence/domain/repositories/shopping_list_repository.dart';

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({
    super.key,
    required this.shoppingListRepository,
    required this.productFamilyRepository,
  });

  final ShoppingListRepository shoppingListRepository;
  final ProductFamilyRepository productFamilyRepository;

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  late Future<_ShoppingListViewData> _future;
  final Set<int> _selectedEntryIds = {};
  final Set<int> _boughtEntries = {};
  int? _uncheckSupermarketId;
  String? _uncheckSupermarketName;
  final Set<int> _uncheckGroupEntryIds = {};

  bool get _selectionMode => _selectedEntryIds.isNotEmpty;
  bool get _uncheckMode => _uncheckSupermarketId != null;

  void _clearUncheckTarget() {
    _uncheckSupermarketId = null;
    _uncheckSupermarketName = null;
    _uncheckGroupEntryIds.clear();
  }

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_ShoppingListViewData> _load() async {
    final optimization = await widget.shoppingListRepository
        .getOptimizedShoppingNeedEntries();
    final activeFamilies = await widget.productFamilyRepository
        .getActiveShoppingFamilies();

    final sortedGroups = optimization.groups
        .map(
          (group) => _ShoppingGroup(
            supermarketId: group.supermarketId,
            supermarketName: group.supermarketName,
            rows: group.entries
                .map(
                  (entry) => _ShoppingRow(
                    entryId: entry.shoppingListEntryId,
                    familyId: entry.productFamilyId,
                    familyName: entry.productFamilyName,
                    quantity: entry.quantity,
                    bestItem: entry.bestItem,
                    estimatedCost: entry.estimatedCost,
                  ),
                )
                .toList(),
          ),
        )
        .toList();

    final pendingRows = optimization.pendingEntries
        .map(
          (entry) => _ShoppingRow(
            entryId: entry.shoppingListEntryId,
            familyId: entry.productFamilyId,
            familyName: entry.productFamilyName,
            quantity: entry.quantity,
            isInactiveFamily: entry.isInactiveFamily,
          ),
        )
        .toList();

    final activeFamilyOptions =
        activeFamilies.where((f) => f.id != null).toList()
          ..sort((a, b) => a.name.compareTo(b.name));

    return _ShoppingListViewData(
      groupedRows: sortedGroups,
      pendingRows: pendingRows,
      activeFamilyOptions: activeFamilyOptions,
    );
  }

  void _refresh() {
    setState(() {
      _clearUncheckTarget();
      _future = _load();
    });
  }

  Future<void> _updateQuantity(_ShoppingRow row, int delta) async {
    if (_uncheckMode) {
      setState(_clearUncheckTarget);
    }
    final nextUnits = (row.quantity + delta).clamp(0, 9999);
    await widget.shoppingListRepository.saveShoppingNeedEntry(
      ShoppingListEntry(
        id: row.entryId < 0 ? null : row.entryId,
        productFamilyId: row.familyId,
        quantity: nextUnits,
      ),
    );
    _refresh();
  }

  Future<void> _openAddFamilyDialog(_ShoppingListViewData data) async {
    if (data.activeFamilyOptions.isEmpty) return;
    final l10n = context.l10n;

    int selectedFamilyId = data.activeFamilyOptions.first.id!;
    final quantityController = TextEditingController(text: '1');

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.addFamilyToShoppingList),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: selectedFamilyId,
                decoration: InputDecoration(labelText: l10n.productFamily),
                items: data.activeFamilyOptions
                    .map(
                      (f) => DropdownMenuItem(value: f.id, child: Text(f.name)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => selectedFamilyId = value);
                  }
                },
              ),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.quantity),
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
              child: Text(l10n.add),
            ),
          ],
        ),
      ),
    );

    final quantity = int.tryParse(quantityController.text.trim());
    if (save == true && quantity != null && quantity > 0) {
      await widget.shoppingListRepository.addOrIncrementShoppingNeedEntry(
        productFamilyId: selectedFamilyId,
        quantity: quantity,
      );
      _refresh();
    }
  }

  Future<void> _deleteSelected() async {
    final count = _selectedEntryIds.length;
    if (count == 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteItemsTitle),
        content: Text(context.l10n.deleteItemsBody(count)),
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

    if (confirmed == true) {
      await widget.shoppingListRepository.deleteShoppingNeedEntries(
        _selectedEntryIds.toList(),
      );
      setState(() {
        _boughtEntries.removeAll(_selectedEntryIds);
        _selectedEntryIds.clear();
      });
      _refresh();
    }
  }

  Future<void> _uncheckSelectedGroup() async {
    final supermarketName = _uncheckSupermarketName;
    if (supermarketName == null) return;
    final entryIds = Set<int>.from(_uncheckGroupEntryIds);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.uncheckItemsTitle),
        content: Text(context.l10n.uncheckItemsBody(supermarketName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.uncheck),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() {
        _boughtEntries.removeAll(entryIds);
        _clearUncheckTarget();
      });
    }
  }

  void _onLongPressSupermarket(_ShoppingGroup group) {
    setState(() {
      _selectedEntryIds.clear();
      _uncheckSupermarketId = group.supermarketId;
      _uncheckSupermarketName = group.supermarketName;
      _uncheckGroupEntryIds
        ..clear()
        ..addAll(group.rows.map((row) => row.entryId));
    });
  }

  void _onLongPressRow(_ShoppingRow row) {
    setState(() {
      _clearUncheckTarget();
      _selectedEntryIds.add(row.entryId);
    });
  }

  void _onTapRow(_ShoppingRow row) {
    if (!_selectionMode) return;
    setState(() {
      if (_selectedEntryIds.contains(row.entryId)) {
        _selectedEntryIds.remove(row.entryId);
      } else {
        _selectedEntryIds.add(row.entryId);
      }
    });
  }

  void _toggleBought(_ShoppingRow row) {
    setState(() {
      if (_boughtEntries.contains(row.entryId)) {
        _boughtEntries.remove(row.entryId);
      } else {
        _boughtEntries.add(row.entryId);
      }
    });
  }

  Widget _buildRow(BuildContext context, _ShoppingRow row) {
    final l10n = context.l10n;
    final isSelected = _selectedEntryIds.contains(row.entryId);
    final isBought = _boughtEntries.contains(row.entryId);
    final textColor = row.isInactiveFamily ? Colors.grey.shade700 : null;
    final tileColor = row.isInactiveFamily ? Colors.grey.shade300 : null;

    return ListTile(
      dense: true,
      selected: isSelected,
      tileColor: tileColor,
      onLongPress: () => _onLongPressRow(row),
      onTap: () => _onTapRow(row),
      leading: _selectionMode
          ? Checkbox(value: isSelected, onChanged: (_) => _onTapRow(row))
          : Checkbox(value: isBought, onChanged: (_) => _toggleBought(row)),
      title: Text(
        row.familyName,
        style: TextStyle(
          color: textColor,
          decoration: isBought ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        row.bestItem == null
            ? (row.isInactiveFamily
                  ? l10n.inactiveFamily
                  : l10n.pendingBestProductItem)
            : l10n.shoppingRowSubtitle(
                row.bestItem!.name,
                row.bestItem!.pricePerQuantity.toStringAsFixed(2),
                row.estimatedCost.toStringAsFixed(2),
              ),
        style: TextStyle(color: textColor),
      ),
      trailing: _selectionMode
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: row.quantity <= 0
                      ? null
                      : () => _updateQuantity(row, -1),
                  icon: const Icon(Icons.remove),
                ),
                Text('${row.quantity}'),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _updateQuantity(row, 1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<_ShoppingListViewData>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;

        return Scaffold(
          drawer: appNavigationDrawer(
            context,
            currentDestination: AppDestination.shoppingList,
          ),
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: Navigator.of(context).canPop() ? const BackButton() : null,
            title: Text(
              _selectionMode
                  ? l10n.selectedCount(_selectedEntryIds.length)
                  : l10n.shoppingList,
            ),
            actions: [
              if (_selectionMode)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _deleteSelected,
                ),
              if (_uncheckMode)
                TextButton(
                  onPressed: _uncheckSelectedGroup,
                  child: Text(l10n.uncheck),
                ),
              const AppNavigationMenuButton(),
            ],
          ),
          floatingActionButton: data == null
              ? null
              : FloatingActionButton(
                  onPressed: () => _openAddFamilyDialog(data),
                  child: const Icon(Icons.add),
                ),
          body: Builder(
            builder: (context) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(l10n.errorWithMessage('${snapshot.error}')),
                );
              }
              if (data == null) {
                return Center(child: Text(l10n.noShoppingItemsYet));
              }

              final grouped = data.groupedRows;
              final pending = data.pendingRows;
              if (grouped.isEmpty && pending.isEmpty) {
                return Center(child: Text(l10n.noShoppingItemsYet));
              }

              final uncheckBackgroundColor = _uncheckMode
                  ? Theme.of(context).colorScheme.secondaryContainer
                  : null;
              return ListView(
                children: [
                  ...grouped.map((group) {
                    final groupTotal = group.rows.fold<double>(
                      0,
                      (sum, row) =>
                          sum + (row.bestItem == null ? 0 : row.estimatedCost),
                    );
                    final isUncheckTarget =
                        _uncheckSupermarketId == group.supermarketId;
                    return ExpansionTile(
                      initiallyExpanded: true,
                      backgroundColor: isUncheckTarget
                          ? uncheckBackgroundColor
                          : null,
                      collapsedBackgroundColor: isUncheckTarget
                          ? uncheckBackgroundColor
                          : null,
                      title: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onLongPress: () => _onLongPressSupermarket(group),
                        child: Text(group.supermarketName),
                      ),
                      subtitle: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onLongPress: () => _onLongPressSupermarket(group),
                        child: Text(
                          l10n.estimatedTotal(groupTotal.toStringAsFixed(2)),
                        ),
                      ),
                      children: group.rows
                          .map((row) => _buildRow(context, row))
                          .toList(),
                    );
                  }),
                  if (pending.isNotEmpty)
                    ListTile(
                      title: Text(
                        l10n.pendingInactive,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ...pending.map((row) => _buildRow(context, row)),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _ShoppingGroup {
  const _ShoppingGroup({
    required this.supermarketId,
    required this.supermarketName,
    required this.rows,
  });

  final int supermarketId;
  final String supermarketName;
  final List<_ShoppingRow> rows;
}

class _ShoppingRow {
  const _ShoppingRow({
    required this.entryId,
    required this.familyId,
    required this.familyName,
    required this.quantity,
    this.estimatedCost = 0,
    this.bestItem,
    this.isInactiveFamily = false,
  });

  final int entryId;
  final int familyId;
  final String familyName;
  final int quantity;
  final double estimatedCost;
  final ProductItem? bestItem;
  final bool isInactiveFamily;
}

class _ShoppingListViewData {
  const _ShoppingListViewData({
    required this.groupedRows,
    required this.pendingRows,
    required this.activeFamilyOptions,
  });

  final List<_ShoppingGroup> groupedRows;
  final List<_ShoppingRow> pendingRows;
  final List<ProductFamily> activeFamilyOptions;
}
