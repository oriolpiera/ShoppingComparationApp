import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../core/normalization/family_normalization.dart';
import '../../../l10n/l10n.dart';
import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';

class IngredientFamilyField extends StatefulWidget {
  const IngredientFamilyField({
    super.key,
    required this.familyController,
    required this.families,
    required this.productFamilyRepository,
    required this.onFamilyChanged,
  });

  final TextEditingController familyController;
  final List<ProductFamily> families;
  final ProductFamilyRepository productFamilyRepository;
  final ValueChanged<ProductFamily?> onFamilyChanged;

  @override
  State<IngredientFamilyField> createState() => _IngredientFamilyFieldState();
}

class _IngredientFamilyFieldState extends State<IngredientFamilyField> {
  static const _kilogram = 'kilogram';
  static const _liter = 'liter';
  static const _piece = 'piece';

  String _shoppingUnit = _kilogram;
  String? _error;
  bool _isCreating = false;
  bool _showCreatePanel = false;

  ProductFamily? _exactMatch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;
    final target = normalizeFamilyKey(trimmed);
    for (final family in widget.families) {
      if (family.id != null && normalizeFamilyKey(family.name) == target) {
        return family;
      }
    }
    return null;
  }

  Iterable<_FamilyOption> _optionsBuilder(TextEditingValue value) {
    final query = value.text.trim();
    if (query.isEmpty) return const Iterable<_FamilyOption>.empty();

    final options = <_FamilyOption>[];
    if (query.length >= 3) {
      final normalizedQuery = normalizeFamilySearchText(query);
      final matches = widget.families
          .where((family) => family.id != null)
          .where(
            (family) => normalizeFamilySearchText(
              family.name,
            ).contains(normalizedQuery),
          )
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      options.addAll(matches.take(8).map(_FamilyOption.existing));
    }

    if (_exactMatch(query) == null) {
      options.add(const _FamilyOption.create());
    }
    return options;
  }

  void _handleTextChanged(String value) {
    if (_isCreating) return;
    widget.familyController.text = value;
    final match = _exactMatch(value);
    setState(() {
      _error = null;
      if (match != null) {
        _showCreatePanel = false;
      }
    });
    widget.onFamilyChanged(match);
  }

  void _handleOptionSelected(_FamilyOption option) {
    if (_isCreating) return;
    final family = option.family;
    if (family == null) {
      setState(() {
        _showCreatePanel = true;
        _error = null;
      });
      return;
    }

    widget.familyController.text = family.name;
    setState(() {
      _showCreatePanel = false;
      _error = null;
    });
    widget.onFamilyChanged(family);
  }

  Future<void> _createFamily() async {
    if (_isCreating) return;
    final l10n = context.l10n;
    final name = widget.familyController.text.trim();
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
      if (!mounted || !_matchesRequestedName(name)) return;

      if (existingId != null) {
        final selected = await _loadFamilyById(existingId);
        if (!mounted || !_matchesRequestedName(name)) return;
        if (selected == null) {
          setState(() {
            _error = context.l10n.couldNotCreateProductFamily;
          });
          return;
        }
        widget.familyController.text = selected.name;
        setState(() {
          _showCreatePanel = false;
        });
        widget.onFamilyChanged(selected);
        return;
      }

      final familyId = await widget.productFamilyRepository.saveProductFamily(
        ProductFamily(
          name: name,
          isActive: true,
          shoppingUnit: _shoppingUnit,
          purchaseMode: _purchaseModeFor(_shoppingUnit),
        ),
      );
      if (!mounted || !_matchesRequestedName(name)) return;

      final created = ProductFamily(
        id: familyId,
        name: name,
        isActive: true,
        shoppingUnit: _shoppingUnit,
        purchaseMode: _purchaseModeFor(_shoppingUnit),
      );
      widget.familyController.text = created.name;
      setState(() {
        _showCreatePanel = false;
      });
      widget.onFamilyChanged(created);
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

  bool _matchesRequestedName(String requested) {
    return normalizeFamilyKey(widget.familyController.text.trim()) ==
        normalizeFamilyKey(requested);
  }

  ProductFamily? _familyById(int id) {
    for (final family in widget.families) {
      if (family.id == id) return family;
    }
    return null;
  }

  Future<ProductFamily?> _loadFamilyById(int id) async {
    final known = _familyById(id);
    if (known != null) return known;
    final families = await widget.productFamilyRepository.getProductFamilies(
      onlyActive: false,
    );
    for (final family in families) {
      if (family.id == id) return family;
    }
    return null;
  }

  String _purchaseModeFor(String shoppingUnit) {
    return shoppingUnit == _piece ? 'piece' : 'packaged';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = widget.familyController.text.trim();
    final exactMatch = _exactMatch(query);
    final showCreatePanel =
        _showCreatePanel && query.isNotEmpty && exactMatch == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Autocomplete<_FamilyOption>(
          displayStringForOption: (option) =>
              option.family?.name ?? widget.familyController.text,
          optionsBuilder: _optionsBuilder,
          onSelected: _handleOptionSelected,
          optionsViewBuilder: (context, onSelected, options) {
            final optionList = options.toList();
            final highlightedIndex = AutocompleteHighlightedOption.of(context);
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: optionList.length,
                    itemBuilder: (context, index) {
                      final option = optionList[index];
                      final isCreate = option.family == null;
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Container(
                          color: highlightedIndex == index
                              ? Theme.of(context).colorScheme.primaryContainer
                              : null,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              if (isCreate) ...[
                                const Icon(Icons.add, size: 18),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  isCreate
                                      ? l10n.createNewFamily
                                      : option.family!.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
          fieldViewBuilder:
              (context, textController, focusNode, onFieldSubmitted) {
            if (textController.text != widget.familyController.text) {
              textController.value = TextEditingValue(
                text: widget.familyController.text,
                selection: TextSelection.collapsed(
                  offset: widget.familyController.text.length,
                ),
              );
            }
            return TextField(
              controller: textController,
              focusNode: focusNode,
              enabled: !_isCreating,
              onChanged: _handleTextChanged,
              onSubmitted: (_) => onFieldSubmitted(),
              decoration: InputDecoration(
                labelText: l10n.selectProductFamily,
                helperText: l10n.suggestionsFrom3Chars,
                helperMaxLines: 2,
              ),
            );
          },
        ),
        if (showCreatePanel) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.createNewFamily,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _shoppingUnit,
                  decoration: InputDecoration(labelText: l10n.shoppingUnit),
                  items: [
                    const DropdownMenuItem(
                      value: _kilogram,
                      child: Text('kg'),
                    ),
                    const DropdownMenuItem(value: _liter, child: Text('L')),
                    DropdownMenuItem(value: _piece, child: Text(l10n.piece)),
                  ],
                  onChanged: _isCreating
                      ? null
                      : (value) {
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
        ],
      ],
    );
  }
}

class _FamilyOption {
  const _FamilyOption.existing(ProductFamily this.family);
  const _FamilyOption.create() : family = null;

  final ProductFamily? family;
}
