// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_database.dart';

// ignore_for_file: type=lint
class $SupermarketTableTable extends SupermarketTable
    with TableInfo<$SupermarketTableTable, SupermarketTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupermarketTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _adrecaMeta = const VerificationMeta('adreca');
  @override
  late final GeneratedColumn<String> adreca = GeneratedColumn<String>(
      'adreca', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _actiuMeta = const VerificationMeta('actiu');
  @override
  late final GeneratedColumn<bool> actiu = GeneratedColumn<bool>(
      'actiu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actiu" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [id, nom, adreca, actiu];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supermarket';
  @override
  VerificationContext validateIntegrity(
      Insertable<SupermarketTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('adreca')) {
      context.handle(_adrecaMeta,
          adreca.isAcceptableOrUnknown(data['adreca']!, _adrecaMeta));
    }
    if (data.containsKey('actiu')) {
      context.handle(
          _actiuMeta, actiu.isAcceptableOrUnknown(data['actiu']!, _actiuMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupermarketTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupermarketTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      adreca: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}adreca']),
      actiu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actiu'])!,
    );
  }

  @override
  $SupermarketTableTable createAlias(String alias) {
    return $SupermarketTableTable(attachedDatabase, alias);
  }
}

class SupermarketTableData extends DataClass
    implements Insertable<SupermarketTableData> {
  final int id;
  final String nom;
  final String? adreca;
  final bool actiu;
  const SupermarketTableData(
      {required this.id, required this.nom, this.adreca, required this.actiu});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || adreca != null) {
      map['adreca'] = Variable<String>(adreca);
    }
    map['actiu'] = Variable<bool>(actiu);
    return map;
  }

  SupermarketTableCompanion toCompanion(bool nullToAbsent) {
    return SupermarketTableCompanion(
      id: Value(id),
      nom: Value(nom),
      adreca:
          adreca == null && nullToAbsent ? const Value.absent() : Value(adreca),
      actiu: Value(actiu),
    );
  }

  factory SupermarketTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupermarketTableData(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      adreca: serializer.fromJson<String?>(json['adreca']),
      actiu: serializer.fromJson<bool>(json['actiu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'adreca': serializer.toJson<String?>(adreca),
      'actiu': serializer.toJson<bool>(actiu),
    };
  }

  SupermarketTableData copyWith(
          {int? id,
          String? nom,
          Value<String?> adreca = const Value.absent(),
          bool? actiu}) =>
      SupermarketTableData(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        adreca: adreca.present ? adreca.value : this.adreca,
        actiu: actiu ?? this.actiu,
      );
  SupermarketTableData copyWithCompanion(SupermarketTableCompanion data) {
    return SupermarketTableData(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      adreca: data.adreca.present ? data.adreca.value : this.adreca,
      actiu: data.actiu.present ? data.actiu.value : this.actiu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupermarketTableData(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('adreca: $adreca, ')
          ..write('actiu: $actiu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, adreca, actiu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupermarketTableData &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.adreca == this.adreca &&
          other.actiu == this.actiu);
}

class SupermarketTableCompanion extends UpdateCompanion<SupermarketTableData> {
  final Value<int> id;
  final Value<String> nom;
  final Value<String?> adreca;
  final Value<bool> actiu;
  const SupermarketTableCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.adreca = const Value.absent(),
    this.actiu = const Value.absent(),
  });
  SupermarketTableCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.adreca = const Value.absent(),
    this.actiu = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<SupermarketTableData> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<String>? adreca,
    Expression<bool>? actiu,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (adreca != null) 'adreca': adreca,
      if (actiu != null) 'actiu': actiu,
    });
  }

  SupermarketTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? nom,
      Value<String?>? adreca,
      Value<bool>? actiu}) {
    return SupermarketTableCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      adreca: adreca ?? this.adreca,
      actiu: actiu ?? this.actiu,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (adreca.present) {
      map['adreca'] = Variable<String>(adreca.value);
    }
    if (actiu.present) {
      map['actiu'] = Variable<bool>(actiu.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupermarketTableCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('adreca: $adreca, ')
          ..write('actiu: $actiu')
          ..write(')'))
        .toString();
  }
}

class $ProductFamilyTableTable extends ProductFamilyTable
    with TableInfo<$ProductFamilyTableTable, ProductFamilyTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductFamilyTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actiuMeta = const VerificationMeta('actiu');
  @override
  late final GeneratedColumn<bool> actiu = GeneratedColumn<bool>(
      'actiu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actiu" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _shoppingUnitMeta =
      const VerificationMeta('shoppingUnit');
  @override
  late final GeneratedColumn<String> shoppingUnit = GeneratedColumn<String>(
      'shopping_unit', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _purchaseModeMeta =
      const VerificationMeta('purchaseMode');
  @override
  late final GeneratedColumn<String> purchaseMode = GeneratedColumn<String>(
      'purchase_mode', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, nom, actiu, shoppingUnit, purchaseMode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_family';
  @override
  VerificationContext validateIntegrity(
      Insertable<ProductFamilyTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('actiu')) {
      context.handle(
          _actiuMeta, actiu.isAcceptableOrUnknown(data['actiu']!, _actiuMeta));
    }
    if (data.containsKey('shopping_unit')) {
      context.handle(
          _shoppingUnitMeta,
          shoppingUnit.isAcceptableOrUnknown(
              data['shopping_unit']!, _shoppingUnitMeta));
    }
    if (data.containsKey('purchase_mode')) {
      context.handle(
          _purchaseModeMeta,
          purchaseMode.isAcceptableOrUnknown(
              data['purchase_mode']!, _purchaseModeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductFamilyTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductFamilyTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      actiu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actiu'])!,
      shoppingUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shopping_unit']),
      purchaseMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purchase_mode']),
    );
  }

  @override
  $ProductFamilyTableTable createAlias(String alias) {
    return $ProductFamilyTableTable(attachedDatabase, alias);
  }
}

class ProductFamilyTableData extends DataClass
    implements Insertable<ProductFamilyTableData> {
  final int id;
  final String nom;
  final bool actiu;
  final String? shoppingUnit;
  final String? purchaseMode;
  const ProductFamilyTableData(
      {required this.id,
      required this.nom,
      required this.actiu,
      this.shoppingUnit,
      this.purchaseMode});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    map['actiu'] = Variable<bool>(actiu);
    if (!nullToAbsent || shoppingUnit != null) {
      map['shopping_unit'] = Variable<String>(shoppingUnit);
    }
    if (!nullToAbsent || purchaseMode != null) {
      map['purchase_mode'] = Variable<String>(purchaseMode);
    }
    return map;
  }

  ProductFamilyTableCompanion toCompanion(bool nullToAbsent) {
    return ProductFamilyTableCompanion(
      id: Value(id),
      nom: Value(nom),
      actiu: Value(actiu),
      shoppingUnit: shoppingUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(shoppingUnit),
      purchaseMode: purchaseMode == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseMode),
    );
  }

  factory ProductFamilyTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductFamilyTableData(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      actiu: serializer.fromJson<bool>(json['actiu']),
      shoppingUnit: serializer.fromJson<String?>(json['shoppingUnit']),
      purchaseMode: serializer.fromJson<String?>(json['purchaseMode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'actiu': serializer.toJson<bool>(actiu),
      'shoppingUnit': serializer.toJson<String?>(shoppingUnit),
      'purchaseMode': serializer.toJson<String?>(purchaseMode),
    };
  }

  ProductFamilyTableData copyWith(
          {int? id,
          String? nom,
          bool? actiu,
          Value<String?> shoppingUnit = const Value.absent(),
          Value<String?> purchaseMode = const Value.absent()}) =>
      ProductFamilyTableData(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        actiu: actiu ?? this.actiu,
        shoppingUnit:
            shoppingUnit.present ? shoppingUnit.value : this.shoppingUnit,
        purchaseMode:
            purchaseMode.present ? purchaseMode.value : this.purchaseMode,
      );
  ProductFamilyTableData copyWithCompanion(ProductFamilyTableCompanion data) {
    return ProductFamilyTableData(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      actiu: data.actiu.present ? data.actiu.value : this.actiu,
      shoppingUnit: data.shoppingUnit.present
          ? data.shoppingUnit.value
          : this.shoppingUnit,
      purchaseMode: data.purchaseMode.present
          ? data.purchaseMode.value
          : this.purchaseMode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductFamilyTableData(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('actiu: $actiu, ')
          ..write('shoppingUnit: $shoppingUnit, ')
          ..write('purchaseMode: $purchaseMode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, actiu, shoppingUnit, purchaseMode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductFamilyTableData &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.actiu == this.actiu &&
          other.shoppingUnit == this.shoppingUnit &&
          other.purchaseMode == this.purchaseMode);
}

class ProductFamilyTableCompanion
    extends UpdateCompanion<ProductFamilyTableData> {
  final Value<int> id;
  final Value<String> nom;
  final Value<bool> actiu;
  final Value<String?> shoppingUnit;
  final Value<String?> purchaseMode;
  const ProductFamilyTableCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.actiu = const Value.absent(),
    this.shoppingUnit = const Value.absent(),
    this.purchaseMode = const Value.absent(),
  });
  ProductFamilyTableCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.actiu = const Value.absent(),
    this.shoppingUnit = const Value.absent(),
    this.purchaseMode = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<ProductFamilyTableData> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<bool>? actiu,
    Expression<String>? shoppingUnit,
    Expression<String>? purchaseMode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (actiu != null) 'actiu': actiu,
      if (shoppingUnit != null) 'shopping_unit': shoppingUnit,
      if (purchaseMode != null) 'purchase_mode': purchaseMode,
    });
  }

  ProductFamilyTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? nom,
      Value<bool>? actiu,
      Value<String?>? shoppingUnit,
      Value<String?>? purchaseMode}) {
    return ProductFamilyTableCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      actiu: actiu ?? this.actiu,
      shoppingUnit: shoppingUnit ?? this.shoppingUnit,
      purchaseMode: purchaseMode ?? this.purchaseMode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (actiu.present) {
      map['actiu'] = Variable<bool>(actiu.value);
    }
    if (shoppingUnit.present) {
      map['shopping_unit'] = Variable<String>(shoppingUnit.value);
    }
    if (purchaseMode.present) {
      map['purchase_mode'] = Variable<String>(purchaseMode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductFamilyTableCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('actiu: $actiu, ')
          ..write('shoppingUnit: $shoppingUnit, ')
          ..write('purchaseMode: $purchaseMode')
          ..write(')'))
        .toString();
  }
}

class $ProductItemTableTable extends ProductItemTable
    with TableInfo<$ProductItemTableTable, ProductItemTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductItemTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actiuMeta = const VerificationMeta('actiu');
  @override
  late final GeneratedColumn<bool> actiu = GeneratedColumn<bool>(
      'actiu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actiu" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _productFamilyIdMeta =
      const VerificationMeta('productFamilyId');
  @override
  late final GeneratedColumn<int> productFamilyId = GeneratedColumn<int>(
      'product_family_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES product_family (id)'));
  static const VerificationMeta _supermarketIdMeta =
      const VerificationMeta('supermarketId');
  @override
  late final GeneratedColumn<int> supermarketId = GeneratedColumn<int>(
      'supermarket_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES supermarket (id)'));
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _unitTypeMeta =
      const VerificationMeta('unitType');
  @override
  late final GeneratedColumn<String> unitType = GeneratedColumn<String>(
      'unit_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pricePerQuantityMeta =
      const VerificationMeta('pricePerQuantity');
  @override
  late final GeneratedColumn<double> pricePerQuantity = GeneratedColumn<double>(
      'price_per_quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _packageQuantityAmountMeta =
      const VerificationMeta('packageQuantityAmount');
  @override
  late final GeneratedColumn<double> packageQuantityAmount =
      GeneratedColumn<double>('package_quantity_amount', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _packageQuantityUnitMeta =
      const VerificationMeta('packageQuantityUnit');
  @override
  late final GeneratedColumn<String> packageQuantityUnit =
      GeneratedColumn<String>('package_quantity_unit', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _normalizedMeasurementUnitMeta =
      const VerificationMeta('normalizedMeasurementUnit');
  @override
  late final GeneratedColumn<String> normalizedMeasurementUnit =
      GeneratedColumn<String>('normalized_measurement_unit', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateAddedMeta =
      const VerificationMeta('dateAdded');
  @override
  late final GeneratedColumn<DateTime> dateAdded = GeneratedColumn<DateTime>(
      'date_added', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _isCurrentPriceMeta =
      const VerificationMeta('isCurrentPrice');
  @override
  late final GeneratedColumn<bool> isCurrentPrice = GeneratedColumn<bool>(
      'is_current_price', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_current_price" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _externalObservationIdMeta =
      const VerificationMeta('externalObservationId');
  @override
  late final GeneratedColumn<int> externalObservationId = GeneratedColumn<int>(
      'external_observation_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nom,
        actiu,
        productFamilyId,
        supermarketId,
        price,
        quantity,
        unitType,
        pricePerQuantity,
        packageQuantityAmount,
        packageQuantityUnit,
        normalizedMeasurementUnit,
        dateAdded,
        isCurrentPrice,
        barcode,
        externalObservationId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_item';
  @override
  VerificationContext validateIntegrity(
      Insertable<ProductItemTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('actiu')) {
      context.handle(
          _actiuMeta, actiu.isAcceptableOrUnknown(data['actiu']!, _actiuMeta));
    }
    if (data.containsKey('product_family_id')) {
      context.handle(
          _productFamilyIdMeta,
          productFamilyId.isAcceptableOrUnknown(
              data['product_family_id']!, _productFamilyIdMeta));
    } else if (isInserting) {
      context.missing(_productFamilyIdMeta);
    }
    if (data.containsKey('supermarket_id')) {
      context.handle(
          _supermarketIdMeta,
          supermarketId.isAcceptableOrUnknown(
              data['supermarket_id']!, _supermarketIdMeta));
    } else if (isInserting) {
      context.missing(_supermarketIdMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_type')) {
      context.handle(_unitTypeMeta,
          unitType.isAcceptableOrUnknown(data['unit_type']!, _unitTypeMeta));
    } else if (isInserting) {
      context.missing(_unitTypeMeta);
    }
    if (data.containsKey('price_per_quantity')) {
      context.handle(
          _pricePerQuantityMeta,
          pricePerQuantity.isAcceptableOrUnknown(
              data['price_per_quantity']!, _pricePerQuantityMeta));
    } else if (isInserting) {
      context.missing(_pricePerQuantityMeta);
    }
    if (data.containsKey('package_quantity_amount')) {
      context.handle(
          _packageQuantityAmountMeta,
          packageQuantityAmount.isAcceptableOrUnknown(
              data['package_quantity_amount']!, _packageQuantityAmountMeta));
    }
    if (data.containsKey('package_quantity_unit')) {
      context.handle(
          _packageQuantityUnitMeta,
          packageQuantityUnit.isAcceptableOrUnknown(
              data['package_quantity_unit']!, _packageQuantityUnitMeta));
    }
    if (data.containsKey('normalized_measurement_unit')) {
      context.handle(
          _normalizedMeasurementUnitMeta,
          normalizedMeasurementUnit.isAcceptableOrUnknown(
              data['normalized_measurement_unit']!,
              _normalizedMeasurementUnitMeta));
    }
    if (data.containsKey('date_added')) {
      context.handle(_dateAddedMeta,
          dateAdded.isAcceptableOrUnknown(data['date_added']!, _dateAddedMeta));
    }
    if (data.containsKey('is_current_price')) {
      context.handle(
          _isCurrentPriceMeta,
          isCurrentPrice.isAcceptableOrUnknown(
              data['is_current_price']!, _isCurrentPriceMeta));
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    if (data.containsKey('external_observation_id')) {
      context.handle(
          _externalObservationIdMeta,
          externalObservationId.isAcceptableOrUnknown(
              data['external_observation_id']!, _externalObservationIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductItemTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductItemTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      actiu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actiu'])!,
      productFamilyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}product_family_id'])!,
      supermarketId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}supermarket_id'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unitType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_type'])!,
      pricePerQuantity: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}price_per_quantity'])!,
      packageQuantityAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}package_quantity_amount']),
      packageQuantityUnit: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}package_quantity_unit']),
      normalizedMeasurementUnit: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}normalized_measurement_unit']),
      dateAdded: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_added'])!,
      isCurrentPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_current_price'])!,
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode']),
      externalObservationId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}external_observation_id']),
    );
  }

  @override
  $ProductItemTableTable createAlias(String alias) {
    return $ProductItemTableTable(attachedDatabase, alias);
  }
}

class ProductItemTableData extends DataClass
    implements Insertable<ProductItemTableData> {
  final int id;
  final String nom;
  final bool actiu;
  final int productFamilyId;
  final int supermarketId;
  final double price;
  final double quantity;
  final String unitType;
  final double pricePerQuantity;
  final double? packageQuantityAmount;
  final String? packageQuantityUnit;
  final String? normalizedMeasurementUnit;
  final DateTime dateAdded;
  final bool isCurrentPrice;
  final String? barcode;
  final int? externalObservationId;
  const ProductItemTableData(
      {required this.id,
      required this.nom,
      required this.actiu,
      required this.productFamilyId,
      required this.supermarketId,
      required this.price,
      required this.quantity,
      required this.unitType,
      required this.pricePerQuantity,
      this.packageQuantityAmount,
      this.packageQuantityUnit,
      this.normalizedMeasurementUnit,
      required this.dateAdded,
      required this.isCurrentPrice,
      this.barcode,
      this.externalObservationId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    map['actiu'] = Variable<bool>(actiu);
    map['product_family_id'] = Variable<int>(productFamilyId);
    map['supermarket_id'] = Variable<int>(supermarketId);
    map['price'] = Variable<double>(price);
    map['quantity'] = Variable<double>(quantity);
    map['unit_type'] = Variable<String>(unitType);
    map['price_per_quantity'] = Variable<double>(pricePerQuantity);
    if (!nullToAbsent || packageQuantityAmount != null) {
      map['package_quantity_amount'] = Variable<double>(packageQuantityAmount);
    }
    if (!nullToAbsent || packageQuantityUnit != null) {
      map['package_quantity_unit'] = Variable<String>(packageQuantityUnit);
    }
    if (!nullToAbsent || normalizedMeasurementUnit != null) {
      map['normalized_measurement_unit'] =
          Variable<String>(normalizedMeasurementUnit);
    }
    map['date_added'] = Variable<DateTime>(dateAdded);
    map['is_current_price'] = Variable<bool>(isCurrentPrice);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || externalObservationId != null) {
      map['external_observation_id'] = Variable<int>(externalObservationId);
    }
    return map;
  }

  ProductItemTableCompanion toCompanion(bool nullToAbsent) {
    return ProductItemTableCompanion(
      id: Value(id),
      nom: Value(nom),
      actiu: Value(actiu),
      productFamilyId: Value(productFamilyId),
      supermarketId: Value(supermarketId),
      price: Value(price),
      quantity: Value(quantity),
      unitType: Value(unitType),
      pricePerQuantity: Value(pricePerQuantity),
      packageQuantityAmount: packageQuantityAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(packageQuantityAmount),
      packageQuantityUnit: packageQuantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(packageQuantityUnit),
      normalizedMeasurementUnit:
          normalizedMeasurementUnit == null && nullToAbsent
              ? const Value.absent()
              : Value(normalizedMeasurementUnit),
      dateAdded: Value(dateAdded),
      isCurrentPrice: Value(isCurrentPrice),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      externalObservationId: externalObservationId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalObservationId),
    );
  }

  factory ProductItemTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductItemTableData(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      actiu: serializer.fromJson<bool>(json['actiu']),
      productFamilyId: serializer.fromJson<int>(json['productFamilyId']),
      supermarketId: serializer.fromJson<int>(json['supermarketId']),
      price: serializer.fromJson<double>(json['price']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitType: serializer.fromJson<String>(json['unitType']),
      pricePerQuantity: serializer.fromJson<double>(json['pricePerQuantity']),
      packageQuantityAmount:
          serializer.fromJson<double?>(json['packageQuantityAmount']),
      packageQuantityUnit:
          serializer.fromJson<String?>(json['packageQuantityUnit']),
      normalizedMeasurementUnit:
          serializer.fromJson<String?>(json['normalizedMeasurementUnit']),
      dateAdded: serializer.fromJson<DateTime>(json['dateAdded']),
      isCurrentPrice: serializer.fromJson<bool>(json['isCurrentPrice']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      externalObservationId:
          serializer.fromJson<int?>(json['externalObservationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'actiu': serializer.toJson<bool>(actiu),
      'productFamilyId': serializer.toJson<int>(productFamilyId),
      'supermarketId': serializer.toJson<int>(supermarketId),
      'price': serializer.toJson<double>(price),
      'quantity': serializer.toJson<double>(quantity),
      'unitType': serializer.toJson<String>(unitType),
      'pricePerQuantity': serializer.toJson<double>(pricePerQuantity),
      'packageQuantityAmount':
          serializer.toJson<double?>(packageQuantityAmount),
      'packageQuantityUnit': serializer.toJson<String?>(packageQuantityUnit),
      'normalizedMeasurementUnit':
          serializer.toJson<String?>(normalizedMeasurementUnit),
      'dateAdded': serializer.toJson<DateTime>(dateAdded),
      'isCurrentPrice': serializer.toJson<bool>(isCurrentPrice),
      'barcode': serializer.toJson<String?>(barcode),
      'externalObservationId': serializer.toJson<int?>(externalObservationId),
    };
  }

  ProductItemTableData copyWith(
          {int? id,
          String? nom,
          bool? actiu,
          int? productFamilyId,
          int? supermarketId,
          double? price,
          double? quantity,
          String? unitType,
          double? pricePerQuantity,
          Value<double?> packageQuantityAmount = const Value.absent(),
          Value<String?> packageQuantityUnit = const Value.absent(),
          Value<String?> normalizedMeasurementUnit = const Value.absent(),
          DateTime? dateAdded,
          bool? isCurrentPrice,
          Value<String?> barcode = const Value.absent(),
          Value<int?> externalObservationId = const Value.absent()}) =>
      ProductItemTableData(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        actiu: actiu ?? this.actiu,
        productFamilyId: productFamilyId ?? this.productFamilyId,
        supermarketId: supermarketId ?? this.supermarketId,
        price: price ?? this.price,
        quantity: quantity ?? this.quantity,
        unitType: unitType ?? this.unitType,
        pricePerQuantity: pricePerQuantity ?? this.pricePerQuantity,
        packageQuantityAmount: packageQuantityAmount.present
            ? packageQuantityAmount.value
            : this.packageQuantityAmount,
        packageQuantityUnit: packageQuantityUnit.present
            ? packageQuantityUnit.value
            : this.packageQuantityUnit,
        normalizedMeasurementUnit: normalizedMeasurementUnit.present
            ? normalizedMeasurementUnit.value
            : this.normalizedMeasurementUnit,
        dateAdded: dateAdded ?? this.dateAdded,
        isCurrentPrice: isCurrentPrice ?? this.isCurrentPrice,
        barcode: barcode.present ? barcode.value : this.barcode,
        externalObservationId: externalObservationId.present
            ? externalObservationId.value
            : this.externalObservationId,
      );
  ProductItemTableData copyWithCompanion(ProductItemTableCompanion data) {
    return ProductItemTableData(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      actiu: data.actiu.present ? data.actiu.value : this.actiu,
      productFamilyId: data.productFamilyId.present
          ? data.productFamilyId.value
          : this.productFamilyId,
      supermarketId: data.supermarketId.present
          ? data.supermarketId.value
          : this.supermarketId,
      price: data.price.present ? data.price.value : this.price,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitType: data.unitType.present ? data.unitType.value : this.unitType,
      pricePerQuantity: data.pricePerQuantity.present
          ? data.pricePerQuantity.value
          : this.pricePerQuantity,
      packageQuantityAmount: data.packageQuantityAmount.present
          ? data.packageQuantityAmount.value
          : this.packageQuantityAmount,
      packageQuantityUnit: data.packageQuantityUnit.present
          ? data.packageQuantityUnit.value
          : this.packageQuantityUnit,
      normalizedMeasurementUnit: data.normalizedMeasurementUnit.present
          ? data.normalizedMeasurementUnit.value
          : this.normalizedMeasurementUnit,
      dateAdded: data.dateAdded.present ? data.dateAdded.value : this.dateAdded,
      isCurrentPrice: data.isCurrentPrice.present
          ? data.isCurrentPrice.value
          : this.isCurrentPrice,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      externalObservationId: data.externalObservationId.present
          ? data.externalObservationId.value
          : this.externalObservationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductItemTableData(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('actiu: $actiu, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('unitType: $unitType, ')
          ..write('pricePerQuantity: $pricePerQuantity, ')
          ..write('packageQuantityAmount: $packageQuantityAmount, ')
          ..write('packageQuantityUnit: $packageQuantityUnit, ')
          ..write('normalizedMeasurementUnit: $normalizedMeasurementUnit, ')
          ..write('dateAdded: $dateAdded, ')
          ..write('isCurrentPrice: $isCurrentPrice, ')
          ..write('barcode: $barcode, ')
          ..write('externalObservationId: $externalObservationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      nom,
      actiu,
      productFamilyId,
      supermarketId,
      price,
      quantity,
      unitType,
      pricePerQuantity,
      packageQuantityAmount,
      packageQuantityUnit,
      normalizedMeasurementUnit,
      dateAdded,
      isCurrentPrice,
      barcode,
      externalObservationId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductItemTableData &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.actiu == this.actiu &&
          other.productFamilyId == this.productFamilyId &&
          other.supermarketId == this.supermarketId &&
          other.price == this.price &&
          other.quantity == this.quantity &&
          other.unitType == this.unitType &&
          other.pricePerQuantity == this.pricePerQuantity &&
          other.packageQuantityAmount == this.packageQuantityAmount &&
          other.packageQuantityUnit == this.packageQuantityUnit &&
          other.normalizedMeasurementUnit == this.normalizedMeasurementUnit &&
          other.dateAdded == this.dateAdded &&
          other.isCurrentPrice == this.isCurrentPrice &&
          other.barcode == this.barcode &&
          other.externalObservationId == this.externalObservationId);
}

class ProductItemTableCompanion extends UpdateCompanion<ProductItemTableData> {
  final Value<int> id;
  final Value<String> nom;
  final Value<bool> actiu;
  final Value<int> productFamilyId;
  final Value<int> supermarketId;
  final Value<double> price;
  final Value<double> quantity;
  final Value<String> unitType;
  final Value<double> pricePerQuantity;
  final Value<double?> packageQuantityAmount;
  final Value<String?> packageQuantityUnit;
  final Value<String?> normalizedMeasurementUnit;
  final Value<DateTime> dateAdded;
  final Value<bool> isCurrentPrice;
  final Value<String?> barcode;
  final Value<int?> externalObservationId;
  const ProductItemTableCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.actiu = const Value.absent(),
    this.productFamilyId = const Value.absent(),
    this.supermarketId = const Value.absent(),
    this.price = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitType = const Value.absent(),
    this.pricePerQuantity = const Value.absent(),
    this.packageQuantityAmount = const Value.absent(),
    this.packageQuantityUnit = const Value.absent(),
    this.normalizedMeasurementUnit = const Value.absent(),
    this.dateAdded = const Value.absent(),
    this.isCurrentPrice = const Value.absent(),
    this.barcode = const Value.absent(),
    this.externalObservationId = const Value.absent(),
  });
  ProductItemTableCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.actiu = const Value.absent(),
    required int productFamilyId,
    required int supermarketId,
    required double price,
    required double quantity,
    required String unitType,
    required double pricePerQuantity,
    this.packageQuantityAmount = const Value.absent(),
    this.packageQuantityUnit = const Value.absent(),
    this.normalizedMeasurementUnit = const Value.absent(),
    this.dateAdded = const Value.absent(),
    this.isCurrentPrice = const Value.absent(),
    this.barcode = const Value.absent(),
    this.externalObservationId = const Value.absent(),
  })  : nom = Value(nom),
        productFamilyId = Value(productFamilyId),
        supermarketId = Value(supermarketId),
        price = Value(price),
        quantity = Value(quantity),
        unitType = Value(unitType),
        pricePerQuantity = Value(pricePerQuantity);
  static Insertable<ProductItemTableData> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<bool>? actiu,
    Expression<int>? productFamilyId,
    Expression<int>? supermarketId,
    Expression<double>? price,
    Expression<double>? quantity,
    Expression<String>? unitType,
    Expression<double>? pricePerQuantity,
    Expression<double>? packageQuantityAmount,
    Expression<String>? packageQuantityUnit,
    Expression<String>? normalizedMeasurementUnit,
    Expression<DateTime>? dateAdded,
    Expression<bool>? isCurrentPrice,
    Expression<String>? barcode,
    Expression<int>? externalObservationId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (actiu != null) 'actiu': actiu,
      if (productFamilyId != null) 'product_family_id': productFamilyId,
      if (supermarketId != null) 'supermarket_id': supermarketId,
      if (price != null) 'price': price,
      if (quantity != null) 'quantity': quantity,
      if (unitType != null) 'unit_type': unitType,
      if (pricePerQuantity != null) 'price_per_quantity': pricePerQuantity,
      if (packageQuantityAmount != null)
        'package_quantity_amount': packageQuantityAmount,
      if (packageQuantityUnit != null)
        'package_quantity_unit': packageQuantityUnit,
      if (normalizedMeasurementUnit != null)
        'normalized_measurement_unit': normalizedMeasurementUnit,
      if (dateAdded != null) 'date_added': dateAdded,
      if (isCurrentPrice != null) 'is_current_price': isCurrentPrice,
      if (barcode != null) 'barcode': barcode,
      if (externalObservationId != null)
        'external_observation_id': externalObservationId,
    });
  }

  ProductItemTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? nom,
      Value<bool>? actiu,
      Value<int>? productFamilyId,
      Value<int>? supermarketId,
      Value<double>? price,
      Value<double>? quantity,
      Value<String>? unitType,
      Value<double>? pricePerQuantity,
      Value<double?>? packageQuantityAmount,
      Value<String?>? packageQuantityUnit,
      Value<String?>? normalizedMeasurementUnit,
      Value<DateTime>? dateAdded,
      Value<bool>? isCurrentPrice,
      Value<String?>? barcode,
      Value<int?>? externalObservationId}) {
    return ProductItemTableCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      actiu: actiu ?? this.actiu,
      productFamilyId: productFamilyId ?? this.productFamilyId,
      supermarketId: supermarketId ?? this.supermarketId,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      unitType: unitType ?? this.unitType,
      pricePerQuantity: pricePerQuantity ?? this.pricePerQuantity,
      packageQuantityAmount:
          packageQuantityAmount ?? this.packageQuantityAmount,
      packageQuantityUnit: packageQuantityUnit ?? this.packageQuantityUnit,
      normalizedMeasurementUnit:
          normalizedMeasurementUnit ?? this.normalizedMeasurementUnit,
      dateAdded: dateAdded ?? this.dateAdded,
      isCurrentPrice: isCurrentPrice ?? this.isCurrentPrice,
      barcode: barcode ?? this.barcode,
      externalObservationId:
          externalObservationId ?? this.externalObservationId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (actiu.present) {
      map['actiu'] = Variable<bool>(actiu.value);
    }
    if (productFamilyId.present) {
      map['product_family_id'] = Variable<int>(productFamilyId.value);
    }
    if (supermarketId.present) {
      map['supermarket_id'] = Variable<int>(supermarketId.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitType.present) {
      map['unit_type'] = Variable<String>(unitType.value);
    }
    if (pricePerQuantity.present) {
      map['price_per_quantity'] = Variable<double>(pricePerQuantity.value);
    }
    if (packageQuantityAmount.present) {
      map['package_quantity_amount'] =
          Variable<double>(packageQuantityAmount.value);
    }
    if (packageQuantityUnit.present) {
      map['package_quantity_unit'] =
          Variable<String>(packageQuantityUnit.value);
    }
    if (normalizedMeasurementUnit.present) {
      map['normalized_measurement_unit'] =
          Variable<String>(normalizedMeasurementUnit.value);
    }
    if (dateAdded.present) {
      map['date_added'] = Variable<DateTime>(dateAdded.value);
    }
    if (isCurrentPrice.present) {
      map['is_current_price'] = Variable<bool>(isCurrentPrice.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (externalObservationId.present) {
      map['external_observation_id'] =
          Variable<int>(externalObservationId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductItemTableCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('actiu: $actiu, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('unitType: $unitType, ')
          ..write('pricePerQuantity: $pricePerQuantity, ')
          ..write('packageQuantityAmount: $packageQuantityAmount, ')
          ..write('packageQuantityUnit: $packageQuantityUnit, ')
          ..write('normalizedMeasurementUnit: $normalizedMeasurementUnit, ')
          ..write('dateAdded: $dateAdded, ')
          ..write('isCurrentPrice: $isCurrentPrice, ')
          ..write('barcode: $barcode, ')
          ..write('externalObservationId: $externalObservationId')
          ..write(')'))
        .toString();
  }
}

class $CatalogProductTableTable extends CatalogProductTable
    with TableInfo<$CatalogProductTableTable, CatalogProductTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogProductTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actiuMeta = const VerificationMeta('actiu');
  @override
  late final GeneratedColumn<bool> actiu = GeneratedColumn<bool>(
      'actiu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actiu" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _productFamilyIdMeta =
      const VerificationMeta('productFamilyId');
  @override
  late final GeneratedColumn<int> productFamilyId = GeneratedColumn<int>(
      'product_family_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES product_family (id)'));
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _packageQuantityAmountMeta =
      const VerificationMeta('packageQuantityAmount');
  @override
  late final GeneratedColumn<double> packageQuantityAmount =
      GeneratedColumn<double>('package_quantity_amount', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _packageQuantityUnitMeta =
      const VerificationMeta('packageQuantityUnit');
  @override
  late final GeneratedColumn<String> packageQuantityUnit =
      GeneratedColumn<String>('package_quantity_unit', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _normalizedMeasurementUnitMeta =
      const VerificationMeta('normalizedMeasurementUnit');
  @override
  late final GeneratedColumn<String> normalizedMeasurementUnit =
      GeneratedColumn<String>('normalized_measurement_unit', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _identityKeyMeta =
      const VerificationMeta('identityKey');
  @override
  late final GeneratedColumn<String> identityKey = GeneratedColumn<String>(
      'identity_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nom,
        actiu,
        productFamilyId,
        barcode,
        packageQuantityAmount,
        packageQuantityUnit,
        normalizedMeasurementUnit,
        identityKey
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_product';
  @override
  VerificationContext validateIntegrity(
      Insertable<CatalogProductTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('actiu')) {
      context.handle(
          _actiuMeta, actiu.isAcceptableOrUnknown(data['actiu']!, _actiuMeta));
    }
    if (data.containsKey('product_family_id')) {
      context.handle(
          _productFamilyIdMeta,
          productFamilyId.isAcceptableOrUnknown(
              data['product_family_id']!, _productFamilyIdMeta));
    } else if (isInserting) {
      context.missing(_productFamilyIdMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    if (data.containsKey('package_quantity_amount')) {
      context.handle(
          _packageQuantityAmountMeta,
          packageQuantityAmount.isAcceptableOrUnknown(
              data['package_quantity_amount']!, _packageQuantityAmountMeta));
    }
    if (data.containsKey('package_quantity_unit')) {
      context.handle(
          _packageQuantityUnitMeta,
          packageQuantityUnit.isAcceptableOrUnknown(
              data['package_quantity_unit']!, _packageQuantityUnitMeta));
    }
    if (data.containsKey('normalized_measurement_unit')) {
      context.handle(
          _normalizedMeasurementUnitMeta,
          normalizedMeasurementUnit.isAcceptableOrUnknown(
              data['normalized_measurement_unit']!,
              _normalizedMeasurementUnitMeta));
    }
    if (data.containsKey('identity_key')) {
      context.handle(
          _identityKeyMeta,
          identityKey.isAcceptableOrUnknown(
              data['identity_key']!, _identityKeyMeta));
    } else if (isInserting) {
      context.missing(_identityKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {identityKey},
      ];
  @override
  CatalogProductTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogProductTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      actiu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actiu'])!,
      productFamilyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}product_family_id'])!,
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode']),
      packageQuantityAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}package_quantity_amount']),
      packageQuantityUnit: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}package_quantity_unit']),
      normalizedMeasurementUnit: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}normalized_measurement_unit']),
      identityKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}identity_key'])!,
    );
  }

  @override
  $CatalogProductTableTable createAlias(String alias) {
    return $CatalogProductTableTable(attachedDatabase, alias);
  }
}

class CatalogProductTableData extends DataClass
    implements Insertable<CatalogProductTableData> {
  final int id;
  final String nom;
  final bool actiu;
  final int productFamilyId;
  final String? barcode;
  final double? packageQuantityAmount;
  final String? packageQuantityUnit;
  final String? normalizedMeasurementUnit;
  final String identityKey;
  const CatalogProductTableData(
      {required this.id,
      required this.nom,
      required this.actiu,
      required this.productFamilyId,
      this.barcode,
      this.packageQuantityAmount,
      this.packageQuantityUnit,
      this.normalizedMeasurementUnit,
      required this.identityKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    map['actiu'] = Variable<bool>(actiu);
    map['product_family_id'] = Variable<int>(productFamilyId);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || packageQuantityAmount != null) {
      map['package_quantity_amount'] = Variable<double>(packageQuantityAmount);
    }
    if (!nullToAbsent || packageQuantityUnit != null) {
      map['package_quantity_unit'] = Variable<String>(packageQuantityUnit);
    }
    if (!nullToAbsent || normalizedMeasurementUnit != null) {
      map['normalized_measurement_unit'] =
          Variable<String>(normalizedMeasurementUnit);
    }
    map['identity_key'] = Variable<String>(identityKey);
    return map;
  }

  CatalogProductTableCompanion toCompanion(bool nullToAbsent) {
    return CatalogProductTableCompanion(
      id: Value(id),
      nom: Value(nom),
      actiu: Value(actiu),
      productFamilyId: Value(productFamilyId),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      packageQuantityAmount: packageQuantityAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(packageQuantityAmount),
      packageQuantityUnit: packageQuantityUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(packageQuantityUnit),
      normalizedMeasurementUnit:
          normalizedMeasurementUnit == null && nullToAbsent
              ? const Value.absent()
              : Value(normalizedMeasurementUnit),
      identityKey: Value(identityKey),
    );
  }

  factory CatalogProductTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogProductTableData(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      actiu: serializer.fromJson<bool>(json['actiu']),
      productFamilyId: serializer.fromJson<int>(json['productFamilyId']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      packageQuantityAmount:
          serializer.fromJson<double?>(json['packageQuantityAmount']),
      packageQuantityUnit:
          serializer.fromJson<String?>(json['packageQuantityUnit']),
      normalizedMeasurementUnit:
          serializer.fromJson<String?>(json['normalizedMeasurementUnit']),
      identityKey: serializer.fromJson<String>(json['identityKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'actiu': serializer.toJson<bool>(actiu),
      'productFamilyId': serializer.toJson<int>(productFamilyId),
      'barcode': serializer.toJson<String?>(barcode),
      'packageQuantityAmount':
          serializer.toJson<double?>(packageQuantityAmount),
      'packageQuantityUnit': serializer.toJson<String?>(packageQuantityUnit),
      'normalizedMeasurementUnit':
          serializer.toJson<String?>(normalizedMeasurementUnit),
      'identityKey': serializer.toJson<String>(identityKey),
    };
  }

  CatalogProductTableData copyWith(
          {int? id,
          String? nom,
          bool? actiu,
          int? productFamilyId,
          Value<String?> barcode = const Value.absent(),
          Value<double?> packageQuantityAmount = const Value.absent(),
          Value<String?> packageQuantityUnit = const Value.absent(),
          Value<String?> normalizedMeasurementUnit = const Value.absent(),
          String? identityKey}) =>
      CatalogProductTableData(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        actiu: actiu ?? this.actiu,
        productFamilyId: productFamilyId ?? this.productFamilyId,
        barcode: barcode.present ? barcode.value : this.barcode,
        packageQuantityAmount: packageQuantityAmount.present
            ? packageQuantityAmount.value
            : this.packageQuantityAmount,
        packageQuantityUnit: packageQuantityUnit.present
            ? packageQuantityUnit.value
            : this.packageQuantityUnit,
        normalizedMeasurementUnit: normalizedMeasurementUnit.present
            ? normalizedMeasurementUnit.value
            : this.normalizedMeasurementUnit,
        identityKey: identityKey ?? this.identityKey,
      );
  CatalogProductTableData copyWithCompanion(CatalogProductTableCompanion data) {
    return CatalogProductTableData(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      actiu: data.actiu.present ? data.actiu.value : this.actiu,
      productFamilyId: data.productFamilyId.present
          ? data.productFamilyId.value
          : this.productFamilyId,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      packageQuantityAmount: data.packageQuantityAmount.present
          ? data.packageQuantityAmount.value
          : this.packageQuantityAmount,
      packageQuantityUnit: data.packageQuantityUnit.present
          ? data.packageQuantityUnit.value
          : this.packageQuantityUnit,
      normalizedMeasurementUnit: data.normalizedMeasurementUnit.present
          ? data.normalizedMeasurementUnit.value
          : this.normalizedMeasurementUnit,
      identityKey:
          data.identityKey.present ? data.identityKey.value : this.identityKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogProductTableData(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('actiu: $actiu, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('barcode: $barcode, ')
          ..write('packageQuantityAmount: $packageQuantityAmount, ')
          ..write('packageQuantityUnit: $packageQuantityUnit, ')
          ..write('normalizedMeasurementUnit: $normalizedMeasurementUnit, ')
          ..write('identityKey: $identityKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      nom,
      actiu,
      productFamilyId,
      barcode,
      packageQuantityAmount,
      packageQuantityUnit,
      normalizedMeasurementUnit,
      identityKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogProductTableData &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.actiu == this.actiu &&
          other.productFamilyId == this.productFamilyId &&
          other.barcode == this.barcode &&
          other.packageQuantityAmount == this.packageQuantityAmount &&
          other.packageQuantityUnit == this.packageQuantityUnit &&
          other.normalizedMeasurementUnit == this.normalizedMeasurementUnit &&
          other.identityKey == this.identityKey);
}

class CatalogProductTableCompanion
    extends UpdateCompanion<CatalogProductTableData> {
  final Value<int> id;
  final Value<String> nom;
  final Value<bool> actiu;
  final Value<int> productFamilyId;
  final Value<String?> barcode;
  final Value<double?> packageQuantityAmount;
  final Value<String?> packageQuantityUnit;
  final Value<String?> normalizedMeasurementUnit;
  final Value<String> identityKey;
  const CatalogProductTableCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.actiu = const Value.absent(),
    this.productFamilyId = const Value.absent(),
    this.barcode = const Value.absent(),
    this.packageQuantityAmount = const Value.absent(),
    this.packageQuantityUnit = const Value.absent(),
    this.normalizedMeasurementUnit = const Value.absent(),
    this.identityKey = const Value.absent(),
  });
  CatalogProductTableCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    this.actiu = const Value.absent(),
    required int productFamilyId,
    this.barcode = const Value.absent(),
    this.packageQuantityAmount = const Value.absent(),
    this.packageQuantityUnit = const Value.absent(),
    this.normalizedMeasurementUnit = const Value.absent(),
    required String identityKey,
  })  : nom = Value(nom),
        productFamilyId = Value(productFamilyId),
        identityKey = Value(identityKey);
  static Insertable<CatalogProductTableData> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<bool>? actiu,
    Expression<int>? productFamilyId,
    Expression<String>? barcode,
    Expression<double>? packageQuantityAmount,
    Expression<String>? packageQuantityUnit,
    Expression<String>? normalizedMeasurementUnit,
    Expression<String>? identityKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (actiu != null) 'actiu': actiu,
      if (productFamilyId != null) 'product_family_id': productFamilyId,
      if (barcode != null) 'barcode': barcode,
      if (packageQuantityAmount != null)
        'package_quantity_amount': packageQuantityAmount,
      if (packageQuantityUnit != null)
        'package_quantity_unit': packageQuantityUnit,
      if (normalizedMeasurementUnit != null)
        'normalized_measurement_unit': normalizedMeasurementUnit,
      if (identityKey != null) 'identity_key': identityKey,
    });
  }

  CatalogProductTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? nom,
      Value<bool>? actiu,
      Value<int>? productFamilyId,
      Value<String?>? barcode,
      Value<double?>? packageQuantityAmount,
      Value<String?>? packageQuantityUnit,
      Value<String?>? normalizedMeasurementUnit,
      Value<String>? identityKey}) {
    return CatalogProductTableCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      actiu: actiu ?? this.actiu,
      productFamilyId: productFamilyId ?? this.productFamilyId,
      barcode: barcode ?? this.barcode,
      packageQuantityAmount:
          packageQuantityAmount ?? this.packageQuantityAmount,
      packageQuantityUnit: packageQuantityUnit ?? this.packageQuantityUnit,
      normalizedMeasurementUnit:
          normalizedMeasurementUnit ?? this.normalizedMeasurementUnit,
      identityKey: identityKey ?? this.identityKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (actiu.present) {
      map['actiu'] = Variable<bool>(actiu.value);
    }
    if (productFamilyId.present) {
      map['product_family_id'] = Variable<int>(productFamilyId.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (packageQuantityAmount.present) {
      map['package_quantity_amount'] =
          Variable<double>(packageQuantityAmount.value);
    }
    if (packageQuantityUnit.present) {
      map['package_quantity_unit'] =
          Variable<String>(packageQuantityUnit.value);
    }
    if (normalizedMeasurementUnit.present) {
      map['normalized_measurement_unit'] =
          Variable<String>(normalizedMeasurementUnit.value);
    }
    if (identityKey.present) {
      map['identity_key'] = Variable<String>(identityKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogProductTableCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('actiu: $actiu, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('barcode: $barcode, ')
          ..write('packageQuantityAmount: $packageQuantityAmount, ')
          ..write('packageQuantityUnit: $packageQuantityUnit, ')
          ..write('normalizedMeasurementUnit: $normalizedMeasurementUnit, ')
          ..write('identityKey: $identityKey')
          ..write(')'))
        .toString();
  }
}

class $PriceRecordTableTable extends PriceRecordTable
    with TableInfo<$PriceRecordTableTable, PriceRecordTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceRecordTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _catalogProductIdMeta =
      const VerificationMeta('catalogProductId');
  @override
  late final GeneratedColumn<int> catalogProductId = GeneratedColumn<int>(
      'catalog_product_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES catalog_product (id)'));
  static const VerificationMeta _supermarketIdMeta =
      const VerificationMeta('supermarketId');
  @override
  late final GeneratedColumn<int> supermarketId = GeneratedColumn<int>(
      'supermarket_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES supermarket (id)'));
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _observedAtMeta =
      const VerificationMeta('observedAt');
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
      'observed_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _actiuMeta = const VerificationMeta('actiu');
  @override
  late final GeneratedColumn<bool> actiu = GeneratedColumn<bool>(
      'actiu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actiu" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _externalObservationIdMeta =
      const VerificationMeta('externalObservationId');
  @override
  late final GeneratedColumn<int> externalObservationId = GeneratedColumn<int>(
      'external_observation_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        catalogProductId,
        supermarketId,
        price,
        observedAt,
        actiu,
        externalObservationId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_record';
  @override
  VerificationContext validateIntegrity(
      Insertable<PriceRecordTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('catalog_product_id')) {
      context.handle(
          _catalogProductIdMeta,
          catalogProductId.isAcceptableOrUnknown(
              data['catalog_product_id']!, _catalogProductIdMeta));
    } else if (isInserting) {
      context.missing(_catalogProductIdMeta);
    }
    if (data.containsKey('supermarket_id')) {
      context.handle(
          _supermarketIdMeta,
          supermarketId.isAcceptableOrUnknown(
              data['supermarket_id']!, _supermarketIdMeta));
    } else if (isInserting) {
      context.missing(_supermarketIdMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('observed_at')) {
      context.handle(
          _observedAtMeta,
          observedAt.isAcceptableOrUnknown(
              data['observed_at']!, _observedAtMeta));
    }
    if (data.containsKey('actiu')) {
      context.handle(
          _actiuMeta, actiu.isAcceptableOrUnknown(data['actiu']!, _actiuMeta));
    }
    if (data.containsKey('external_observation_id')) {
      context.handle(
          _externalObservationIdMeta,
          externalObservationId.isAcceptableOrUnknown(
              data['external_observation_id']!, _externalObservationIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PriceRecordTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceRecordTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      catalogProductId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}catalog_product_id'])!,
      supermarketId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}supermarket_id'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price'])!,
      observedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}observed_at'])!,
      actiu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actiu'])!,
      externalObservationId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}external_observation_id']),
    );
  }

  @override
  $PriceRecordTableTable createAlias(String alias) {
    return $PriceRecordTableTable(attachedDatabase, alias);
  }
}

class PriceRecordTableData extends DataClass
    implements Insertable<PriceRecordTableData> {
  final int id;
  final int catalogProductId;
  final int supermarketId;
  final double price;
  final DateTime observedAt;
  final bool actiu;
  final int? externalObservationId;
  const PriceRecordTableData(
      {required this.id,
      required this.catalogProductId,
      required this.supermarketId,
      required this.price,
      required this.observedAt,
      required this.actiu,
      this.externalObservationId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['catalog_product_id'] = Variable<int>(catalogProductId);
    map['supermarket_id'] = Variable<int>(supermarketId);
    map['price'] = Variable<double>(price);
    map['observed_at'] = Variable<DateTime>(observedAt);
    map['actiu'] = Variable<bool>(actiu);
    if (!nullToAbsent || externalObservationId != null) {
      map['external_observation_id'] = Variable<int>(externalObservationId);
    }
    return map;
  }

  PriceRecordTableCompanion toCompanion(bool nullToAbsent) {
    return PriceRecordTableCompanion(
      id: Value(id),
      catalogProductId: Value(catalogProductId),
      supermarketId: Value(supermarketId),
      price: Value(price),
      observedAt: Value(observedAt),
      actiu: Value(actiu),
      externalObservationId: externalObservationId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalObservationId),
    );
  }

  factory PriceRecordTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceRecordTableData(
      id: serializer.fromJson<int>(json['id']),
      catalogProductId: serializer.fromJson<int>(json['catalogProductId']),
      supermarketId: serializer.fromJson<int>(json['supermarketId']),
      price: serializer.fromJson<double>(json['price']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
      actiu: serializer.fromJson<bool>(json['actiu']),
      externalObservationId:
          serializer.fromJson<int?>(json['externalObservationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'catalogProductId': serializer.toJson<int>(catalogProductId),
      'supermarketId': serializer.toJson<int>(supermarketId),
      'price': serializer.toJson<double>(price),
      'observedAt': serializer.toJson<DateTime>(observedAt),
      'actiu': serializer.toJson<bool>(actiu),
      'externalObservationId': serializer.toJson<int?>(externalObservationId),
    };
  }

  PriceRecordTableData copyWith(
          {int? id,
          int? catalogProductId,
          int? supermarketId,
          double? price,
          DateTime? observedAt,
          bool? actiu,
          Value<int?> externalObservationId = const Value.absent()}) =>
      PriceRecordTableData(
        id: id ?? this.id,
        catalogProductId: catalogProductId ?? this.catalogProductId,
        supermarketId: supermarketId ?? this.supermarketId,
        price: price ?? this.price,
        observedAt: observedAt ?? this.observedAt,
        actiu: actiu ?? this.actiu,
        externalObservationId: externalObservationId.present
            ? externalObservationId.value
            : this.externalObservationId,
      );
  PriceRecordTableData copyWithCompanion(PriceRecordTableCompanion data) {
    return PriceRecordTableData(
      id: data.id.present ? data.id.value : this.id,
      catalogProductId: data.catalogProductId.present
          ? data.catalogProductId.value
          : this.catalogProductId,
      supermarketId: data.supermarketId.present
          ? data.supermarketId.value
          : this.supermarketId,
      price: data.price.present ? data.price.value : this.price,
      observedAt:
          data.observedAt.present ? data.observedAt.value : this.observedAt,
      actiu: data.actiu.present ? data.actiu.value : this.actiu,
      externalObservationId: data.externalObservationId.present
          ? data.externalObservationId.value
          : this.externalObservationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceRecordTableData(')
          ..write('id: $id, ')
          ..write('catalogProductId: $catalogProductId, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('price: $price, ')
          ..write('observedAt: $observedAt, ')
          ..write('actiu: $actiu, ')
          ..write('externalObservationId: $externalObservationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, catalogProductId, supermarketId, price,
      observedAt, actiu, externalObservationId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceRecordTableData &&
          other.id == this.id &&
          other.catalogProductId == this.catalogProductId &&
          other.supermarketId == this.supermarketId &&
          other.price == this.price &&
          other.observedAt == this.observedAt &&
          other.actiu == this.actiu &&
          other.externalObservationId == this.externalObservationId);
}

class PriceRecordTableCompanion extends UpdateCompanion<PriceRecordTableData> {
  final Value<int> id;
  final Value<int> catalogProductId;
  final Value<int> supermarketId;
  final Value<double> price;
  final Value<DateTime> observedAt;
  final Value<bool> actiu;
  final Value<int?> externalObservationId;
  const PriceRecordTableCompanion({
    this.id = const Value.absent(),
    this.catalogProductId = const Value.absent(),
    this.supermarketId = const Value.absent(),
    this.price = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.actiu = const Value.absent(),
    this.externalObservationId = const Value.absent(),
  });
  PriceRecordTableCompanion.insert({
    this.id = const Value.absent(),
    required int catalogProductId,
    required int supermarketId,
    required double price,
    this.observedAt = const Value.absent(),
    this.actiu = const Value.absent(),
    this.externalObservationId = const Value.absent(),
  })  : catalogProductId = Value(catalogProductId),
        supermarketId = Value(supermarketId),
        price = Value(price);
  static Insertable<PriceRecordTableData> custom({
    Expression<int>? id,
    Expression<int>? catalogProductId,
    Expression<int>? supermarketId,
    Expression<double>? price,
    Expression<DateTime>? observedAt,
    Expression<bool>? actiu,
    Expression<int>? externalObservationId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (catalogProductId != null) 'catalog_product_id': catalogProductId,
      if (supermarketId != null) 'supermarket_id': supermarketId,
      if (price != null) 'price': price,
      if (observedAt != null) 'observed_at': observedAt,
      if (actiu != null) 'actiu': actiu,
      if (externalObservationId != null)
        'external_observation_id': externalObservationId,
    });
  }

  PriceRecordTableCompanion copyWith(
      {Value<int>? id,
      Value<int>? catalogProductId,
      Value<int>? supermarketId,
      Value<double>? price,
      Value<DateTime>? observedAt,
      Value<bool>? actiu,
      Value<int?>? externalObservationId}) {
    return PriceRecordTableCompanion(
      id: id ?? this.id,
      catalogProductId: catalogProductId ?? this.catalogProductId,
      supermarketId: supermarketId ?? this.supermarketId,
      price: price ?? this.price,
      observedAt: observedAt ?? this.observedAt,
      actiu: actiu ?? this.actiu,
      externalObservationId:
          externalObservationId ?? this.externalObservationId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (catalogProductId.present) {
      map['catalog_product_id'] = Variable<int>(catalogProductId.value);
    }
    if (supermarketId.present) {
      map['supermarket_id'] = Variable<int>(supermarketId.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    if (actiu.present) {
      map['actiu'] = Variable<bool>(actiu.value);
    }
    if (externalObservationId.present) {
      map['external_observation_id'] =
          Variable<int>(externalObservationId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceRecordTableCompanion(')
          ..write('id: $id, ')
          ..write('catalogProductId: $catalogProductId, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('price: $price, ')
          ..write('observedAt: $observedAt, ')
          ..write('actiu: $actiu, ')
          ..write('externalObservationId: $externalObservationId')
          ..write(')'))
        .toString();
  }
}

class $ShoppingListTableTable extends ShoppingListTable
    with TableInfo<$ShoppingListTableTable, ShoppingListTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingListTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _productFamilyIdMeta =
      const VerificationMeta('productFamilyId');
  @override
  late final GeneratedColumn<int> productFamilyId = GeneratedColumn<int>(
      'product_family_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES product_family (id)'));
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
      'quantity', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _productItemIdMeta =
      const VerificationMeta('productItemId');
  @override
  late final GeneratedColumn<int> productItemId = GeneratedColumn<int>(
      'product_item_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES product_item (id)'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, productFamilyId, quantity, productItemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_list';
  @override
  VerificationContext validateIntegrity(
      Insertable<ShoppingListTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_family_id')) {
      context.handle(
          _productFamilyIdMeta,
          productFamilyId.isAcceptableOrUnknown(
              data['product_family_id']!, _productFamilyIdMeta));
    } else if (isInserting) {
      context.missing(_productFamilyIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('product_item_id')) {
      context.handle(
          _productItemIdMeta,
          productItemId.isAcceptableOrUnknown(
              data['product_item_id']!, _productItemIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingListTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingListTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      productFamilyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}product_family_id'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity'])!,
      productItemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}product_item_id']),
    );
  }

  @override
  $ShoppingListTableTable createAlias(String alias) {
    return $ShoppingListTableTable(attachedDatabase, alias);
  }
}

class ShoppingListTableData extends DataClass
    implements Insertable<ShoppingListTableData> {
  final int id;
  final int productFamilyId;
  final int quantity;
  final int? productItemId;
  const ShoppingListTableData(
      {required this.id,
      required this.productFamilyId,
      required this.quantity,
      this.productItemId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_family_id'] = Variable<int>(productFamilyId);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || productItemId != null) {
      map['product_item_id'] = Variable<int>(productItemId);
    }
    return map;
  }

  ShoppingListTableCompanion toCompanion(bool nullToAbsent) {
    return ShoppingListTableCompanion(
      id: Value(id),
      productFamilyId: Value(productFamilyId),
      quantity: Value(quantity),
      productItemId: productItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(productItemId),
    );
  }

  factory ShoppingListTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingListTableData(
      id: serializer.fromJson<int>(json['id']),
      productFamilyId: serializer.fromJson<int>(json['productFamilyId']),
      quantity: serializer.fromJson<int>(json['quantity']),
      productItemId: serializer.fromJson<int?>(json['productItemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productFamilyId': serializer.toJson<int>(productFamilyId),
      'quantity': serializer.toJson<int>(quantity),
      'productItemId': serializer.toJson<int?>(productItemId),
    };
  }

  ShoppingListTableData copyWith(
          {int? id,
          int? productFamilyId,
          int? quantity,
          Value<int?> productItemId = const Value.absent()}) =>
      ShoppingListTableData(
        id: id ?? this.id,
        productFamilyId: productFamilyId ?? this.productFamilyId,
        quantity: quantity ?? this.quantity,
        productItemId:
            productItemId.present ? productItemId.value : this.productItemId,
      );
  ShoppingListTableData copyWithCompanion(ShoppingListTableCompanion data) {
    return ShoppingListTableData(
      id: data.id.present ? data.id.value : this.id,
      productFamilyId: data.productFamilyId.present
          ? data.productFamilyId.value
          : this.productFamilyId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      productItemId: data.productItemId.present
          ? data.productItemId.value
          : this.productItemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListTableData(')
          ..write('id: $id, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('quantity: $quantity, ')
          ..write('productItemId: $productItemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productFamilyId, quantity, productItemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingListTableData &&
          other.id == this.id &&
          other.productFamilyId == this.productFamilyId &&
          other.quantity == this.quantity &&
          other.productItemId == this.productItemId);
}

class ShoppingListTableCompanion
    extends UpdateCompanion<ShoppingListTableData> {
  final Value<int> id;
  final Value<int> productFamilyId;
  final Value<int> quantity;
  final Value<int?> productItemId;
  const ShoppingListTableCompanion({
    this.id = const Value.absent(),
    this.productFamilyId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.productItemId = const Value.absent(),
  });
  ShoppingListTableCompanion.insert({
    this.id = const Value.absent(),
    required int productFamilyId,
    required int quantity,
    this.productItemId = const Value.absent(),
  })  : productFamilyId = Value(productFamilyId),
        quantity = Value(quantity);
  static Insertable<ShoppingListTableData> custom({
    Expression<int>? id,
    Expression<int>? productFamilyId,
    Expression<int>? quantity,
    Expression<int>? productItemId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productFamilyId != null) 'product_family_id': productFamilyId,
      if (quantity != null) 'quantity': quantity,
      if (productItemId != null) 'product_item_id': productItemId,
    });
  }

  ShoppingListTableCompanion copyWith(
      {Value<int>? id,
      Value<int>? productFamilyId,
      Value<int>? quantity,
      Value<int?>? productItemId}) {
    return ShoppingListTableCompanion(
      id: id ?? this.id,
      productFamilyId: productFamilyId ?? this.productFamilyId,
      quantity: quantity ?? this.quantity,
      productItemId: productItemId ?? this.productItemId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productFamilyId.present) {
      map['product_family_id'] = Variable<int>(productFamilyId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (productItemId.present) {
      map['product_item_id'] = Variable<int>(productItemId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingListTableCompanion(')
          ..write('id: $id, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('quantity: $quantity, ')
          ..write('productItemId: $productItemId')
          ..write(')'))
        .toString();
  }
}

class $ExternalStoreMappingTableTable extends ExternalStoreMappingTable
    with
        TableInfo<$ExternalStoreMappingTableTable,
            ExternalStoreMappingTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExternalStoreMappingTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _externalStoreIdMeta =
      const VerificationMeta('externalStoreId');
  @override
  late final GeneratedColumn<String> externalStoreId = GeneratedColumn<String>(
      'external_store_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _externalStoreNameMeta =
      const VerificationMeta('externalStoreName');
  @override
  late final GeneratedColumn<String> externalStoreName =
      GeneratedColumn<String>('external_store_name', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supermarketIdMeta =
      const VerificationMeta('supermarketId');
  @override
  late final GeneratedColumn<int> supermarketId = GeneratedColumn<int>(
      'supermarket_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES supermarket (id)'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, externalStoreId, externalStoreName, supermarketId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'external_store_mapping';
  @override
  VerificationContext validateIntegrity(
      Insertable<ExternalStoreMappingTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('external_store_id')) {
      context.handle(
          _externalStoreIdMeta,
          externalStoreId.isAcceptableOrUnknown(
              data['external_store_id']!, _externalStoreIdMeta));
    } else if (isInserting) {
      context.missing(_externalStoreIdMeta);
    }
    if (data.containsKey('external_store_name')) {
      context.handle(
          _externalStoreNameMeta,
          externalStoreName.isAcceptableOrUnknown(
              data['external_store_name']!, _externalStoreNameMeta));
    } else if (isInserting) {
      context.missing(_externalStoreNameMeta);
    }
    if (data.containsKey('supermarket_id')) {
      context.handle(
          _supermarketIdMeta,
          supermarketId.isAcceptableOrUnknown(
              data['supermarket_id']!, _supermarketIdMeta));
    } else if (isInserting) {
      context.missing(_supermarketIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {externalStoreId},
      ];
  @override
  ExternalStoreMappingTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExternalStoreMappingTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      externalStoreId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}external_store_id'])!,
      externalStoreName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}external_store_name'])!,
      supermarketId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}supermarket_id'])!,
    );
  }

  @override
  $ExternalStoreMappingTableTable createAlias(String alias) {
    return $ExternalStoreMappingTableTable(attachedDatabase, alias);
  }
}

class ExternalStoreMappingTableData extends DataClass
    implements Insertable<ExternalStoreMappingTableData> {
  final int id;
  final String externalStoreId;
  final String externalStoreName;
  final int supermarketId;
  const ExternalStoreMappingTableData(
      {required this.id,
      required this.externalStoreId,
      required this.externalStoreName,
      required this.supermarketId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['external_store_id'] = Variable<String>(externalStoreId);
    map['external_store_name'] = Variable<String>(externalStoreName);
    map['supermarket_id'] = Variable<int>(supermarketId);
    return map;
  }

  ExternalStoreMappingTableCompanion toCompanion(bool nullToAbsent) {
    return ExternalStoreMappingTableCompanion(
      id: Value(id),
      externalStoreId: Value(externalStoreId),
      externalStoreName: Value(externalStoreName),
      supermarketId: Value(supermarketId),
    );
  }

  factory ExternalStoreMappingTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExternalStoreMappingTableData(
      id: serializer.fromJson<int>(json['id']),
      externalStoreId: serializer.fromJson<String>(json['externalStoreId']),
      externalStoreName: serializer.fromJson<String>(json['externalStoreName']),
      supermarketId: serializer.fromJson<int>(json['supermarketId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'externalStoreId': serializer.toJson<String>(externalStoreId),
      'externalStoreName': serializer.toJson<String>(externalStoreName),
      'supermarketId': serializer.toJson<int>(supermarketId),
    };
  }

  ExternalStoreMappingTableData copyWith(
          {int? id,
          String? externalStoreId,
          String? externalStoreName,
          int? supermarketId}) =>
      ExternalStoreMappingTableData(
        id: id ?? this.id,
        externalStoreId: externalStoreId ?? this.externalStoreId,
        externalStoreName: externalStoreName ?? this.externalStoreName,
        supermarketId: supermarketId ?? this.supermarketId,
      );
  ExternalStoreMappingTableData copyWithCompanion(
      ExternalStoreMappingTableCompanion data) {
    return ExternalStoreMappingTableData(
      id: data.id.present ? data.id.value : this.id,
      externalStoreId: data.externalStoreId.present
          ? data.externalStoreId.value
          : this.externalStoreId,
      externalStoreName: data.externalStoreName.present
          ? data.externalStoreName.value
          : this.externalStoreName,
      supermarketId: data.supermarketId.present
          ? data.supermarketId.value
          : this.supermarketId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExternalStoreMappingTableData(')
          ..write('id: $id, ')
          ..write('externalStoreId: $externalStoreId, ')
          ..write('externalStoreName: $externalStoreName, ')
          ..write('supermarketId: $supermarketId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, externalStoreId, externalStoreName, supermarketId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExternalStoreMappingTableData &&
          other.id == this.id &&
          other.externalStoreId == this.externalStoreId &&
          other.externalStoreName == this.externalStoreName &&
          other.supermarketId == this.supermarketId);
}

class ExternalStoreMappingTableCompanion
    extends UpdateCompanion<ExternalStoreMappingTableData> {
  final Value<int> id;
  final Value<String> externalStoreId;
  final Value<String> externalStoreName;
  final Value<int> supermarketId;
  const ExternalStoreMappingTableCompanion({
    this.id = const Value.absent(),
    this.externalStoreId = const Value.absent(),
    this.externalStoreName = const Value.absent(),
    this.supermarketId = const Value.absent(),
  });
  ExternalStoreMappingTableCompanion.insert({
    this.id = const Value.absent(),
    required String externalStoreId,
    required String externalStoreName,
    required int supermarketId,
  })  : externalStoreId = Value(externalStoreId),
        externalStoreName = Value(externalStoreName),
        supermarketId = Value(supermarketId);
  static Insertable<ExternalStoreMappingTableData> custom({
    Expression<int>? id,
    Expression<String>? externalStoreId,
    Expression<String>? externalStoreName,
    Expression<int>? supermarketId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (externalStoreId != null) 'external_store_id': externalStoreId,
      if (externalStoreName != null) 'external_store_name': externalStoreName,
      if (supermarketId != null) 'supermarket_id': supermarketId,
    });
  }

  ExternalStoreMappingTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? externalStoreId,
      Value<String>? externalStoreName,
      Value<int>? supermarketId}) {
    return ExternalStoreMappingTableCompanion(
      id: id ?? this.id,
      externalStoreId: externalStoreId ?? this.externalStoreId,
      externalStoreName: externalStoreName ?? this.externalStoreName,
      supermarketId: supermarketId ?? this.supermarketId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (externalStoreId.present) {
      map['external_store_id'] = Variable<String>(externalStoreId.value);
    }
    if (externalStoreName.present) {
      map['external_store_name'] = Variable<String>(externalStoreName.value);
    }
    if (supermarketId.present) {
      map['supermarket_id'] = Variable<int>(supermarketId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExternalStoreMappingTableCompanion(')
          ..write('id: $id, ')
          ..write('externalStoreId: $externalStoreId, ')
          ..write('externalStoreName: $externalStoreName, ')
          ..write('supermarketId: $supermarketId')
          ..write(')'))
        .toString();
  }
}

class $ExternalPriceObservationTableTable extends ExternalPriceObservationTable
    with
        TableInfo<$ExternalPriceObservationTableTable,
            ExternalPriceObservationTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExternalPriceObservationTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _openPricesIdMeta =
      const VerificationMeta('openPricesId');
  @override
  late final GeneratedColumn<String> openPricesId = GeneratedColumn<String>(
      'open_prices_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _productNameMeta =
      const VerificationMeta('productName');
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
      'product_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _familyNameMeta =
      const VerificationMeta('familyName');
  @override
  late final GeneratedColumn<String> familyName = GeneratedColumn<String>(
      'family_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _externalStoreIdMeta =
      const VerificationMeta('externalStoreId');
  @override
  late final GeneratedColumn<String> externalStoreId = GeneratedColumn<String>(
      'external_store_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _externalStoreNameMeta =
      const VerificationMeta('externalStoreName');
  @override
  late final GeneratedColumn<String> externalStoreName =
      GeneratedColumn<String>('external_store_name', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _unitTypeMeta =
      const VerificationMeta('unitType');
  @override
  late final GeneratedColumn<String> unitType = GeneratedColumn<String>(
      'unit_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pricePerQuantityMeta =
      const VerificationMeta('pricePerQuantity');
  @override
  late final GeneratedColumn<double> pricePerQuantity = GeneratedColumn<double>(
      'price_per_quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _observedAtMeta =
      const VerificationMeta('observedAt');
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
      'observed_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _reviewStatusMeta =
      const VerificationMeta('reviewStatus');
  @override
  late final GeneratedColumn<String> reviewStatus = GeneratedColumn<String>(
      'review_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('unreviewed'));
  static const VerificationMeta _localProductItemIdMeta =
      const VerificationMeta('localProductItemId');
  @override
  late final GeneratedColumn<int> localProductItemId = GeneratedColumn<int>(
      'local_product_item_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _localPriceRecordIdMeta =
      const VerificationMeta('localPriceRecordId');
  @override
  late final GeneratedColumn<int> localPriceRecordId = GeneratedColumn<int>(
      'local_price_record_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        openPricesId,
        productName,
        familyName,
        externalStoreId,
        externalStoreName,
        price,
        quantity,
        unitType,
        pricePerQuantity,
        observedAt,
        reviewStatus,
        localProductItemId,
        localPriceRecordId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'external_price_observation';
  @override
  VerificationContext validateIntegrity(
      Insertable<ExternalPriceObservationTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('open_prices_id')) {
      context.handle(
          _openPricesIdMeta,
          openPricesId.isAcceptableOrUnknown(
              data['open_prices_id']!, _openPricesIdMeta));
    } else if (isInserting) {
      context.missing(_openPricesIdMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
          _productNameMeta,
          productName.isAcceptableOrUnknown(
              data['product_name']!, _productNameMeta));
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('family_name')) {
      context.handle(
          _familyNameMeta,
          familyName.isAcceptableOrUnknown(
              data['family_name']!, _familyNameMeta));
    } else if (isInserting) {
      context.missing(_familyNameMeta);
    }
    if (data.containsKey('external_store_id')) {
      context.handle(
          _externalStoreIdMeta,
          externalStoreId.isAcceptableOrUnknown(
              data['external_store_id']!, _externalStoreIdMeta));
    } else if (isInserting) {
      context.missing(_externalStoreIdMeta);
    }
    if (data.containsKey('external_store_name')) {
      context.handle(
          _externalStoreNameMeta,
          externalStoreName.isAcceptableOrUnknown(
              data['external_store_name']!, _externalStoreNameMeta));
    } else if (isInserting) {
      context.missing(_externalStoreNameMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_type')) {
      context.handle(_unitTypeMeta,
          unitType.isAcceptableOrUnknown(data['unit_type']!, _unitTypeMeta));
    } else if (isInserting) {
      context.missing(_unitTypeMeta);
    }
    if (data.containsKey('price_per_quantity')) {
      context.handle(
          _pricePerQuantityMeta,
          pricePerQuantity.isAcceptableOrUnknown(
              data['price_per_quantity']!, _pricePerQuantityMeta));
    } else if (isInserting) {
      context.missing(_pricePerQuantityMeta);
    }
    if (data.containsKey('observed_at')) {
      context.handle(
          _observedAtMeta,
          observedAt.isAcceptableOrUnknown(
              data['observed_at']!, _observedAtMeta));
    }
    if (data.containsKey('review_status')) {
      context.handle(
          _reviewStatusMeta,
          reviewStatus.isAcceptableOrUnknown(
              data['review_status']!, _reviewStatusMeta));
    }
    if (data.containsKey('local_product_item_id')) {
      context.handle(
          _localProductItemIdMeta,
          localProductItemId.isAcceptableOrUnknown(
              data['local_product_item_id']!, _localProductItemIdMeta));
    }
    if (data.containsKey('local_price_record_id')) {
      context.handle(
          _localPriceRecordIdMeta,
          localPriceRecordId.isAcceptableOrUnknown(
              data['local_price_record_id']!, _localPriceRecordIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {openPricesId},
      ];
  @override
  ExternalPriceObservationTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExternalPriceObservationTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      openPricesId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}open_prices_id'])!,
      productName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_name'])!,
      familyName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}family_name'])!,
      externalStoreId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}external_store_id'])!,
      externalStoreName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}external_store_name'])!,
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unitType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_type'])!,
      pricePerQuantity: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}price_per_quantity'])!,
      observedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}observed_at'])!,
      reviewStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}review_status'])!,
      localProductItemId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}local_product_item_id']),
      localPriceRecordId: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}local_price_record_id']),
    );
  }

  @override
  $ExternalPriceObservationTableTable createAlias(String alias) {
    return $ExternalPriceObservationTableTable(attachedDatabase, alias);
  }
}

class ExternalPriceObservationTableData extends DataClass
    implements Insertable<ExternalPriceObservationTableData> {
  final int id;
  final String openPricesId;
  final String productName;
  final String familyName;
  final String externalStoreId;
  final String externalStoreName;
  final double price;
  final double quantity;
  final String unitType;
  final double pricePerQuantity;
  final DateTime observedAt;
  final String reviewStatus;
  final int? localProductItemId;
  final int? localPriceRecordId;
  const ExternalPriceObservationTableData(
      {required this.id,
      required this.openPricesId,
      required this.productName,
      required this.familyName,
      required this.externalStoreId,
      required this.externalStoreName,
      required this.price,
      required this.quantity,
      required this.unitType,
      required this.pricePerQuantity,
      required this.observedAt,
      required this.reviewStatus,
      this.localProductItemId,
      this.localPriceRecordId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['open_prices_id'] = Variable<String>(openPricesId);
    map['product_name'] = Variable<String>(productName);
    map['family_name'] = Variable<String>(familyName);
    map['external_store_id'] = Variable<String>(externalStoreId);
    map['external_store_name'] = Variable<String>(externalStoreName);
    map['price'] = Variable<double>(price);
    map['quantity'] = Variable<double>(quantity);
    map['unit_type'] = Variable<String>(unitType);
    map['price_per_quantity'] = Variable<double>(pricePerQuantity);
    map['observed_at'] = Variable<DateTime>(observedAt);
    map['review_status'] = Variable<String>(reviewStatus);
    if (!nullToAbsent || localProductItemId != null) {
      map['local_product_item_id'] = Variable<int>(localProductItemId);
    }
    if (!nullToAbsent || localPriceRecordId != null) {
      map['local_price_record_id'] = Variable<int>(localPriceRecordId);
    }
    return map;
  }

  ExternalPriceObservationTableCompanion toCompanion(bool nullToAbsent) {
    return ExternalPriceObservationTableCompanion(
      id: Value(id),
      openPricesId: Value(openPricesId),
      productName: Value(productName),
      familyName: Value(familyName),
      externalStoreId: Value(externalStoreId),
      externalStoreName: Value(externalStoreName),
      price: Value(price),
      quantity: Value(quantity),
      unitType: Value(unitType),
      pricePerQuantity: Value(pricePerQuantity),
      observedAt: Value(observedAt),
      reviewStatus: Value(reviewStatus),
      localProductItemId: localProductItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(localProductItemId),
      localPriceRecordId: localPriceRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(localPriceRecordId),
    );
  }

  factory ExternalPriceObservationTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExternalPriceObservationTableData(
      id: serializer.fromJson<int>(json['id']),
      openPricesId: serializer.fromJson<String>(json['openPricesId']),
      productName: serializer.fromJson<String>(json['productName']),
      familyName: serializer.fromJson<String>(json['familyName']),
      externalStoreId: serializer.fromJson<String>(json['externalStoreId']),
      externalStoreName: serializer.fromJson<String>(json['externalStoreName']),
      price: serializer.fromJson<double>(json['price']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitType: serializer.fromJson<String>(json['unitType']),
      pricePerQuantity: serializer.fromJson<double>(json['pricePerQuantity']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
      reviewStatus: serializer.fromJson<String>(json['reviewStatus']),
      localProductItemId: serializer.fromJson<int?>(json['localProductItemId']),
      localPriceRecordId: serializer.fromJson<int?>(json['localPriceRecordId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'openPricesId': serializer.toJson<String>(openPricesId),
      'productName': serializer.toJson<String>(productName),
      'familyName': serializer.toJson<String>(familyName),
      'externalStoreId': serializer.toJson<String>(externalStoreId),
      'externalStoreName': serializer.toJson<String>(externalStoreName),
      'price': serializer.toJson<double>(price),
      'quantity': serializer.toJson<double>(quantity),
      'unitType': serializer.toJson<String>(unitType),
      'pricePerQuantity': serializer.toJson<double>(pricePerQuantity),
      'observedAt': serializer.toJson<DateTime>(observedAt),
      'reviewStatus': serializer.toJson<String>(reviewStatus),
      'localProductItemId': serializer.toJson<int?>(localProductItemId),
      'localPriceRecordId': serializer.toJson<int?>(localPriceRecordId),
    };
  }

  ExternalPriceObservationTableData copyWith(
          {int? id,
          String? openPricesId,
          String? productName,
          String? familyName,
          String? externalStoreId,
          String? externalStoreName,
          double? price,
          double? quantity,
          String? unitType,
          double? pricePerQuantity,
          DateTime? observedAt,
          String? reviewStatus,
          Value<int?> localProductItemId = const Value.absent(),
          Value<int?> localPriceRecordId = const Value.absent()}) =>
      ExternalPriceObservationTableData(
        id: id ?? this.id,
        openPricesId: openPricesId ?? this.openPricesId,
        productName: productName ?? this.productName,
        familyName: familyName ?? this.familyName,
        externalStoreId: externalStoreId ?? this.externalStoreId,
        externalStoreName: externalStoreName ?? this.externalStoreName,
        price: price ?? this.price,
        quantity: quantity ?? this.quantity,
        unitType: unitType ?? this.unitType,
        pricePerQuantity: pricePerQuantity ?? this.pricePerQuantity,
        observedAt: observedAt ?? this.observedAt,
        reviewStatus: reviewStatus ?? this.reviewStatus,
        localProductItemId: localProductItemId.present
            ? localProductItemId.value
            : this.localProductItemId,
        localPriceRecordId: localPriceRecordId.present
            ? localPriceRecordId.value
            : this.localPriceRecordId,
      );
  ExternalPriceObservationTableData copyWithCompanion(
      ExternalPriceObservationTableCompanion data) {
    return ExternalPriceObservationTableData(
      id: data.id.present ? data.id.value : this.id,
      openPricesId: data.openPricesId.present
          ? data.openPricesId.value
          : this.openPricesId,
      productName:
          data.productName.present ? data.productName.value : this.productName,
      familyName:
          data.familyName.present ? data.familyName.value : this.familyName,
      externalStoreId: data.externalStoreId.present
          ? data.externalStoreId.value
          : this.externalStoreId,
      externalStoreName: data.externalStoreName.present
          ? data.externalStoreName.value
          : this.externalStoreName,
      price: data.price.present ? data.price.value : this.price,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitType: data.unitType.present ? data.unitType.value : this.unitType,
      pricePerQuantity: data.pricePerQuantity.present
          ? data.pricePerQuantity.value
          : this.pricePerQuantity,
      observedAt:
          data.observedAt.present ? data.observedAt.value : this.observedAt,
      reviewStatus: data.reviewStatus.present
          ? data.reviewStatus.value
          : this.reviewStatus,
      localProductItemId: data.localProductItemId.present
          ? data.localProductItemId.value
          : this.localProductItemId,
      localPriceRecordId: data.localPriceRecordId.present
          ? data.localPriceRecordId.value
          : this.localPriceRecordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExternalPriceObservationTableData(')
          ..write('id: $id, ')
          ..write('openPricesId: $openPricesId, ')
          ..write('productName: $productName, ')
          ..write('familyName: $familyName, ')
          ..write('externalStoreId: $externalStoreId, ')
          ..write('externalStoreName: $externalStoreName, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('unitType: $unitType, ')
          ..write('pricePerQuantity: $pricePerQuantity, ')
          ..write('observedAt: $observedAt, ')
          ..write('reviewStatus: $reviewStatus, ')
          ..write('localProductItemId: $localProductItemId, ')
          ..write('localPriceRecordId: $localPriceRecordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      openPricesId,
      productName,
      familyName,
      externalStoreId,
      externalStoreName,
      price,
      quantity,
      unitType,
      pricePerQuantity,
      observedAt,
      reviewStatus,
      localProductItemId,
      localPriceRecordId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExternalPriceObservationTableData &&
          other.id == this.id &&
          other.openPricesId == this.openPricesId &&
          other.productName == this.productName &&
          other.familyName == this.familyName &&
          other.externalStoreId == this.externalStoreId &&
          other.externalStoreName == this.externalStoreName &&
          other.price == this.price &&
          other.quantity == this.quantity &&
          other.unitType == this.unitType &&
          other.pricePerQuantity == this.pricePerQuantity &&
          other.observedAt == this.observedAt &&
          other.reviewStatus == this.reviewStatus &&
          other.localProductItemId == this.localProductItemId &&
          other.localPriceRecordId == this.localPriceRecordId);
}

class ExternalPriceObservationTableCompanion
    extends UpdateCompanion<ExternalPriceObservationTableData> {
  final Value<int> id;
  final Value<String> openPricesId;
  final Value<String> productName;
  final Value<String> familyName;
  final Value<String> externalStoreId;
  final Value<String> externalStoreName;
  final Value<double> price;
  final Value<double> quantity;
  final Value<String> unitType;
  final Value<double> pricePerQuantity;
  final Value<DateTime> observedAt;
  final Value<String> reviewStatus;
  final Value<int?> localProductItemId;
  final Value<int?> localPriceRecordId;
  const ExternalPriceObservationTableCompanion({
    this.id = const Value.absent(),
    this.openPricesId = const Value.absent(),
    this.productName = const Value.absent(),
    this.familyName = const Value.absent(),
    this.externalStoreId = const Value.absent(),
    this.externalStoreName = const Value.absent(),
    this.price = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitType = const Value.absent(),
    this.pricePerQuantity = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.reviewStatus = const Value.absent(),
    this.localProductItemId = const Value.absent(),
    this.localPriceRecordId = const Value.absent(),
  });
  ExternalPriceObservationTableCompanion.insert({
    this.id = const Value.absent(),
    required String openPricesId,
    required String productName,
    required String familyName,
    required String externalStoreId,
    required String externalStoreName,
    required double price,
    required double quantity,
    required String unitType,
    required double pricePerQuantity,
    this.observedAt = const Value.absent(),
    this.reviewStatus = const Value.absent(),
    this.localProductItemId = const Value.absent(),
    this.localPriceRecordId = const Value.absent(),
  })  : openPricesId = Value(openPricesId),
        productName = Value(productName),
        familyName = Value(familyName),
        externalStoreId = Value(externalStoreId),
        externalStoreName = Value(externalStoreName),
        price = Value(price),
        quantity = Value(quantity),
        unitType = Value(unitType),
        pricePerQuantity = Value(pricePerQuantity);
  static Insertable<ExternalPriceObservationTableData> custom({
    Expression<int>? id,
    Expression<String>? openPricesId,
    Expression<String>? productName,
    Expression<String>? familyName,
    Expression<String>? externalStoreId,
    Expression<String>? externalStoreName,
    Expression<double>? price,
    Expression<double>? quantity,
    Expression<String>? unitType,
    Expression<double>? pricePerQuantity,
    Expression<DateTime>? observedAt,
    Expression<String>? reviewStatus,
    Expression<int>? localProductItemId,
    Expression<int>? localPriceRecordId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (openPricesId != null) 'open_prices_id': openPricesId,
      if (productName != null) 'product_name': productName,
      if (familyName != null) 'family_name': familyName,
      if (externalStoreId != null) 'external_store_id': externalStoreId,
      if (externalStoreName != null) 'external_store_name': externalStoreName,
      if (price != null) 'price': price,
      if (quantity != null) 'quantity': quantity,
      if (unitType != null) 'unit_type': unitType,
      if (pricePerQuantity != null) 'price_per_quantity': pricePerQuantity,
      if (observedAt != null) 'observed_at': observedAt,
      if (reviewStatus != null) 'review_status': reviewStatus,
      if (localProductItemId != null)
        'local_product_item_id': localProductItemId,
      if (localPriceRecordId != null)
        'local_price_record_id': localPriceRecordId,
    });
  }

  ExternalPriceObservationTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? openPricesId,
      Value<String>? productName,
      Value<String>? familyName,
      Value<String>? externalStoreId,
      Value<String>? externalStoreName,
      Value<double>? price,
      Value<double>? quantity,
      Value<String>? unitType,
      Value<double>? pricePerQuantity,
      Value<DateTime>? observedAt,
      Value<String>? reviewStatus,
      Value<int?>? localProductItemId,
      Value<int?>? localPriceRecordId}) {
    return ExternalPriceObservationTableCompanion(
      id: id ?? this.id,
      openPricesId: openPricesId ?? this.openPricesId,
      productName: productName ?? this.productName,
      familyName: familyName ?? this.familyName,
      externalStoreId: externalStoreId ?? this.externalStoreId,
      externalStoreName: externalStoreName ?? this.externalStoreName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      unitType: unitType ?? this.unitType,
      pricePerQuantity: pricePerQuantity ?? this.pricePerQuantity,
      observedAt: observedAt ?? this.observedAt,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      localProductItemId: localProductItemId ?? this.localProductItemId,
      localPriceRecordId: localPriceRecordId ?? this.localPriceRecordId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (openPricesId.present) {
      map['open_prices_id'] = Variable<String>(openPricesId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (familyName.present) {
      map['family_name'] = Variable<String>(familyName.value);
    }
    if (externalStoreId.present) {
      map['external_store_id'] = Variable<String>(externalStoreId.value);
    }
    if (externalStoreName.present) {
      map['external_store_name'] = Variable<String>(externalStoreName.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitType.present) {
      map['unit_type'] = Variable<String>(unitType.value);
    }
    if (pricePerQuantity.present) {
      map['price_per_quantity'] = Variable<double>(pricePerQuantity.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    if (reviewStatus.present) {
      map['review_status'] = Variable<String>(reviewStatus.value);
    }
    if (localProductItemId.present) {
      map['local_product_item_id'] = Variable<int>(localProductItemId.value);
    }
    if (localPriceRecordId.present) {
      map['local_price_record_id'] = Variable<int>(localPriceRecordId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExternalPriceObservationTableCompanion(')
          ..write('id: $id, ')
          ..write('openPricesId: $openPricesId, ')
          ..write('productName: $productName, ')
          ..write('familyName: $familyName, ')
          ..write('externalStoreId: $externalStoreId, ')
          ..write('externalStoreName: $externalStoreName, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('unitType: $unitType, ')
          ..write('pricePerQuantity: $pricePerQuantity, ')
          ..write('observedAt: $observedAt, ')
          ..write('reviewStatus: $reviewStatus, ')
          ..write('localProductItemId: $localProductItemId, ')
          ..write('localPriceRecordId: $localPriceRecordId')
          ..write(')'))
        .toString();
  }
}

class $DishTableTable extends DishTable
    with TableInfo<$DishTableTable, DishTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DishTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseServingsMeta =
      const VerificationMeta('baseServings');
  @override
  late final GeneratedColumn<int> baseServings = GeneratedColumn<int>(
      'base_servings', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _actiuMeta = const VerificationMeta('actiu');
  @override
  late final GeneratedColumn<bool> actiu = GeneratedColumn<bool>(
      'actiu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actiu" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [id, nom, baseServings, actiu];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dish';
  @override
  VerificationContext validateIntegrity(Insertable<DishTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('base_servings')) {
      context.handle(
          _baseServingsMeta,
          baseServings.isAcceptableOrUnknown(
              data['base_servings']!, _baseServingsMeta));
    } else if (isInserting) {
      context.missing(_baseServingsMeta);
    }
    if (data.containsKey('actiu')) {
      context.handle(
          _actiuMeta, actiu.isAcceptableOrUnknown(data['actiu']!, _actiuMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DishTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DishTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      baseServings: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_servings'])!,
      actiu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actiu'])!,
    );
  }

  @override
  $DishTableTable createAlias(String alias) {
    return $DishTableTable(attachedDatabase, alias);
  }
}

class DishTableData extends DataClass implements Insertable<DishTableData> {
  final int id;
  final String nom;
  final int baseServings;
  final bool actiu;
  const DishTableData(
      {required this.id,
      required this.nom,
      required this.baseServings,
      required this.actiu});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom'] = Variable<String>(nom);
    map['base_servings'] = Variable<int>(baseServings);
    map['actiu'] = Variable<bool>(actiu);
    return map;
  }

  DishTableCompanion toCompanion(bool nullToAbsent) {
    return DishTableCompanion(
      id: Value(id),
      nom: Value(nom),
      baseServings: Value(baseServings),
      actiu: Value(actiu),
    );
  }

  factory DishTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DishTableData(
      id: serializer.fromJson<int>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      baseServings: serializer.fromJson<int>(json['baseServings']),
      actiu: serializer.fromJson<bool>(json['actiu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nom': serializer.toJson<String>(nom),
      'baseServings': serializer.toJson<int>(baseServings),
      'actiu': serializer.toJson<bool>(actiu),
    };
  }

  DishTableData copyWith(
          {int? id, String? nom, int? baseServings, bool? actiu}) =>
      DishTableData(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        baseServings: baseServings ?? this.baseServings,
        actiu: actiu ?? this.actiu,
      );
  DishTableData copyWithCompanion(DishTableCompanion data) {
    return DishTableData(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      baseServings: data.baseServings.present
          ? data.baseServings.value
          : this.baseServings,
      actiu: data.actiu.present ? data.actiu.value : this.actiu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DishTableData(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('baseServings: $baseServings, ')
          ..write('actiu: $actiu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, baseServings, actiu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DishTableData &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.baseServings == this.baseServings &&
          other.actiu == this.actiu);
}

class DishTableCompanion extends UpdateCompanion<DishTableData> {
  final Value<int> id;
  final Value<String> nom;
  final Value<int> baseServings;
  final Value<bool> actiu;
  const DishTableCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.baseServings = const Value.absent(),
    this.actiu = const Value.absent(),
  });
  DishTableCompanion.insert({
    this.id = const Value.absent(),
    required String nom,
    required int baseServings,
    this.actiu = const Value.absent(),
  })  : nom = Value(nom),
        baseServings = Value(baseServings);
  static Insertable<DishTableData> custom({
    Expression<int>? id,
    Expression<String>? nom,
    Expression<int>? baseServings,
    Expression<bool>? actiu,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (baseServings != null) 'base_servings': baseServings,
      if (actiu != null) 'actiu': actiu,
    });
  }

  DishTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? nom,
      Value<int>? baseServings,
      Value<bool>? actiu}) {
    return DishTableCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      baseServings: baseServings ?? this.baseServings,
      actiu: actiu ?? this.actiu,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (baseServings.present) {
      map['base_servings'] = Variable<int>(baseServings.value);
    }
    if (actiu.present) {
      map['actiu'] = Variable<bool>(actiu.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DishTableCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('baseServings: $baseServings, ')
          ..write('actiu: $actiu')
          ..write(')'))
        .toString();
  }
}

class $DishIngredientTableTable extends DishIngredientTable
    with TableInfo<$DishIngredientTableTable, DishIngredientTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DishIngredientTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dishIdMeta = const VerificationMeta('dishId');
  @override
  late final GeneratedColumn<int> dishId = GeneratedColumn<int>(
      'dish_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES dish (id)'));
  static const VerificationMeta _productFamilyIdMeta =
      const VerificationMeta('productFamilyId');
  @override
  late final GeneratedColumn<int> productFamilyId = GeneratedColumn<int>(
      'product_family_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES product_family (id)'));
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, dishId, productFamilyId, quantity];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dish_ingredient';
  @override
  VerificationContext validateIntegrity(
      Insertable<DishIngredientTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dish_id')) {
      context.handle(_dishIdMeta,
          dishId.isAcceptableOrUnknown(data['dish_id']!, _dishIdMeta));
    } else if (isInserting) {
      context.missing(_dishIdMeta);
    }
    if (data.containsKey('product_family_id')) {
      context.handle(
          _productFamilyIdMeta,
          productFamilyId.isAcceptableOrUnknown(
              data['product_family_id']!, _productFamilyIdMeta));
    } else if (isInserting) {
      context.missing(_productFamilyIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DishIngredientTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DishIngredientTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dishId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dish_id'])!,
      productFamilyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}product_family_id'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
    );
  }

  @override
  $DishIngredientTableTable createAlias(String alias) {
    return $DishIngredientTableTable(attachedDatabase, alias);
  }
}

class DishIngredientTableData extends DataClass
    implements Insertable<DishIngredientTableData> {
  final int id;
  final int dishId;
  final int productFamilyId;
  final double quantity;
  const DishIngredientTableData(
      {required this.id,
      required this.dishId,
      required this.productFamilyId,
      required this.quantity});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dish_id'] = Variable<int>(dishId);
    map['product_family_id'] = Variable<int>(productFamilyId);
    map['quantity'] = Variable<double>(quantity);
    return map;
  }

  DishIngredientTableCompanion toCompanion(bool nullToAbsent) {
    return DishIngredientTableCompanion(
      id: Value(id),
      dishId: Value(dishId),
      productFamilyId: Value(productFamilyId),
      quantity: Value(quantity),
    );
  }

  factory DishIngredientTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DishIngredientTableData(
      id: serializer.fromJson<int>(json['id']),
      dishId: serializer.fromJson<int>(json['dishId']),
      productFamilyId: serializer.fromJson<int>(json['productFamilyId']),
      quantity: serializer.fromJson<double>(json['quantity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dishId': serializer.toJson<int>(dishId),
      'productFamilyId': serializer.toJson<int>(productFamilyId),
      'quantity': serializer.toJson<double>(quantity),
    };
  }

  DishIngredientTableData copyWith(
          {int? id, int? dishId, int? productFamilyId, double? quantity}) =>
      DishIngredientTableData(
        id: id ?? this.id,
        dishId: dishId ?? this.dishId,
        productFamilyId: productFamilyId ?? this.productFamilyId,
        quantity: quantity ?? this.quantity,
      );
  DishIngredientTableData copyWithCompanion(DishIngredientTableCompanion data) {
    return DishIngredientTableData(
      id: data.id.present ? data.id.value : this.id,
      dishId: data.dishId.present ? data.dishId.value : this.dishId,
      productFamilyId: data.productFamilyId.present
          ? data.productFamilyId.value
          : this.productFamilyId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DishIngredientTableData(')
          ..write('id: $id, ')
          ..write('dishId: $dishId, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('quantity: $quantity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dishId, productFamilyId, quantity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DishIngredientTableData &&
          other.id == this.id &&
          other.dishId == this.dishId &&
          other.productFamilyId == this.productFamilyId &&
          other.quantity == this.quantity);
}

class DishIngredientTableCompanion
    extends UpdateCompanion<DishIngredientTableData> {
  final Value<int> id;
  final Value<int> dishId;
  final Value<int> productFamilyId;
  final Value<double> quantity;
  const DishIngredientTableCompanion({
    this.id = const Value.absent(),
    this.dishId = const Value.absent(),
    this.productFamilyId = const Value.absent(),
    this.quantity = const Value.absent(),
  });
  DishIngredientTableCompanion.insert({
    this.id = const Value.absent(),
    required int dishId,
    required int productFamilyId,
    required double quantity,
  })  : dishId = Value(dishId),
        productFamilyId = Value(productFamilyId),
        quantity = Value(quantity);
  static Insertable<DishIngredientTableData> custom({
    Expression<int>? id,
    Expression<int>? dishId,
    Expression<int>? productFamilyId,
    Expression<double>? quantity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dishId != null) 'dish_id': dishId,
      if (productFamilyId != null) 'product_family_id': productFamilyId,
      if (quantity != null) 'quantity': quantity,
    });
  }

  DishIngredientTableCompanion copyWith(
      {Value<int>? id,
      Value<int>? dishId,
      Value<int>? productFamilyId,
      Value<double>? quantity}) {
    return DishIngredientTableCompanion(
      id: id ?? this.id,
      dishId: dishId ?? this.dishId,
      productFamilyId: productFamilyId ?? this.productFamilyId,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dishId.present) {
      map['dish_id'] = Variable<int>(dishId.value);
    }
    if (productFamilyId.present) {
      map['product_family_id'] = Variable<int>(productFamilyId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DishIngredientTableCompanion(')
          ..write('id: $id, ')
          ..write('dishId: $dishId, ')
          ..write('productFamilyId: $productFamilyId, ')
          ..write('quantity: $quantity')
          ..write(')'))
        .toString();
  }
}

class $MealPlanTableTable extends MealPlanTable
    with TableInfo<$MealPlanTableTable, MealPlanTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPlanTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _durationDaysMeta =
      const VerificationMeta('durationDays');
  @override
  late final GeneratedColumn<int> durationDays = GeneratedColumn<int>(
      'duration_days', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _householdServingsMeta =
      const VerificationMeta('householdServings');
  @override
  late final GeneratedColumn<int> householdServings = GeneratedColumn<int>(
      'household_servings', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _actiuMeta = const VerificationMeta('actiu');
  @override
  late final GeneratedColumn<bool> actiu = GeneratedColumn<bool>(
      'actiu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actiu" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns =>
      [id, startDate, durationDays, householdServings, actiu];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_plan';
  @override
  VerificationContext validateIntegrity(Insertable<MealPlanTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('duration_days')) {
      context.handle(
          _durationDaysMeta,
          durationDays.isAcceptableOrUnknown(
              data['duration_days']!, _durationDaysMeta));
    } else if (isInserting) {
      context.missing(_durationDaysMeta);
    }
    if (data.containsKey('household_servings')) {
      context.handle(
          _householdServingsMeta,
          householdServings.isAcceptableOrUnknown(
              data['household_servings']!, _householdServingsMeta));
    } else if (isInserting) {
      context.missing(_householdServingsMeta);
    }
    if (data.containsKey('actiu')) {
      context.handle(
          _actiuMeta, actiu.isAcceptableOrUnknown(data['actiu']!, _actiuMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealPlanTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPlanTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      durationDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_days'])!,
      householdServings: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}household_servings'])!,
      actiu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actiu'])!,
    );
  }

  @override
  $MealPlanTableTable createAlias(String alias) {
    return $MealPlanTableTable(attachedDatabase, alias);
  }
}

class MealPlanTableData extends DataClass
    implements Insertable<MealPlanTableData> {
  final int id;
  final DateTime startDate;
  final int durationDays;
  final int householdServings;
  final bool actiu;
  const MealPlanTableData(
      {required this.id,
      required this.startDate,
      required this.durationDays,
      required this.householdServings,
      required this.actiu});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_date'] = Variable<DateTime>(startDate);
    map['duration_days'] = Variable<int>(durationDays);
    map['household_servings'] = Variable<int>(householdServings);
    map['actiu'] = Variable<bool>(actiu);
    return map;
  }

  MealPlanTableCompanion toCompanion(bool nullToAbsent) {
    return MealPlanTableCompanion(
      id: Value(id),
      startDate: Value(startDate),
      durationDays: Value(durationDays),
      householdServings: Value(householdServings),
      actiu: Value(actiu),
    );
  }

  factory MealPlanTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPlanTableData(
      id: serializer.fromJson<int>(json['id']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      durationDays: serializer.fromJson<int>(json['durationDays']),
      householdServings: serializer.fromJson<int>(json['householdServings']),
      actiu: serializer.fromJson<bool>(json['actiu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startDate': serializer.toJson<DateTime>(startDate),
      'durationDays': serializer.toJson<int>(durationDays),
      'householdServings': serializer.toJson<int>(householdServings),
      'actiu': serializer.toJson<bool>(actiu),
    };
  }

  MealPlanTableData copyWith(
          {int? id,
          DateTime? startDate,
          int? durationDays,
          int? householdServings,
          bool? actiu}) =>
      MealPlanTableData(
        id: id ?? this.id,
        startDate: startDate ?? this.startDate,
        durationDays: durationDays ?? this.durationDays,
        householdServings: householdServings ?? this.householdServings,
        actiu: actiu ?? this.actiu,
      );
  MealPlanTableData copyWithCompanion(MealPlanTableCompanion data) {
    return MealPlanTableData(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      durationDays: data.durationDays.present
          ? data.durationDays.value
          : this.durationDays,
      householdServings: data.householdServings.present
          ? data.householdServings.value
          : this.householdServings,
      actiu: data.actiu.present ? data.actiu.value : this.actiu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPlanTableData(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('durationDays: $durationDays, ')
          ..write('householdServings: $householdServings, ')
          ..write('actiu: $actiu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, startDate, durationDays, householdServings, actiu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPlanTableData &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.durationDays == this.durationDays &&
          other.householdServings == this.householdServings &&
          other.actiu == this.actiu);
}

class MealPlanTableCompanion extends UpdateCompanion<MealPlanTableData> {
  final Value<int> id;
  final Value<DateTime> startDate;
  final Value<int> durationDays;
  final Value<int> householdServings;
  final Value<bool> actiu;
  const MealPlanTableCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.durationDays = const Value.absent(),
    this.householdServings = const Value.absent(),
    this.actiu = const Value.absent(),
  });
  MealPlanTableCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startDate,
    required int durationDays,
    required int householdServings,
    this.actiu = const Value.absent(),
  })  : startDate = Value(startDate),
        durationDays = Value(durationDays),
        householdServings = Value(householdServings);
  static Insertable<MealPlanTableData> custom({
    Expression<int>? id,
    Expression<DateTime>? startDate,
    Expression<int>? durationDays,
    Expression<int>? householdServings,
    Expression<bool>? actiu,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (durationDays != null) 'duration_days': durationDays,
      if (householdServings != null) 'household_servings': householdServings,
      if (actiu != null) 'actiu': actiu,
    });
  }

  MealPlanTableCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? startDate,
      Value<int>? durationDays,
      Value<int>? householdServings,
      Value<bool>? actiu}) {
    return MealPlanTableCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      durationDays: durationDays ?? this.durationDays,
      householdServings: householdServings ?? this.householdServings,
      actiu: actiu ?? this.actiu,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (durationDays.present) {
      map['duration_days'] = Variable<int>(durationDays.value);
    }
    if (householdServings.present) {
      map['household_servings'] = Variable<int>(householdServings.value);
    }
    if (actiu.present) {
      map['actiu'] = Variable<bool>(actiu.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPlanTableCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('durationDays: $durationDays, ')
          ..write('householdServings: $householdServings, ')
          ..write('actiu: $actiu')
          ..write(')'))
        .toString();
  }
}

class $MealSlotTableTable extends MealSlotTable
    with TableInfo<$MealSlotTableTable, MealSlotTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealSlotTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _mealPlanIdMeta =
      const VerificationMeta('mealPlanId');
  @override
  late final GeneratedColumn<int> mealPlanId = GeneratedColumn<int>(
      'meal_plan_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES meal_plan (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [id, mealPlanId, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_slot';
  @override
  VerificationContext validateIntegrity(Insertable<MealSlotTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meal_plan_id')) {
      context.handle(
          _mealPlanIdMeta,
          mealPlanId.isAcceptableOrUnknown(
              data['meal_plan_id']!, _mealPlanIdMeta));
    } else if (isInserting) {
      context.missing(_mealPlanIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealSlotTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealSlotTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      mealPlanId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}meal_plan_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $MealSlotTableTable createAlias(String alias) {
    return $MealSlotTableTable(attachedDatabase, alias);
  }
}

class MealSlotTableData extends DataClass
    implements Insertable<MealSlotTableData> {
  final int id;
  final int mealPlanId;
  final String name;
  final int sortOrder;
  const MealSlotTableData(
      {required this.id,
      required this.mealPlanId,
      required this.name,
      required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meal_plan_id'] = Variable<int>(mealPlanId);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  MealSlotTableCompanion toCompanion(bool nullToAbsent) {
    return MealSlotTableCompanion(
      id: Value(id),
      mealPlanId: Value(mealPlanId),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory MealSlotTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealSlotTableData(
      id: serializer.fromJson<int>(json['id']),
      mealPlanId: serializer.fromJson<int>(json['mealPlanId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mealPlanId': serializer.toJson<int>(mealPlanId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  MealSlotTableData copyWith(
          {int? id, int? mealPlanId, String? name, int? sortOrder}) =>
      MealSlotTableData(
        id: id ?? this.id,
        mealPlanId: mealPlanId ?? this.mealPlanId,
        name: name ?? this.name,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  MealSlotTableData copyWithCompanion(MealSlotTableCompanion data) {
    return MealSlotTableData(
      id: data.id.present ? data.id.value : this.id,
      mealPlanId:
          data.mealPlanId.present ? data.mealPlanId.value : this.mealPlanId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealSlotTableData(')
          ..write('id: $id, ')
          ..write('mealPlanId: $mealPlanId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, mealPlanId, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealSlotTableData &&
          other.id == this.id &&
          other.mealPlanId == this.mealPlanId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class MealSlotTableCompanion extends UpdateCompanion<MealSlotTableData> {
  final Value<int> id;
  final Value<int> mealPlanId;
  final Value<String> name;
  final Value<int> sortOrder;
  const MealSlotTableCompanion({
    this.id = const Value.absent(),
    this.mealPlanId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  MealSlotTableCompanion.insert({
    this.id = const Value.absent(),
    required int mealPlanId,
    required String name,
    this.sortOrder = const Value.absent(),
  })  : mealPlanId = Value(mealPlanId),
        name = Value(name);
  static Insertable<MealSlotTableData> custom({
    Expression<int>? id,
    Expression<int>? mealPlanId,
    Expression<String>? name,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mealPlanId != null) 'meal_plan_id': mealPlanId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  MealSlotTableCompanion copyWith(
      {Value<int>? id,
      Value<int>? mealPlanId,
      Value<String>? name,
      Value<int>? sortOrder}) {
    return MealSlotTableCompanion(
      id: id ?? this.id,
      mealPlanId: mealPlanId ?? this.mealPlanId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mealPlanId.present) {
      map['meal_plan_id'] = Variable<int>(mealPlanId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealSlotTableCompanion(')
          ..write('id: $id, ')
          ..write('mealPlanId: $mealPlanId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $PlannedMealTableTable extends PlannedMealTable
    with TableInfo<$PlannedMealTableTable, PlannedMealTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannedMealTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _mealPlanIdMeta =
      const VerificationMeta('mealPlanId');
  @override
  late final GeneratedColumn<int> mealPlanId = GeneratedColumn<int>(
      'meal_plan_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES meal_plan (id)'));
  static const VerificationMeta _mealSlotIdMeta =
      const VerificationMeta('mealSlotId');
  @override
  late final GeneratedColumn<int> mealSlotId = GeneratedColumn<int>(
      'meal_slot_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES meal_slot (id)'));
  static const VerificationMeta _dayIndexMeta =
      const VerificationMeta('dayIndex');
  @override
  late final GeneratedColumn<int> dayIndex = GeneratedColumn<int>(
      'day_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dishIdMeta = const VerificationMeta('dishId');
  @override
  late final GeneratedColumn<int> dishId = GeneratedColumn<int>(
      'dish_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES dish (id)'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, mealPlanId, mealSlotId, dayIndex, dishId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planned_meal';
  @override
  VerificationContext validateIntegrity(
      Insertable<PlannedMealTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('meal_plan_id')) {
      context.handle(
          _mealPlanIdMeta,
          mealPlanId.isAcceptableOrUnknown(
              data['meal_plan_id']!, _mealPlanIdMeta));
    } else if (isInserting) {
      context.missing(_mealPlanIdMeta);
    }
    if (data.containsKey('meal_slot_id')) {
      context.handle(
          _mealSlotIdMeta,
          mealSlotId.isAcceptableOrUnknown(
              data['meal_slot_id']!, _mealSlotIdMeta));
    } else if (isInserting) {
      context.missing(_mealSlotIdMeta);
    }
    if (data.containsKey('day_index')) {
      context.handle(_dayIndexMeta,
          dayIndex.isAcceptableOrUnknown(data['day_index']!, _dayIndexMeta));
    } else if (isInserting) {
      context.missing(_dayIndexMeta);
    }
    if (data.containsKey('dish_id')) {
      context.handle(_dishIdMeta,
          dishId.isAcceptableOrUnknown(data['dish_id']!, _dishIdMeta));
    } else if (isInserting) {
      context.missing(_dishIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {mealSlotId, dayIndex},
      ];
  @override
  PlannedMealTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannedMealTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      mealPlanId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}meal_plan_id'])!,
      mealSlotId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}meal_slot_id'])!,
      dayIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_index'])!,
      dishId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dish_id'])!,
    );
  }

  @override
  $PlannedMealTableTable createAlias(String alias) {
    return $PlannedMealTableTable(attachedDatabase, alias);
  }
}

class PlannedMealTableData extends DataClass
    implements Insertable<PlannedMealTableData> {
  final int id;
  final int mealPlanId;
  final int mealSlotId;
  final int dayIndex;
  final int dishId;
  const PlannedMealTableData(
      {required this.id,
      required this.mealPlanId,
      required this.mealSlotId,
      required this.dayIndex,
      required this.dishId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['meal_plan_id'] = Variable<int>(mealPlanId);
    map['meal_slot_id'] = Variable<int>(mealSlotId);
    map['day_index'] = Variable<int>(dayIndex);
    map['dish_id'] = Variable<int>(dishId);
    return map;
  }

  PlannedMealTableCompanion toCompanion(bool nullToAbsent) {
    return PlannedMealTableCompanion(
      id: Value(id),
      mealPlanId: Value(mealPlanId),
      mealSlotId: Value(mealSlotId),
      dayIndex: Value(dayIndex),
      dishId: Value(dishId),
    );
  }

  factory PlannedMealTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannedMealTableData(
      id: serializer.fromJson<int>(json['id']),
      mealPlanId: serializer.fromJson<int>(json['mealPlanId']),
      mealSlotId: serializer.fromJson<int>(json['mealSlotId']),
      dayIndex: serializer.fromJson<int>(json['dayIndex']),
      dishId: serializer.fromJson<int>(json['dishId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mealPlanId': serializer.toJson<int>(mealPlanId),
      'mealSlotId': serializer.toJson<int>(mealSlotId),
      'dayIndex': serializer.toJson<int>(dayIndex),
      'dishId': serializer.toJson<int>(dishId),
    };
  }

  PlannedMealTableData copyWith(
          {int? id,
          int? mealPlanId,
          int? mealSlotId,
          int? dayIndex,
          int? dishId}) =>
      PlannedMealTableData(
        id: id ?? this.id,
        mealPlanId: mealPlanId ?? this.mealPlanId,
        mealSlotId: mealSlotId ?? this.mealSlotId,
        dayIndex: dayIndex ?? this.dayIndex,
        dishId: dishId ?? this.dishId,
      );
  PlannedMealTableData copyWithCompanion(PlannedMealTableCompanion data) {
    return PlannedMealTableData(
      id: data.id.present ? data.id.value : this.id,
      mealPlanId:
          data.mealPlanId.present ? data.mealPlanId.value : this.mealPlanId,
      mealSlotId:
          data.mealSlotId.present ? data.mealSlotId.value : this.mealSlotId,
      dayIndex: data.dayIndex.present ? data.dayIndex.value : this.dayIndex,
      dishId: data.dishId.present ? data.dishId.value : this.dishId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannedMealTableData(')
          ..write('id: $id, ')
          ..write('mealPlanId: $mealPlanId, ')
          ..write('mealSlotId: $mealSlotId, ')
          ..write('dayIndex: $dayIndex, ')
          ..write('dishId: $dishId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, mealPlanId, mealSlotId, dayIndex, dishId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannedMealTableData &&
          other.id == this.id &&
          other.mealPlanId == this.mealPlanId &&
          other.mealSlotId == this.mealSlotId &&
          other.dayIndex == this.dayIndex &&
          other.dishId == this.dishId);
}

class PlannedMealTableCompanion extends UpdateCompanion<PlannedMealTableData> {
  final Value<int> id;
  final Value<int> mealPlanId;
  final Value<int> mealSlotId;
  final Value<int> dayIndex;
  final Value<int> dishId;
  const PlannedMealTableCompanion({
    this.id = const Value.absent(),
    this.mealPlanId = const Value.absent(),
    this.mealSlotId = const Value.absent(),
    this.dayIndex = const Value.absent(),
    this.dishId = const Value.absent(),
  });
  PlannedMealTableCompanion.insert({
    this.id = const Value.absent(),
    required int mealPlanId,
    required int mealSlotId,
    required int dayIndex,
    required int dishId,
  })  : mealPlanId = Value(mealPlanId),
        mealSlotId = Value(mealSlotId),
        dayIndex = Value(dayIndex),
        dishId = Value(dishId);
  static Insertable<PlannedMealTableData> custom({
    Expression<int>? id,
    Expression<int>? mealPlanId,
    Expression<int>? mealSlotId,
    Expression<int>? dayIndex,
    Expression<int>? dishId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mealPlanId != null) 'meal_plan_id': mealPlanId,
      if (mealSlotId != null) 'meal_slot_id': mealSlotId,
      if (dayIndex != null) 'day_index': dayIndex,
      if (dishId != null) 'dish_id': dishId,
    });
  }

  PlannedMealTableCompanion copyWith(
      {Value<int>? id,
      Value<int>? mealPlanId,
      Value<int>? mealSlotId,
      Value<int>? dayIndex,
      Value<int>? dishId}) {
    return PlannedMealTableCompanion(
      id: id ?? this.id,
      mealPlanId: mealPlanId ?? this.mealPlanId,
      mealSlotId: mealSlotId ?? this.mealSlotId,
      dayIndex: dayIndex ?? this.dayIndex,
      dishId: dishId ?? this.dishId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mealPlanId.present) {
      map['meal_plan_id'] = Variable<int>(mealPlanId.value);
    }
    if (mealSlotId.present) {
      map['meal_slot_id'] = Variable<int>(mealSlotId.value);
    }
    if (dayIndex.present) {
      map['day_index'] = Variable<int>(dayIndex.value);
    }
    if (dishId.present) {
      map['dish_id'] = Variable<int>(dishId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannedMealTableCompanion(')
          ..write('id: $id, ')
          ..write('mealPlanId: $mealPlanId, ')
          ..write('mealSlotId: $mealSlotId, ')
          ..write('dayIndex: $dayIndex, ')
          ..write('dishId: $dishId')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDriftDatabase extends GeneratedDatabase {
  _$AppDriftDatabase(QueryExecutor e) : super(e);
  $AppDriftDatabaseManager get managers => $AppDriftDatabaseManager(this);
  late final $SupermarketTableTable supermarketTable =
      $SupermarketTableTable(this);
  late final $ProductFamilyTableTable productFamilyTable =
      $ProductFamilyTableTable(this);
  late final $ProductItemTableTable productItemTable =
      $ProductItemTableTable(this);
  late final $CatalogProductTableTable catalogProductTable =
      $CatalogProductTableTable(this);
  late final $PriceRecordTableTable priceRecordTable =
      $PriceRecordTableTable(this);
  late final $ShoppingListTableTable shoppingListTable =
      $ShoppingListTableTable(this);
  late final $ExternalStoreMappingTableTable externalStoreMappingTable =
      $ExternalStoreMappingTableTable(this);
  late final $ExternalPriceObservationTableTable externalPriceObservationTable =
      $ExternalPriceObservationTableTable(this);
  late final $DishTableTable dishTable = $DishTableTable(this);
  late final $DishIngredientTableTable dishIngredientTable =
      $DishIngredientTableTable(this);
  late final $MealPlanTableTable mealPlanTable = $MealPlanTableTable(this);
  late final $MealSlotTableTable mealSlotTable = $MealSlotTableTable(this);
  late final $PlannedMealTableTable plannedMealTable =
      $PlannedMealTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        supermarketTable,
        productFamilyTable,
        productItemTable,
        catalogProductTable,
        priceRecordTable,
        shoppingListTable,
        externalStoreMappingTable,
        externalPriceObservationTable,
        dishTable,
        dishIngredientTable,
        mealPlanTable,
        mealSlotTable,
        plannedMealTable
      ];
}

typedef $$SupermarketTableTableCreateCompanionBuilder
    = SupermarketTableCompanion Function({
  Value<int> id,
  required String nom,
  Value<String?> adreca,
  Value<bool> actiu,
});
typedef $$SupermarketTableTableUpdateCompanionBuilder
    = SupermarketTableCompanion Function({
  Value<int> id,
  Value<String> nom,
  Value<String?> adreca,
  Value<bool> actiu,
});

final class $$SupermarketTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $SupermarketTableTable, SupermarketTableData> {
  $$SupermarketTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductItemTableTable, List<ProductItemTableData>>
      _productItemTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.productItemTable,
              aliasName: 'supermarket__id__product_item__supermarket_id');

  $$ProductItemTableTableProcessedTableManager get productItemTableRefs {
    final manager = $$ProductItemTableTableTableManager(
            $_db, $_db.productItemTable)
        .filter((f) => f.supermarketId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_productItemTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PriceRecordTableTable, List<PriceRecordTableData>>
      _priceRecordTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.priceRecordTable,
              aliasName: 'supermarket__id__price_record__supermarket_id');

  $$PriceRecordTableTableProcessedTableManager get priceRecordTableRefs {
    final manager = $$PriceRecordTableTableTableManager(
            $_db, $_db.priceRecordTable)
        .filter((f) => f.supermarketId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_priceRecordTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ExternalStoreMappingTableTable,
      List<ExternalStoreMappingTableData>> _externalStoreMappingTableRefsTable(
          _$AppDriftDatabase db) =>
      MultiTypedResultKey.fromTable(db.externalStoreMappingTable,
          aliasName: 'supermarket__id__external_store_mapping__supermarket_id');

  $$ExternalStoreMappingTableTableProcessedTableManager
      get externalStoreMappingTableRefs {
    final manager = $$ExternalStoreMappingTableTableTableManager(
            $_db, $_db.externalStoreMappingTable)
        .filter((f) => f.supermarketId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult
        .readTableOrNull(_externalStoreMappingTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SupermarketTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $SupermarketTableTable> {
  $$SupermarketTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get adreca => $composableBuilder(
      column: $table.adreca, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnFilters(column));

  Expression<bool> productItemTableRefs(
      Expression<bool> Function($$ProductItemTableTableFilterComposer f) f) {
    final $$ProductItemTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.productItemTable,
        getReferencedColumn: (t) => t.supermarketId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductItemTableTableFilterComposer(
              $db: $db,
              $table: $db.productItemTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> priceRecordTableRefs(
      Expression<bool> Function($$PriceRecordTableTableFilterComposer f) f) {
    final $$PriceRecordTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.priceRecordTable,
        getReferencedColumn: (t) => t.supermarketId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PriceRecordTableTableFilterComposer(
              $db: $db,
              $table: $db.priceRecordTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> externalStoreMappingTableRefs(
      Expression<bool> Function(
              $$ExternalStoreMappingTableTableFilterComposer f)
          f) {
    final $$ExternalStoreMappingTableTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.externalStoreMappingTable,
            getReferencedColumn: (t) => t.supermarketId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ExternalStoreMappingTableTableFilterComposer(
                  $db: $db,
                  $table: $db.externalStoreMappingTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$SupermarketTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $SupermarketTableTable> {
  $$SupermarketTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get adreca => $composableBuilder(
      column: $table.adreca, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnOrderings(column));
}

class $$SupermarketTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $SupermarketTableTable> {
  $$SupermarketTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get adreca =>
      $composableBuilder(column: $table.adreca, builder: (column) => column);

  GeneratedColumn<bool> get actiu =>
      $composableBuilder(column: $table.actiu, builder: (column) => column);

  Expression<T> productItemTableRefs<T extends Object>(
      Expression<T> Function($$ProductItemTableTableAnnotationComposer a) f) {
    final $$ProductItemTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.productItemTable,
        getReferencedColumn: (t) => t.supermarketId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductItemTableTableAnnotationComposer(
              $db: $db,
              $table: $db.productItemTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> priceRecordTableRefs<T extends Object>(
      Expression<T> Function($$PriceRecordTableTableAnnotationComposer a) f) {
    final $$PriceRecordTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.priceRecordTable,
        getReferencedColumn: (t) => t.supermarketId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PriceRecordTableTableAnnotationComposer(
              $db: $db,
              $table: $db.priceRecordTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> externalStoreMappingTableRefs<T extends Object>(
      Expression<T> Function(
              $$ExternalStoreMappingTableTableAnnotationComposer a)
          f) {
    final $$ExternalStoreMappingTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.externalStoreMappingTable,
            getReferencedColumn: (t) => t.supermarketId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ExternalStoreMappingTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.externalStoreMappingTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$SupermarketTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $SupermarketTableTable,
    SupermarketTableData,
    $$SupermarketTableTableFilterComposer,
    $$SupermarketTableTableOrderingComposer,
    $$SupermarketTableTableAnnotationComposer,
    $$SupermarketTableTableCreateCompanionBuilder,
    $$SupermarketTableTableUpdateCompanionBuilder,
    (SupermarketTableData, $$SupermarketTableTableReferences),
    SupermarketTableData,
    PrefetchHooks Function(
        {bool productItemTableRefs,
        bool priceRecordTableRefs,
        bool externalStoreMappingTableRefs})> {
  $$SupermarketTableTableTableManager(
      _$AppDriftDatabase db, $SupermarketTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupermarketTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupermarketTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupermarketTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<String?> adreca = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
          }) =>
              SupermarketTableCompanion(
            id: id,
            nom: nom,
            adreca: adreca,
            actiu: actiu,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nom,
            Value<String?> adreca = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
          }) =>
              SupermarketTableCompanion.insert(
            id: id,
            nom: nom,
            adreca: adreca,
            actiu: actiu,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SupermarketTableTable, SupermarketTableData>(
                        table),
                    $$SupermarketTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {productItemTableRefs = false,
              priceRecordTableRefs = false,
              externalStoreMappingTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (productItemTableRefs) db.productItemTable,
                if (priceRecordTableRefs) db.priceRecordTable,
                if (externalStoreMappingTableRefs) db.externalStoreMappingTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productItemTableRefs)
                    await $_getPrefetchedDataByColumns<
                            SupermarketTableData,
                            $SupermarketTableTable,
                            ProductItemTableData,
                            $ProductItemTableTable>(
                        currentTable: table,
                        referencedTable: $$SupermarketTableTableReferences
                            ._productItemTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SupermarketTableTableReferences(db, table, p0)
                                .productItemTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'supermarket_id',
                        typedResults: items),
                  if (priceRecordTableRefs)
                    await $_getPrefetchedDataByColumns<
                            SupermarketTableData,
                            $SupermarketTableTable,
                            PriceRecordTableData,
                            $PriceRecordTableTable>(
                        currentTable: table,
                        referencedTable: $$SupermarketTableTableReferences
                            ._priceRecordTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SupermarketTableTableReferences(db, table, p0)
                                .priceRecordTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'supermarket_id',
                        typedResults: items),
                  if (externalStoreMappingTableRefs)
                    await $_getPrefetchedDataByColumns<
                            SupermarketTableData,
                            $SupermarketTableTable,
                            ExternalStoreMappingTableData,
                            $ExternalStoreMappingTableTable>(
                        currentTable: table,
                        referencedTable: $$SupermarketTableTableReferences
                            ._externalStoreMappingTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SupermarketTableTableReferences(db, table, p0)
                                .externalStoreMappingTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'supermarket_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SupermarketTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $SupermarketTableTable,
    SupermarketTableData,
    $$SupermarketTableTableFilterComposer,
    $$SupermarketTableTableOrderingComposer,
    $$SupermarketTableTableAnnotationComposer,
    $$SupermarketTableTableCreateCompanionBuilder,
    $$SupermarketTableTableUpdateCompanionBuilder,
    (SupermarketTableData, $$SupermarketTableTableReferences),
    SupermarketTableData,
    PrefetchHooks Function(
        {bool productItemTableRefs,
        bool priceRecordTableRefs,
        bool externalStoreMappingTableRefs})>;
typedef $$ProductFamilyTableTableCreateCompanionBuilder
    = ProductFamilyTableCompanion Function({
  Value<int> id,
  required String nom,
  Value<bool> actiu,
  Value<String?> shoppingUnit,
  Value<String?> purchaseMode,
});
typedef $$ProductFamilyTableTableUpdateCompanionBuilder
    = ProductFamilyTableCompanion Function({
  Value<int> id,
  Value<String> nom,
  Value<bool> actiu,
  Value<String?> shoppingUnit,
  Value<String?> purchaseMode,
});

final class $$ProductFamilyTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $ProductFamilyTableTable, ProductFamilyTableData> {
  $$ProductFamilyTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductItemTableTable, List<ProductItemTableData>>
      _productItemTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.productItemTable,
              aliasName: 'product_family__id__product_item__product_family_id');

  $$ProductItemTableTableProcessedTableManager get productItemTableRefs {
    final manager =
        $$ProductItemTableTableTableManager($_db, $_db.productItemTable).filter(
            (f) => f.productFamilyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_productItemTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CatalogProductTableTable,
      List<CatalogProductTableData>> _catalogProductTableRefsTable(
          _$AppDriftDatabase db) =>
      MultiTypedResultKey.fromTable(db.catalogProductTable,
          aliasName: 'product_family__id__catalog_product__product_family_id');

  $$CatalogProductTableTableProcessedTableManager get catalogProductTableRefs {
    final manager = $$CatalogProductTableTableTableManager(
            $_db, $_db.catalogProductTable)
        .filter(
            (f) => f.productFamilyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_catalogProductTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ShoppingListTableTable,
      List<ShoppingListTableData>> _shoppingListTableRefsTable(
          _$AppDriftDatabase db) =>
      MultiTypedResultKey.fromTable(db.shoppingListTable,
          aliasName: 'product_family__id__shopping_list__product_family_id');

  $$ShoppingListTableTableProcessedTableManager get shoppingListTableRefs {
    final manager = $$ShoppingListTableTableTableManager(
            $_db, $_db.shoppingListTable)
        .filter(
            (f) => f.productFamilyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_shoppingListTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DishIngredientTableTable,
      List<DishIngredientTableData>> _dishIngredientTableRefsTable(
          _$AppDriftDatabase db) =>
      MultiTypedResultKey.fromTable(db.dishIngredientTable,
          aliasName: 'product_family__id__dish_ingredient__product_family_id');

  $$DishIngredientTableTableProcessedTableManager get dishIngredientTableRefs {
    final manager = $$DishIngredientTableTableTableManager(
            $_db, $_db.dishIngredientTable)
        .filter(
            (f) => f.productFamilyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_dishIngredientTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ProductFamilyTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $ProductFamilyTableTable> {
  $$ProductFamilyTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get shoppingUnit => $composableBuilder(
      column: $table.shoppingUnit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purchaseMode => $composableBuilder(
      column: $table.purchaseMode, builder: (column) => ColumnFilters(column));

  Expression<bool> productItemTableRefs(
      Expression<bool> Function($$ProductItemTableTableFilterComposer f) f) {
    final $$ProductItemTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.productItemTable,
        getReferencedColumn: (t) => t.productFamilyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductItemTableTableFilterComposer(
              $db: $db,
              $table: $db.productItemTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> catalogProductTableRefs(
      Expression<bool> Function($$CatalogProductTableTableFilterComposer f) f) {
    final $$CatalogProductTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.catalogProductTable,
        getReferencedColumn: (t) => t.productFamilyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CatalogProductTableTableFilterComposer(
              $db: $db,
              $table: $db.catalogProductTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> shoppingListTableRefs(
      Expression<bool> Function($$ShoppingListTableTableFilterComposer f) f) {
    final $$ShoppingListTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shoppingListTable,
        getReferencedColumn: (t) => t.productFamilyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShoppingListTableTableFilterComposer(
              $db: $db,
              $table: $db.shoppingListTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> dishIngredientTableRefs(
      Expression<bool> Function($$DishIngredientTableTableFilterComposer f) f) {
    final $$DishIngredientTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dishIngredientTable,
        getReferencedColumn: (t) => t.productFamilyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishIngredientTableTableFilterComposer(
              $db: $db,
              $table: $db.dishIngredientTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProductFamilyTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $ProductFamilyTableTable> {
  $$ProductFamilyTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get shoppingUnit => $composableBuilder(
      column: $table.shoppingUnit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purchaseMode => $composableBuilder(
      column: $table.purchaseMode,
      builder: (column) => ColumnOrderings(column));
}

class $$ProductFamilyTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $ProductFamilyTableTable> {
  $$ProductFamilyTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<bool> get actiu =>
      $composableBuilder(column: $table.actiu, builder: (column) => column);

  GeneratedColumn<String> get shoppingUnit => $composableBuilder(
      column: $table.shoppingUnit, builder: (column) => column);

  GeneratedColumn<String> get purchaseMode => $composableBuilder(
      column: $table.purchaseMode, builder: (column) => column);

  Expression<T> productItemTableRefs<T extends Object>(
      Expression<T> Function($$ProductItemTableTableAnnotationComposer a) f) {
    final $$ProductItemTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.productItemTable,
        getReferencedColumn: (t) => t.productFamilyId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductItemTableTableAnnotationComposer(
              $db: $db,
              $table: $db.productItemTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> catalogProductTableRefs<T extends Object>(
      Expression<T> Function($$CatalogProductTableTableAnnotationComposer a)
          f) {
    final $$CatalogProductTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.catalogProductTable,
            getReferencedColumn: (t) => t.productFamilyId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CatalogProductTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.catalogProductTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> shoppingListTableRefs<T extends Object>(
      Expression<T> Function($$ShoppingListTableTableAnnotationComposer a) f) {
    final $$ShoppingListTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.shoppingListTable,
            getReferencedColumn: (t) => t.productFamilyId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ShoppingListTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.shoppingListTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> dishIngredientTableRefs<T extends Object>(
      Expression<T> Function($$DishIngredientTableTableAnnotationComposer a)
          f) {
    final $$DishIngredientTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.dishIngredientTable,
            getReferencedColumn: (t) => t.productFamilyId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$DishIngredientTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.dishIngredientTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$ProductFamilyTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $ProductFamilyTableTable,
    ProductFamilyTableData,
    $$ProductFamilyTableTableFilterComposer,
    $$ProductFamilyTableTableOrderingComposer,
    $$ProductFamilyTableTableAnnotationComposer,
    $$ProductFamilyTableTableCreateCompanionBuilder,
    $$ProductFamilyTableTableUpdateCompanionBuilder,
    (ProductFamilyTableData, $$ProductFamilyTableTableReferences),
    ProductFamilyTableData,
    PrefetchHooks Function(
        {bool productItemTableRefs,
        bool catalogProductTableRefs,
        bool shoppingListTableRefs,
        bool dishIngredientTableRefs})> {
  $$ProductFamilyTableTableTableManager(
      _$AppDriftDatabase db, $ProductFamilyTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductFamilyTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductFamilyTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductFamilyTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
            Value<String?> shoppingUnit = const Value.absent(),
            Value<String?> purchaseMode = const Value.absent(),
          }) =>
              ProductFamilyTableCompanion(
            id: id,
            nom: nom,
            actiu: actiu,
            shoppingUnit: shoppingUnit,
            purchaseMode: purchaseMode,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nom,
            Value<bool> actiu = const Value.absent(),
            Value<String?> shoppingUnit = const Value.absent(),
            Value<String?> purchaseMode = const Value.absent(),
          }) =>
              ProductFamilyTableCompanion.insert(
            id: id,
            nom: nom,
            actiu: actiu,
            shoppingUnit: shoppingUnit,
            purchaseMode: purchaseMode,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProductFamilyTableTable,
                        ProductFamilyTableData>(table),
                    $$ProductFamilyTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {productItemTableRefs = false,
              catalogProductTableRefs = false,
              shoppingListTableRefs = false,
              dishIngredientTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (productItemTableRefs) db.productItemTable,
                if (catalogProductTableRefs) db.catalogProductTable,
                if (shoppingListTableRefs) db.shoppingListTable,
                if (dishIngredientTableRefs) db.dishIngredientTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productItemTableRefs)
                    await $_getPrefetchedDataByColumns<
                            ProductFamilyTableData,
                            $ProductFamilyTableTable,
                            ProductItemTableData,
                            $ProductItemTableTable>(
                        currentTable: table,
                        referencedTable: $$ProductFamilyTableTableReferences
                            ._productItemTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductFamilyTableTableReferences(db, table, p0)
                                .productItemTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'product_family_id',
                        typedResults: items),
                  if (catalogProductTableRefs)
                    await $_getPrefetchedDataByColumns<
                            ProductFamilyTableData,
                            $ProductFamilyTableTable,
                            CatalogProductTableData,
                            $CatalogProductTableTable>(
                        currentTable: table,
                        referencedTable: $$ProductFamilyTableTableReferences
                            ._catalogProductTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductFamilyTableTableReferences(db, table, p0)
                                .catalogProductTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'product_family_id',
                        typedResults: items),
                  if (shoppingListTableRefs)
                    await $_getPrefetchedDataByColumns<
                            ProductFamilyTableData,
                            $ProductFamilyTableTable,
                            ShoppingListTableData,
                            $ShoppingListTableTable>(
                        currentTable: table,
                        referencedTable: $$ProductFamilyTableTableReferences
                            ._shoppingListTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductFamilyTableTableReferences(db, table, p0)
                                .shoppingListTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'product_family_id',
                        typedResults: items),
                  if (dishIngredientTableRefs)
                    await $_getPrefetchedDataByColumns<
                            ProductFamilyTableData,
                            $ProductFamilyTableTable,
                            DishIngredientTableData,
                            $DishIngredientTableTable>(
                        currentTable: table,
                        referencedTable: $$ProductFamilyTableTableReferences
                            ._dishIngredientTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductFamilyTableTableReferences(db, table, p0)
                                .dishIngredientTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'product_family_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ProductFamilyTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $ProductFamilyTableTable,
    ProductFamilyTableData,
    $$ProductFamilyTableTableFilterComposer,
    $$ProductFamilyTableTableOrderingComposer,
    $$ProductFamilyTableTableAnnotationComposer,
    $$ProductFamilyTableTableCreateCompanionBuilder,
    $$ProductFamilyTableTableUpdateCompanionBuilder,
    (ProductFamilyTableData, $$ProductFamilyTableTableReferences),
    ProductFamilyTableData,
    PrefetchHooks Function(
        {bool productItemTableRefs,
        bool catalogProductTableRefs,
        bool shoppingListTableRefs,
        bool dishIngredientTableRefs})>;
typedef $$ProductItemTableTableCreateCompanionBuilder
    = ProductItemTableCompanion Function({
  Value<int> id,
  required String nom,
  Value<bool> actiu,
  required int productFamilyId,
  required int supermarketId,
  required double price,
  required double quantity,
  required String unitType,
  required double pricePerQuantity,
  Value<double?> packageQuantityAmount,
  Value<String?> packageQuantityUnit,
  Value<String?> normalizedMeasurementUnit,
  Value<DateTime> dateAdded,
  Value<bool> isCurrentPrice,
  Value<String?> barcode,
  Value<int?> externalObservationId,
});
typedef $$ProductItemTableTableUpdateCompanionBuilder
    = ProductItemTableCompanion Function({
  Value<int> id,
  Value<String> nom,
  Value<bool> actiu,
  Value<int> productFamilyId,
  Value<int> supermarketId,
  Value<double> price,
  Value<double> quantity,
  Value<String> unitType,
  Value<double> pricePerQuantity,
  Value<double?> packageQuantityAmount,
  Value<String?> packageQuantityUnit,
  Value<String?> normalizedMeasurementUnit,
  Value<DateTime> dateAdded,
  Value<bool> isCurrentPrice,
  Value<String?> barcode,
  Value<int?> externalObservationId,
});

final class $$ProductItemTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $ProductItemTableTable, ProductItemTableData> {
  $$ProductItemTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ProductFamilyTableTable _productFamilyIdTable(
          _$AppDriftDatabase db) =>
      db.productFamilyTable
          .createAlias('product_item__product_family_id__product_family__id');

  $$ProductFamilyTableTableProcessedTableManager get productFamilyId {
    final $_column = $_itemColumn<int>('product_family_id')!;

    final manager =
        $$ProductFamilyTableTableTableManager($_db, $_db.productFamilyTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productFamilyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SupermarketTableTable _supermarketIdTable(_$AppDriftDatabase db) =>
      db.supermarketTable
          .createAlias('product_item__supermarket_id__supermarket__id');

  $$SupermarketTableTableProcessedTableManager get supermarketId {
    final $_column = $_itemColumn<int>('supermarket_id')!;

    final manager =
        $$SupermarketTableTableTableManager($_db, $_db.supermarketTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_supermarketIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ShoppingListTableTable,
      List<ShoppingListTableData>> _shoppingListTableRefsTable(
          _$AppDriftDatabase db) =>
      MultiTypedResultKey.fromTable(db.shoppingListTable,
          aliasName: 'product_item__id__shopping_list__product_item_id');

  $$ShoppingListTableTableProcessedTableManager get shoppingListTableRefs {
    final manager = $$ShoppingListTableTableTableManager(
            $_db, $_db.shoppingListTable)
        .filter((f) => f.productItemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_shoppingListTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ProductItemTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $ProductItemTableTable> {
  $$ProductItemTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitType => $composableBuilder(
      column: $table.unitType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get pricePerQuantity => $composableBuilder(
      column: $table.pricePerQuantity,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get packageQuantityAmount => $composableBuilder(
      column: $table.packageQuantityAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get packageQuantityUnit => $composableBuilder(
      column: $table.packageQuantityUnit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get normalizedMeasurementUnit => $composableBuilder(
      column: $table.normalizedMeasurementUnit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateAdded => $composableBuilder(
      column: $table.dateAdded, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCurrentPrice => $composableBuilder(
      column: $table.isCurrentPrice,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get externalObservationId => $composableBuilder(
      column: $table.externalObservationId,
      builder: (column) => ColumnFilters(column));

  $$ProductFamilyTableTableFilterComposer get productFamilyId {
    final $$ProductFamilyTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableFilterComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SupermarketTableTableFilterComposer get supermarketId {
    final $$SupermarketTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableFilterComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> shoppingListTableRefs(
      Expression<bool> Function($$ShoppingListTableTableFilterComposer f) f) {
    final $$ShoppingListTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shoppingListTable,
        getReferencedColumn: (t) => t.productItemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShoppingListTableTableFilterComposer(
              $db: $db,
              $table: $db.shoppingListTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ProductItemTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $ProductItemTableTable> {
  $$ProductItemTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitType => $composableBuilder(
      column: $table.unitType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get pricePerQuantity => $composableBuilder(
      column: $table.pricePerQuantity,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get packageQuantityAmount => $composableBuilder(
      column: $table.packageQuantityAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get packageQuantityUnit => $composableBuilder(
      column: $table.packageQuantityUnit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get normalizedMeasurementUnit => $composableBuilder(
      column: $table.normalizedMeasurementUnit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateAdded => $composableBuilder(
      column: $table.dateAdded, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCurrentPrice => $composableBuilder(
      column: $table.isCurrentPrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get externalObservationId => $composableBuilder(
      column: $table.externalObservationId,
      builder: (column) => ColumnOrderings(column));

  $$ProductFamilyTableTableOrderingComposer get productFamilyId {
    final $$ProductFamilyTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableOrderingComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SupermarketTableTableOrderingComposer get supermarketId {
    final $$SupermarketTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableOrderingComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ProductItemTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $ProductItemTableTable> {
  $$ProductItemTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<bool> get actiu =>
      $composableBuilder(column: $table.actiu, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unitType =>
      $composableBuilder(column: $table.unitType, builder: (column) => column);

  GeneratedColumn<double> get pricePerQuantity => $composableBuilder(
      column: $table.pricePerQuantity, builder: (column) => column);

  GeneratedColumn<double> get packageQuantityAmount => $composableBuilder(
      column: $table.packageQuantityAmount, builder: (column) => column);

  GeneratedColumn<String> get packageQuantityUnit => $composableBuilder(
      column: $table.packageQuantityUnit, builder: (column) => column);

  GeneratedColumn<String> get normalizedMeasurementUnit => $composableBuilder(
      column: $table.normalizedMeasurementUnit, builder: (column) => column);

  GeneratedColumn<DateTime> get dateAdded =>
      $composableBuilder(column: $table.dateAdded, builder: (column) => column);

  GeneratedColumn<bool> get isCurrentPrice => $composableBuilder(
      column: $table.isCurrentPrice, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<int> get externalObservationId => $composableBuilder(
      column: $table.externalObservationId, builder: (column) => column);

  $$ProductFamilyTableTableAnnotationComposer get productFamilyId {
    final $$ProductFamilyTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.productFamilyId,
            referencedTable: $db.productFamilyTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ProductFamilyTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.productFamilyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$SupermarketTableTableAnnotationComposer get supermarketId {
    final $$SupermarketTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableAnnotationComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> shoppingListTableRefs<T extends Object>(
      Expression<T> Function($$ShoppingListTableTableAnnotationComposer a) f) {
    final $$ShoppingListTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.shoppingListTable,
            getReferencedColumn: (t) => t.productItemId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ShoppingListTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.shoppingListTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$ProductItemTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $ProductItemTableTable,
    ProductItemTableData,
    $$ProductItemTableTableFilterComposer,
    $$ProductItemTableTableOrderingComposer,
    $$ProductItemTableTableAnnotationComposer,
    $$ProductItemTableTableCreateCompanionBuilder,
    $$ProductItemTableTableUpdateCompanionBuilder,
    (ProductItemTableData, $$ProductItemTableTableReferences),
    ProductItemTableData,
    PrefetchHooks Function(
        {bool productFamilyId,
        bool supermarketId,
        bool shoppingListTableRefs})> {
  $$ProductItemTableTableTableManager(
      _$AppDriftDatabase db, $ProductItemTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductItemTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductItemTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductItemTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
            Value<int> productFamilyId = const Value.absent(),
            Value<int> supermarketId = const Value.absent(),
            Value<double> price = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<String> unitType = const Value.absent(),
            Value<double> pricePerQuantity = const Value.absent(),
            Value<double?> packageQuantityAmount = const Value.absent(),
            Value<String?> packageQuantityUnit = const Value.absent(),
            Value<String?> normalizedMeasurementUnit = const Value.absent(),
            Value<DateTime> dateAdded = const Value.absent(),
            Value<bool> isCurrentPrice = const Value.absent(),
            Value<String?> barcode = const Value.absent(),
            Value<int?> externalObservationId = const Value.absent(),
          }) =>
              ProductItemTableCompanion(
            id: id,
            nom: nom,
            actiu: actiu,
            productFamilyId: productFamilyId,
            supermarketId: supermarketId,
            price: price,
            quantity: quantity,
            unitType: unitType,
            pricePerQuantity: pricePerQuantity,
            packageQuantityAmount: packageQuantityAmount,
            packageQuantityUnit: packageQuantityUnit,
            normalizedMeasurementUnit: normalizedMeasurementUnit,
            dateAdded: dateAdded,
            isCurrentPrice: isCurrentPrice,
            barcode: barcode,
            externalObservationId: externalObservationId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nom,
            Value<bool> actiu = const Value.absent(),
            required int productFamilyId,
            required int supermarketId,
            required double price,
            required double quantity,
            required String unitType,
            required double pricePerQuantity,
            Value<double?> packageQuantityAmount = const Value.absent(),
            Value<String?> packageQuantityUnit = const Value.absent(),
            Value<String?> normalizedMeasurementUnit = const Value.absent(),
            Value<DateTime> dateAdded = const Value.absent(),
            Value<bool> isCurrentPrice = const Value.absent(),
            Value<String?> barcode = const Value.absent(),
            Value<int?> externalObservationId = const Value.absent(),
          }) =>
              ProductItemTableCompanion.insert(
            id: id,
            nom: nom,
            actiu: actiu,
            productFamilyId: productFamilyId,
            supermarketId: supermarketId,
            price: price,
            quantity: quantity,
            unitType: unitType,
            pricePerQuantity: pricePerQuantity,
            packageQuantityAmount: packageQuantityAmount,
            packageQuantityUnit: packageQuantityUnit,
            normalizedMeasurementUnit: normalizedMeasurementUnit,
            dateAdded: dateAdded,
            isCurrentPrice: isCurrentPrice,
            barcode: barcode,
            externalObservationId: externalObservationId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProductItemTableTable, ProductItemTableData>(
                        table),
                    $$ProductItemTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {productFamilyId = false,
              supermarketId = false,
              shoppingListTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shoppingListTableRefs) db.shoppingListTable
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (productFamilyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productFamilyId,
                    referencedTable: $$ProductItemTableTableReferences
                        ._productFamilyIdTable(db),
                    referencedColumn: $$ProductItemTableTableReferences
                        ._productFamilyIdTable(db)
                        .id,
                  ) as T;
                }
                if (supermarketId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.supermarketId,
                    referencedTable: $$ProductItemTableTableReferences
                        ._supermarketIdTable(db),
                    referencedColumn: $$ProductItemTableTableReferences
                        ._supermarketIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shoppingListTableRefs)
                    await $_getPrefetchedDataByColumns<
                            ProductItemTableData,
                            $ProductItemTableTable,
                            ShoppingListTableData,
                            $ShoppingListTableTable>(
                        currentTable: table,
                        referencedTable: $$ProductItemTableTableReferences
                            ._shoppingListTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ProductItemTableTableReferences(db, table, p0)
                                .shoppingListTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'product_item_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ProductItemTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $ProductItemTableTable,
    ProductItemTableData,
    $$ProductItemTableTableFilterComposer,
    $$ProductItemTableTableOrderingComposer,
    $$ProductItemTableTableAnnotationComposer,
    $$ProductItemTableTableCreateCompanionBuilder,
    $$ProductItemTableTableUpdateCompanionBuilder,
    (ProductItemTableData, $$ProductItemTableTableReferences),
    ProductItemTableData,
    PrefetchHooks Function(
        {bool productFamilyId,
        bool supermarketId,
        bool shoppingListTableRefs})>;
typedef $$CatalogProductTableTableCreateCompanionBuilder
    = CatalogProductTableCompanion Function({
  Value<int> id,
  required String nom,
  Value<bool> actiu,
  required int productFamilyId,
  Value<String?> barcode,
  Value<double?> packageQuantityAmount,
  Value<String?> packageQuantityUnit,
  Value<String?> normalizedMeasurementUnit,
  required String identityKey,
});
typedef $$CatalogProductTableTableUpdateCompanionBuilder
    = CatalogProductTableCompanion Function({
  Value<int> id,
  Value<String> nom,
  Value<bool> actiu,
  Value<int> productFamilyId,
  Value<String?> barcode,
  Value<double?> packageQuantityAmount,
  Value<String?> packageQuantityUnit,
  Value<String?> normalizedMeasurementUnit,
  Value<String> identityKey,
});

final class $$CatalogProductTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $CatalogProductTableTable, CatalogProductTableData> {
  $$CatalogProductTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ProductFamilyTableTable _productFamilyIdTable(
          _$AppDriftDatabase db) =>
      db.productFamilyTable.createAlias(
          'catalog_product__product_family_id__product_family__id');

  $$ProductFamilyTableTableProcessedTableManager get productFamilyId {
    final $_column = $_itemColumn<int>('product_family_id')!;

    final manager =
        $$ProductFamilyTableTableTableManager($_db, $_db.productFamilyTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productFamilyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PriceRecordTableTable, List<PriceRecordTableData>>
      _priceRecordTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.priceRecordTable,
              aliasName:
                  'catalog_product__id__price_record__catalog_product_id');

  $$PriceRecordTableTableProcessedTableManager get priceRecordTableRefs {
    final manager =
        $$PriceRecordTableTableTableManager($_db, $_db.priceRecordTable).filter(
            (f) => f.catalogProductId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_priceRecordTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CatalogProductTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $CatalogProductTableTable> {
  $$CatalogProductTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get packageQuantityAmount => $composableBuilder(
      column: $table.packageQuantityAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get packageQuantityUnit => $composableBuilder(
      column: $table.packageQuantityUnit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get normalizedMeasurementUnit => $composableBuilder(
      column: $table.normalizedMeasurementUnit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get identityKey => $composableBuilder(
      column: $table.identityKey, builder: (column) => ColumnFilters(column));

  $$ProductFamilyTableTableFilterComposer get productFamilyId {
    final $$ProductFamilyTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableFilterComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> priceRecordTableRefs(
      Expression<bool> Function($$PriceRecordTableTableFilterComposer f) f) {
    final $$PriceRecordTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.priceRecordTable,
        getReferencedColumn: (t) => t.catalogProductId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PriceRecordTableTableFilterComposer(
              $db: $db,
              $table: $db.priceRecordTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CatalogProductTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $CatalogProductTableTable> {
  $$CatalogProductTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get packageQuantityAmount => $composableBuilder(
      column: $table.packageQuantityAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get packageQuantityUnit => $composableBuilder(
      column: $table.packageQuantityUnit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get normalizedMeasurementUnit => $composableBuilder(
      column: $table.normalizedMeasurementUnit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get identityKey => $composableBuilder(
      column: $table.identityKey, builder: (column) => ColumnOrderings(column));

  $$ProductFamilyTableTableOrderingComposer get productFamilyId {
    final $$ProductFamilyTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableOrderingComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CatalogProductTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $CatalogProductTableTable> {
  $$CatalogProductTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<bool> get actiu =>
      $composableBuilder(column: $table.actiu, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get packageQuantityAmount => $composableBuilder(
      column: $table.packageQuantityAmount, builder: (column) => column);

  GeneratedColumn<String> get packageQuantityUnit => $composableBuilder(
      column: $table.packageQuantityUnit, builder: (column) => column);

  GeneratedColumn<String> get normalizedMeasurementUnit => $composableBuilder(
      column: $table.normalizedMeasurementUnit, builder: (column) => column);

  GeneratedColumn<String> get identityKey => $composableBuilder(
      column: $table.identityKey, builder: (column) => column);

  $$ProductFamilyTableTableAnnotationComposer get productFamilyId {
    final $$ProductFamilyTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.productFamilyId,
            referencedTable: $db.productFamilyTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ProductFamilyTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.productFamilyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  Expression<T> priceRecordTableRefs<T extends Object>(
      Expression<T> Function($$PriceRecordTableTableAnnotationComposer a) f) {
    final $$PriceRecordTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.priceRecordTable,
        getReferencedColumn: (t) => t.catalogProductId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PriceRecordTableTableAnnotationComposer(
              $db: $db,
              $table: $db.priceRecordTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CatalogProductTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $CatalogProductTableTable,
    CatalogProductTableData,
    $$CatalogProductTableTableFilterComposer,
    $$CatalogProductTableTableOrderingComposer,
    $$CatalogProductTableTableAnnotationComposer,
    $$CatalogProductTableTableCreateCompanionBuilder,
    $$CatalogProductTableTableUpdateCompanionBuilder,
    (CatalogProductTableData, $$CatalogProductTableTableReferences),
    CatalogProductTableData,
    PrefetchHooks Function({bool productFamilyId, bool priceRecordTableRefs})> {
  $$CatalogProductTableTableTableManager(
      _$AppDriftDatabase db, $CatalogProductTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogProductTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogProductTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogProductTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
            Value<int> productFamilyId = const Value.absent(),
            Value<String?> barcode = const Value.absent(),
            Value<double?> packageQuantityAmount = const Value.absent(),
            Value<String?> packageQuantityUnit = const Value.absent(),
            Value<String?> normalizedMeasurementUnit = const Value.absent(),
            Value<String> identityKey = const Value.absent(),
          }) =>
              CatalogProductTableCompanion(
            id: id,
            nom: nom,
            actiu: actiu,
            productFamilyId: productFamilyId,
            barcode: barcode,
            packageQuantityAmount: packageQuantityAmount,
            packageQuantityUnit: packageQuantityUnit,
            normalizedMeasurementUnit: normalizedMeasurementUnit,
            identityKey: identityKey,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nom,
            Value<bool> actiu = const Value.absent(),
            required int productFamilyId,
            Value<String?> barcode = const Value.absent(),
            Value<double?> packageQuantityAmount = const Value.absent(),
            Value<String?> packageQuantityUnit = const Value.absent(),
            Value<String?> normalizedMeasurementUnit = const Value.absent(),
            required String identityKey,
          }) =>
              CatalogProductTableCompanion.insert(
            id: id,
            nom: nom,
            actiu: actiu,
            productFamilyId: productFamilyId,
            barcode: barcode,
            packageQuantityAmount: packageQuantityAmount,
            packageQuantityUnit: packageQuantityUnit,
            normalizedMeasurementUnit: normalizedMeasurementUnit,
            identityKey: identityKey,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CatalogProductTableTable,
                        CatalogProductTableData>(table),
                    $$CatalogProductTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {productFamilyId = false, priceRecordTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (priceRecordTableRefs) db.priceRecordTable
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (productFamilyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productFamilyId,
                    referencedTable: $$CatalogProductTableTableReferences
                        ._productFamilyIdTable(db),
                    referencedColumn: $$CatalogProductTableTableReferences
                        ._productFamilyIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (priceRecordTableRefs)
                    await $_getPrefetchedDataByColumns<
                            CatalogProductTableData,
                            $CatalogProductTableTable,
                            PriceRecordTableData,
                            $PriceRecordTableTable>(
                        currentTable: table,
                        referencedTable: $$CatalogProductTableTableReferences
                            ._priceRecordTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CatalogProductTableTableReferences(db, table, p0)
                                .priceRecordTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'catalog_product_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CatalogProductTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $CatalogProductTableTable,
    CatalogProductTableData,
    $$CatalogProductTableTableFilterComposer,
    $$CatalogProductTableTableOrderingComposer,
    $$CatalogProductTableTableAnnotationComposer,
    $$CatalogProductTableTableCreateCompanionBuilder,
    $$CatalogProductTableTableUpdateCompanionBuilder,
    (CatalogProductTableData, $$CatalogProductTableTableReferences),
    CatalogProductTableData,
    PrefetchHooks Function({bool productFamilyId, bool priceRecordTableRefs})>;
typedef $$PriceRecordTableTableCreateCompanionBuilder
    = PriceRecordTableCompanion Function({
  Value<int> id,
  required int catalogProductId,
  required int supermarketId,
  required double price,
  Value<DateTime> observedAt,
  Value<bool> actiu,
  Value<int?> externalObservationId,
});
typedef $$PriceRecordTableTableUpdateCompanionBuilder
    = PriceRecordTableCompanion Function({
  Value<int> id,
  Value<int> catalogProductId,
  Value<int> supermarketId,
  Value<double> price,
  Value<DateTime> observedAt,
  Value<bool> actiu,
  Value<int?> externalObservationId,
});

final class $$PriceRecordTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $PriceRecordTableTable, PriceRecordTableData> {
  $$PriceRecordTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CatalogProductTableTable _catalogProductIdTable(
          _$AppDriftDatabase db) =>
      db.catalogProductTable
          .createAlias('price_record__catalog_product_id__catalog_product__id');

  $$CatalogProductTableTableProcessedTableManager get catalogProductId {
    final $_column = $_itemColumn<int>('catalog_product_id')!;

    final manager =
        $$CatalogProductTableTableTableManager($_db, $_db.catalogProductTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_catalogProductIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SupermarketTableTable _supermarketIdTable(_$AppDriftDatabase db) =>
      db.supermarketTable
          .createAlias('price_record__supermarket_id__supermarket__id');

  $$SupermarketTableTableProcessedTableManager get supermarketId {
    final $_column = $_itemColumn<int>('supermarket_id')!;

    final manager =
        $$SupermarketTableTableTableManager($_db, $_db.supermarketTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_supermarketIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PriceRecordTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $PriceRecordTableTable> {
  $$PriceRecordTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
      column: $table.observedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get externalObservationId => $composableBuilder(
      column: $table.externalObservationId,
      builder: (column) => ColumnFilters(column));

  $$CatalogProductTableTableFilterComposer get catalogProductId {
    final $$CatalogProductTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.catalogProductId,
        referencedTable: $db.catalogProductTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CatalogProductTableTableFilterComposer(
              $db: $db,
              $table: $db.catalogProductTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SupermarketTableTableFilterComposer get supermarketId {
    final $$SupermarketTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableFilterComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PriceRecordTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $PriceRecordTableTable> {
  $$PriceRecordTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
      column: $table.observedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get externalObservationId => $composableBuilder(
      column: $table.externalObservationId,
      builder: (column) => ColumnOrderings(column));

  $$CatalogProductTableTableOrderingComposer get catalogProductId {
    final $$CatalogProductTableTableOrderingComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.catalogProductId,
            referencedTable: $db.catalogProductTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CatalogProductTableTableOrderingComposer(
                  $db: $db,
                  $table: $db.catalogProductTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$SupermarketTableTableOrderingComposer get supermarketId {
    final $$SupermarketTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableOrderingComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PriceRecordTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $PriceRecordTableTable> {
  $$PriceRecordTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
      column: $table.observedAt, builder: (column) => column);

  GeneratedColumn<bool> get actiu =>
      $composableBuilder(column: $table.actiu, builder: (column) => column);

  GeneratedColumn<int> get externalObservationId => $composableBuilder(
      column: $table.externalObservationId, builder: (column) => column);

  $$CatalogProductTableTableAnnotationComposer get catalogProductId {
    final $$CatalogProductTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.catalogProductId,
            referencedTable: $db.catalogProductTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$CatalogProductTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.catalogProductTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$SupermarketTableTableAnnotationComposer get supermarketId {
    final $$SupermarketTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableAnnotationComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PriceRecordTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $PriceRecordTableTable,
    PriceRecordTableData,
    $$PriceRecordTableTableFilterComposer,
    $$PriceRecordTableTableOrderingComposer,
    $$PriceRecordTableTableAnnotationComposer,
    $$PriceRecordTableTableCreateCompanionBuilder,
    $$PriceRecordTableTableUpdateCompanionBuilder,
    (PriceRecordTableData, $$PriceRecordTableTableReferences),
    PriceRecordTableData,
    PrefetchHooks Function({bool catalogProductId, bool supermarketId})> {
  $$PriceRecordTableTableTableManager(
      _$AppDriftDatabase db, $PriceRecordTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceRecordTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceRecordTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceRecordTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> catalogProductId = const Value.absent(),
            Value<int> supermarketId = const Value.absent(),
            Value<double> price = const Value.absent(),
            Value<DateTime> observedAt = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
            Value<int?> externalObservationId = const Value.absent(),
          }) =>
              PriceRecordTableCompanion(
            id: id,
            catalogProductId: catalogProductId,
            supermarketId: supermarketId,
            price: price,
            observedAt: observedAt,
            actiu: actiu,
            externalObservationId: externalObservationId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int catalogProductId,
            required int supermarketId,
            required double price,
            Value<DateTime> observedAt = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
            Value<int?> externalObservationId = const Value.absent(),
          }) =>
              PriceRecordTableCompanion.insert(
            id: id,
            catalogProductId: catalogProductId,
            supermarketId: supermarketId,
            price: price,
            observedAt: observedAt,
            actiu: actiu,
            externalObservationId: externalObservationId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PriceRecordTableTable, PriceRecordTableData>(
                        table),
                    $$PriceRecordTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {catalogProductId = false, supermarketId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (catalogProductId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.catalogProductId,
                    referencedTable: $$PriceRecordTableTableReferences
                        ._catalogProductIdTable(db),
                    referencedColumn: $$PriceRecordTableTableReferences
                        ._catalogProductIdTable(db)
                        .id,
                  ) as T;
                }
                if (supermarketId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.supermarketId,
                    referencedTable: $$PriceRecordTableTableReferences
                        ._supermarketIdTable(db),
                    referencedColumn: $$PriceRecordTableTableReferences
                        ._supermarketIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PriceRecordTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $PriceRecordTableTable,
    PriceRecordTableData,
    $$PriceRecordTableTableFilterComposer,
    $$PriceRecordTableTableOrderingComposer,
    $$PriceRecordTableTableAnnotationComposer,
    $$PriceRecordTableTableCreateCompanionBuilder,
    $$PriceRecordTableTableUpdateCompanionBuilder,
    (PriceRecordTableData, $$PriceRecordTableTableReferences),
    PriceRecordTableData,
    PrefetchHooks Function({bool catalogProductId, bool supermarketId})>;
typedef $$ShoppingListTableTableCreateCompanionBuilder
    = ShoppingListTableCompanion Function({
  Value<int> id,
  required int productFamilyId,
  required int quantity,
  Value<int?> productItemId,
});
typedef $$ShoppingListTableTableUpdateCompanionBuilder
    = ShoppingListTableCompanion Function({
  Value<int> id,
  Value<int> productFamilyId,
  Value<int> quantity,
  Value<int?> productItemId,
});

final class $$ShoppingListTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $ShoppingListTableTable, ShoppingListTableData> {
  $$ShoppingListTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ProductFamilyTableTable _productFamilyIdTable(
          _$AppDriftDatabase db) =>
      db.productFamilyTable
          .createAlias('shopping_list__product_family_id__product_family__id');

  $$ProductFamilyTableTableProcessedTableManager get productFamilyId {
    final $_column = $_itemColumn<int>('product_family_id')!;

    final manager =
        $$ProductFamilyTableTableTableManager($_db, $_db.productFamilyTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productFamilyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ProductItemTableTable _productItemIdTable(_$AppDriftDatabase db) =>
      db.productItemTable
          .createAlias('shopping_list__product_item_id__product_item__id');

  $$ProductItemTableTableProcessedTableManager? get productItemId {
    final $_column = $_itemColumn<int>('product_item_id');
    if ($_column == null) return null;
    final manager =
        $$ProductItemTableTableTableManager($_db, $_db.productItemTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ShoppingListTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $ShoppingListTableTable> {
  $$ShoppingListTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  $$ProductFamilyTableTableFilterComposer get productFamilyId {
    final $$ProductFamilyTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableFilterComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductItemTableTableFilterComposer get productItemId {
    final $$ProductItemTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productItemId,
        referencedTable: $db.productItemTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductItemTableTableFilterComposer(
              $db: $db,
              $table: $db.productItemTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShoppingListTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $ShoppingListTableTable> {
  $$ShoppingListTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  $$ProductFamilyTableTableOrderingComposer get productFamilyId {
    final $$ProductFamilyTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableOrderingComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductItemTableTableOrderingComposer get productItemId {
    final $$ProductItemTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productItemId,
        referencedTable: $db.productItemTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductItemTableTableOrderingComposer(
              $db: $db,
              $table: $db.productItemTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShoppingListTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $ShoppingListTableTable> {
  $$ShoppingListTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  $$ProductFamilyTableTableAnnotationComposer get productFamilyId {
    final $$ProductFamilyTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.productFamilyId,
            referencedTable: $db.productFamilyTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ProductFamilyTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.productFamilyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$ProductItemTableTableAnnotationComposer get productItemId {
    final $$ProductItemTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productItemId,
        referencedTable: $db.productItemTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductItemTableTableAnnotationComposer(
              $db: $db,
              $table: $db.productItemTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShoppingListTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $ShoppingListTableTable,
    ShoppingListTableData,
    $$ShoppingListTableTableFilterComposer,
    $$ShoppingListTableTableOrderingComposer,
    $$ShoppingListTableTableAnnotationComposer,
    $$ShoppingListTableTableCreateCompanionBuilder,
    $$ShoppingListTableTableUpdateCompanionBuilder,
    (ShoppingListTableData, $$ShoppingListTableTableReferences),
    ShoppingListTableData,
    PrefetchHooks Function({bool productFamilyId, bool productItemId})> {
  $$ShoppingListTableTableTableManager(
      _$AppDriftDatabase db, $ShoppingListTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShoppingListTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShoppingListTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShoppingListTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> productFamilyId = const Value.absent(),
            Value<int> quantity = const Value.absent(),
            Value<int?> productItemId = const Value.absent(),
          }) =>
              ShoppingListTableCompanion(
            id: id,
            productFamilyId: productFamilyId,
            quantity: quantity,
            productItemId: productItemId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int productFamilyId,
            required int quantity,
            Value<int?> productItemId = const Value.absent(),
          }) =>
              ShoppingListTableCompanion.insert(
            id: id,
            productFamilyId: productFamilyId,
            quantity: quantity,
            productItemId: productItemId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ShoppingListTableTable, ShoppingListTableData>(
                        table),
                    $$ShoppingListTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {productFamilyId = false, productItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (productFamilyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productFamilyId,
                    referencedTable: $$ShoppingListTableTableReferences
                        ._productFamilyIdTable(db),
                    referencedColumn: $$ShoppingListTableTableReferences
                        ._productFamilyIdTable(db)
                        .id,
                  ) as T;
                }
                if (productItemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productItemId,
                    referencedTable: $$ShoppingListTableTableReferences
                        ._productItemIdTable(db),
                    referencedColumn: $$ShoppingListTableTableReferences
                        ._productItemIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ShoppingListTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $ShoppingListTableTable,
    ShoppingListTableData,
    $$ShoppingListTableTableFilterComposer,
    $$ShoppingListTableTableOrderingComposer,
    $$ShoppingListTableTableAnnotationComposer,
    $$ShoppingListTableTableCreateCompanionBuilder,
    $$ShoppingListTableTableUpdateCompanionBuilder,
    (ShoppingListTableData, $$ShoppingListTableTableReferences),
    ShoppingListTableData,
    PrefetchHooks Function({bool productFamilyId, bool productItemId})>;
typedef $$ExternalStoreMappingTableTableCreateCompanionBuilder
    = ExternalStoreMappingTableCompanion Function({
  Value<int> id,
  required String externalStoreId,
  required String externalStoreName,
  required int supermarketId,
});
typedef $$ExternalStoreMappingTableTableUpdateCompanionBuilder
    = ExternalStoreMappingTableCompanion Function({
  Value<int> id,
  Value<String> externalStoreId,
  Value<String> externalStoreName,
  Value<int> supermarketId,
});

final class $$ExternalStoreMappingTableTableReferences extends BaseReferences<
    _$AppDriftDatabase,
    $ExternalStoreMappingTableTable,
    ExternalStoreMappingTableData> {
  $$ExternalStoreMappingTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $SupermarketTableTable _supermarketIdTable(_$AppDriftDatabase db) => db
      .supermarketTable
      .createAlias('external_store_mapping__supermarket_id__supermarket__id');

  $$SupermarketTableTableProcessedTableManager get supermarketId {
    final $_column = $_itemColumn<int>('supermarket_id')!;

    final manager =
        $$SupermarketTableTableTableManager($_db, $_db.supermarketTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_supermarketIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ExternalStoreMappingTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $ExternalStoreMappingTableTable> {
  $$ExternalStoreMappingTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalStoreId => $composableBuilder(
      column: $table.externalStoreId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalStoreName => $composableBuilder(
      column: $table.externalStoreName,
      builder: (column) => ColumnFilters(column));

  $$SupermarketTableTableFilterComposer get supermarketId {
    final $$SupermarketTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableFilterComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExternalStoreMappingTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $ExternalStoreMappingTableTable> {
  $$ExternalStoreMappingTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalStoreId => $composableBuilder(
      column: $table.externalStoreId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalStoreName => $composableBuilder(
      column: $table.externalStoreName,
      builder: (column) => ColumnOrderings(column));

  $$SupermarketTableTableOrderingComposer get supermarketId {
    final $$SupermarketTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableOrderingComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExternalStoreMappingTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $ExternalStoreMappingTableTable> {
  $$ExternalStoreMappingTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get externalStoreId => $composableBuilder(
      column: $table.externalStoreId, builder: (column) => column);

  GeneratedColumn<String> get externalStoreName => $composableBuilder(
      column: $table.externalStoreName, builder: (column) => column);

  $$SupermarketTableTableAnnotationComposer get supermarketId {
    final $$SupermarketTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.supermarketId,
        referencedTable: $db.supermarketTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SupermarketTableTableAnnotationComposer(
              $db: $db,
              $table: $db.supermarketTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExternalStoreMappingTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $ExternalStoreMappingTableTable,
    ExternalStoreMappingTableData,
    $$ExternalStoreMappingTableTableFilterComposer,
    $$ExternalStoreMappingTableTableOrderingComposer,
    $$ExternalStoreMappingTableTableAnnotationComposer,
    $$ExternalStoreMappingTableTableCreateCompanionBuilder,
    $$ExternalStoreMappingTableTableUpdateCompanionBuilder,
    (ExternalStoreMappingTableData, $$ExternalStoreMappingTableTableReferences),
    ExternalStoreMappingTableData,
    PrefetchHooks Function({bool supermarketId})> {
  $$ExternalStoreMappingTableTableTableManager(
      _$AppDriftDatabase db, $ExternalStoreMappingTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExternalStoreMappingTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$ExternalStoreMappingTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExternalStoreMappingTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> externalStoreId = const Value.absent(),
            Value<String> externalStoreName = const Value.absent(),
            Value<int> supermarketId = const Value.absent(),
          }) =>
              ExternalStoreMappingTableCompanion(
            id: id,
            externalStoreId: externalStoreId,
            externalStoreName: externalStoreName,
            supermarketId: supermarketId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String externalStoreId,
            required String externalStoreName,
            required int supermarketId,
          }) =>
              ExternalStoreMappingTableCompanion.insert(
            id: id,
            externalStoreId: externalStoreId,
            externalStoreName: externalStoreName,
            supermarketId: supermarketId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ExternalStoreMappingTableTable,
                        ExternalStoreMappingTableData>(table),
                    $$ExternalStoreMappingTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({supermarketId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (supermarketId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.supermarketId,
                    referencedTable: $$ExternalStoreMappingTableTableReferences
                        ._supermarketIdTable(db),
                    referencedColumn: $$ExternalStoreMappingTableTableReferences
                        ._supermarketIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ExternalStoreMappingTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDriftDatabase,
        $ExternalStoreMappingTableTable,
        ExternalStoreMappingTableData,
        $$ExternalStoreMappingTableTableFilterComposer,
        $$ExternalStoreMappingTableTableOrderingComposer,
        $$ExternalStoreMappingTableTableAnnotationComposer,
        $$ExternalStoreMappingTableTableCreateCompanionBuilder,
        $$ExternalStoreMappingTableTableUpdateCompanionBuilder,
        (
          ExternalStoreMappingTableData,
          $$ExternalStoreMappingTableTableReferences
        ),
        ExternalStoreMappingTableData,
        PrefetchHooks Function({bool supermarketId})>;
typedef $$ExternalPriceObservationTableTableCreateCompanionBuilder
    = ExternalPriceObservationTableCompanion Function({
  Value<int> id,
  required String openPricesId,
  required String productName,
  required String familyName,
  required String externalStoreId,
  required String externalStoreName,
  required double price,
  required double quantity,
  required String unitType,
  required double pricePerQuantity,
  Value<DateTime> observedAt,
  Value<String> reviewStatus,
  Value<int?> localProductItemId,
  Value<int?> localPriceRecordId,
});
typedef $$ExternalPriceObservationTableTableUpdateCompanionBuilder
    = ExternalPriceObservationTableCompanion Function({
  Value<int> id,
  Value<String> openPricesId,
  Value<String> productName,
  Value<String> familyName,
  Value<String> externalStoreId,
  Value<String> externalStoreName,
  Value<double> price,
  Value<double> quantity,
  Value<String> unitType,
  Value<double> pricePerQuantity,
  Value<DateTime> observedAt,
  Value<String> reviewStatus,
  Value<int?> localProductItemId,
  Value<int?> localPriceRecordId,
});

class $$ExternalPriceObservationTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $ExternalPriceObservationTableTable> {
  $$ExternalPriceObservationTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get openPricesId => $composableBuilder(
      column: $table.openPricesId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productName => $composableBuilder(
      column: $table.productName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get familyName => $composableBuilder(
      column: $table.familyName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalStoreId => $composableBuilder(
      column: $table.externalStoreId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalStoreName => $composableBuilder(
      column: $table.externalStoreName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitType => $composableBuilder(
      column: $table.unitType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get pricePerQuantity => $composableBuilder(
      column: $table.pricePerQuantity,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
      column: $table.observedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reviewStatus => $composableBuilder(
      column: $table.reviewStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localProductItemId => $composableBuilder(
      column: $table.localProductItemId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localPriceRecordId => $composableBuilder(
      column: $table.localPriceRecordId,
      builder: (column) => ColumnFilters(column));
}

class $$ExternalPriceObservationTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $ExternalPriceObservationTableTable> {
  $$ExternalPriceObservationTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get openPricesId => $composableBuilder(
      column: $table.openPricesId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productName => $composableBuilder(
      column: $table.productName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get familyName => $composableBuilder(
      column: $table.familyName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalStoreId => $composableBuilder(
      column: $table.externalStoreId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalStoreName => $composableBuilder(
      column: $table.externalStoreName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitType => $composableBuilder(
      column: $table.unitType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get pricePerQuantity => $composableBuilder(
      column: $table.pricePerQuantity,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
      column: $table.observedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reviewStatus => $composableBuilder(
      column: $table.reviewStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localProductItemId => $composableBuilder(
      column: $table.localProductItemId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localPriceRecordId => $composableBuilder(
      column: $table.localPriceRecordId,
      builder: (column) => ColumnOrderings(column));
}

class $$ExternalPriceObservationTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $ExternalPriceObservationTableTable> {
  $$ExternalPriceObservationTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get openPricesId => $composableBuilder(
      column: $table.openPricesId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
      column: $table.productName, builder: (column) => column);

  GeneratedColumn<String> get familyName => $composableBuilder(
      column: $table.familyName, builder: (column) => column);

  GeneratedColumn<String> get externalStoreId => $composableBuilder(
      column: $table.externalStoreId, builder: (column) => column);

  GeneratedColumn<String> get externalStoreName => $composableBuilder(
      column: $table.externalStoreName, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unitType =>
      $composableBuilder(column: $table.unitType, builder: (column) => column);

  GeneratedColumn<double> get pricePerQuantity => $composableBuilder(
      column: $table.pricePerQuantity, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
      column: $table.observedAt, builder: (column) => column);

  GeneratedColumn<String> get reviewStatus => $composableBuilder(
      column: $table.reviewStatus, builder: (column) => column);

  GeneratedColumn<int> get localProductItemId => $composableBuilder(
      column: $table.localProductItemId, builder: (column) => column);

  GeneratedColumn<int> get localPriceRecordId => $composableBuilder(
      column: $table.localPriceRecordId, builder: (column) => column);
}

class $$ExternalPriceObservationTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $ExternalPriceObservationTableTable,
    ExternalPriceObservationTableData,
    $$ExternalPriceObservationTableTableFilterComposer,
    $$ExternalPriceObservationTableTableOrderingComposer,
    $$ExternalPriceObservationTableTableAnnotationComposer,
    $$ExternalPriceObservationTableTableCreateCompanionBuilder,
    $$ExternalPriceObservationTableTableUpdateCompanionBuilder,
    (
      ExternalPriceObservationTableData,
      BaseReferences<_$AppDriftDatabase, $ExternalPriceObservationTableTable,
          ExternalPriceObservationTableData>
    ),
    ExternalPriceObservationTableData,
    PrefetchHooks Function()> {
  $$ExternalPriceObservationTableTableTableManager(
      _$AppDriftDatabase db, $ExternalPriceObservationTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExternalPriceObservationTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$ExternalPriceObservationTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExternalPriceObservationTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> openPricesId = const Value.absent(),
            Value<String> productName = const Value.absent(),
            Value<String> familyName = const Value.absent(),
            Value<String> externalStoreId = const Value.absent(),
            Value<String> externalStoreName = const Value.absent(),
            Value<double> price = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<String> unitType = const Value.absent(),
            Value<double> pricePerQuantity = const Value.absent(),
            Value<DateTime> observedAt = const Value.absent(),
            Value<String> reviewStatus = const Value.absent(),
            Value<int?> localProductItemId = const Value.absent(),
            Value<int?> localPriceRecordId = const Value.absent(),
          }) =>
              ExternalPriceObservationTableCompanion(
            id: id,
            openPricesId: openPricesId,
            productName: productName,
            familyName: familyName,
            externalStoreId: externalStoreId,
            externalStoreName: externalStoreName,
            price: price,
            quantity: quantity,
            unitType: unitType,
            pricePerQuantity: pricePerQuantity,
            observedAt: observedAt,
            reviewStatus: reviewStatus,
            localProductItemId: localProductItemId,
            localPriceRecordId: localPriceRecordId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String openPricesId,
            required String productName,
            required String familyName,
            required String externalStoreId,
            required String externalStoreName,
            required double price,
            required double quantity,
            required String unitType,
            required double pricePerQuantity,
            Value<DateTime> observedAt = const Value.absent(),
            Value<String> reviewStatus = const Value.absent(),
            Value<int?> localProductItemId = const Value.absent(),
            Value<int?> localPriceRecordId = const Value.absent(),
          }) =>
              ExternalPriceObservationTableCompanion.insert(
            id: id,
            openPricesId: openPricesId,
            productName: productName,
            familyName: familyName,
            externalStoreId: externalStoreId,
            externalStoreName: externalStoreName,
            price: price,
            quantity: quantity,
            unitType: unitType,
            pricePerQuantity: pricePerQuantity,
            observedAt: observedAt,
            reviewStatus: reviewStatus,
            localProductItemId: localProductItemId,
            localPriceRecordId: localPriceRecordId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ExternalPriceObservationTableTable,
                        ExternalPriceObservationTableData>(table),
                    BaseReferences<
                        _$AppDriftDatabase,
                        $ExternalPriceObservationTableTable,
                        ExternalPriceObservationTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExternalPriceObservationTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDriftDatabase,
        $ExternalPriceObservationTableTable,
        ExternalPriceObservationTableData,
        $$ExternalPriceObservationTableTableFilterComposer,
        $$ExternalPriceObservationTableTableOrderingComposer,
        $$ExternalPriceObservationTableTableAnnotationComposer,
        $$ExternalPriceObservationTableTableCreateCompanionBuilder,
        $$ExternalPriceObservationTableTableUpdateCompanionBuilder,
        (
          ExternalPriceObservationTableData,
          BaseReferences<
              _$AppDriftDatabase,
              $ExternalPriceObservationTableTable,
              ExternalPriceObservationTableData>
        ),
        ExternalPriceObservationTableData,
        PrefetchHooks Function()>;
typedef $$DishTableTableCreateCompanionBuilder = DishTableCompanion Function({
  Value<int> id,
  required String nom,
  required int baseServings,
  Value<bool> actiu,
});
typedef $$DishTableTableUpdateCompanionBuilder = DishTableCompanion Function({
  Value<int> id,
  Value<String> nom,
  Value<int> baseServings,
  Value<bool> actiu,
});

final class $$DishTableTableReferences
    extends BaseReferences<_$AppDriftDatabase, $DishTableTable, DishTableData> {
  $$DishTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DishIngredientTableTable,
      List<DishIngredientTableData>> _dishIngredientTableRefsTable(
          _$AppDriftDatabase db) =>
      MultiTypedResultKey.fromTable(db.dishIngredientTable,
          aliasName: 'dish__id__dish_ingredient__dish_id');

  $$DishIngredientTableTableProcessedTableManager get dishIngredientTableRefs {
    final manager =
        $$DishIngredientTableTableTableManager($_db, $_db.dishIngredientTable)
            .filter((f) => f.dishId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_dishIngredientTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PlannedMealTableTable, List<PlannedMealTableData>>
      _plannedMealTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.plannedMealTable,
              aliasName: 'dish__id__planned_meal__dish_id');

  $$PlannedMealTableTableProcessedTableManager get plannedMealTableRefs {
    final manager =
        $$PlannedMealTableTableTableManager($_db, $_db.plannedMealTable)
            .filter((f) => f.dishId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_plannedMealTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$DishTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $DishTableTable> {
  $$DishTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baseServings => $composableBuilder(
      column: $table.baseServings, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnFilters(column));

  Expression<bool> dishIngredientTableRefs(
      Expression<bool> Function($$DishIngredientTableTableFilterComposer f) f) {
    final $$DishIngredientTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dishIngredientTable,
        getReferencedColumn: (t) => t.dishId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishIngredientTableTableFilterComposer(
              $db: $db,
              $table: $db.dishIngredientTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> plannedMealTableRefs(
      Expression<bool> Function($$PlannedMealTableTableFilterComposer f) f) {
    final $$PlannedMealTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.plannedMealTable,
        getReferencedColumn: (t) => t.dishId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlannedMealTableTableFilterComposer(
              $db: $db,
              $table: $db.plannedMealTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$DishTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $DishTableTable> {
  $$DishTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseServings => $composableBuilder(
      column: $table.baseServings,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnOrderings(column));
}

class $$DishTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $DishTableTable> {
  $$DishTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<int> get baseServings => $composableBuilder(
      column: $table.baseServings, builder: (column) => column);

  GeneratedColumn<bool> get actiu =>
      $composableBuilder(column: $table.actiu, builder: (column) => column);

  Expression<T> dishIngredientTableRefs<T extends Object>(
      Expression<T> Function($$DishIngredientTableTableAnnotationComposer a)
          f) {
    final $$DishIngredientTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.dishIngredientTable,
            getReferencedColumn: (t) => t.dishId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$DishIngredientTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.dishIngredientTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> plannedMealTableRefs<T extends Object>(
      Expression<T> Function($$PlannedMealTableTableAnnotationComposer a) f) {
    final $$PlannedMealTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.plannedMealTable,
        getReferencedColumn: (t) => t.dishId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlannedMealTableTableAnnotationComposer(
              $db: $db,
              $table: $db.plannedMealTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$DishTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $DishTableTable,
    DishTableData,
    $$DishTableTableFilterComposer,
    $$DishTableTableOrderingComposer,
    $$DishTableTableAnnotationComposer,
    $$DishTableTableCreateCompanionBuilder,
    $$DishTableTableUpdateCompanionBuilder,
    (DishTableData, $$DishTableTableReferences),
    DishTableData,
    PrefetchHooks Function(
        {bool dishIngredientTableRefs, bool plannedMealTableRefs})> {
  $$DishTableTableTableManager(_$AppDriftDatabase db, $DishTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DishTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DishTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DishTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<int> baseServings = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
          }) =>
              DishTableCompanion(
            id: id,
            nom: nom,
            baseServings: baseServings,
            actiu: actiu,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nom,
            required int baseServings,
            Value<bool> actiu = const Value.absent(),
          }) =>
              DishTableCompanion.insert(
            id: id,
            nom: nom,
            baseServings: baseServings,
            actiu: actiu,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DishTableTable, DishTableData>(table),
                    $$DishTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {dishIngredientTableRefs = false, plannedMealTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (dishIngredientTableRefs) db.dishIngredientTable,
                if (plannedMealTableRefs) db.plannedMealTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (dishIngredientTableRefs)
                    await $_getPrefetchedDataByColumns<
                            DishTableData,
                            $DishTableTable,
                            DishIngredientTableData,
                            $DishIngredientTableTable>(
                        currentTable: table,
                        referencedTable: $$DishTableTableReferences
                            ._dishIngredientTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DishTableTableReferences(db, table, p0)
                                .dishIngredientTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'dish_id',
                        typedResults: items),
                  if (plannedMealTableRefs)
                    await $_getPrefetchedDataByColumns<
                            DishTableData,
                            $DishTableTable,
                            PlannedMealTableData,
                            $PlannedMealTableTable>(
                        currentTable: table,
                        referencedTable: $$DishTableTableReferences
                            ._plannedMealTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DishTableTableReferences(db, table, p0)
                                .plannedMealTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'dish_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$DishTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $DishTableTable,
    DishTableData,
    $$DishTableTableFilterComposer,
    $$DishTableTableOrderingComposer,
    $$DishTableTableAnnotationComposer,
    $$DishTableTableCreateCompanionBuilder,
    $$DishTableTableUpdateCompanionBuilder,
    (DishTableData, $$DishTableTableReferences),
    DishTableData,
    PrefetchHooks Function(
        {bool dishIngredientTableRefs, bool plannedMealTableRefs})>;
typedef $$DishIngredientTableTableCreateCompanionBuilder
    = DishIngredientTableCompanion Function({
  Value<int> id,
  required int dishId,
  required int productFamilyId,
  required double quantity,
});
typedef $$DishIngredientTableTableUpdateCompanionBuilder
    = DishIngredientTableCompanion Function({
  Value<int> id,
  Value<int> dishId,
  Value<int> productFamilyId,
  Value<double> quantity,
});

final class $$DishIngredientTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $DishIngredientTableTable, DishIngredientTableData> {
  $$DishIngredientTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $DishTableTable _dishIdTable(_$AppDriftDatabase db) =>
      db.dishTable.createAlias('dish_ingredient__dish_id__dish__id');

  $$DishTableTableProcessedTableManager get dishId {
    final $_column = $_itemColumn<int>('dish_id')!;

    final manager = $$DishTableTableTableManager($_db, $_db.dishTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dishIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ProductFamilyTableTable _productFamilyIdTable(
          _$AppDriftDatabase db) =>
      db.productFamilyTable.createAlias(
          'dish_ingredient__product_family_id__product_family__id');

  $$ProductFamilyTableTableProcessedTableManager get productFamilyId {
    final $_column = $_itemColumn<int>('product_family_id')!;

    final manager =
        $$ProductFamilyTableTableTableManager($_db, $_db.productFamilyTable)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productFamilyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DishIngredientTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $DishIngredientTableTable> {
  $$DishIngredientTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  $$DishTableTableFilterComposer get dishId {
    final $$DishTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dishId,
        referencedTable: $db.dishTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishTableTableFilterComposer(
              $db: $db,
              $table: $db.dishTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductFamilyTableTableFilterComposer get productFamilyId {
    final $$ProductFamilyTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableFilterComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DishIngredientTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $DishIngredientTableTable> {
  $$DishIngredientTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  $$DishTableTableOrderingComposer get dishId {
    final $$DishTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dishId,
        referencedTable: $db.dishTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishTableTableOrderingComposer(
              $db: $db,
              $table: $db.dishTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductFamilyTableTableOrderingComposer get productFamilyId {
    final $$ProductFamilyTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.productFamilyId,
        referencedTable: $db.productFamilyTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ProductFamilyTableTableOrderingComposer(
              $db: $db,
              $table: $db.productFamilyTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DishIngredientTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $DishIngredientTableTable> {
  $$DishIngredientTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  $$DishTableTableAnnotationComposer get dishId {
    final $$DishTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dishId,
        referencedTable: $db.dishTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishTableTableAnnotationComposer(
              $db: $db,
              $table: $db.dishTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ProductFamilyTableTableAnnotationComposer get productFamilyId {
    final $$ProductFamilyTableTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.productFamilyId,
            referencedTable: $db.productFamilyTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ProductFamilyTableTableAnnotationComposer(
                  $db: $db,
                  $table: $db.productFamilyTable,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$DishIngredientTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $DishIngredientTableTable,
    DishIngredientTableData,
    $$DishIngredientTableTableFilterComposer,
    $$DishIngredientTableTableOrderingComposer,
    $$DishIngredientTableTableAnnotationComposer,
    $$DishIngredientTableTableCreateCompanionBuilder,
    $$DishIngredientTableTableUpdateCompanionBuilder,
    (DishIngredientTableData, $$DishIngredientTableTableReferences),
    DishIngredientTableData,
    PrefetchHooks Function({bool dishId, bool productFamilyId})> {
  $$DishIngredientTableTableTableManager(
      _$AppDriftDatabase db, $DishIngredientTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DishIngredientTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DishIngredientTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DishIngredientTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> dishId = const Value.absent(),
            Value<int> productFamilyId = const Value.absent(),
            Value<double> quantity = const Value.absent(),
          }) =>
              DishIngredientTableCompanion(
            id: id,
            dishId: dishId,
            productFamilyId: productFamilyId,
            quantity: quantity,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int dishId,
            required int productFamilyId,
            required double quantity,
          }) =>
              DishIngredientTableCompanion.insert(
            id: id,
            dishId: dishId,
            productFamilyId: productFamilyId,
            quantity: quantity,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DishIngredientTableTable,
                        DishIngredientTableData>(table),
                    $$DishIngredientTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({dishId = false, productFamilyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (dishId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.dishId,
                    referencedTable:
                        $$DishIngredientTableTableReferences._dishIdTable(db),
                    referencedColumn: $$DishIngredientTableTableReferences
                        ._dishIdTable(db)
                        .id,
                  ) as T;
                }
                if (productFamilyId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.productFamilyId,
                    referencedTable: $$DishIngredientTableTableReferences
                        ._productFamilyIdTable(db),
                    referencedColumn: $$DishIngredientTableTableReferences
                        ._productFamilyIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DishIngredientTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $DishIngredientTableTable,
    DishIngredientTableData,
    $$DishIngredientTableTableFilterComposer,
    $$DishIngredientTableTableOrderingComposer,
    $$DishIngredientTableTableAnnotationComposer,
    $$DishIngredientTableTableCreateCompanionBuilder,
    $$DishIngredientTableTableUpdateCompanionBuilder,
    (DishIngredientTableData, $$DishIngredientTableTableReferences),
    DishIngredientTableData,
    PrefetchHooks Function({bool dishId, bool productFamilyId})>;
typedef $$MealPlanTableTableCreateCompanionBuilder = MealPlanTableCompanion
    Function({
  Value<int> id,
  required DateTime startDate,
  required int durationDays,
  required int householdServings,
  Value<bool> actiu,
});
typedef $$MealPlanTableTableUpdateCompanionBuilder = MealPlanTableCompanion
    Function({
  Value<int> id,
  Value<DateTime> startDate,
  Value<int> durationDays,
  Value<int> householdServings,
  Value<bool> actiu,
});

final class $$MealPlanTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $MealPlanTableTable, MealPlanTableData> {
  $$MealPlanTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MealSlotTableTable, List<MealSlotTableData>>
      _mealSlotTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.mealSlotTable,
              aliasName: 'meal_plan__id__meal_slot__meal_plan_id');

  $$MealSlotTableTableProcessedTableManager get mealSlotTableRefs {
    final manager = $$MealSlotTableTableTableManager($_db, $_db.mealSlotTable)
        .filter((f) => f.mealPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealSlotTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PlannedMealTableTable, List<PlannedMealTableData>>
      _plannedMealTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.plannedMealTable,
              aliasName: 'meal_plan__id__planned_meal__meal_plan_id');

  $$PlannedMealTableTableProcessedTableManager get plannedMealTableRefs {
    final manager =
        $$PlannedMealTableTableTableManager($_db, $_db.plannedMealTable)
            .filter((f) => f.mealPlanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_plannedMealTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MealPlanTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $MealPlanTableTable> {
  $$MealPlanTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationDays => $composableBuilder(
      column: $table.durationDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get householdServings => $composableBuilder(
      column: $table.householdServings,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnFilters(column));

  Expression<bool> mealSlotTableRefs(
      Expression<bool> Function($$MealSlotTableTableFilterComposer f) f) {
    final $$MealSlotTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mealSlotTable,
        getReferencedColumn: (t) => t.mealPlanId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealSlotTableTableFilterComposer(
              $db: $db,
              $table: $db.mealSlotTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> plannedMealTableRefs(
      Expression<bool> Function($$PlannedMealTableTableFilterComposer f) f) {
    final $$PlannedMealTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.plannedMealTable,
        getReferencedColumn: (t) => t.mealPlanId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlannedMealTableTableFilterComposer(
              $db: $db,
              $table: $db.plannedMealTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MealPlanTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $MealPlanTableTable> {
  $$MealPlanTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationDays => $composableBuilder(
      column: $table.durationDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get householdServings => $composableBuilder(
      column: $table.householdServings,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actiu => $composableBuilder(
      column: $table.actiu, builder: (column) => ColumnOrderings(column));
}

class $$MealPlanTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $MealPlanTableTable> {
  $$MealPlanTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get durationDays => $composableBuilder(
      column: $table.durationDays, builder: (column) => column);

  GeneratedColumn<int> get householdServings => $composableBuilder(
      column: $table.householdServings, builder: (column) => column);

  GeneratedColumn<bool> get actiu =>
      $composableBuilder(column: $table.actiu, builder: (column) => column);

  Expression<T> mealSlotTableRefs<T extends Object>(
      Expression<T> Function($$MealSlotTableTableAnnotationComposer a) f) {
    final $$MealSlotTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mealSlotTable,
        getReferencedColumn: (t) => t.mealPlanId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealSlotTableTableAnnotationComposer(
              $db: $db,
              $table: $db.mealSlotTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> plannedMealTableRefs<T extends Object>(
      Expression<T> Function($$PlannedMealTableTableAnnotationComposer a) f) {
    final $$PlannedMealTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.plannedMealTable,
        getReferencedColumn: (t) => t.mealPlanId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlannedMealTableTableAnnotationComposer(
              $db: $db,
              $table: $db.plannedMealTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MealPlanTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $MealPlanTableTable,
    MealPlanTableData,
    $$MealPlanTableTableFilterComposer,
    $$MealPlanTableTableOrderingComposer,
    $$MealPlanTableTableAnnotationComposer,
    $$MealPlanTableTableCreateCompanionBuilder,
    $$MealPlanTableTableUpdateCompanionBuilder,
    (MealPlanTableData, $$MealPlanTableTableReferences),
    MealPlanTableData,
    PrefetchHooks Function(
        {bool mealSlotTableRefs, bool plannedMealTableRefs})> {
  $$MealPlanTableTableTableManager(
      _$AppDriftDatabase db, $MealPlanTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealPlanTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealPlanTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealPlanTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> startDate = const Value.absent(),
            Value<int> durationDays = const Value.absent(),
            Value<int> householdServings = const Value.absent(),
            Value<bool> actiu = const Value.absent(),
          }) =>
              MealPlanTableCompanion(
            id: id,
            startDate: startDate,
            durationDays: durationDays,
            householdServings: householdServings,
            actiu: actiu,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime startDate,
            required int durationDays,
            required int householdServings,
            Value<bool> actiu = const Value.absent(),
          }) =>
              MealPlanTableCompanion.insert(
            id: id,
            startDate: startDate,
            durationDays: durationDays,
            householdServings: householdServings,
            actiu: actiu,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MealPlanTableTable, MealPlanTableData>(table),
                    $$MealPlanTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {mealSlotTableRefs = false, plannedMealTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (mealSlotTableRefs) db.mealSlotTable,
                if (plannedMealTableRefs) db.plannedMealTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mealSlotTableRefs)
                    await $_getPrefetchedDataByColumns<
                            MealPlanTableData,
                            $MealPlanTableTable,
                            MealSlotTableData,
                            $MealSlotTableTable>(
                        currentTable: table,
                        referencedTable: $$MealPlanTableTableReferences
                            ._mealSlotTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MealPlanTableTableReferences(db, table, p0)
                                .mealSlotTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'meal_plan_id',
                        typedResults: items),
                  if (plannedMealTableRefs)
                    await $_getPrefetchedDataByColumns<
                            MealPlanTableData,
                            $MealPlanTableTable,
                            PlannedMealTableData,
                            $PlannedMealTableTable>(
                        currentTable: table,
                        referencedTable: $$MealPlanTableTableReferences
                            ._plannedMealTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MealPlanTableTableReferences(db, table, p0)
                                .plannedMealTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'meal_plan_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MealPlanTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $MealPlanTableTable,
    MealPlanTableData,
    $$MealPlanTableTableFilterComposer,
    $$MealPlanTableTableOrderingComposer,
    $$MealPlanTableTableAnnotationComposer,
    $$MealPlanTableTableCreateCompanionBuilder,
    $$MealPlanTableTableUpdateCompanionBuilder,
    (MealPlanTableData, $$MealPlanTableTableReferences),
    MealPlanTableData,
    PrefetchHooks Function(
        {bool mealSlotTableRefs, bool plannedMealTableRefs})>;
typedef $$MealSlotTableTableCreateCompanionBuilder = MealSlotTableCompanion
    Function({
  Value<int> id,
  required int mealPlanId,
  required String name,
  Value<int> sortOrder,
});
typedef $$MealSlotTableTableUpdateCompanionBuilder = MealSlotTableCompanion
    Function({
  Value<int> id,
  Value<int> mealPlanId,
  Value<String> name,
  Value<int> sortOrder,
});

final class $$MealSlotTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $MealSlotTableTable, MealSlotTableData> {
  $$MealSlotTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MealPlanTableTable _mealPlanIdTable(_$AppDriftDatabase db) =>
      db.mealPlanTable.createAlias('meal_slot__meal_plan_id__meal_plan__id');

  $$MealPlanTableTableProcessedTableManager get mealPlanId {
    final $_column = $_itemColumn<int>('meal_plan_id')!;

    final manager = $$MealPlanTableTableTableManager($_db, $_db.mealPlanTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mealPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PlannedMealTableTable, List<PlannedMealTableData>>
      _plannedMealTableRefsTable(_$AppDriftDatabase db) =>
          MultiTypedResultKey.fromTable(db.plannedMealTable,
              aliasName: 'meal_slot__id__planned_meal__meal_slot_id');

  $$PlannedMealTableTableProcessedTableManager get plannedMealTableRefs {
    final manager =
        $$PlannedMealTableTableTableManager($_db, $_db.plannedMealTable)
            .filter((f) => f.mealSlotId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_plannedMealTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MealSlotTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $MealSlotTableTable> {
  $$MealSlotTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  $$MealPlanTableTableFilterComposer get mealPlanId {
    final $$MealPlanTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealPlanId,
        referencedTable: $db.mealPlanTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealPlanTableTableFilterComposer(
              $db: $db,
              $table: $db.mealPlanTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> plannedMealTableRefs(
      Expression<bool> Function($$PlannedMealTableTableFilterComposer f) f) {
    final $$PlannedMealTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.plannedMealTable,
        getReferencedColumn: (t) => t.mealSlotId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlannedMealTableTableFilterComposer(
              $db: $db,
              $table: $db.plannedMealTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MealSlotTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $MealSlotTableTable> {
  $$MealSlotTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  $$MealPlanTableTableOrderingComposer get mealPlanId {
    final $$MealPlanTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealPlanId,
        referencedTable: $db.mealPlanTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealPlanTableTableOrderingComposer(
              $db: $db,
              $table: $db.mealPlanTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MealSlotTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $MealSlotTableTable> {
  $$MealSlotTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$MealPlanTableTableAnnotationComposer get mealPlanId {
    final $$MealPlanTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealPlanId,
        referencedTable: $db.mealPlanTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealPlanTableTableAnnotationComposer(
              $db: $db,
              $table: $db.mealPlanTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> plannedMealTableRefs<T extends Object>(
      Expression<T> Function($$PlannedMealTableTableAnnotationComposer a) f) {
    final $$PlannedMealTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.plannedMealTable,
        getReferencedColumn: (t) => t.mealSlotId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlannedMealTableTableAnnotationComposer(
              $db: $db,
              $table: $db.plannedMealTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MealSlotTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $MealSlotTableTable,
    MealSlotTableData,
    $$MealSlotTableTableFilterComposer,
    $$MealSlotTableTableOrderingComposer,
    $$MealSlotTableTableAnnotationComposer,
    $$MealSlotTableTableCreateCompanionBuilder,
    $$MealSlotTableTableUpdateCompanionBuilder,
    (MealSlotTableData, $$MealSlotTableTableReferences),
    MealSlotTableData,
    PrefetchHooks Function({bool mealPlanId, bool plannedMealTableRefs})> {
  $$MealSlotTableTableTableManager(
      _$AppDriftDatabase db, $MealSlotTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealSlotTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealSlotTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealSlotTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> mealPlanId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
          }) =>
              MealSlotTableCompanion(
            id: id,
            mealPlanId: mealPlanId,
            name: name,
            sortOrder: sortOrder,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int mealPlanId,
            required String name,
            Value<int> sortOrder = const Value.absent(),
          }) =>
              MealSlotTableCompanion.insert(
            id: id,
            mealPlanId: mealPlanId,
            name: name,
            sortOrder: sortOrder,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MealSlotTableTable, MealSlotTableData>(table),
                    $$MealSlotTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {mealPlanId = false, plannedMealTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (plannedMealTableRefs) db.plannedMealTable
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (mealPlanId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.mealPlanId,
                    referencedTable:
                        $$MealSlotTableTableReferences._mealPlanIdTable(db),
                    referencedColumn:
                        $$MealSlotTableTableReferences._mealPlanIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (plannedMealTableRefs)
                    await $_getPrefetchedDataByColumns<
                            MealSlotTableData,
                            $MealSlotTableTable,
                            PlannedMealTableData,
                            $PlannedMealTableTable>(
                        currentTable: table,
                        referencedTable: $$MealSlotTableTableReferences
                            ._plannedMealTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MealSlotTableTableReferences(db, table, p0)
                                .plannedMealTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'meal_slot_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MealSlotTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $MealSlotTableTable,
    MealSlotTableData,
    $$MealSlotTableTableFilterComposer,
    $$MealSlotTableTableOrderingComposer,
    $$MealSlotTableTableAnnotationComposer,
    $$MealSlotTableTableCreateCompanionBuilder,
    $$MealSlotTableTableUpdateCompanionBuilder,
    (MealSlotTableData, $$MealSlotTableTableReferences),
    MealSlotTableData,
    PrefetchHooks Function({bool mealPlanId, bool plannedMealTableRefs})>;
typedef $$PlannedMealTableTableCreateCompanionBuilder
    = PlannedMealTableCompanion Function({
  Value<int> id,
  required int mealPlanId,
  required int mealSlotId,
  required int dayIndex,
  required int dishId,
});
typedef $$PlannedMealTableTableUpdateCompanionBuilder
    = PlannedMealTableCompanion Function({
  Value<int> id,
  Value<int> mealPlanId,
  Value<int> mealSlotId,
  Value<int> dayIndex,
  Value<int> dishId,
});

final class $$PlannedMealTableTableReferences extends BaseReferences<
    _$AppDriftDatabase, $PlannedMealTableTable, PlannedMealTableData> {
  $$PlannedMealTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MealPlanTableTable _mealPlanIdTable(_$AppDriftDatabase db) =>
      db.mealPlanTable.createAlias('planned_meal__meal_plan_id__meal_plan__id');

  $$MealPlanTableTableProcessedTableManager get mealPlanId {
    final $_column = $_itemColumn<int>('meal_plan_id')!;

    final manager = $$MealPlanTableTableTableManager($_db, $_db.mealPlanTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mealPlanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MealSlotTableTable _mealSlotIdTable(_$AppDriftDatabase db) =>
      db.mealSlotTable.createAlias('planned_meal__meal_slot_id__meal_slot__id');

  $$MealSlotTableTableProcessedTableManager get mealSlotId {
    final $_column = $_itemColumn<int>('meal_slot_id')!;

    final manager = $$MealSlotTableTableTableManager($_db, $_db.mealSlotTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mealSlotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $DishTableTable _dishIdTable(_$AppDriftDatabase db) =>
      db.dishTable.createAlias('planned_meal__dish_id__dish__id');

  $$DishTableTableProcessedTableManager get dishId {
    final $_column = $_itemColumn<int>('dish_id')!;

    final manager = $$DishTableTableTableManager($_db, $_db.dishTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dishIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PlannedMealTableTableFilterComposer
    extends Composer<_$AppDriftDatabase, $PlannedMealTableTable> {
  $$PlannedMealTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayIndex => $composableBuilder(
      column: $table.dayIndex, builder: (column) => ColumnFilters(column));

  $$MealPlanTableTableFilterComposer get mealPlanId {
    final $$MealPlanTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealPlanId,
        referencedTable: $db.mealPlanTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealPlanTableTableFilterComposer(
              $db: $db,
              $table: $db.mealPlanTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MealSlotTableTableFilterComposer get mealSlotId {
    final $$MealSlotTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealSlotId,
        referencedTable: $db.mealSlotTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealSlotTableTableFilterComposer(
              $db: $db,
              $table: $db.mealSlotTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DishTableTableFilterComposer get dishId {
    final $$DishTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dishId,
        referencedTable: $db.dishTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishTableTableFilterComposer(
              $db: $db,
              $table: $db.dishTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PlannedMealTableTableOrderingComposer
    extends Composer<_$AppDriftDatabase, $PlannedMealTableTable> {
  $$PlannedMealTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayIndex => $composableBuilder(
      column: $table.dayIndex, builder: (column) => ColumnOrderings(column));

  $$MealPlanTableTableOrderingComposer get mealPlanId {
    final $$MealPlanTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealPlanId,
        referencedTable: $db.mealPlanTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealPlanTableTableOrderingComposer(
              $db: $db,
              $table: $db.mealPlanTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MealSlotTableTableOrderingComposer get mealSlotId {
    final $$MealSlotTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealSlotId,
        referencedTable: $db.mealSlotTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealSlotTableTableOrderingComposer(
              $db: $db,
              $table: $db.mealSlotTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DishTableTableOrderingComposer get dishId {
    final $$DishTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dishId,
        referencedTable: $db.dishTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishTableTableOrderingComposer(
              $db: $db,
              $table: $db.dishTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PlannedMealTableTableAnnotationComposer
    extends Composer<_$AppDriftDatabase, $PlannedMealTableTable> {
  $$PlannedMealTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dayIndex =>
      $composableBuilder(column: $table.dayIndex, builder: (column) => column);

  $$MealPlanTableTableAnnotationComposer get mealPlanId {
    final $$MealPlanTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealPlanId,
        referencedTable: $db.mealPlanTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealPlanTableTableAnnotationComposer(
              $db: $db,
              $table: $db.mealPlanTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MealSlotTableTableAnnotationComposer get mealSlotId {
    final $$MealSlotTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.mealSlotId,
        referencedTable: $db.mealSlotTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MealSlotTableTableAnnotationComposer(
              $db: $db,
              $table: $db.mealSlotTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$DishTableTableAnnotationComposer get dishId {
    final $$DishTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.dishId,
        referencedTable: $db.dishTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DishTableTableAnnotationComposer(
              $db: $db,
              $table: $db.dishTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PlannedMealTableTableTableManager extends RootTableManager<
    _$AppDriftDatabase,
    $PlannedMealTableTable,
    PlannedMealTableData,
    $$PlannedMealTableTableFilterComposer,
    $$PlannedMealTableTableOrderingComposer,
    $$PlannedMealTableTableAnnotationComposer,
    $$PlannedMealTableTableCreateCompanionBuilder,
    $$PlannedMealTableTableUpdateCompanionBuilder,
    (PlannedMealTableData, $$PlannedMealTableTableReferences),
    PlannedMealTableData,
    PrefetchHooks Function({bool mealPlanId, bool mealSlotId, bool dishId})> {
  $$PlannedMealTableTableTableManager(
      _$AppDriftDatabase db, $PlannedMealTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannedMealTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannedMealTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannedMealTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> mealPlanId = const Value.absent(),
            Value<int> mealSlotId = const Value.absent(),
            Value<int> dayIndex = const Value.absent(),
            Value<int> dishId = const Value.absent(),
          }) =>
              PlannedMealTableCompanion(
            id: id,
            mealPlanId: mealPlanId,
            mealSlotId: mealSlotId,
            dayIndex: dayIndex,
            dishId: dishId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int mealPlanId,
            required int mealSlotId,
            required int dayIndex,
            required int dishId,
          }) =>
              PlannedMealTableCompanion.insert(
            id: id,
            mealPlanId: mealPlanId,
            mealSlotId: mealSlotId,
            dayIndex: dayIndex,
            dishId: dishId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PlannedMealTableTable, PlannedMealTableData>(
                        table),
                    $$PlannedMealTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {mealPlanId = false, mealSlotId = false, dishId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (mealPlanId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.mealPlanId,
                    referencedTable:
                        $$PlannedMealTableTableReferences._mealPlanIdTable(db),
                    referencedColumn: $$PlannedMealTableTableReferences
                        ._mealPlanIdTable(db)
                        .id,
                  ) as T;
                }
                if (mealSlotId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.mealSlotId,
                    referencedTable:
                        $$PlannedMealTableTableReferences._mealSlotIdTable(db),
                    referencedColumn: $$PlannedMealTableTableReferences
                        ._mealSlotIdTable(db)
                        .id,
                  ) as T;
                }
                if (dishId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.dishId,
                    referencedTable:
                        $$PlannedMealTableTableReferences._dishIdTable(db),
                    referencedColumn:
                        $$PlannedMealTableTableReferences._dishIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PlannedMealTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDriftDatabase,
    $PlannedMealTableTable,
    PlannedMealTableData,
    $$PlannedMealTableTableFilterComposer,
    $$PlannedMealTableTableOrderingComposer,
    $$PlannedMealTableTableAnnotationComposer,
    $$PlannedMealTableTableCreateCompanionBuilder,
    $$PlannedMealTableTableUpdateCompanionBuilder,
    (PlannedMealTableData, $$PlannedMealTableTableReferences),
    PlannedMealTableData,
    PrefetchHooks Function({bool mealPlanId, bool mealSlotId, bool dishId})>;

class $AppDriftDatabaseManager {
  final _$AppDriftDatabase _db;
  $AppDriftDatabaseManager(this._db);
  $$SupermarketTableTableTableManager get supermarketTable =>
      $$SupermarketTableTableTableManager(_db, _db.supermarketTable);
  $$ProductFamilyTableTableTableManager get productFamilyTable =>
      $$ProductFamilyTableTableTableManager(_db, _db.productFamilyTable);
  $$ProductItemTableTableTableManager get productItemTable =>
      $$ProductItemTableTableTableManager(_db, _db.productItemTable);
  $$CatalogProductTableTableTableManager get catalogProductTable =>
      $$CatalogProductTableTableTableManager(_db, _db.catalogProductTable);
  $$PriceRecordTableTableTableManager get priceRecordTable =>
      $$PriceRecordTableTableTableManager(_db, _db.priceRecordTable);
  $$ShoppingListTableTableTableManager get shoppingListTable =>
      $$ShoppingListTableTableTableManager(_db, _db.shoppingListTable);
  $$ExternalStoreMappingTableTableTableManager get externalStoreMappingTable =>
      $$ExternalStoreMappingTableTableTableManager(
          _db, _db.externalStoreMappingTable);
  $$ExternalPriceObservationTableTableTableManager
      get externalPriceObservationTable =>
          $$ExternalPriceObservationTableTableTableManager(
              _db, _db.externalPriceObservationTable);
  $$DishTableTableTableManager get dishTable =>
      $$DishTableTableTableManager(_db, _db.dishTable);
  $$DishIngredientTableTableTableManager get dishIngredientTable =>
      $$DishIngredientTableTableTableManager(_db, _db.dishIngredientTable);
  $$MealPlanTableTableTableManager get mealPlanTable =>
      $$MealPlanTableTableTableManager(_db, _db.mealPlanTable);
  $$MealSlotTableTableTableManager get mealSlotTable =>
      $$MealSlotTableTableTableManager(_db, _db.mealSlotTable);
  $$PlannedMealTableTableTableManager get plannedMealTable =>
      $$PlannedMealTableTableTableManager(_db, _db.plannedMealTable);
}
