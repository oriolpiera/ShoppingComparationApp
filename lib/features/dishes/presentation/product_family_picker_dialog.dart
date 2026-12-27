import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final name = _newFamilyNameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = l10n.familyNameRequired;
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
        _error = context.l10n.couldNotCreateProductFamily;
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
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.selectProductFamily),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.families.isNotEmpty)
              DropdownButtonFormField<int>(
                initialValue: _selectedFamilyId,
                decoration: InputDecoration(labelText: l10n.productFamily),
                items: widget.families
                    .where((family) => family.id != null)
                    .map(
                      (family) => DropdownMenuItem(
                        value: family.id,
                        child: Text(
                          family.shoppingUnit == null ||
                                  family.shoppingUnit!.trim().isEmpty
                              ? l10n.missingShoppingUnitInFamily(family.name)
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
              Text(l10n.noActiveProductFamiliesYet),
            const SizedBox(height: 16),
            Text(l10n.createNewFamily),
            const SizedBox(height: 8),
            TextField(
              controller: _newFamilyNameController,
              decoration: InputDecoration(labelText: l10n.newFamilyName),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _shoppingUnit,
              decoration: InputDecoration(labelText: l10n.shoppingUnit),
              items: [
                const DropdownMenuItem(value: 'kilogram', child: Text('kg')),
                const DropdownMenuItem(value: 'liter', child: Text('L')),
                DropdownMenuItem(value: 'piece', child: Text(l10n.piece)),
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
                child: Text(l10n.createFamily),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _selectedFamilyId == null || _isCreating
              ? null
              : () => Navigator.pop(context, _selectedFamilyId),
          child: Text(l10n.select),
        ),
      ],
    );
  }
}
