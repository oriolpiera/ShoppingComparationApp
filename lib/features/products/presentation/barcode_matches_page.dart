import 'package:flutter/material.dart';

import '../../../core/normalization/unit_normalization.dart';
import '../../../l10n/l10n.dart';
import '../../persistence/domain/entities/barcode_match_result.dart';
import '../../persistence/domain/entities/product_family.dart';
import '../../persistence/domain/entities/scanned_price_registration_result.dart';
import '../../persistence/domain/repositories/price_record_repository.dart';
import '../../persistence/domain/repositories/product_family_repository.dart';
import '../../persistence/domain/repositories/supermarket_repository.dart';
import '../../persistence/domain/entities/supermarket.dart';
import '../data/open_food_facts_name_prefill_service.dart';
import '../data/open_prices_price_prefill_service.dart';
import '../application/family_lookup.dart';
import '../domain/open_prices_price_validation.dart';
import '../domain/validation/product_item_validation.dart';
import 'product_item_capture_form_support.dart';
import 'quick_price_update_sheet.dart';

String _priceValidationMessage(
  AppLocalizations l10n,
  OpenPricesPriceValidationFailure failure,
  Iterable<Supermarket> supermarkets,
) {
  switch (failure.issue) {
    case OpenPricesPriceValidationIssue.differentCountry:
      return l10n.priceDifferentCountry(failure.value);
    case OpenPricesPriceValidationIssue.storeMismatch:
      final matchesKnownSupermarket = validateOpenPricesPrice(
            priceStoreName: failure.value,
            priceCountryCode: null,
            userCountryCode: null,
            expectedSupermarketNames: supermarkets.map((s) => s.name),
          ) ==
          null;
      return matchesKnownSupermarket
          ? l10n.priceDifferentSupermarket(failure.value)
          : l10n.priceUnknownSupermarket(failure.value);
  }
}

class BarcodeMatchesPage extends StatefulWidget {
  const BarcodeMatchesPage({
    super.key,
    required this.priceRecordRepository,
    required this.productFamilyRepository,
    required this.supermarketRepository,
    required this.barcode,
    required this.namePrefillService,
    required this.pricePrefillService,
  });

  final PriceRecordRepository priceRecordRepository;
  final ProductFamilyRepository productFamilyRepository;
  final SupermarketRepository supermarketRepository;
  final String barcode;
  final OpenFoodFactsNamePrefillService namePrefillService;
  final OpenPricesPricePrefillService pricePrefillService;

  @override
  State<BarcodeMatchesPage> createState() => _BarcodeMatchesPageState();
}

class _BarcodeMatchesPageState extends State<BarcodeMatchesPage> {
  late Future<_BarcodeLookupData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_BarcodeLookupData> _load() async {
    final matches =
        await widget.priceRecordRepository.findCurrentActiveByBarcode(
      widget.barcode,
    );

    if (matches.isNotEmpty) {
      return _BarcodeLookupData(matches: matches);
    }

    final metadataPrefillFuture =
        widget.namePrefillService.tryGetProductPrefillByBarcode(
      widget.barcode,
      preferredLanguageCodes: _preferredOffLanguageCodes(),
    );
    final pricePrefillFuture =
        widget.pricePrefillService.tryGetPricePrefillByBarcode(widget.barcode);
    final prefill = await metadataPrefillFuture;
    final pricePrefill = await pricePrefillFuture;
    return _BarcodeLookupData(
      matches: matches,
      prefilledName: prefill?.productName,
      prefilledBrand: prefill?.brand,
      prefilledFamilySuggestion: prefill?.familySuggestion,
      prefilledQuantity: prefill?.packageQuantityHint,
      prefilledUnitType: prefill?.packageUnitHint,
      prefilledPrice: pricePrefill?.price,
      prefilledPriceStoreName: pricePrefill?.storeName,
      prefilledPriceCountryCode: pricePrefill?.countryCode,
    );
  }

  List<String> _preferredOffLanguageCodes() {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    return [locale.languageCode];
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
  }

  /// Validates whether the OpenPrices price is suitable for the user.
  ///
  /// Returns a warning [String] if the price should NOT be pre-filled,
  /// or `null` if the price is valid.
  ///
  /// Checks two things in order:
  /// 1. Country match — the price's country must match the device locale country
  /// 2. Store match — the store name must match at least one local supermarket
  String? _validatePrice({
    required String? priceStoreName,
    required String? priceCountryCode,
    required String selectedSupermarketName,
    required List<Supermarket> supermarkets,
  }) {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    final failure = validateOpenPricesPrice(
      priceStoreName: priceStoreName,
      priceCountryCode: priceCountryCode,
      userCountryCode: locale.countryCode,
      expectedSupermarketNames: [selectedSupermarketName],
    );
    if (failure == null) return null;

    return _priceValidationMessage(context.l10n, failure, supermarkets);
  }

  Supermarket _defaultSupermarket(
    List<Supermarket> supermarkets,
    int? lastUsedSupermarketId,
  ) {
    final allowedIds = supermarkets
        .where((supermarket) => supermarket.id != null)
        .map((supermarket) => supermarket.id!)
        .toSet();
    if (lastUsedSupermarketId != null &&
        allowedIds.contains(lastUsedSupermarketId)) {
      return supermarkets.firstWhere(
        (supermarket) => supermarket.id == lastUsedSupermarketId,
      );
    }
    return supermarkets.first;
  }

  Future<void> _createProductItem(_BarcodeLookupData lookupData) async {
    final latest = lookupData.matches.isEmpty ? null : lookupData.matches.first;
    final data = await _loadCreateData();
    if (!mounted) return;

    if (data.supermarkets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.needAtLeastOneActiveSupermarket),
        ),
      );
      return;
    }

    // Validate price against user country and the default selected supermarket
    final selectedSupermarket = _defaultSupermarket(
      data.supermarkets,
      data.lastUsedSupermarketId,
    );
    String? priceWarning;
    double? effectivePrice = lookupData.prefilledPrice;
    if (effectivePrice != null) {
      priceWarning = _validatePrice(
        priceStoreName: lookupData.prefilledPriceStoreName,
        priceCountryCode: lookupData.prefilledPriceCountryCode,
        selectedSupermarketName: selectedSupermarket.name,
        supermarkets: data.supermarkets,
      );
      if (priceWarning != null) {
        effectivePrice = null;
      }
    }

    final result = await showModalBottomSheet<ScannedPriceRegistrationResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RegisterScannedPriceSheet(
        priceRecordRepository: widget.priceRecordRepository,
        productFamilyRepository: widget.productFamilyRepository,
        supermarketRepository: widget.supermarketRepository,
        pricePrefillService: widget.pricePrefillService,
        barcode: widget.barcode,
        families: data.families,
        supermarkets: data.supermarkets,
        lastUsedSupermarketId: data.lastUsedSupermarketId,
        prefilledName: latest?.catalogProduct.name ?? lookupData.prefilledName,
        prefilledFamily:
            latest?.familyName ?? lookupData.prefilledFamilySuggestion,
        isPrefilledFamilyFromOff:
            latest == null && lookupData.prefilledFamilySuggestion != null,
        prefilledPrice: effectivePrice,
        prefilledQuantity: lookupData.prefilledQuantity,
        prefilledUnitType: lookupData.prefilledUnitType,
        priceWarningMessage: priceWarning,
      ),
    );

    if (!mounted || result == null) return;
    final l10n = context.l10n;
    final message = switch (result.outcome) {
      ScannedPriceRegistrationOutcome.barcodeRequired =>
        l10n.scannedPriceBarcodeRequired,
      ScannedPriceRegistrationOutcome.alreadyCurrent =>
        l10n.scannedPriceAlreadyCurrent,
      ScannedPriceRegistrationOutcome.newCurrent => l10n.scannedPriceNewCurrent,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    if (result.created) {
      Navigator.of(context).pop(true);
    } else {
      await _refresh();
    }
  }

  Future<void> _updateMatchPrice(BarcodeMatchResult match) async {
    final result = await showModalBottomSheet<ScannedPriceRegistrationResult>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      builder: (_) => QuickPriceUpdateSheet(
        match: match,
        priceRecordRepository: widget.priceRecordRepository,
      ),
    );

    if (!mounted || result == null) return;
    final l10n = context.l10n;
    final message = switch (result.outcome) {
      ScannedPriceRegistrationOutcome.barcodeRequired =>
        l10n.scannedPriceBarcodeRequired,
      ScannedPriceRegistrationOutcome.alreadyCurrent =>
        l10n.scannedPriceAlreadyCurrent,
      ScannedPriceRegistrationOutcome.newCurrent => l10n.scannedPriceNewCurrent,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    if (result.created) {
      Navigator.of(context).pop(true);
    } else {
      await _refresh();
    }
  }

  Future<_BarcodeCreateData> _loadCreateData() async {
    final families = await widget.productFamilyRepository.getProductFamilies(
      onlyActive: true,
    );
    final supermarkets = await widget.supermarketRepository.getSupermarkets(
      onlyActive: true,
    );
    final lastUsedSupermarketId =
        await widget.supermarketRepository.getLastUsedSupermarketId();
    return _BarcodeCreateData(
      families: families,
      supermarkets: supermarkets,
      lastUsedSupermarketId: lastUsedSupermarketId,
    );
  }

  Widget _buildOffCard(_BarcodeLookupData data) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.offFound,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (data.prefilledName != null)
              _infoTile(l10n.product, data.prefilledName!),
            if (data.prefilledBrand != null)
              _infoTile(l10n.brand, data.prefilledBrand!),
            if (data.prefilledQuantity != null)
              _infoTile(
                l10n.quantity,
                '${data.prefilledQuantity!.toString()} ${data.prefilledUnitType ?? ''}',
              ),
            if (data.prefilledFamilySuggestion != null)
              _infoTile(
                l10n.suggestedFamily,
                data.prefilledFamilySuggestion!,
              ),
            if (data.prefilledPrice != null) ...[const Divider()],
            if (data.prefilledPrice != null)
              _infoTile(
                l10n.priceOpenPrices,
                '\u20AC${data.prefilledPrice!.toStringAsFixed(2)}',
              ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.barcodeMatches(widget.barcode))),
      body: FutureBuilder<_BarcodeLookupData>(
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

          final lookupData =
              snapshot.data ?? const _BarcodeLookupData(matches: []);
          final matches = lookupData.matches;
          if (matches.isEmpty) {
            if (lookupData.hasExternalData) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildOffCard(lookupData),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => _createProductItem(lookupData),
                      child: Text(l10n.createProductItem),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.rescan),
                    ),
                  ],
                ),
              );
            }

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.noCurrentItemsForBarcode),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _createProductItem(lookupData),
                      child: Text(l10n.createProductItem),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.rescan),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: matches.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final match = matches[index];
                    return ListTile(
                      onTap: () => _updateMatchPrice(match),
                      trailing: Icon(
                        Icons.edit_outlined,
                        semanticLabel: l10n.updateCurrentPrice,
                      ),
                      title: Text(
                        '${match.supermarketName} · ${match.catalogProduct.name}',
                      ),
                      subtitle: Text(
                        l10n.matchSubtitle(
                          match.priceRecord.price.toStringAsFixed(2),
                          '${match.quantity}',
                          match.unitType,
                          match.pricePerQuantity.toStringAsFixed(2),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.rescan),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _createProductItem(lookupData),
                          child: Text(l10n.createProductItem),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RegisterScannedPriceSheet extends StatefulWidget {
  const _RegisterScannedPriceSheet({
    required this.priceRecordRepository,
    required this.productFamilyRepository,
    required this.supermarketRepository,
    required this.pricePrefillService,
    required this.barcode,
    required this.families,
    required this.supermarkets,
    required this.lastUsedSupermarketId,
    this.prefilledName,
    this.prefilledFamily,
    this.isPrefilledFamilyFromOff = false,
    this.prefilledPrice,
    this.prefilledQuantity,
    this.prefilledUnitType,
    this.priceWarningMessage,
  });

  final PriceRecordRepository priceRecordRepository;
  final ProductFamilyRepository productFamilyRepository;
  final SupermarketRepository supermarketRepository;
  final OpenPricesPricePrefillService pricePrefillService;
  final String barcode;
  final List<ProductFamily> families;
  final List<Supermarket> supermarkets;
  final int? lastUsedSupermarketId;
  final String? prefilledName;
  final String? prefilledFamily;
  final bool isPrefilledFamilyFromOff;
  final double? prefilledPrice;
  final double? prefilledQuantity;
  final String? prefilledUnitType;
  final String? priceWarningMessage;

  @override
  State<_RegisterScannedPriceSheet> createState() =>
      _RegisterScannedPriceSheetState();
}

class _RegisterScannedPriceSheetState
    extends State<_RegisterScannedPriceSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _familyController;
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  String _unitType = 'kg';
  late int _supermarketId;
  bool _isFetchingPrice = false;
  bool _priceFetchedFromOpenPrices = false;

  @override
  void initState() {
    super.initState();
    _priceFetchedFromOpenPrices = widget.prefilledPrice != null;
    _nameController = TextEditingController(text: widget.prefilledName ?? '');
    _familyController = TextEditingController(
      text: widget.prefilledFamily ?? '',
    );
    _priceController = TextEditingController(
      text: widget.prefilledPrice?.toStringAsFixed(2) ?? '',
    );
    _quantityController = TextEditingController(
      text: widget.prefilledQuantity?.toString() ?? '1',
    );
    _unitType = normalizeUnitTypeForDisplay(widget.prefilledUnitType ?? 'kg');

    if (widget.supermarkets.isEmpty) {
      _supermarketId = 0;
      return;
    }

    final fallbackId = widget.supermarkets.first.id ?? 0;
    final allowedIds = widget.supermarkets
        .where((s) => s.id != null)
        .map((s) => s.id!)
        .toSet();
    _supermarketId = (widget.lastUsedSupermarketId != null &&
            allowedIds.contains(widget.lastUsedSupermarketId))
        ? widget.lastUsedSupermarketId!
        : fallbackId;

    // Show price validation warning after the sheet has been built
    if (widget.priceWarningMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.priceWarningMessage!)),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _familyController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  String? _selectedSupermarketName() {
    for (final supermarket in widget.supermarkets) {
      if (supermarket.id == _supermarketId) return supermarket.name;
    }
    return null;
  }

  Future<void> _fetchPriceFromOpenPrices() async {
    setState(() => _isFetchingPrice = true);
    final prefill = await widget.pricePrefillService
        .tryGetPricePrefillByBarcode(widget.barcode);
    if (!mounted) return;
    setState(() => _isFetchingPrice = false);

    final l10n = context.l10n;
    if (prefill == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noOpenPricesPriceFound)),
      );
      return;
    }

    final selectedSupermarketName = _selectedSupermarketName();
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    final failure = validateOpenPricesPrice(
      priceStoreName: prefill.storeName,
      priceCountryCode: prefill.countryCode,
      userCountryCode: locale.countryCode,
      expectedSupermarketNames: selectedSupermarketName == null
          ? const []
          : [selectedSupermarketName],
    );
    if (failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _priceValidationMessage(l10n, failure, widget.supermarkets),
          ),
        ),
      );
      return;
    }

    _priceController.text = prefill.price.toStringAsFixed(2);
    _priceFetchedFromOpenPrices = true;
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final family = _familyController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final quantity = double.tryParse(_quantityController.text.trim());

    if (name.isEmpty || family.isEmpty || price == null || quantity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.pleaseFillAllRequiredFields)),
      );
      return;
    }

    final refreshedFamilies =
        await widget.productFamilyRepository.getProductFamilies(
      onlyActive: true,
    );
    final selectedFamily = findExistingFamilyByName(
          families: refreshedFamilies,
          familyName: family,
        ) ??
        ProductFamily(name: family);
    final familyError = validateItemForFamily(
      family: selectedFamily,
      quantity: quantity,
      unitType: _unitType,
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

    final storedUnitType = normalizeUnitTypeForStorage(_unitType);

    final familyId = await widget.productFamilyRepository
        .resolveProductFamilyIdByName(family);
    final result = await widget.priceRecordRepository.registerScannedPrice(
      barcode: widget.barcode,
      productName: name,
      familyId: familyId,
      supermarketId: _supermarketId,
      price: price,
      quantity: quantity,
      unitType: storedUnitType,
    );
    if (!mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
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
            children: [
              TextFormField(
                readOnly: true,
                initialValue: widget.barcode,
                decoration: InputDecoration(labelText: l10n.barcode),
              ),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.name),
              ),
              buildFamilyAutocompleteField(
                familyController: _familyController,
                families: widget.families,
                helperText: widget.isPrefilledFamilyFromOff
                    ? l10n.suggestedFromOffHelper
                    : null,
              ),
              DropdownButtonFormField<int>(
                initialValue: _supermarketId,
                decoration: InputDecoration(labelText: l10n.supermarket),
                items: widget.supermarkets
                    .where((s) => s.id != null)
                    .map(
                      (s) => DropdownMenuItem<int>(
                        value: s.id,
                        child: Text(s.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null || value == _supermarketId) return;
                  setState(() {
                    _supermarketId = value;
                    if (_priceFetchedFromOpenPrices) {
                      _priceController.clear();
                      _priceFetchedFromOpenPrices = false;
                    }
                  });
                },
              ),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                onChanged: (_) => _priceFetchedFromOpenPrices = false,
                decoration: InputDecoration(labelText: l10n.price),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed:
                      _isFetchingPrice ? null : _fetchPriceFromOpenPrices,
                  icon: _isFetchingPrice
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_download_outlined),
                  label: Text(l10n.fetchPriceOpenPrices),
                ),
              ),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.quantity),
              ),
              DropdownButtonFormField<String>(
                initialValue: _unitType,
                decoration: InputDecoration(labelText: l10n.unitType),
                items: [
                  const DropdownMenuItem(value: 'kg', child: Text('kg')),
                  const DropdownMenuItem(value: 'L', child: Text('L')),
                  DropdownMenuItem(value: 'unit', child: Text(l10n.unit)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _unitType = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: _save,
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarcodeLookupData {
  const _BarcodeLookupData({
    required this.matches,
    this.prefilledName,
    this.prefilledBrand,
    this.prefilledFamilySuggestion,
    this.prefilledPrice,
    this.prefilledPriceStoreName,
    this.prefilledPriceCountryCode,
    this.prefilledQuantity,
    this.prefilledUnitType,
  });

  final List<BarcodeMatchResult> matches;
  final String? prefilledName;
  final String? prefilledBrand;
  final String? prefilledFamilySuggestion;
  final double? prefilledPrice;
  final String? prefilledPriceStoreName;
  final String? prefilledPriceCountryCode;
  final double? prefilledQuantity;
  final String? prefilledUnitType;

  /// Whether Open Food Facts returned actual product data for this barcode.
  /// Only OFF fields are checked — OpenPrices price alone does not trigger
  /// the card, avoiding a misleading "Open Food Facts found:" header when
  /// OFF found nothing but a price is available.
  bool get hasExternalData =>
      prefilledName != null ||
      prefilledBrand != null ||
      prefilledFamilySuggestion != null ||
      (prefilledQuantity != null && prefilledUnitType != null);
}

class _BarcodeCreateData {
  const _BarcodeCreateData({
    required this.families,
    required this.supermarkets,
    required this.lastUsedSupermarketId,
  });

  final List<ProductFamily> families;
  final List<Supermarket> supermarkets;
  final int? lastUsedSupermarketId;
}
