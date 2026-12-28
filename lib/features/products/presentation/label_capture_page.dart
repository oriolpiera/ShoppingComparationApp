import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/entities/supermarket.dart';
import '../application/label_capture_service.dart';
import '../application/product_item_capture_module.dart';
import '../domain/label_capture/label_photo_source.dart';
import '../domain/label_ocr/label_extraction.dart';
import 'label_photo_preview.dart';
import 'product_item_capture_form_support.dart';

class LabelCapturePage extends StatefulWidget {
  const LabelCapturePage({
    super.key,
    required this.captureService,
    required this.captureModule,
    required this.families,
    required this.supermarkets,
    this.lastUsedSupermarketId,
  });

  final LabelCaptureService captureService;
  final ProductItemCaptureModule captureModule;
  final List<ProductFamily> families;
  final List<Supermarket> supermarkets;
  final int? lastUsedSupermarketId;

  @override
  State<LabelCapturePage> createState() => _LabelCapturePageState();
}

class _LabelCapturePageState extends State<LabelCapturePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _familyController;
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  late final int _defaultSupermarketId;
  late final String _defaultUnitType;

  LabelCaptureResult? _captureResult;
  int _supermarketId = 0;
  String _unitType = 'kg';
  bool _isFreshCapture = false;
  bool _processing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final defaults = widget.captureModule.buildDefaults(
      item: null,
      families: widget.families,
      supermarkets: widget.supermarkets,
      lastUsedSupermarketId: widget.lastUsedSupermarketId,
      defaultFreshCapture: false,
    );
    final fallbackSupermarketId = widget.supermarkets.isEmpty
        ? 0
        : (widget.supermarkets.first.id ?? 0);
    _defaultSupermarketId = defaults?.supermarketId ?? fallbackSupermarketId;
    _supermarketId = _defaultSupermarketId;
    _defaultUnitType = defaults?.unitType ?? 'kg';
    _unitType = _defaultUnitType;
    _nameController = TextEditingController();
    _familyController = TextEditingController();
    _priceController = TextEditingController();
    _quantityController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _familyController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    final imagePath = _captureResult?.imagePath;
    if (imagePath != null) {
      unawaited(widget.captureService.deletePhoto(imagePath));
    }
    super.dispose();
  }

  Future<void> _captureSource(LabelPhotoSourceType sourceType) async {
    if (_processing) return;
    setState(() => _processing = true);

    try {
      final result = await widget.captureService.capture(sourceType);
      if (!mounted) {
        if (result != null) {
          await widget.captureService.deletePhoto(result.imagePath);
        }
        return;
      }
      if (result == null) {
        setState(() => _processing = false);
        return;
      }

      final previousImagePath = _captureResult?.imagePath;
      setState(() {
        _processing = false;
        _captureResult = result;
        _applyDraft(result.draft);
      });
      if (previousImagePath != null && previousImagePath != result.imagePath) {
        await widget.captureService.deletePhoto(previousImagePath);
      }
    } catch (error, stackTrace) {
      developer.log(
        'Failed to capture shelf label',
        name: 'products',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() => _processing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.labelScanFailed)));
    }
  }

  void _applyDraft(LabelExtractionDraft draft) {
    _nameController.text = draft.name;
    _priceController.text = draft.price == null
        ? ''
        : draft.price!.toStringAsFixed(2);
    _quantityController.text = _formatQuantity(draft.quantity);
    _unitType = draft.unitType ?? _defaultUnitType;
  }

  String _formatQuantity(double? quantity) {
    if (quantity == null) return '';
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }
    return quantity.toString();
  }

  String _formatUnitPrice(LabelUnitPrice unitPrice) =>
      '${unitPrice.amount.toStringAsFixed(2)} €/${unitPrice.unitType}';

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      final result = await widget.captureModule.save(
        item: null,
        submission: ProductItemCaptureSubmission(
          name: _nameController.text,
          familyName: _familyController.text,
          priceText: _priceController.text,
          quantityText: _quantityController.text,
          unitType: _unitType,
          supermarketId: _supermarketId,
          isFreshCapture: _isFreshCapture,
        ),
      );
      if (!mounted) return;

      switch (result.outcome) {
        case ProductItemCaptureOutcome.invalidInput:
          setState(() => _saving = false);
          showValidationSnackBar(
            context,
            context.l10n.pleaseFillAllRequiredFields,
          );
          return;
        case ProductItemCaptureOutcome.validationFailed:
          setState(() => _saving = false);
          showValidationSnackBar(
            context,
            localizeAppMessage(context.l10n, result.message!),
          );
          return;
        case ProductItemCaptureOutcome.saved:
          setState(() => _saving = false);
          Navigator.of(context).pop(true);
          return;
      }
    } catch (error, stackTrace) {
      developer.log(
        'Failed to save shelf label capture',
        name: 'products',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      showValidationSnackBar(context, context.l10n.labelSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final captureResult = _captureResult;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            captureResult == null
                ? l10n.labelCaptureTitle
                : l10n.reviewLabelCapture,
          ),
        ),
        body: captureResult == null
            ? _buildCaptureStage(l10n)
            : _buildReviewStage(l10n, captureResult),
        bottomNavigationBar: captureResult == null
            ? null
            : _buildActionBar(l10n),
      ),
    );
  }

  Widget _buildCaptureStage(AppLocalizations l10n) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.document_scanner_outlined, size: 72),
            const SizedBox(height: 16),
            Text(l10n.labelCaptureHint, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            if (_processing) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(l10n.labelProcessing),
            ] else ...[
              FilledButton.icon(
                onPressed: () => _captureSource(LabelPhotoSourceType.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.takeLabelPhoto),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _captureSource(LabelPhotoSourceType.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.chooseLabelPhoto),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewStage(
    AppLocalizations l10n,
    LabelCaptureResult captureResult,
  ) {
    final draft = captureResult.draft;
    return Column(
      children: [
        if (_processing) const LinearProgressIndicator(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabelPhotoPreview(
                  imagePath: captureResult.imagePath,
                  semanticLabel: l10n.labelPhoto,
                ),
                const SizedBox(height: 12),
                ..._buildWarnings(l10n, draft),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.name),
                ),
                buildFamilyAutocompleteField(
                  familyController: _familyController,
                  families: widget.families,
                ),
                DropdownButtonFormField<int>(
                  initialValue: _supermarketId,
                  decoration: InputDecoration(labelText: l10n.supermarket),
                  items: widget.supermarkets
                      .where((supermarket) => supermarket.id != null)
                      .map(
                        (supermarket) => DropdownMenuItem<int>(
                          value: supermarket.id,
                          child: Text(supermarket.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _supermarketId = value);
                    }
                  },
                ),
                TextField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: l10n.price),
                ),
                if (draft.printedUnitPrice != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.printedUnitPriceSummary(
                        _formatUnitPrice(draft.printedUnitPrice!),
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (draft.priceCandidates.length > 1)
                  _buildPriceCandidates(l10n, draft),
                TextField(
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: l10n.quantity),
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey('unitType-$_unitType'),
                  initialValue: _unitType,
                  decoration: InputDecoration(labelText: l10n.unitType),
                  items: buildUnitTypeDropdownItems(l10n),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _unitType = value);
                    }
                  },
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _isFreshCapture,
                  title: Text(l10n.freshProduct),
                  subtitle: Text(l10n.freshProductSubtitle),
                  onChanged: (value) {
                    setState(() => _isFreshCapture = value);
                  },
                ),
                const SizedBox(height: 8),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(l10n.recognizedText),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  childrenPadding: const EdgeInsets.only(bottom: 12),
                  children: [
                    Text(
                      captureResult.recognized.rawText.trim().isEmpty
                          ? l10n.noTextRecognized
                          : captureResult.recognized.rawText,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionBar(AppLocalizations l10n) {
    final busy = _processing || _saving;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: busy
                    ? null
                    : () => _captureSource(LabelPhotoSourceType.camera),
                child: Text(l10n.retakePhoto),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: busy ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceCandidates(
    AppLocalizations l10n,
    LabelExtractionDraft draft,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.detectedPrices,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final candidate in draft.priceCandidates)
                ActionChip(
                  label: Text('€${candidate.toStringAsFixed(2)}'),
                  onPressed: () {
                    _priceController.text = candidate.toStringAsFixed(2);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildWarnings(
    AppLocalizations l10n,
    LabelExtractionDraft draft,
  ) {
    return [
      for (final warning in draft.warnings)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_localizeWarning(l10n, draft, warning.code)),
              ),
            ],
          ),
        ),
    ];
  }

  String _localizeWarning(
    AppLocalizations l10n,
    LabelExtractionDraft draft,
    LabelExtractionWarningCode code,
  ) {
    switch (code) {
      case LabelExtractionWarningCode.noTextDetected:
        return l10n.labelWarningNoText;
      case LabelExtractionWarningCode.missingProductName:
        return l10n.labelWarningMissingName;
      case LabelExtractionWarningCode.missingPrice:
        return l10n.labelWarningMissingPrice;
      case LabelExtractionWarningCode.ambiguousPrice:
        return l10n.labelWarningAmbiguousPrice;
      case LabelExtractionWarningCode.missingQuantity:
        return l10n.labelWarningMissingQuantity;
      case LabelExtractionWarningCode.multipackQuantity:
        return l10n.labelWarningMultipack;
      case LabelExtractionWarningCode.unitPriceMismatch:
        final printed = draft.printedUnitPrice;
        return l10n.labelWarningUnitPriceMismatch(
          printed == null ? '' : _formatUnitPrice(printed),
        );
    }
  }
}
