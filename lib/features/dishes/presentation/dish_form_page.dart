import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';
import '../domain/entities/dish.dart';
import '../domain/entities/dish_ingredient.dart';
import '../domain/repositories/dish_repository.dart';
import '../domain/validation/dish_validation.dart';
import 'dish_presentation_helpers.dart';
import 'ingredient_family_field.dart';

class DishFormPage extends StatefulWidget {
  const DishFormPage({
    super.key,
    required this.dishRepository,
    required this.productFamilyRepository,
    this.dish,
  });

  final DishRepository dishRepository;
  final ProductFamilyRepository productFamilyRepository;
  final Dish? dish;

  @override
  State<DishFormPage> createState() => _DishFormPageState();
}

class _DishFormPageState extends State<DishFormPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _servingsController;
  final List<_IngredientDraft> _ingredients = [];
  List<ProductFamily> _families = const [];
  List<String> _errors = const [];
  bool _isSaving = false;
  bool _isDeleting = false;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    final dish = widget.dish;
    _isActive = dish?.isActive ?? true;
    _nameController = TextEditingController(text: dish?.name ?? '');
    _servingsController = TextEditingController(
      text: dish == null ? '' : '${dish.baseServings}',
    );
    if (dish == null || dish.ingredients.isEmpty) {
      _ingredients.add(_IngredientDraft());
    } else {
      _ingredients.addAll(
        dish.ingredients.map(
          (ingredient) => _IngredientDraft(
            productFamilyId: ingredient.productFamilyId,
            initialQuantity: formatDishQuantity(ingredient.quantity),
          ),
        ),
      );
    }
    _loadFamilies();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _servingsController.dispose();
    for (final ingredient in _ingredients) {
      ingredient.dispose();
    }
    super.dispose();
  }

  Future<void> _loadFamilies() async {
    final families = await widget.productFamilyRepository.getProductFamilies(
      onlyActive: false,
    );
    if (!mounted) return;
    setState(() {
      _families = families;
      for (final ingredient in _ingredients) {
        if (ingredient.familyController.text.trim().isNotEmpty) continue;
        final family = _familyById(ingredient.productFamilyId);
        if (family != null) {
          ingredient.familyController.text = family.name;
        }
      }
    });
  }

  void _addIngredient() {
    setState(() {
      _ingredients.add(_IngredientDraft());
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      _ingredients.removeAt(index).dispose();
    });
  }

  void _handleFamilyChanged(int index, ProductFamily? family) {
    setState(() {
      _ingredients[index].productFamilyId = family?.id;
      final familyId = family?.id;
      if (family != null &&
          familyId != null &&
          !_families.any((existing) => existing.id == familyId)) {
        _families = [..._families, family];
      }
    });
  }

  Future<void> _save() async {
    if (_isSaving || _isDeleting) return;

    final baseServings = int.tryParse(_servingsController.text.trim()) ?? 0;
    final draft = Dish(
      id: widget.dish?.id,
      name: _nameController.text.trim(),
      baseServings: baseServings,
      isActive: _isActive,
      ingredients: _ingredients
          .map(
            (ingredient) => DishIngredient(
              productFamilyId: ingredient.productFamilyId ?? 0,
              quantity:
                  double.tryParse(ingredient.quantityController.text.trim()) ??
                      0,
            ),
          )
          .toList(),
    );

    final shoppingUnitByFamilyId = {
      for (final family in _families)
        if (family.id != null) family.id!: family.shoppingUnit,
    };
    final l10n = context.l10n;
    final errors = [
      ...validateDish(draft),
      ...validateDishIngredientShoppingUnits(
        draft,
        shoppingUnitByFamilyId: shoppingUnitByFamilyId,
      ),
    ];
    if (errors.isNotEmpty) {
      setState(() {
        _errors =
            errors.map((error) => localizeAppMessage(l10n, error)).toList();
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });
    try {
      await widget.dishRepository.saveDish(draft);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to save dish',
        name: 'dishes',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.couldNotSaveDish),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _deleteDish() async {
    if (_isDeleting || _isSaving) return;
    final dish = widget.dish;
    if (dish?.id == null) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.deleteDishTitle),
          content: Text(context.l10n.deleteDishBody),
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
      if (confirmed != true) return;

      await widget.dishRepository.deleteDish(dish!.id!);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to delete dish',
        name: 'dishes',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.couldNotDeleteDish),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  ProductFamily? _familyById(int? id) {
    if (id == null) return null;
    for (final family in _families) {
      if (family.id == id) return family;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = widget.dish != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editDish : l10n.addDish),
        actions: [
          TextButton(
            onPressed: _isSaving || _isDeleting ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_errors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _errors
                    .map(
                      (error) => Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l10n.name),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _servingsController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.baseServings),
          ),
          if (isEditing) ...[
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.active),
              value: _isActive,
              onChanged: _isSaving || _isDeleting
                  ? null
                  : (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
            ),
          ],
          const SizedBox(height: 20),
          Text(
            l10n.ingredients,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_ingredients.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.noIngredientsYet),
            ),
          for (var index = 0; index < _ingredients.length; index++)
            _buildIngredientDraft(index),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _addIngredient,
              icon: const Icon(Icons.add),
              label: Text(l10n.addIngredient),
            ),
          ),
          if (isEditing) ...[
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: _isSaving || _isDeleting ? null : _deleteDish,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.delete),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIngredientDraft(int index) {
    final l10n = context.l10n;
    final ingredient = _ingredients[index];
    final family = _familyById(ingredient.productFamilyId);
    final confirmedUnit = family?.shoppingUnit;
    final hasConfirmedUnit =
        confirmedUnit != null && confirmedUnit.trim().isNotEmpty;
    final unitLabel =
        hasConfirmedUnit ? formatShoppingUnitLabel(confirmedUnit, l10n) : null;

    return Card(
      key: ObjectKey(ingredient),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: IngredientFamilyField(
                    familyController: ingredient.familyController,
                    families: _families,
                    productFamilyRepository: widget.productFamilyRepository,
                    onFamilyChanged: (family) =>
                        _handleFamilyChanged(index, family),
                  ),
                ),
                IconButton(
                  tooltip: l10n.removeIngredient,
                  onPressed: () => _removeIngredient(index),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: ingredient.quantityController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.quantity,
                suffixText:
                    ingredient.productFamilyId == null || unitLabel == null
                        ? null
                        : unitLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientDraft {
  _IngredientDraft({this.productFamilyId, String initialQuantity = ''})
      : familyController = TextEditingController(),
        quantityController = TextEditingController(text: initialQuantity);

  int? productFamilyId;
  final TextEditingController familyController;
  final TextEditingController quantityController;

  void dispose() {
    familyController.dispose();
    quantityController.dispose();
  }
}
