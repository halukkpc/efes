// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AssetsTable extends Assets with TableInfo<$AssetsTable, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortNameMeta = const VerificationMeta(
    'shortName',
  );
  @override
  late final GeneratedColumn<String> shortName = GeneratedColumn<String>(
    'short_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AssetCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AssetCategory>($AssetsTable.$convertercategory);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    shortName,
    category,
    unit,
    sortOrder,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('short_name')) {
      context.handle(
        _shortNameMeta,
        shortName.isAcceptableOrUnknown(data['short_name']!, _shortNameMeta),
      );
    } else if (isInserting) {
      context.missing(_shortNameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      shortName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_name'],
      )!,
      category: $AssetsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }

  static TypeConverter<AssetCategory, String> $convertercategory =
      const AssetCategoryConverter();
}

class Asset extends DataClass implements Insertable<Asset> {
  final String id;
  final String name;
  final String shortName;
  final AssetCategory category;
  final String unit;
  final int sortOrder;
  final bool isFavorite;
  const Asset({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.unit,
    required this.sortOrder,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['short_name'] = Variable<String>(shortName);
    {
      map['category'] = Variable<String>(
        $AssetsTable.$convertercategory.toSql(category),
      );
    }
    map['unit'] = Variable<String>(unit);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      name: Value(name),
      shortName: Value(shortName),
      category: Value(category),
      unit: Value(unit),
      sortOrder: Value(sortOrder),
      isFavorite: Value(isFavorite),
    );
  }

  factory Asset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      shortName: serializer.fromJson<String>(json['shortName']),
      category: serializer.fromJson<AssetCategory>(json['category']),
      unit: serializer.fromJson<String>(json['unit']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'shortName': serializer.toJson<String>(shortName),
      'category': serializer.toJson<AssetCategory>(category),
      'unit': serializer.toJson<String>(unit),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  Asset copyWith({
    String? id,
    String? name,
    String? shortName,
    AssetCategory? category,
    String? unit,
    int? sortOrder,
    bool? isFavorite,
  }) => Asset(
    id: id ?? this.id,
    name: name ?? this.name,
    shortName: shortName ?? this.shortName,
    category: category ?? this.category,
    unit: unit ?? this.unit,
    sortOrder: sortOrder ?? this.sortOrder,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      shortName: data.shortName.present ? data.shortName.value : this.shortName,
      category: data.category.present ? data.category.value : this.category,
      unit: data.unit.present ? data.unit.value : this.unit,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('category: $category, ')
          ..write('unit: $unit, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, shortName, category, unit, sortOrder, isFavorite);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.name == this.name &&
          other.shortName == this.shortName &&
          other.category == this.category &&
          other.unit == this.unit &&
          other.sortOrder == this.sortOrder &&
          other.isFavorite == this.isFavorite);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> shortName;
  final Value<AssetCategory> category;
  final Value<String> unit;
  final Value<int> sortOrder;
  final Value<bool> isFavorite;
  final Value<int> rowid;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.shortName = const Value.absent(),
    this.category = const Value.absent(),
    this.unit = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetsCompanion.insert({
    required String id,
    required String name,
    required String shortName,
    required AssetCategory category,
    required String unit,
    this.sortOrder = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       shortName = Value(shortName),
       category = Value(category),
       unit = Value(unit);
  static Insertable<Asset> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? shortName,
    Expression<String>? category,
    Expression<String>? unit,
    Expression<int>? sortOrder,
    Expression<bool>? isFavorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (shortName != null) 'short_name': shortName,
      if (category != null) 'category': category,
      if (unit != null) 'unit': unit,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? shortName,
    Value<AssetCategory>? category,
    Value<String>? unit,
    Value<int>? sortOrder,
    Value<bool>? isFavorite,
    Value<int>? rowid,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      sortOrder: sortOrder ?? this.sortOrder,
      isFavorite: isFavorite ?? this.isFavorite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (shortName.present) {
      map['short_name'] = Variable<String>(shortName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $AssetsTable.$convertercategory.toSql(category.value),
      );
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('shortName: $shortName, ')
          ..write('category: $category, ')
          ..write('unit: $unit, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PriceQuotesTable extends PriceQuotes
    with TableInfo<$PriceQuotesTable, PriceQuote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceQuotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id)',
    ),
  );
  static const VerificationMeta _buyMeta = const VerificationMeta('buy');
  @override
  late final GeneratedColumn<double> buy = GeneratedColumn<double>(
    'buy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellMeta = const VerificationMeta('sell');
  @override
  late final GeneratedColumn<double> sell = GeneratedColumn<double>(
    'sell',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changePercentMeta = const VerificationMeta(
    'changePercent',
  );
  @override
  late final GeneratedColumn<double> changePercent = GeneratedColumn<double>(
    'change_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PriceDirection, String>
  changeDirection = GeneratedColumn<String>(
    'change_direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<PriceDirection>($PriceQuotesTable.$converterchangeDirection);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('truncgil'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    assetId,
    buy,
    sell,
    changePercent,
    changeDirection,
    updatedAt,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_quotes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceQuote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('buy')) {
      context.handle(
        _buyMeta,
        buy.isAcceptableOrUnknown(data['buy']!, _buyMeta),
      );
    } else if (isInserting) {
      context.missing(_buyMeta);
    }
    if (data.containsKey('sell')) {
      context.handle(
        _sellMeta,
        sell.isAcceptableOrUnknown(data['sell']!, _sellMeta),
      );
    } else if (isInserting) {
      context.missing(_sellMeta);
    }
    if (data.containsKey('change_percent')) {
      context.handle(
        _changePercentMeta,
        changePercent.isAcceptableOrUnknown(
          data['change_percent']!,
          _changePercentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changePercentMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  PriceQuote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceQuote(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      buy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}buy'],
      )!,
      sell: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sell'],
      )!,
      changePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}change_percent'],
      )!,
      changeDirection: $PriceQuotesTable.$converterchangeDirection.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}change_direction'],
        )!,
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $PriceQuotesTable createAlias(String alias) {
    return $PriceQuotesTable(attachedDatabase, alias);
  }

  static TypeConverter<PriceDirection, String> $converterchangeDirection =
      const PriceDirectionConverter();
}

class PriceQuote extends DataClass implements Insertable<PriceQuote> {
  final String assetId;
  final double buy;
  final double sell;
  final double changePercent;

  /// changeDirection, changePercent işaretinden türetilir (API doğrudan vermez).
  final PriceDirection changeDirection;
  final DateTime updatedAt;
  final String source;
  const PriceQuote({
    required this.assetId,
    required this.buy,
    required this.sell,
    required this.changePercent,
    required this.changeDirection,
    required this.updatedAt,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<String>(assetId);
    map['buy'] = Variable<double>(buy);
    map['sell'] = Variable<double>(sell);
    map['change_percent'] = Variable<double>(changePercent);
    {
      map['change_direction'] = Variable<String>(
        $PriceQuotesTable.$converterchangeDirection.toSql(changeDirection),
      );
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['source'] = Variable<String>(source);
    return map;
  }

  PriceQuotesCompanion toCompanion(bool nullToAbsent) {
    return PriceQuotesCompanion(
      assetId: Value(assetId),
      buy: Value(buy),
      sell: Value(sell),
      changePercent: Value(changePercent),
      changeDirection: Value(changeDirection),
      updatedAt: Value(updatedAt),
      source: Value(source),
    );
  }

  factory PriceQuote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceQuote(
      assetId: serializer.fromJson<String>(json['assetId']),
      buy: serializer.fromJson<double>(json['buy']),
      sell: serializer.fromJson<double>(json['sell']),
      changePercent: serializer.fromJson<double>(json['changePercent']),
      changeDirection: serializer.fromJson<PriceDirection>(
        json['changeDirection'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<String>(assetId),
      'buy': serializer.toJson<double>(buy),
      'sell': serializer.toJson<double>(sell),
      'changePercent': serializer.toJson<double>(changePercent),
      'changeDirection': serializer.toJson<PriceDirection>(changeDirection),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'source': serializer.toJson<String>(source),
    };
  }

  PriceQuote copyWith({
    String? assetId,
    double? buy,
    double? sell,
    double? changePercent,
    PriceDirection? changeDirection,
    DateTime? updatedAt,
    String? source,
  }) => PriceQuote(
    assetId: assetId ?? this.assetId,
    buy: buy ?? this.buy,
    sell: sell ?? this.sell,
    changePercent: changePercent ?? this.changePercent,
    changeDirection: changeDirection ?? this.changeDirection,
    updatedAt: updatedAt ?? this.updatedAt,
    source: source ?? this.source,
  );
  PriceQuote copyWithCompanion(PriceQuotesCompanion data) {
    return PriceQuote(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      buy: data.buy.present ? data.buy.value : this.buy,
      sell: data.sell.present ? data.sell.value : this.sell,
      changePercent: data.changePercent.present
          ? data.changePercent.value
          : this.changePercent,
      changeDirection: data.changeDirection.present
          ? data.changeDirection.value
          : this.changeDirection,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceQuote(')
          ..write('assetId: $assetId, ')
          ..write('buy: $buy, ')
          ..write('sell: $sell, ')
          ..write('changePercent: $changePercent, ')
          ..write('changeDirection: $changeDirection, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    assetId,
    buy,
    sell,
    changePercent,
    changeDirection,
    updatedAt,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceQuote &&
          other.assetId == this.assetId &&
          other.buy == this.buy &&
          other.sell == this.sell &&
          other.changePercent == this.changePercent &&
          other.changeDirection == this.changeDirection &&
          other.updatedAt == this.updatedAt &&
          other.source == this.source);
}

class PriceQuotesCompanion extends UpdateCompanion<PriceQuote> {
  final Value<String> assetId;
  final Value<double> buy;
  final Value<double> sell;
  final Value<double> changePercent;
  final Value<PriceDirection> changeDirection;
  final Value<DateTime> updatedAt;
  final Value<String> source;
  final Value<int> rowid;
  const PriceQuotesCompanion({
    this.assetId = const Value.absent(),
    this.buy = const Value.absent(),
    this.sell = const Value.absent(),
    this.changePercent = const Value.absent(),
    this.changeDirection = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PriceQuotesCompanion.insert({
    required String assetId,
    required double buy,
    required double sell,
    required double changePercent,
    required PriceDirection changeDirection,
    required DateTime updatedAt,
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : assetId = Value(assetId),
       buy = Value(buy),
       sell = Value(sell),
       changePercent = Value(changePercent),
       changeDirection = Value(changeDirection),
       updatedAt = Value(updatedAt);
  static Insertable<PriceQuote> custom({
    Expression<String>? assetId,
    Expression<double>? buy,
    Expression<double>? sell,
    Expression<double>? changePercent,
    Expression<String>? changeDirection,
    Expression<DateTime>? updatedAt,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (buy != null) 'buy': buy,
      if (sell != null) 'sell': sell,
      if (changePercent != null) 'change_percent': changePercent,
      if (changeDirection != null) 'change_direction': changeDirection,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PriceQuotesCompanion copyWith({
    Value<String>? assetId,
    Value<double>? buy,
    Value<double>? sell,
    Value<double>? changePercent,
    Value<PriceDirection>? changeDirection,
    Value<DateTime>? updatedAt,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return PriceQuotesCompanion(
      assetId: assetId ?? this.assetId,
      buy: buy ?? this.buy,
      sell: sell ?? this.sell,
      changePercent: changePercent ?? this.changePercent,
      changeDirection: changeDirection ?? this.changeDirection,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (buy.present) {
      map['buy'] = Variable<double>(buy.value);
    }
    if (sell.present) {
      map['sell'] = Variable<double>(sell.value);
    }
    if (changePercent.present) {
      map['change_percent'] = Variable<double>(changePercent.value);
    }
    if (changeDirection.present) {
      map['change_direction'] = Variable<String>(
        $PriceQuotesTable.$converterchangeDirection.toSql(
          changeDirection.value,
        ),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceQuotesCompanion(')
          ..write('assetId: $assetId, ')
          ..write('buy: $buy, ')
          ..write('sell: $sell, ')
          ..write('changePercent: $changePercent, ')
          ..write('changeDirection: $changeDirection, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PortfolioItemsTable extends PortfolioItems
    with TableInfo<$PortfolioItemsTable, PortfolioItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortfolioItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avgCostTryMeta = const VerificationMeta(
    'avgCostTry',
  );
  @override
  late final GeneratedColumn<double> avgCostTry = GeneratedColumn<double>(
    'avg_cost_try',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetId,
    amount,
    avgCostTry,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolio_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PortfolioItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('avg_cost_try')) {
      context.handle(
        _avgCostTryMeta,
        avgCostTry.isAcceptableOrUnknown(
          data['avg_cost_try']!,
          _avgCostTryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avgCostTryMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      avgCostTry: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_cost_try'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $PortfolioItemsTable createAlias(String alias) {
    return $PortfolioItemsTable(attachedDatabase, alias);
  }
}

class PortfolioItem extends DataClass implements Insertable<PortfolioItem> {
  final int id;
  final String assetId;
  final double amount;
  final double avgCostTry;
  final DateTime addedAt;
  const PortfolioItem({
    required this.id,
    required this.assetId,
    required this.amount,
    required this.avgCostTry,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['asset_id'] = Variable<String>(assetId);
    map['amount'] = Variable<double>(amount);
    map['avg_cost_try'] = Variable<double>(avgCostTry);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  PortfolioItemsCompanion toCompanion(bool nullToAbsent) {
    return PortfolioItemsCompanion(
      id: Value(id),
      assetId: Value(assetId),
      amount: Value(amount),
      avgCostTry: Value(avgCostTry),
      addedAt: Value(addedAt),
    );
  }

  factory PortfolioItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioItem(
      id: serializer.fromJson<int>(json['id']),
      assetId: serializer.fromJson<String>(json['assetId']),
      amount: serializer.fromJson<double>(json['amount']),
      avgCostTry: serializer.fromJson<double>(json['avgCostTry']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'assetId': serializer.toJson<String>(assetId),
      'amount': serializer.toJson<double>(amount),
      'avgCostTry': serializer.toJson<double>(avgCostTry),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  PortfolioItem copyWith({
    int? id,
    String? assetId,
    double? amount,
    double? avgCostTry,
    DateTime? addedAt,
  }) => PortfolioItem(
    id: id ?? this.id,
    assetId: assetId ?? this.assetId,
    amount: amount ?? this.amount,
    avgCostTry: avgCostTry ?? this.avgCostTry,
    addedAt: addedAt ?? this.addedAt,
  );
  PortfolioItem copyWithCompanion(PortfolioItemsCompanion data) {
    return PortfolioItem(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      amount: data.amount.present ? data.amount.value : this.amount,
      avgCostTry: data.avgCostTry.present
          ? data.avgCostTry.value
          : this.avgCostTry,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioItem(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('amount: $amount, ')
          ..write('avgCostTry: $avgCostTry, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, assetId, amount, avgCostTry, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioItem &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.amount == this.amount &&
          other.avgCostTry == this.avgCostTry &&
          other.addedAt == this.addedAt);
}

class PortfolioItemsCompanion extends UpdateCompanion<PortfolioItem> {
  final Value<int> id;
  final Value<String> assetId;
  final Value<double> amount;
  final Value<double> avgCostTry;
  final Value<DateTime> addedAt;
  const PortfolioItemsCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.amount = const Value.absent(),
    this.avgCostTry = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  PortfolioItemsCompanion.insert({
    this.id = const Value.absent(),
    required String assetId,
    required double amount,
    required double avgCostTry,
    required DateTime addedAt,
  }) : assetId = Value(assetId),
       amount = Value(amount),
       avgCostTry = Value(avgCostTry),
       addedAt = Value(addedAt);
  static Insertable<PortfolioItem> custom({
    Expression<int>? id,
    Expression<String>? assetId,
    Expression<double>? amount,
    Expression<double>? avgCostTry,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (amount != null) 'amount': amount,
      if (avgCostTry != null) 'avg_cost_try': avgCostTry,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  PortfolioItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? assetId,
    Value<double>? amount,
    Value<double>? avgCostTry,
    Value<DateTime>? addedAt,
  }) {
    return PortfolioItemsCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      amount: amount ?? this.amount,
      avgCostTry: avgCostTry ?? this.avgCostTry,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (avgCostTry.present) {
      map['avg_cost_try'] = Variable<double>(avgCostTry.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioItemsCompanion(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('amount: $amount, ')
          ..write('avgCostTry: $avgCostTry, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $PriceQuotesTable priceQuotes = $PriceQuotesTable(this);
  late final $PortfolioItemsTable portfolioItems = $PortfolioItemsTable(this);
  late final AssetsDao assetsDao = AssetsDao(this as AppDatabase);
  late final PriceQuotesDao priceQuotesDao = PriceQuotesDao(
    this as AppDatabase,
  );
  late final PortfolioItemsDao portfolioItemsDao = PortfolioItemsDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    assets,
    priceQuotes,
    portfolioItems,
  ];
}

typedef $$AssetsTableCreateCompanionBuilder =
    AssetsCompanion Function({
      required String id,
      required String name,
      required String shortName,
      required AssetCategory category,
      required String unit,
      Value<int> sortOrder,
      Value<bool> isFavorite,
      Value<int> rowid,
    });
typedef $$AssetsTableUpdateCompanionBuilder =
    AssetsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> shortName,
      Value<AssetCategory> category,
      Value<String> unit,
      Value<int> sortOrder,
      Value<bool> isFavorite,
      Value<int> rowid,
    });

final class $$AssetsTableReferences
    extends BaseReferences<_$AppDatabase, $AssetsTable, Asset> {
  $$AssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PriceQuotesTable, List<PriceQuote>>
  _priceQuotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.priceQuotes,
    aliasName: 'assets__id__price_quotes__asset_id',
  );

  $$PriceQuotesTableProcessedTableManager get priceQuotesRefs {
    final manager = $$PriceQuotesTableTableManager(
      $_db,
      $_db.priceQuotes,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceQuotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PortfolioItemsTable, List<PortfolioItem>>
  _portfolioItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.portfolioItems,
    aliasName: 'assets__id__portfolio_items__asset_id',
  );

  $$PortfolioItemsTableProcessedTableManager get portfolioItemsRefs {
    final manager = $$PortfolioItemsTableTableManager(
      $_db,
      $_db.portfolioItems,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_portfolioItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AssetCategory, AssetCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> priceQuotesRefs(
    Expression<bool> Function($$PriceQuotesTableFilterComposer f) f,
  ) {
    final $$PriceQuotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceQuotes,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceQuotesTableFilterComposer(
            $db: $db,
            $table: $db.priceQuotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> portfolioItemsRefs(
    Expression<bool> Function($$PortfolioItemsTableFilterComposer f) f,
  ) {
    final $$PortfolioItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.portfolioItems,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfolioItemsTableFilterComposer(
            $db: $db,
            $table: $db.portfolioItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortName => $composableBuilder(
    column: $table.shortName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get shortName =>
      $composableBuilder(column: $table.shortName, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AssetCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  Expression<T> priceQuotesRefs<T extends Object>(
    Expression<T> Function($$PriceQuotesTableAnnotationComposer a) f,
  ) {
    final $$PriceQuotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceQuotes,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceQuotesTableAnnotationComposer(
            $db: $db,
            $table: $db.priceQuotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> portfolioItemsRefs<T extends Object>(
    Expression<T> Function($$PortfolioItemsTableAnnotationComposer a) f,
  ) {
    final $$PortfolioItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.portfolioItems,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PortfolioItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.portfolioItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetsTable,
          Asset,
          $$AssetsTableFilterComposer,
          $$AssetsTableOrderingComposer,
          $$AssetsTableAnnotationComposer,
          $$AssetsTableCreateCompanionBuilder,
          $$AssetsTableUpdateCompanionBuilder,
          (Asset, $$AssetsTableReferences),
          Asset,
          PrefetchHooks Function({
            bool priceQuotesRefs,
            bool portfolioItemsRefs,
          })
        > {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> shortName = const Value.absent(),
                Value<AssetCategory> category = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                name: name,
                shortName: shortName,
                category: category,
                unit: unit,
                sortOrder: sortOrder,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String shortName,
                required AssetCategory category,
                required String unit,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                name: name,
                shortName: shortName,
                category: category,
                unit: unit,
                sortOrder: sortOrder,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$AssetsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({priceQuotesRefs = false, portfolioItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (priceQuotesRefs) db.priceQuotes,
                    if (portfolioItemsRefs) db.portfolioItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (priceQuotesRefs)
                        await $_getPrefetchedData<
                          Asset,
                          $AssetsTable,
                          PriceQuote
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._priceQuotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceQuotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.assetId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (portfolioItemsRefs)
                        await $_getPrefetchedData<
                          Asset,
                          $AssetsTable,
                          PortfolioItem
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._portfolioItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).portfolioItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.assetId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetsTable,
      Asset,
      $$AssetsTableFilterComposer,
      $$AssetsTableOrderingComposer,
      $$AssetsTableAnnotationComposer,
      $$AssetsTableCreateCompanionBuilder,
      $$AssetsTableUpdateCompanionBuilder,
      (Asset, $$AssetsTableReferences),
      Asset,
      PrefetchHooks Function({bool priceQuotesRefs, bool portfolioItemsRefs})
    >;
typedef $$PriceQuotesTableCreateCompanionBuilder =
    PriceQuotesCompanion Function({
      required String assetId,
      required double buy,
      required double sell,
      required double changePercent,
      required PriceDirection changeDirection,
      required DateTime updatedAt,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$PriceQuotesTableUpdateCompanionBuilder =
    PriceQuotesCompanion Function({
      Value<String> assetId,
      Value<double> buy,
      Value<double> sell,
      Value<double> changePercent,
      Value<PriceDirection> changeDirection,
      Value<DateTime> updatedAt,
      Value<String> source,
      Value<int> rowid,
    });

final class $$PriceQuotesTableReferences
    extends BaseReferences<_$AppDatabase, $PriceQuotesTable, PriceQuote> {
  $$PriceQuotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('price_quotes__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PriceQuotesTableFilterComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get buy => $composableBuilder(
    column: $table.buy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sell => $composableBuilder(
    column: $table.sell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get changePercent => $composableBuilder(
    column: $table.changePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PriceDirection, PriceDirection, String>
  get changeDirection => $composableBuilder(
    column: $table.changeDirection,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceQuotesTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get buy => $composableBuilder(
    column: $table.buy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sell => $composableBuilder(
    column: $table.sell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get changePercent => $composableBuilder(
    column: $table.changePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeDirection => $composableBuilder(
    column: $table.changeDirection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceQuotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceQuotesTable> {
  $$PriceQuotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get buy =>
      $composableBuilder(column: $table.buy, builder: (column) => column);

  GeneratedColumn<double> get sell =>
      $composableBuilder(column: $table.sell, builder: (column) => column);

  GeneratedColumn<double> get changePercent => $composableBuilder(
    column: $table.changePercent,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PriceDirection, String>
  get changeDirection => $composableBuilder(
    column: $table.changeDirection,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceQuotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceQuotesTable,
          PriceQuote,
          $$PriceQuotesTableFilterComposer,
          $$PriceQuotesTableOrderingComposer,
          $$PriceQuotesTableAnnotationComposer,
          $$PriceQuotesTableCreateCompanionBuilder,
          $$PriceQuotesTableUpdateCompanionBuilder,
          (PriceQuote, $$PriceQuotesTableReferences),
          PriceQuote,
          PrefetchHooks Function({bool assetId})
        > {
  $$PriceQuotesTableTableManager(_$AppDatabase db, $PriceQuotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceQuotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceQuotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceQuotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> assetId = const Value.absent(),
                Value<double> buy = const Value.absent(),
                Value<double> sell = const Value.absent(),
                Value<double> changePercent = const Value.absent(),
                Value<PriceDirection> changeDirection = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceQuotesCompanion(
                assetId: assetId,
                buy: buy,
                sell: sell,
                changePercent: changePercent,
                changeDirection: changeDirection,
                updatedAt: updatedAt,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String assetId,
                required double buy,
                required double sell,
                required double changePercent,
                required PriceDirection changeDirection,
                required DateTime updatedAt,
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceQuotesCompanion.insert(
                assetId: assetId,
                buy: buy,
                sell: sell,
                changePercent: changePercent,
                changeDirection: changeDirection,
                updatedAt: updatedAt,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PriceQuotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (assetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assetId,
                                referencedTable: $$PriceQuotesTableReferences
                                    ._assetIdTable(db),
                                referencedColumn: $$PriceQuotesTableReferences
                                    ._assetIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PriceQuotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceQuotesTable,
      PriceQuote,
      $$PriceQuotesTableFilterComposer,
      $$PriceQuotesTableOrderingComposer,
      $$PriceQuotesTableAnnotationComposer,
      $$PriceQuotesTableCreateCompanionBuilder,
      $$PriceQuotesTableUpdateCompanionBuilder,
      (PriceQuote, $$PriceQuotesTableReferences),
      PriceQuote,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$PortfolioItemsTableCreateCompanionBuilder =
    PortfolioItemsCompanion Function({
      Value<int> id,
      required String assetId,
      required double amount,
      required double avgCostTry,
      required DateTime addedAt,
    });
typedef $$PortfolioItemsTableUpdateCompanionBuilder =
    PortfolioItemsCompanion Function({
      Value<int> id,
      Value<String> assetId,
      Value<double> amount,
      Value<double> avgCostTry,
      Value<DateTime> addedAt,
    });

final class $$PortfolioItemsTableReferences
    extends BaseReferences<_$AppDatabase, $PortfolioItemsTable, PortfolioItem> {
  $$PortfolioItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('portfolio_items__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<String>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PortfolioItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PortfolioItemsTable> {
  $$PortfolioItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgCostTry => $composableBuilder(
    column: $table.avgCostTry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PortfolioItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PortfolioItemsTable> {
  $$PortfolioItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgCostTry => $composableBuilder(
    column: $table.avgCostTry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PortfolioItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PortfolioItemsTable> {
  $$PortfolioItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get avgCostTry => $composableBuilder(
    column: $table.avgCostTry,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PortfolioItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PortfolioItemsTable,
          PortfolioItem,
          $$PortfolioItemsTableFilterComposer,
          $$PortfolioItemsTableOrderingComposer,
          $$PortfolioItemsTableAnnotationComposer,
          $$PortfolioItemsTableCreateCompanionBuilder,
          $$PortfolioItemsTableUpdateCompanionBuilder,
          (PortfolioItem, $$PortfolioItemsTableReferences),
          PortfolioItem,
          PrefetchHooks Function({bool assetId})
        > {
  $$PortfolioItemsTableTableManager(
    _$AppDatabase db,
    $PortfolioItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfolioItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortfolioItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortfolioItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double> avgCostTry = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => PortfolioItemsCompanion(
                id: id,
                assetId: assetId,
                amount: amount,
                avgCostTry: avgCostTry,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String assetId,
                required double amount,
                required double avgCostTry,
                required DateTime addedAt,
              }) => PortfolioItemsCompanion.insert(
                id: id,
                assetId: assetId,
                amount: amount,
                avgCostTry: avgCostTry,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PortfolioItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (assetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assetId,
                                referencedTable: $$PortfolioItemsTableReferences
                                    ._assetIdTable(db),
                                referencedColumn:
                                    $$PortfolioItemsTableReferences
                                        ._assetIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PortfolioItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PortfolioItemsTable,
      PortfolioItem,
      $$PortfolioItemsTableFilterComposer,
      $$PortfolioItemsTableOrderingComposer,
      $$PortfolioItemsTableAnnotationComposer,
      $$PortfolioItemsTableCreateCompanionBuilder,
      $$PortfolioItemsTableUpdateCompanionBuilder,
      (PortfolioItem, $$PortfolioItemsTableReferences),
      PortfolioItem,
      PrefetchHooks Function({bool assetId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$PriceQuotesTableTableManager get priceQuotes =>
      $$PriceQuotesTableTableManager(_db, _db.priceQuotes);
  $$PortfolioItemsTableTableManager get portfolioItems =>
      $$PortfolioItemsTableTableManager(_db, _db.portfolioItems);
}

mixin _$AssetsDaoMixin on DatabaseAccessor<AppDatabase> {
  $AssetsTable get assets => attachedDatabase.assets;
  AssetsDaoManager get managers => AssetsDaoManager(this);
}

class AssetsDaoManager {
  final _$AssetsDaoMixin _db;
  AssetsDaoManager(this._db);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db.attachedDatabase, _db.assets);
}

mixin _$PriceQuotesDaoMixin on DatabaseAccessor<AppDatabase> {
  $AssetsTable get assets => attachedDatabase.assets;
  $PriceQuotesTable get priceQuotes => attachedDatabase.priceQuotes;
  PriceQuotesDaoManager get managers => PriceQuotesDaoManager(this);
}

class PriceQuotesDaoManager {
  final _$PriceQuotesDaoMixin _db;
  PriceQuotesDaoManager(this._db);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db.attachedDatabase, _db.assets);
  $$PriceQuotesTableTableManager get priceQuotes =>
      $$PriceQuotesTableTableManager(_db.attachedDatabase, _db.priceQuotes);
}

mixin _$PortfolioItemsDaoMixin on DatabaseAccessor<AppDatabase> {
  $AssetsTable get assets => attachedDatabase.assets;
  $PortfolioItemsTable get portfolioItems => attachedDatabase.portfolioItems;
  PortfolioItemsDaoManager get managers => PortfolioItemsDaoManager(this);
}

class PortfolioItemsDaoManager {
  final _$PortfolioItemsDaoMixin _db;
  PortfolioItemsDaoManager(this._db);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db.attachedDatabase, _db.assets);
  $$PortfolioItemsTableTableManager get portfolioItems =>
      $$PortfolioItemsTableTableManager(
        _db.attachedDatabase,
        _db.portfolioItems,
      );
}
