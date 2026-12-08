// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_database.dart';

// ignore_for_file: type=lint
class $TransactionRowsTable extends TransactionRows
    with TableInfo<$TransactionRowsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookedAtMeta = const VerificationMeta(
    'bookedAt',
  );
  @override
  late final GeneratedColumn<DateTime> bookedAt = GeneratedColumn<DateTime>(
    'booked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TransactionCategory, int>
  category =
      GeneratedColumn<int>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<TransactionCategory>(
        $TransactionRowsTable.$convertercategory,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    position,
    title,
    amount,
    currency,
    bookedAt,
    category,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('booked_at')) {
      context.handle(
        _bookedAtMeta,
        bookedAt.isAcceptableOrUnknown(data['booked_at']!, _bookedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_bookedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      bookedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}booked_at'],
      )!,
      category: $TransactionRowsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}category'],
        )!,
      ),
    );
  }

  @override
  $TransactionRowsTable createAlias(String alias) {
    return $TransactionRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TransactionCategory, int, int> $convertercategory =
      const EnumIndexConverter<TransactionCategory>(TransactionCategory.values);
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final int id;
  final int position;
  final String title;
  final double amount;
  final String currency;
  final DateTime bookedAt;
  final TransactionCategory category;
  const TransactionRow({
    required this.id,
    required this.position,
    required this.title,
    required this.amount,
    required this.currency,
    required this.bookedAt,
    required this.category,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['position'] = Variable<int>(position);
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<double>(amount);
    map['currency'] = Variable<String>(currency);
    map['booked_at'] = Variable<DateTime>(bookedAt);
    {
      map['category'] = Variable<int>(
        $TransactionRowsTable.$convertercategory.toSql(category),
      );
    }
    return map;
  }

  TransactionRowsCompanion toCompanion(bool nullToAbsent) {
    return TransactionRowsCompanion(
      id: Value(id),
      position: Value(position),
      title: Value(title),
      amount: Value(amount),
      currency: Value(currency),
      bookedAt: Value(bookedAt),
      category: Value(category),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<int>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<double>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      bookedAt: serializer.fromJson<DateTime>(json['bookedAt']),
      category: $TransactionRowsTable.$convertercategory.fromJson(
        serializer.fromJson<int>(json['category']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'position': serializer.toJson<int>(position),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<double>(amount),
      'currency': serializer.toJson<String>(currency),
      'bookedAt': serializer.toJson<DateTime>(bookedAt),
      'category': serializer.toJson<int>(
        $TransactionRowsTable.$convertercategory.toJson(category),
      ),
    };
  }

  TransactionRow copyWith({
    int? id,
    int? position,
    String? title,
    double? amount,
    String? currency,
    DateTime? bookedAt,
    TransactionCategory? category,
  }) => TransactionRow(
    id: id ?? this.id,
    position: position ?? this.position,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    bookedAt: bookedAt ?? this.bookedAt,
    category: category ?? this.category,
  );
  TransactionRow copyWithCompanion(TransactionRowsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      bookedAt: data.bookedAt.present ? data.bookedAt.value : this.bookedAt,
      category: data.category.present ? data.category.value : this.category,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('bookedAt: $bookedAt, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, position, title, amount, currency, bookedAt, category);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.position == this.position &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.bookedAt == this.bookedAt &&
          other.category == this.category);
}

class TransactionRowsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<int> id;
  final Value<int> position;
  final Value<String> title;
  final Value<double> amount;
  final Value<String> currency;
  final Value<DateTime> bookedAt;
  final Value<TransactionCategory> category;
  const TransactionRowsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.bookedAt = const Value.absent(),
    this.category = const Value.absent(),
  });
  TransactionRowsCompanion.insert({
    this.id = const Value.absent(),
    required int position,
    required String title,
    required double amount,
    required String currency,
    required DateTime bookedAt,
    required TransactionCategory category,
  }) : position = Value(position),
       title = Value(title),
       amount = Value(amount),
       currency = Value(currency),
       bookedAt = Value(bookedAt),
       category = Value(category);
  static Insertable<TransactionRow> custom({
    Expression<int>? id,
    Expression<int>? position,
    Expression<String>? title,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<DateTime>? bookedAt,
    Expression<int>? category,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (bookedAt != null) 'booked_at': bookedAt,
      if (category != null) 'category': category,
    });
  }

  TransactionRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? position,
    Value<String>? title,
    Value<double>? amount,
    Value<String>? currency,
    Value<DateTime>? bookedAt,
    Value<TransactionCategory>? category,
  }) {
    return TransactionRowsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      bookedAt: bookedAt ?? this.bookedAt,
      category: category ?? this.category,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (bookedAt.present) {
      map['booked_at'] = Variable<DateTime>(bookedAt.value);
    }
    if (category.present) {
      map['category'] = Variable<int>(
        $TransactionRowsTable.$convertercategory.toSql(category.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRowsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('bookedAt: $bookedAt, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }
}

class $RemoteKeysTable extends RemoteKeys
    with TableInfo<$RemoteKeysTable, RemoteKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemoteKeysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextCursorMeta = const VerificationMeta(
    'nextCursor',
  );
  @override
  late final GeneratedColumn<String> nextCursor = GeneratedColumn<String>(
    'next_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endReachedMeta = const VerificationMeta(
    'endReached',
  );
  @override
  late final GeneratedColumn<bool> endReached = GeneratedColumn<bool>(
    'end_reached',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("end_reached" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nextCursor, endReached];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'remote_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<RemoteKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('next_cursor')) {
      context.handle(
        _nextCursorMeta,
        nextCursor.isAcceptableOrUnknown(data['next_cursor']!, _nextCursorMeta),
      );
    }
    if (data.containsKey('end_reached')) {
      context.handle(
        _endReachedMeta,
        endReached.isAcceptableOrUnknown(data['end_reached']!, _endReachedMeta),
      );
    } else if (isInserting) {
      context.missing(_endReachedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RemoteKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RemoteKey(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nextCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_cursor'],
      ),
      endReached: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}end_reached'],
      )!,
    );
  }

  @override
  $RemoteKeysTable createAlias(String alias) {
    return $RemoteKeysTable(attachedDatabase, alias);
  }
}

class RemoteKey extends DataClass implements Insertable<RemoteKey> {
  final int id;
  final String? nextCursor;
  final bool endReached;
  const RemoteKey({
    required this.id,
    this.nextCursor,
    required this.endReached,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || nextCursor != null) {
      map['next_cursor'] = Variable<String>(nextCursor);
    }
    map['end_reached'] = Variable<bool>(endReached);
    return map;
  }

  RemoteKeysCompanion toCompanion(bool nullToAbsent) {
    return RemoteKeysCompanion(
      id: Value(id),
      nextCursor: nextCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(nextCursor),
      endReached: Value(endReached),
    );
  }

  factory RemoteKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RemoteKey(
      id: serializer.fromJson<int>(json['id']),
      nextCursor: serializer.fromJson<String?>(json['nextCursor']),
      endReached: serializer.fromJson<bool>(json['endReached']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nextCursor': serializer.toJson<String?>(nextCursor),
      'endReached': serializer.toJson<bool>(endReached),
    };
  }

  RemoteKey copyWith({
    int? id,
    Value<String?> nextCursor = const Value.absent(),
    bool? endReached,
  }) => RemoteKey(
    id: id ?? this.id,
    nextCursor: nextCursor.present ? nextCursor.value : this.nextCursor,
    endReached: endReached ?? this.endReached,
  );
  RemoteKey copyWithCompanion(RemoteKeysCompanion data) {
    return RemoteKey(
      id: data.id.present ? data.id.value : this.id,
      nextCursor: data.nextCursor.present
          ? data.nextCursor.value
          : this.nextCursor,
      endReached: data.endReached.present
          ? data.endReached.value
          : this.endReached,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RemoteKey(')
          ..write('id: $id, ')
          ..write('nextCursor: $nextCursor, ')
          ..write('endReached: $endReached')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nextCursor, endReached);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RemoteKey &&
          other.id == this.id &&
          other.nextCursor == this.nextCursor &&
          other.endReached == this.endReached);
}

class RemoteKeysCompanion extends UpdateCompanion<RemoteKey> {
  final Value<int> id;
  final Value<String?> nextCursor;
  final Value<bool> endReached;
  const RemoteKeysCompanion({
    this.id = const Value.absent(),
    this.nextCursor = const Value.absent(),
    this.endReached = const Value.absent(),
  });
  RemoteKeysCompanion.insert({
    this.id = const Value.absent(),
    this.nextCursor = const Value.absent(),
    required bool endReached,
  }) : endReached = Value(endReached);
  static Insertable<RemoteKey> custom({
    Expression<int>? id,
    Expression<String>? nextCursor,
    Expression<bool>? endReached,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nextCursor != null) 'next_cursor': nextCursor,
      if (endReached != null) 'end_reached': endReached,
    });
  }

  RemoteKeysCompanion copyWith({
    Value<int>? id,
    Value<String?>? nextCursor,
    Value<bool>? endReached,
  }) {
    return RemoteKeysCompanion(
      id: id ?? this.id,
      nextCursor: nextCursor ?? this.nextCursor,
      endReached: endReached ?? this.endReached,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nextCursor.present) {
      map['next_cursor'] = Variable<String>(nextCursor.value);
    }
    if (endReached.present) {
      map['end_reached'] = Variable<bool>(endReached.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemoteKeysCompanion(')
          ..write('id: $id, ')
          ..write('nextCursor: $nextCursor, ')
          ..write('endReached: $endReached')
          ..write(')'))
        .toString();
  }
}

abstract class _$TransactionDatabase extends GeneratedDatabase {
  _$TransactionDatabase(QueryExecutor e) : super(e);
  $TransactionDatabaseManager get managers => $TransactionDatabaseManager(this);
  late final $TransactionRowsTable transactionRows = $TransactionRowsTable(
    this,
  );
  late final $RemoteKeysTable remoteKeys = $RemoteKeysTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactionRows,
    remoteKeys,
  ];
}

typedef $$TransactionRowsTableCreateCompanionBuilder =
    TransactionRowsCompanion Function({
      Value<int> id,
      required int position,
      required String title,
      required double amount,
      required String currency,
      required DateTime bookedAt,
      required TransactionCategory category,
    });
typedef $$TransactionRowsTableUpdateCompanionBuilder =
    TransactionRowsCompanion Function({
      Value<int> id,
      Value<int> position,
      Value<String> title,
      Value<double> amount,
      Value<String> currency,
      Value<DateTime> bookedAt,
      Value<TransactionCategory> category,
    });

class $$TransactionRowsTableFilterComposer
    extends Composer<_$TransactionDatabase, $TransactionRowsTable> {
  $$TransactionRowsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bookedAt => $composableBuilder(
    column: $table.bookedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TransactionCategory, TransactionCategory, int>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$TransactionRowsTableOrderingComposer
    extends Composer<_$TransactionDatabase, $TransactionRowsTable> {
  $$TransactionRowsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bookedAt => $composableBuilder(
    column: $table.bookedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionRowsTableAnnotationComposer
    extends Composer<_$TransactionDatabase, $TransactionRowsTable> {
  $$TransactionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<DateTime> get bookedAt =>
      $composableBuilder(column: $table.bookedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionCategory, int> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);
}

class $$TransactionRowsTableTableManager
    extends
        RootTableManager<
          _$TransactionDatabase,
          $TransactionRowsTable,
          TransactionRow,
          $$TransactionRowsTableFilterComposer,
          $$TransactionRowsTableOrderingComposer,
          $$TransactionRowsTableAnnotationComposer,
          $$TransactionRowsTableCreateCompanionBuilder,
          $$TransactionRowsTableUpdateCompanionBuilder,
          (
            TransactionRow,
            BaseReferences<
              _$TransactionDatabase,
              $TransactionRowsTable,
              TransactionRow
            >,
          ),
          TransactionRow,
          PrefetchHooks Function()
        > {
  $$TransactionRowsTableTableManager(
    _$TransactionDatabase db,
    $TransactionRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<DateTime> bookedAt = const Value.absent(),
                Value<TransactionCategory> category = const Value.absent(),
              }) => TransactionRowsCompanion(
                id: id,
                position: position,
                title: title,
                amount: amount,
                currency: currency,
                bookedAt: bookedAt,
                category: category,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int position,
                required String title,
                required double amount,
                required String currency,
                required DateTime bookedAt,
                required TransactionCategory category,
              }) => TransactionRowsCompanion.insert(
                id: id,
                position: position,
                title: title,
                amount: amount,
                currency: currency,
                bookedAt: bookedAt,
                category: category,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionRowsTable, TransactionRow>(table),
                  BaseReferences<
                    _$TransactionDatabase,
                    $TransactionRowsTable,
                    TransactionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$TransactionDatabase,
      $TransactionRowsTable,
      TransactionRow,
      $$TransactionRowsTableFilterComposer,
      $$TransactionRowsTableOrderingComposer,
      $$TransactionRowsTableAnnotationComposer,
      $$TransactionRowsTableCreateCompanionBuilder,
      $$TransactionRowsTableUpdateCompanionBuilder,
      (
        TransactionRow,
        BaseReferences<
          _$TransactionDatabase,
          $TransactionRowsTable,
          TransactionRow
        >,
      ),
      TransactionRow,
      PrefetchHooks Function()
    >;
typedef $$RemoteKeysTableCreateCompanionBuilder = RemoteKeysCompanion Function({
  Value<int> id,
  Value<String?> nextCursor,
  required bool endReached,
});
typedef $$RemoteKeysTableUpdateCompanionBuilder = RemoteKeysCompanion Function({
  Value<int> id,
  Value<String?> nextCursor,
  Value<bool> endReached,
});

class $$RemoteKeysTableFilterComposer
    extends Composer<_$TransactionDatabase, $RemoteKeysTable> {
  $$RemoteKeysTableFilterComposer({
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

  ColumnFilters<String> get nextCursor => $composableBuilder(
    column: $table.nextCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get endReached => $composableBuilder(
    column: $table.endReached,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemoteKeysTableOrderingComposer
    extends Composer<_$TransactionDatabase, $RemoteKeysTable> {
  $$RemoteKeysTableOrderingComposer({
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

  ColumnOrderings<String> get nextCursor => $composableBuilder(
    column: $table.nextCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get endReached => $composableBuilder(
    column: $table.endReached,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemoteKeysTableAnnotationComposer
    extends Composer<_$TransactionDatabase, $RemoteKeysTable> {
  $$RemoteKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nextCursor => $composableBuilder(
    column: $table.nextCursor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get endReached => $composableBuilder(
    column: $table.endReached,
    builder: (column) => column,
  );
}

class $$RemoteKeysTableTableManager
    extends
        RootTableManager<
          _$TransactionDatabase,
          $RemoteKeysTable,
          RemoteKey,
          $$RemoteKeysTableFilterComposer,
          $$RemoteKeysTableOrderingComposer,
          $$RemoteKeysTableAnnotationComposer,
          $$RemoteKeysTableCreateCompanionBuilder,
          $$RemoteKeysTableUpdateCompanionBuilder,
          (
            RemoteKey,
            BaseReferences<_$TransactionDatabase, $RemoteKeysTable, RemoteKey>,
          ),
          RemoteKey,
          PrefetchHooks Function()
        > {
  $$RemoteKeysTableTableManager(
    _$TransactionDatabase db,
    $RemoteKeysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemoteKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemoteKeysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemoteKeysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> nextCursor = const Value.absent(),
                Value<bool> endReached = const Value.absent(),
              }) => RemoteKeysCompanion(
                id: id,
                nextCursor: nextCursor,
                endReached: endReached,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> nextCursor = const Value.absent(),
                required bool endReached,
              }) => RemoteKeysCompanion.insert(
                id: id,
                nextCursor: nextCursor,
                endReached: endReached,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemoteKeysTable, RemoteKey>(table),
                  BaseReferences<
                    _$TransactionDatabase,
                    $RemoteKeysTable,
                    RemoteKey
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemoteKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$TransactionDatabase,
      $RemoteKeysTable,
      RemoteKey,
      $$RemoteKeysTableFilterComposer,
      $$RemoteKeysTableOrderingComposer,
      $$RemoteKeysTableAnnotationComposer,
      $$RemoteKeysTableCreateCompanionBuilder,
      $$RemoteKeysTableUpdateCompanionBuilder,
      (
        RemoteKey,
        BaseReferences<_$TransactionDatabase, $RemoteKeysTable, RemoteKey>,
      ),
      RemoteKey,
      PrefetchHooks Function()
    >;

class $TransactionDatabaseManager {
  final _$TransactionDatabase _db;
  $TransactionDatabaseManager(this._db);
  $$TransactionRowsTableTableManager get transactionRows =>
      $$TransactionRowsTableTableManager(_db, _db.transactionRows);
  $$RemoteKeysTableTableManager get remoteKeys =>
      $$RemoteKeysTableTableManager(_db, _db.remoteKeys);
}
