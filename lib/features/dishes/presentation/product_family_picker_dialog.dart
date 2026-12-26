import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';

class ProductFamilyPickerDialog extends StatefulWidget {
  const ProductFamilyPickerDialog({
    super.key,
    required this.families,
    required this.productFamilyRepository,
    this.initialFamilyId,
  });

  final List<ProductFamily> families;
  final ProductFamilyRepository productFamilyRepository;
  final int? initialFamilyId;

  @override
  State<ProductFamilyPickerDialog> createState() =>
      _ProductFamilyPickerDialogState();
}

class _ProductFamilyPickerDialogState extends State<ProductFamilyPickerDialog> {
  late int? _selectedFamilyId;
  final _newFamilyNameController = TextEditingController();
  String _shoppingUnit = 'kilogram';
  String? _error;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _selectedFamilyId = widget.initialFamilyId;
  }

  @override
  void dispose() {
    _newFamilyNameController.dispose();
    super.dispose();
  }

  Future<void> _createFamily() async {
    if (_isCreating) return;
    final name = _newFamilyNameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'Family name is required.';
      });
      return;
    }

    setState(() {
      _isCreating = true;
      _error = null;
    });
    try {
      final existingId =
          await widget.productFamilyRepository.findProductFamilyIdByName(name);
      if (!mounted) return;
      if (existingId != null) {
        Navigator.of(context).pop(existingId);
        return;
      }

      final familyId = await widget.productFamilyRepository.saveProductFamily(
        ProductFamily(
          name: name,
          isActive: true,
          shoppingUnit: _shoppingUnit,
          purchaseMode: _shoppingUnit == 'piece' ? 'piece' : 'packaged',
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(familyId);
    } catch (error, stackTrace) {
      developer.log(
        'Failed to create product family',
        name: 'dishes',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _error = 'Could not create product family. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select product family'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.families.isNotEmpty)
              DropdownButtonFormField<int>(
                initialValue: _selectedFamilyId,
                decoration: const InputDecoration(labelText: 'Product family'),
                items: widget.families
                    .where((family) => family.id != null)
                    .map(
                      (family) => DropdownMenuItem(
                        value: family.id,
                        child: Text(
                          family.shoppingUnit == null ||
                                  family.shoppingUnit!.trim().isEmpty
                              ? '${family.name} (missing Shopping Unit)'
                              : family.name,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedFamilyId = value;
                  });
                },
              )
            else
              const Text('No active product families yet.'),
            const SizedBox(height: 16),
            const Text('Create new family'),
            const SizedBox(height: 8),
            TextField(
              controller: _newFamilyNameController,
              decoration: const InputDecoration(labelText: 'New family name'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _shoppingUnit,
              decoration: const InputDecoration(labelText: 'Shopping unit'),
              items: const [
                DropdownMenuItem(value: 'kilogram', child: Text('kg')),
                DropdownMenuItem(value: 'liter', child: Text('L')),
                DropdownMenuItem(value: 'piece', child: Text('piece')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _shoppingUnit = value;
                  });
                }
              },
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: _isCreating ? null : _createFamily,
                child: const Text('Create family'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _selectedFamilyId == null || _isCreating
              ? null
              : () => Navigator.pop(context, _selectedFamilyId),
          child: const Text('Select'),
        ),
      ],
    );
  }
}
