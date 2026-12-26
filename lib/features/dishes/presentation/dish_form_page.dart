import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';
import '../domain/entities/dish.dart';
import '../domain/entities/dish_ingredient.dart';
import '../domain/repositories/dish_repository.dart';
import '../domain/validation/dish_validation.dart';
import 'dish_presentation_helpers.dart';
import 'product_family_picker_dialog.dart';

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

  @override
  void initState() {
    super.initState();
    final dish = widget.dish;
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

  Future<void> _pickFamily(int index) async {
    final selectedFamilyId = await showDialog<int>(
      context: context,
      builder: (context) => ProductFamilyPickerDialog(
        families: _families,
        initialFamilyId: _ingredients[index].productFamilyId,
        productFamilyRepository: widget.productFamilyRepository,
      ),
    );
    if (selectedFamilyId == null || !mounted) return;

    final isKnownFamily = _families.any((f) => f.id == selectedFamilyId);
    if (!isKnownFamily) {
      await _loadFamilies();
      if (!mounted) return;
    }
    setState(() {
      _ingredients[index].productFamilyId = selectedFamilyId;
    });
  }

  Future<void> _save() async {
    if (_isSaving || _isDeleting) return;

    final baseServings = int.tryParse(_servingsController.text.trim()) ?? 0;
    final draft = Dish(
      id: widget.dish?.id,
      name: _nameController.text.trim(),
      baseServings: baseServings,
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
    final errors = [
      ...validateDish(draft),
      ...validateDishIngredientShoppingUnits(
        draft,
        shoppingUnitByFamilyId: shoppingUnitByFamilyId,
      ),
    ];
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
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
        const SnackBar(
          content: Text('Could not save dish. Please try again.'),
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
          title: const Text('Delete dish?'),
          content: const Text('This will delete the dish and its ingredients.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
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
        const SnackBar(
          content: Text('Could not delete dish. Please try again.'),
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
    final isEditing = widget.dish != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit dish' : 'Add dish'),
        actions: [
          TextButton(
            onPressed: _isSaving || _isDeleting ? null : _save,
            child: const Text('Save'),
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
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _servingsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Base servings'),
          ),
          const SizedBox(height: 20),
          Text(
            'Ingredients',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_ingredients.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('No ingredients yet. Add at least one ingredient.'),
            ),
          for (var index = 0; index < _ingredients.length; index++)
            _buildIngredientDraft(index),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _addIngredient,
              icon: const Icon(Icons.add),
              label: const Text('Add ingredient'),
            ),
          ),
          if (isEditing) ...[
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: _isSaving || _isDeleting ? null : _deleteDish,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIngredientDraft(int index) {
    final ingredient = _ingredients[index];
    final family = _familyById(ingredient.productFamilyId);
    final familyLabel = ingredient.productFamilyId == null
        ? 'Select product family'
        : (family?.name ?? 'Unknown family');
    final confirmedUnit = family?.shoppingUnit;
    final hasConfirmedUnit =
        confirmedUnit != null && confirmedUnit.trim().isNotEmpty;
    final unitLabel =
        hasConfirmedUnit ? formatShoppingUnitLabel(confirmedUnit) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickFamily(index),
                    child: Text(
                      familyLabel,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ingredient',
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
                labelText: 'Quantity',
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
      : quantityController = TextEditingController(text: initialQuantity);

  int? productFamilyId;
  final TextEditingController quantityController;

  void dispose() {
    quantityController.dispose();
  }
}
