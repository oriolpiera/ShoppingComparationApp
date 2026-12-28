import 'package:flutter/material.dart';

import '../../../core/normalization/family_normalization.dart';
import '../../../l10n/l10n.dart';
import '../../persistence/domain/entities/product_family.dart';

void showValidationSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

List<DropdownMenuItem<String>> buildUnitTypeDropdownItems(
  AppLocalizations l10n,
) {
  return [
    const DropdownMenuItem(value: 'kg', child: Text('kg')),
    const DropdownMenuItem(value: 'g', child: Text('g')),
    const DropdownMenuItem(value: 'L', child: Text('L')),
    const DropdownMenuItem(value: 'ml', child: Text('ml')),
    DropdownMenuItem(value: 'unit', child: Text(l10n.unit)),
  ];
}

Widget buildFamilyAutocompleteField({
  required TextEditingController familyController,
  required Iterable<ProductFamily> families,
  String? helperText,
}) {
  return Autocomplete<String>(
    optionsBuilder: (textEditingValue) {
      final query = textEditingValue.text.trim();
      if (query.length < 3) {
        return const Iterable<String>.empty();
      }
      final normalizedQuery = normalizeFamilySearchText(query);
      final names = families.map((f) => f.name).toSet().toList()..sort();
      return names
          .where(
            (name) => normalizeFamilySearchText(name).contains(normalizedQuery),
          )
          .take(8);
    },
    onSelected: (selection) {
      familyController.text = selection;
    },
    fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
      final l10n = context.l10n;
      if (textController.text != familyController.text) {
        textController.value = TextEditingValue(
          text: familyController.text,
          selection: TextSelection.collapsed(
            offset: familyController.text.length,
          ),
        );
      }
      return TextField(
        controller: textController,
        focusNode: focusNode,
        onChanged: (value) => familyController.text = value,
        decoration: InputDecoration(
          labelText: l10n.family,
          helperText: _buildFamilyFieldHelperText(
            l10n,
            extraContext: helperText,
          ),
          helperMaxLines: 2,
        ),
      );
    },
  );
}

String? _buildFamilyFieldHelperText(
  AppLocalizations l10n, {
  String? extraContext,
}) {
  final suggestionHint = l10n.suggestionsFrom3Chars;
  if (extraContext == null || extraContext.isEmpty) {
    return suggestionHint;
  }
  return '$extraContext\n$suggestionHint';
}
