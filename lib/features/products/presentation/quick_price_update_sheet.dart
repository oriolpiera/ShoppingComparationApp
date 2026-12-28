import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../persistence/domain/entities/barcode_match_result.dart';
import '../../persistence/domain/repositories/price_record_repository.dart';

class QuickPriceUpdateSheet extends StatefulWidget {
  const QuickPriceUpdateSheet({
    super.key,
    required this.match,
    required this.priceRecordRepository,
  });

  final BarcodeMatchResult match;
  final PriceRecordRepository priceRecordRepository;

  @override
  State<QuickPriceUpdateSheet> createState() => _QuickPriceUpdateSheetState();
}

class _QuickPriceUpdateSheetState extends State<QuickPriceUpdateSheet> {
  final _priceController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final price = double.tryParse(
      _priceController.text.trim().replaceAll(',', '.'),
    );
    if (price == null || !price.isFinite || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.priceMustBePositive)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final catalogProductId = widget.match.catalogProduct.id;
      if (catalogProductId == null) {
        throw StateError('Catalog product id is required to update price.');
      }
      final result =
          await widget.priceRecordRepository.registerPriceForCatalogProduct(
        catalogProductId: catalogProductId,
        supermarketId: widget.match.priceRecord.supermarketId,
        price: price,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'QuickPriceUpdateSheet',
        ),
      );
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotSavePrice)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final match = widget.match;

    return PopScope(
      canPop: !_saving,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.updateCurrentPrice,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _SummaryRow(
                    label: l10n.product, value: match.catalogProduct.name),
                _SummaryRow(label: l10n.family, value: match.familyName),
                _SummaryRow(
                    label: l10n.supermarket, value: match.supermarketName),
                _SummaryRow(
                  label: l10n.quantity,
                  value: '${match.quantity} ${match.unitType}',
                ),
                _SummaryRow(
                  label: l10n.currentPrice,
                  value: '€${match.priceRecord.price.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _priceController,
                  autofocus: true,
                  enabled: !_saving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.price,
                    helperText: l10n.priceRecordWillBeCreated,
                    helperMaxLines: 2,
                  ),
                  onSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed:
                            _saving ? null : () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(l10n.save),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
