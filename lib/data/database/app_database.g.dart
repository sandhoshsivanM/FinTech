// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconCodepointMeta =
      const VerificationMeta('iconCodepoint');
  @override
  late final GeneratedColumn<int> iconCodepoint = GeneratedColumn<int>(
      'icon_codepoint', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, vaultId, name, iconCodepoint, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(Insertable<CategoryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_codepoint')) {
      context.handle(
          _iconCodepointMeta,
          iconCodepoint.isAcceptableOrUnknown(
              data['icon_codepoint']!, _iconCodepointMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      iconCodepoint: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}icon_codepoint']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind']),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String vaultId;
  final String name;
  final int? iconCodepoint;

  /// 'need' | 'want' | 'save', or null for "use the default for the name".
  /// Free text rather than an int enum so it matches the web vault's field.
  final String? kind;
  const CategoryRow(
      {required this.id,
      required this.vaultId,
      required this.name,
      this.iconCodepoint,
      this.kind});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || iconCodepoint != null) {
      map['icon_codepoint'] = Variable<int>(iconCodepoint);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      name: Value(name),
      iconCodepoint: iconCodepoint == null && nullToAbsent
          ? const Value.absent()
          : Value(iconCodepoint),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
    );
  }

  factory CategoryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      name: serializer.fromJson<String>(json['name']),
      iconCodepoint: serializer.fromJson<int?>(json['iconCodepoint']),
      kind: serializer.fromJson<String?>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'name': serializer.toJson<String>(name),
      'iconCodepoint': serializer.toJson<int?>(iconCodepoint),
      'kind': serializer.toJson<String?>(kind),
    };
  }

  CategoryRow copyWith(
          {String? id,
          String? vaultId,
          String? name,
          Value<int?> iconCodepoint = const Value.absent(),
          Value<String?> kind = const Value.absent()}) =>
      CategoryRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        name: name ?? this.name,
        iconCodepoint:
            iconCodepoint.present ? iconCodepoint.value : this.iconCodepoint,
        kind: kind.present ? kind.value : this.kind,
      );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      name: data.name.present ? data.name.value : this.name,
      iconCodepoint: data.iconCodepoint.present
          ? data.iconCodepoint.value
          : this.iconCodepoint,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('iconCodepoint: $iconCodepoint, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, name, iconCodepoint, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.name == this.name &&
          other.iconCodepoint == this.iconCodepoint &&
          other.kind == this.kind);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> name;
  final Value<int?> iconCodepoint;
  final Value<String?> kind;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.name = const Value.absent(),
    this.iconCodepoint = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String vaultId,
    required String name,
    this.iconCodepoint = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        name = Value(name);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? name,
    Expression<int>? iconCodepoint,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (name != null) 'name': name,
      if (iconCodepoint != null) 'icon_codepoint': iconCodepoint,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? name,
      Value<int?>? iconCodepoint,
      Value<String?>? kind,
      Value<int>? rowid}) {
    return CategoriesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      name: name ?? this.name,
      iconCodepoint: iconCodepoint ?? this.iconCodepoint,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconCodepoint.present) {
      map['icon_codepoint'] = Variable<int>(iconCodepoint.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('iconCodepoint: $iconCodepoint, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($TransactionsTable.$converteramount);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES categories (id)'));
  static const VerificationMeta _merchantMeta =
      const VerificationMeta('merchant');
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
      'merchant', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _attachmentRefMeta =
      const VerificationMeta('attachmentRef');
  @override
  late final GeneratedColumn<String> attachmentRef = GeneratedColumn<String>(
      'attachment_ref', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _captureIdMeta =
      const VerificationMeta('captureId');
  @override
  late final GeneratedColumn<String> captureId = GeneratedColumn<String>(
      'capture_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
      'date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        amount,
        type,
        categoryId,
        merchant,
        note,
        accountId,
        attachmentRef,
        source,
        captureId,
        date,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(Insertable<TransactionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('merchant')) {
      context.handle(_merchantMeta,
          merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('attachment_ref')) {
      context.handle(
          _attachmentRefMeta,
          attachmentRef.isAcceptableOrUnknown(
              data['attachment_ref']!, _attachmentRefMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('capture_id')) {
      context.handle(_captureIdMeta,
          captureId.isAcceptableOrUnknown(data['capture_id']!, _captureIdMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      amount: $TransactionsTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      merchant: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}merchant']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      attachmentRef: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}attachment_ref']),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source']),
      captureId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capture_id']),
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}date'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String vaultId;

  /// Always positive; the [type] column carries the sign.
  final Decimal amount;

  /// 'expense' | 'income'.
  final String type;
  final String categoryId;
  final String? merchant;
  final String? note;

  /// Double-entry header (PRD §16): the money account (cash/bank/credit) this
  /// entry moves. Nullable for pre-v3 rows until the migration backfills them.
  final String? accountId;

  /// Receipt attachment — sandbox file path (PRD §11 local media).
  final String? attachmentRef;

  /// Where the entry came from (v7): null/manual, sms or notification. Lets the
  /// list show an "auto" chip and lets Undo find what auto-capture wrote.
  final String? source;

  /// The [PendingCaptures] row this entry was created from, if any (v7).
  final String? captureId;

  /// Transaction date and creation time (Unix ms).
  final int date;
  final int createdAt;
  const TransactionRow(
      {required this.id,
      required this.vaultId,
      required this.amount,
      required this.type,
      required this.categoryId,
      this.merchant,
      this.note,
      this.accountId,
      this.attachmentRef,
      this.source,
      this.captureId,
      required this.date,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    {
      map['amount'] =
          Variable<String>($TransactionsTable.$converteramount.toSql(amount));
    }
    map['type'] = Variable<String>(type);
    map['category_id'] = Variable<String>(categoryId);
    if (!nullToAbsent || merchant != null) {
      map['merchant'] = Variable<String>(merchant);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || attachmentRef != null) {
      map['attachment_ref'] = Variable<String>(attachmentRef);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || captureId != null) {
      map['capture_id'] = Variable<String>(captureId);
    }
    map['date'] = Variable<int>(date);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      amount: Value(amount),
      type: Value(type),
      categoryId: Value(categoryId),
      merchant: merchant == null && nullToAbsent
          ? const Value.absent()
          : Value(merchant),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      attachmentRef: attachmentRef == null && nullToAbsent
          ? const Value.absent()
          : Value(attachmentRef),
      source:
          source == null && nullToAbsent ? const Value.absent() : Value(source),
      captureId: captureId == null && nullToAbsent
          ? const Value.absent()
          : Value(captureId),
      date: Value(date),
      createdAt: Value(createdAt),
    );
  }

  factory TransactionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      type: serializer.fromJson<String>(json['type']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      merchant: serializer.fromJson<String?>(json['merchant']),
      note: serializer.fromJson<String?>(json['note']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      attachmentRef: serializer.fromJson<String?>(json['attachmentRef']),
      source: serializer.fromJson<String?>(json['source']),
      captureId: serializer.fromJson<String?>(json['captureId']),
      date: serializer.fromJson<int>(json['date']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'amount': serializer.toJson<Decimal>(amount),
      'type': serializer.toJson<String>(type),
      'categoryId': serializer.toJson<String>(categoryId),
      'merchant': serializer.toJson<String?>(merchant),
      'note': serializer.toJson<String?>(note),
      'accountId': serializer.toJson<String?>(accountId),
      'attachmentRef': serializer.toJson<String?>(attachmentRef),
      'source': serializer.toJson<String?>(source),
      'captureId': serializer.toJson<String?>(captureId),
      'date': serializer.toJson<int>(date),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TransactionRow copyWith(
          {String? id,
          String? vaultId,
          Decimal? amount,
          String? type,
          String? categoryId,
          Value<String?> merchant = const Value.absent(),
          Value<String?> note = const Value.absent(),
          Value<String?> accountId = const Value.absent(),
          Value<String?> attachmentRef = const Value.absent(),
          Value<String?> source = const Value.absent(),
          Value<String?> captureId = const Value.absent(),
          int? date,
          int? createdAt}) =>
      TransactionRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        categoryId: categoryId ?? this.categoryId,
        merchant: merchant.present ? merchant.value : this.merchant,
        note: note.present ? note.value : this.note,
        accountId: accountId.present ? accountId.value : this.accountId,
        attachmentRef:
            attachmentRef.present ? attachmentRef.value : this.attachmentRef,
        source: source.present ? source.value : this.source,
        captureId: captureId.present ? captureId.value : this.captureId,
        date: date ?? this.date,
        createdAt: createdAt ?? this.createdAt,
      );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      amount: data.amount.present ? data.amount.value : this.amount,
      type: data.type.present ? data.type.value : this.type,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      note: data.note.present ? data.note.value : this.note,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      attachmentRef: data.attachmentRef.present
          ? data.attachmentRef.value
          : this.attachmentRef,
      source: data.source.present ? data.source.value : this.source,
      captureId: data.captureId.present ? data.captureId.value : this.captureId,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchant: $merchant, ')
          ..write('note: $note, ')
          ..write('accountId: $accountId, ')
          ..write('attachmentRef: $attachmentRef, ')
          ..write('source: $source, ')
          ..write('captureId: $captureId, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      vaultId,
      amount,
      type,
      categoryId,
      merchant,
      note,
      accountId,
      attachmentRef,
      source,
      captureId,
      date,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.amount == this.amount &&
          other.type == this.type &&
          other.categoryId == this.categoryId &&
          other.merchant == this.merchant &&
          other.note == this.note &&
          other.accountId == this.accountId &&
          other.attachmentRef == this.attachmentRef &&
          other.source == this.source &&
          other.captureId == this.captureId &&
          other.date == this.date &&
          other.createdAt == this.createdAt);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<Decimal> amount;
  final Value<String> type;
  final Value<String> categoryId;
  final Value<String?> merchant;
  final Value<String?> note;
  final Value<String?> accountId;
  final Value<String?> attachmentRef;
  final Value<String?> source;
  final Value<String?> captureId;
  final Value<int> date;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.amount = const Value.absent(),
    this.type = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.merchant = const Value.absent(),
    this.note = const Value.absent(),
    this.accountId = const Value.absent(),
    this.attachmentRef = const Value.absent(),
    this.source = const Value.absent(),
    this.captureId = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String vaultId,
    required Decimal amount,
    required String type,
    required String categoryId,
    this.merchant = const Value.absent(),
    this.note = const Value.absent(),
    this.accountId = const Value.absent(),
    this.attachmentRef = const Value.absent(),
    this.source = const Value.absent(),
    this.captureId = const Value.absent(),
    required int date,
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        amount = Value(amount),
        type = Value(type),
        categoryId = Value(categoryId),
        date = Value(date),
        createdAt = Value(createdAt);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? amount,
    Expression<String>? type,
    Expression<String>? categoryId,
    Expression<String>? merchant,
    Expression<String>? note,
    Expression<String>? accountId,
    Expression<String>? attachmentRef,
    Expression<String>? source,
    Expression<String>? captureId,
    Expression<int>? date,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (amount != null) 'amount': amount,
      if (type != null) 'type': type,
      if (categoryId != null) 'category_id': categoryId,
      if (merchant != null) 'merchant': merchant,
      if (note != null) 'note': note,
      if (accountId != null) 'account_id': accountId,
      if (attachmentRef != null) 'attachment_ref': attachmentRef,
      if (source != null) 'source': source,
      if (captureId != null) 'capture_id': captureId,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<Decimal>? amount,
      Value<String>? type,
      Value<String>? categoryId,
      Value<String?>? merchant,
      Value<String?>? note,
      Value<String?>? accountId,
      Value<String?>? attachmentRef,
      Value<String?>? source,
      Value<String?>? captureId,
      Value<int>? date,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return TransactionsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      merchant: merchant ?? this.merchant,
      note: note ?? this.note,
      accountId: accountId ?? this.accountId,
      attachmentRef: attachmentRef ?? this.attachmentRef,
      source: source ?? this.source,
      captureId: captureId ?? this.captureId,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $TransactionsTable.$converteramount.toSql(amount.value));
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (attachmentRef.present) {
      map['attachment_ref'] = Variable<String>(attachmentRef.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (captureId.present) {
      map['capture_id'] = Variable<String>(captureId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchant: $merchant, ')
          ..write('note: $note, ')
          ..write('accountId: $accountId, ')
          ..write('attachmentRef: $attachmentRef, ')
          ..write('source: $source, ')
          ..write('captureId: $captureId, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, BudgetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES categories (id)'));
  static const VerificationMeta _periodTypeMeta =
      const VerificationMeta('periodType');
  @override
  late final GeneratedColumn<String> periodType = GeneratedColumn<String>(
      'period_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('monthly'));
  static const VerificationMeta _amountLimitMeta =
      const VerificationMeta('amountLimit');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amountLimit =
      GeneratedColumn<String>('amount_limit', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($BudgetsTable.$converteramountLimit);
  static const VerificationMeta _rolloverEnabledMeta =
      const VerificationMeta('rolloverEnabled');
  @override
  late final GeneratedColumn<bool> rolloverEnabled = GeneratedColumn<bool>(
      'rollover_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("rollover_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _alertThresholdPctMeta =
      const VerificationMeta('alertThresholdPct');
  @override
  late final GeneratedColumn<int> alertThresholdPct = GeneratedColumn<int>(
      'alert_threshold_pct', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(90));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        categoryId,
        periodType,
        amountLimit,
        rolloverEnabled,
        alertThresholdPct,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(Insertable<BudgetRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('period_type')) {
      context.handle(
          _periodTypeMeta,
          periodType.isAcceptableOrUnknown(
              data['period_type']!, _periodTypeMeta));
    }
    context.handle(_amountLimitMeta, const VerificationResult.success());
    if (data.containsKey('rollover_enabled')) {
      context.handle(
          _rolloverEnabledMeta,
          rolloverEnabled.isAcceptableOrUnknown(
              data['rollover_enabled']!, _rolloverEnabledMeta));
    }
    if (data.containsKey('alert_threshold_pct')) {
      context.handle(
          _alertThresholdPctMeta,
          alertThresholdPct.isAcceptableOrUnknown(
              data['alert_threshold_pct']!, _alertThresholdPctMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      periodType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}period_type'])!,
      amountLimit: $BudgetsTable.$converteramountLimit.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount_limit'])!),
      rolloverEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}rollover_enabled'])!,
      alertThresholdPct: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}alert_threshold_pct'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramountLimit =
      const DecimalConverter();
}

class BudgetRow extends DataClass implements Insertable<BudgetRow> {
  final String id;
  final String vaultId;
  final String categoryId;

  /// ENUM: monthly (only in v1 — PRD §7B).
  final String periodType;

  /// Monthly limit in vault currency, Decimal as TEXT.
  final Decimal amountLimit;
  final bool rolloverEnabled;

  /// Default 90 (PRD §7B). Range 1–100.
  final int alertThresholdPct;
  final int createdAt;
  const BudgetRow(
      {required this.id,
      required this.vaultId,
      required this.categoryId,
      required this.periodType,
      required this.amountLimit,
      required this.rolloverEnabled,
      required this.alertThresholdPct,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['category_id'] = Variable<String>(categoryId);
    map['period_type'] = Variable<String>(periodType);
    {
      map['amount_limit'] = Variable<String>(
          $BudgetsTable.$converteramountLimit.toSql(amountLimit));
    }
    map['rollover_enabled'] = Variable<bool>(rolloverEnabled);
    map['alert_threshold_pct'] = Variable<int>(alertThresholdPct);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      categoryId: Value(categoryId),
      periodType: Value(periodType),
      amountLimit: Value(amountLimit),
      rolloverEnabled: Value(rolloverEnabled),
      alertThresholdPct: Value(alertThresholdPct),
      createdAt: Value(createdAt),
    );
  }

  factory BudgetRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      periodType: serializer.fromJson<String>(json['periodType']),
      amountLimit: serializer.fromJson<Decimal>(json['amountLimit']),
      rolloverEnabled: serializer.fromJson<bool>(json['rolloverEnabled']),
      alertThresholdPct: serializer.fromJson<int>(json['alertThresholdPct']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'categoryId': serializer.toJson<String>(categoryId),
      'periodType': serializer.toJson<String>(periodType),
      'amountLimit': serializer.toJson<Decimal>(amountLimit),
      'rolloverEnabled': serializer.toJson<bool>(rolloverEnabled),
      'alertThresholdPct': serializer.toJson<int>(alertThresholdPct),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  BudgetRow copyWith(
          {String? id,
          String? vaultId,
          String? categoryId,
          String? periodType,
          Decimal? amountLimit,
          bool? rolloverEnabled,
          int? alertThresholdPct,
          int? createdAt}) =>
      BudgetRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        categoryId: categoryId ?? this.categoryId,
        periodType: periodType ?? this.periodType,
        amountLimit: amountLimit ?? this.amountLimit,
        rolloverEnabled: rolloverEnabled ?? this.rolloverEnabled,
        alertThresholdPct: alertThresholdPct ?? this.alertThresholdPct,
        createdAt: createdAt ?? this.createdAt,
      );
  BudgetRow copyWithCompanion(BudgetsCompanion data) {
    return BudgetRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      periodType:
          data.periodType.present ? data.periodType.value : this.periodType,
      amountLimit:
          data.amountLimit.present ? data.amountLimit.value : this.amountLimit,
      rolloverEnabled: data.rolloverEnabled.present
          ? data.rolloverEnabled.value
          : this.rolloverEnabled,
      alertThresholdPct: data.alertThresholdPct.present
          ? data.alertThresholdPct.value
          : this.alertThresholdPct,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('categoryId: $categoryId, ')
          ..write('periodType: $periodType, ')
          ..write('amountLimit: $amountLimit, ')
          ..write('rolloverEnabled: $rolloverEnabled, ')
          ..write('alertThresholdPct: $alertThresholdPct, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, categoryId, periodType,
      amountLimit, rolloverEnabled, alertThresholdPct, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.categoryId == this.categoryId &&
          other.periodType == this.periodType &&
          other.amountLimit == this.amountLimit &&
          other.rolloverEnabled == this.rolloverEnabled &&
          other.alertThresholdPct == this.alertThresholdPct &&
          other.createdAt == this.createdAt);
}

class BudgetsCompanion extends UpdateCompanion<BudgetRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> categoryId;
  final Value<String> periodType;
  final Value<Decimal> amountLimit;
  final Value<bool> rolloverEnabled;
  final Value<int> alertThresholdPct;
  final Value<int> createdAt;
  final Value<int> rowid;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.periodType = const Value.absent(),
    this.amountLimit = const Value.absent(),
    this.rolloverEnabled = const Value.absent(),
    this.alertThresholdPct = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsCompanion.insert({
    required String id,
    required String vaultId,
    required String categoryId,
    this.periodType = const Value.absent(),
    required Decimal amountLimit,
    this.rolloverEnabled = const Value.absent(),
    this.alertThresholdPct = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        categoryId = Value(categoryId),
        amountLimit = Value(amountLimit),
        createdAt = Value(createdAt);
  static Insertable<BudgetRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? categoryId,
    Expression<String>? periodType,
    Expression<String>? amountLimit,
    Expression<bool>? rolloverEnabled,
    Expression<int>? alertThresholdPct,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (categoryId != null) 'category_id': categoryId,
      if (periodType != null) 'period_type': periodType,
      if (amountLimit != null) 'amount_limit': amountLimit,
      if (rolloverEnabled != null) 'rollover_enabled': rolloverEnabled,
      if (alertThresholdPct != null) 'alert_threshold_pct': alertThresholdPct,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? categoryId,
      Value<String>? periodType,
      Value<Decimal>? amountLimit,
      Value<bool>? rolloverEnabled,
      Value<int>? alertThresholdPct,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return BudgetsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      categoryId: categoryId ?? this.categoryId,
      periodType: periodType ?? this.periodType,
      amountLimit: amountLimit ?? this.amountLimit,
      rolloverEnabled: rolloverEnabled ?? this.rolloverEnabled,
      alertThresholdPct: alertThresholdPct ?? this.alertThresholdPct,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (periodType.present) {
      map['period_type'] = Variable<String>(periodType.value);
    }
    if (amountLimit.present) {
      map['amount_limit'] = Variable<String>(
          $BudgetsTable.$converteramountLimit.toSql(amountLimit.value));
    }
    if (rolloverEnabled.present) {
      map['rollover_enabled'] = Variable<bool>(rolloverEnabled.value);
    }
    if (alertThresholdPct.present) {
      map['alert_threshold_pct'] = Variable<int>(alertThresholdPct.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('categoryId: $categoryId, ')
          ..write('periodType: $periodType, ')
          ..write('amountLimit: $amountLimit, ')
          ..write('rolloverEnabled: $rolloverEnabled, ')
          ..write('alertThresholdPct: $alertThresholdPct, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MerchantAliasesTable extends MerchantAliases
    with TableInfo<$MerchantAliasesTable, MerchantAliasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _merchantPatternMeta =
      const VerificationMeta('merchantPattern');
  @override
  late final GeneratedColumn<String> merchantPattern = GeneratedColumn<String>(
      'merchant_pattern', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES categories (id)'));
  static const VerificationMeta _hitCountMeta =
      const VerificationMeta('hitCount');
  @override
  late final GeneratedColumn<int> hitCount = GeneratedColumn<int>(
      'hit_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  @override
  List<GeneratedColumn> get $columns =>
      [id, vaultId, merchantPattern, categoryId, hitCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_aliases';
  @override
  VerificationContext validateIntegrity(Insertable<MerchantAliasRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('merchant_pattern')) {
      context.handle(
          _merchantPatternMeta,
          merchantPattern.isAcceptableOrUnknown(
              data['merchant_pattern']!, _merchantPatternMeta));
    } else if (isInserting) {
      context.missing(_merchantPatternMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('hit_count')) {
      context.handle(_hitCountMeta,
          hitCount.isAcceptableOrUnknown(data['hit_count']!, _hitCountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MerchantAliasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantAliasRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      merchantPattern: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}merchant_pattern'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      hitCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hit_count'])!,
    );
  }

  @override
  $MerchantAliasesTable createAlias(String alias) {
    return $MerchantAliasesTable(attachedDatabase, alias);
  }
}

class MerchantAliasRow extends DataClass
    implements Insertable<MerchantAliasRow> {
  final String id;
  final String vaultId;
  final String merchantPattern;
  final String categoryId;
  final int hitCount;
  const MerchantAliasRow(
      {required this.id,
      required this.vaultId,
      required this.merchantPattern,
      required this.categoryId,
      required this.hitCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['merchant_pattern'] = Variable<String>(merchantPattern);
    map['category_id'] = Variable<String>(categoryId);
    map['hit_count'] = Variable<int>(hitCount);
    return map;
  }

  MerchantAliasesCompanion toCompanion(bool nullToAbsent) {
    return MerchantAliasesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      merchantPattern: Value(merchantPattern),
      categoryId: Value(categoryId),
      hitCount: Value(hitCount),
    );
  }

  factory MerchantAliasRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantAliasRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      merchantPattern: serializer.fromJson<String>(json['merchantPattern']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      hitCount: serializer.fromJson<int>(json['hitCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'merchantPattern': serializer.toJson<String>(merchantPattern),
      'categoryId': serializer.toJson<String>(categoryId),
      'hitCount': serializer.toJson<int>(hitCount),
    };
  }

  MerchantAliasRow copyWith(
          {String? id,
          String? vaultId,
          String? merchantPattern,
          String? categoryId,
          int? hitCount}) =>
      MerchantAliasRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        merchantPattern: merchantPattern ?? this.merchantPattern,
        categoryId: categoryId ?? this.categoryId,
        hitCount: hitCount ?? this.hitCount,
      );
  MerchantAliasRow copyWithCompanion(MerchantAliasesCompanion data) {
    return MerchantAliasRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      merchantPattern: data.merchantPattern.present
          ? data.merchantPattern.value
          : this.merchantPattern,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      hitCount: data.hitCount.present ? data.hitCount.value : this.hitCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantAliasRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('merchantPattern: $merchantPattern, ')
          ..write('categoryId: $categoryId, ')
          ..write('hitCount: $hitCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vaultId, merchantPattern, categoryId, hitCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantAliasRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.merchantPattern == this.merchantPattern &&
          other.categoryId == this.categoryId &&
          other.hitCount == this.hitCount);
}

class MerchantAliasesCompanion extends UpdateCompanion<MerchantAliasRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> merchantPattern;
  final Value<String> categoryId;
  final Value<int> hitCount;
  final Value<int> rowid;
  const MerchantAliasesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.merchantPattern = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.hitCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MerchantAliasesCompanion.insert({
    required String id,
    required String vaultId,
    required String merchantPattern,
    required String categoryId,
    this.hitCount = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        merchantPattern = Value(merchantPattern),
        categoryId = Value(categoryId);
  static Insertable<MerchantAliasRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? merchantPattern,
    Expression<String>? categoryId,
    Expression<int>? hitCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (merchantPattern != null) 'merchant_pattern': merchantPattern,
      if (categoryId != null) 'category_id': categoryId,
      if (hitCount != null) 'hit_count': hitCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MerchantAliasesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? merchantPattern,
      Value<String>? categoryId,
      Value<int>? hitCount,
      Value<int>? rowid}) {
    return MerchantAliasesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      merchantPattern: merchantPattern ?? this.merchantPattern,
      categoryId: categoryId ?? this.categoryId,
      hitCount: hitCount ?? this.hitCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (merchantPattern.present) {
      map['merchant_pattern'] = Variable<String>(merchantPattern.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (hitCount.present) {
      map['hit_count'] = Variable<int>(hitCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MerchantAliasesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('merchantPattern: $merchantPattern, ')
          ..write('categoryId: $categoryId, ')
          ..write('hitCount: $hitCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HoldingsTable extends Holdings
    with TableInfo<$HoldingsTable, HoldingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HoldingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
      'symbol', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _exchangeMeta =
      const VerificationMeta('exchange');
  @override
  late final GeneratedColumn<String> exchange = GeneratedColumn<String>(
      'exchange', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('NSE'));
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> quantity =
      GeneratedColumn<String>('quantity', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($HoldingsTable.$converterquantity);
  static const VerificationMeta _avgCostMeta =
      const VerificationMeta('avgCost');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> avgCost =
      GeneratedColumn<String>('avg_cost', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($HoldingsTable.$converteravgCost);
  static const VerificationMeta _firstPurchaseDateMeta =
      const VerificationMeta('firstPurchaseDate');
  @override
  late final GeneratedColumn<int> firstPurchaseDate = GeneratedColumn<int>(
      'first_purchase_date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _assetTypeMeta =
      const VerificationMeta('assetType');
  @override
  late final GeneratedColumn<String> assetType = GeneratedColumn<String>(
      'asset_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('equity_etf'));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INR'));
  static const VerificationMeta _lastPriceMeta =
      const VerificationMeta('lastPrice');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> lastPrice =
      GeneratedColumn<String>('last_price', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<Decimal?>($HoldingsTable.$converterlastPricen);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        symbol,
        exchange,
        quantity,
        avgCost,
        firstPurchaseDate,
        assetType,
        currency,
        lastPrice
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'holdings';
  @override
  VerificationContext validateIntegrity(Insertable<HoldingRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(_symbolMeta,
          symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta));
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('exchange')) {
      context.handle(_exchangeMeta,
          exchange.isAcceptableOrUnknown(data['exchange']!, _exchangeMeta));
    }
    context.handle(_quantityMeta, const VerificationResult.success());
    context.handle(_avgCostMeta, const VerificationResult.success());
    if (data.containsKey('first_purchase_date')) {
      context.handle(
          _firstPurchaseDateMeta,
          firstPurchaseDate.isAcceptableOrUnknown(
              data['first_purchase_date']!, _firstPurchaseDateMeta));
    } else if (isInserting) {
      context.missing(_firstPurchaseDateMeta);
    }
    if (data.containsKey('asset_type')) {
      context.handle(_assetTypeMeta,
          assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    context.handle(_lastPriceMeta, const VerificationResult.success());
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HoldingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HoldingRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      symbol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symbol'])!,
      exchange: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exchange'])!,
      quantity: $HoldingsTable.$converterquantity.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quantity'])!),
      avgCost: $HoldingsTable.$converteravgCost.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}avg_cost'])!),
      firstPurchaseDate: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}first_purchase_date'])!,
      assetType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asset_type'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      lastPrice: $HoldingsTable.$converterlastPricen.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_price'])),
    );
  }

  @override
  $HoldingsTable createAlias(String alias) {
    return $HoldingsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterquantity =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converteravgCost =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterlastPrice =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converterlastPricen =
      NullAwareTypeConverter.wrap($converterlastPrice);
}

class HoldingRow extends DataClass implements Insertable<HoldingRow> {
  final String id;
  final String vaultId;
  final String symbol;
  final String exchange;
  final Decimal quantity;
  final Decimal avgCost;
  final int firstPurchaseDate;
  final String assetType;
  final String currency;
  final Decimal? lastPrice;
  const HoldingRow(
      {required this.id,
      required this.vaultId,
      required this.symbol,
      required this.exchange,
      required this.quantity,
      required this.avgCost,
      required this.firstPurchaseDate,
      required this.assetType,
      required this.currency,
      this.lastPrice});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['symbol'] = Variable<String>(symbol);
    map['exchange'] = Variable<String>(exchange);
    {
      map['quantity'] =
          Variable<String>($HoldingsTable.$converterquantity.toSql(quantity));
    }
    {
      map['avg_cost'] =
          Variable<String>($HoldingsTable.$converteravgCost.toSql(avgCost));
    }
    map['first_purchase_date'] = Variable<int>(firstPurchaseDate);
    map['asset_type'] = Variable<String>(assetType);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || lastPrice != null) {
      map['last_price'] = Variable<String>(
          $HoldingsTable.$converterlastPricen.toSql(lastPrice));
    }
    return map;
  }

  HoldingsCompanion toCompanion(bool nullToAbsent) {
    return HoldingsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      symbol: Value(symbol),
      exchange: Value(exchange),
      quantity: Value(quantity),
      avgCost: Value(avgCost),
      firstPurchaseDate: Value(firstPurchaseDate),
      assetType: Value(assetType),
      currency: Value(currency),
      lastPrice: lastPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPrice),
    );
  }

  factory HoldingRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HoldingRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      symbol: serializer.fromJson<String>(json['symbol']),
      exchange: serializer.fromJson<String>(json['exchange']),
      quantity: serializer.fromJson<Decimal>(json['quantity']),
      avgCost: serializer.fromJson<Decimal>(json['avgCost']),
      firstPurchaseDate: serializer.fromJson<int>(json['firstPurchaseDate']),
      assetType: serializer.fromJson<String>(json['assetType']),
      currency: serializer.fromJson<String>(json['currency']),
      lastPrice: serializer.fromJson<Decimal?>(json['lastPrice']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'symbol': serializer.toJson<String>(symbol),
      'exchange': serializer.toJson<String>(exchange),
      'quantity': serializer.toJson<Decimal>(quantity),
      'avgCost': serializer.toJson<Decimal>(avgCost),
      'firstPurchaseDate': serializer.toJson<int>(firstPurchaseDate),
      'assetType': serializer.toJson<String>(assetType),
      'currency': serializer.toJson<String>(currency),
      'lastPrice': serializer.toJson<Decimal?>(lastPrice),
    };
  }

  HoldingRow copyWith(
          {String? id,
          String? vaultId,
          String? symbol,
          String? exchange,
          Decimal? quantity,
          Decimal? avgCost,
          int? firstPurchaseDate,
          String? assetType,
          String? currency,
          Value<Decimal?> lastPrice = const Value.absent()}) =>
      HoldingRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        symbol: symbol ?? this.symbol,
        exchange: exchange ?? this.exchange,
        quantity: quantity ?? this.quantity,
        avgCost: avgCost ?? this.avgCost,
        firstPurchaseDate: firstPurchaseDate ?? this.firstPurchaseDate,
        assetType: assetType ?? this.assetType,
        currency: currency ?? this.currency,
        lastPrice: lastPrice.present ? lastPrice.value : this.lastPrice,
      );
  HoldingRow copyWithCompanion(HoldingsCompanion data) {
    return HoldingRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      exchange: data.exchange.present ? data.exchange.value : this.exchange,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      avgCost: data.avgCost.present ? data.avgCost.value : this.avgCost,
      firstPurchaseDate: data.firstPurchaseDate.present
          ? data.firstPurchaseDate.value
          : this.firstPurchaseDate,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      currency: data.currency.present ? data.currency.value : this.currency,
      lastPrice: data.lastPrice.present ? data.lastPrice.value : this.lastPrice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HoldingRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('symbol: $symbol, ')
          ..write('exchange: $exchange, ')
          ..write('quantity: $quantity, ')
          ..write('avgCost: $avgCost, ')
          ..write('firstPurchaseDate: $firstPurchaseDate, ')
          ..write('assetType: $assetType, ')
          ..write('currency: $currency, ')
          ..write('lastPrice: $lastPrice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, symbol, exchange, quantity,
      avgCost, firstPurchaseDate, assetType, currency, lastPrice);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HoldingRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.symbol == this.symbol &&
          other.exchange == this.exchange &&
          other.quantity == this.quantity &&
          other.avgCost == this.avgCost &&
          other.firstPurchaseDate == this.firstPurchaseDate &&
          other.assetType == this.assetType &&
          other.currency == this.currency &&
          other.lastPrice == this.lastPrice);
}

class HoldingsCompanion extends UpdateCompanion<HoldingRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> symbol;
  final Value<String> exchange;
  final Value<Decimal> quantity;
  final Value<Decimal> avgCost;
  final Value<int> firstPurchaseDate;
  final Value<String> assetType;
  final Value<String> currency;
  final Value<Decimal?> lastPrice;
  final Value<int> rowid;
  const HoldingsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.symbol = const Value.absent(),
    this.exchange = const Value.absent(),
    this.quantity = const Value.absent(),
    this.avgCost = const Value.absent(),
    this.firstPurchaseDate = const Value.absent(),
    this.assetType = const Value.absent(),
    this.currency = const Value.absent(),
    this.lastPrice = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HoldingsCompanion.insert({
    required String id,
    required String vaultId,
    required String symbol,
    this.exchange = const Value.absent(),
    required Decimal quantity,
    required Decimal avgCost,
    required int firstPurchaseDate,
    this.assetType = const Value.absent(),
    this.currency = const Value.absent(),
    this.lastPrice = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        symbol = Value(symbol),
        quantity = Value(quantity),
        avgCost = Value(avgCost),
        firstPurchaseDate = Value(firstPurchaseDate);
  static Insertable<HoldingRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? symbol,
    Expression<String>? exchange,
    Expression<String>? quantity,
    Expression<String>? avgCost,
    Expression<int>? firstPurchaseDate,
    Expression<String>? assetType,
    Expression<String>? currency,
    Expression<String>? lastPrice,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (symbol != null) 'symbol': symbol,
      if (exchange != null) 'exchange': exchange,
      if (quantity != null) 'quantity': quantity,
      if (avgCost != null) 'avg_cost': avgCost,
      if (firstPurchaseDate != null) 'first_purchase_date': firstPurchaseDate,
      if (assetType != null) 'asset_type': assetType,
      if (currency != null) 'currency': currency,
      if (lastPrice != null) 'last_price': lastPrice,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HoldingsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? symbol,
      Value<String>? exchange,
      Value<Decimal>? quantity,
      Value<Decimal>? avgCost,
      Value<int>? firstPurchaseDate,
      Value<String>? assetType,
      Value<String>? currency,
      Value<Decimal?>? lastPrice,
      Value<int>? rowid}) {
    return HoldingsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      symbol: symbol ?? this.symbol,
      exchange: exchange ?? this.exchange,
      quantity: quantity ?? this.quantity,
      avgCost: avgCost ?? this.avgCost,
      firstPurchaseDate: firstPurchaseDate ?? this.firstPurchaseDate,
      assetType: assetType ?? this.assetType,
      currency: currency ?? this.currency,
      lastPrice: lastPrice ?? this.lastPrice,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (exchange.present) {
      map['exchange'] = Variable<String>(exchange.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(
          $HoldingsTable.$converterquantity.toSql(quantity.value));
    }
    if (avgCost.present) {
      map['avg_cost'] = Variable<String>(
          $HoldingsTable.$converteravgCost.toSql(avgCost.value));
    }
    if (firstPurchaseDate.present) {
      map['first_purchase_date'] = Variable<int>(firstPurchaseDate.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (lastPrice.present) {
      map['last_price'] = Variable<String>(
          $HoldingsTable.$converterlastPricen.toSql(lastPrice.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HoldingsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('symbol: $symbol, ')
          ..write('exchange: $exchange, ')
          ..write('quantity: $quantity, ')
          ..write('avgCost: $avgCost, ')
          ..write('firstPurchaseDate: $firstPurchaseDate, ')
          ..write('assetType: $assetType, ')
          ..write('currency: $currency, ')
          ..write('lastPrice: $lastPrice, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LiabilitiesTable extends Liabilities
    with TableInfo<$LiabilitiesTable, LiabilityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LiabilitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _principalMeta =
      const VerificationMeta('principal');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> principal =
      GeneratedColumn<String>('principal', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($LiabilitiesTable.$converterprincipal);
  static const VerificationMeta _aprPctMeta = const VerificationMeta('aprPct');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> aprPct =
      GeneratedColumn<String>('apr_pct', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($LiabilitiesTable.$converteraprPct);
  static const VerificationMeta _termMonthsMeta =
      const VerificationMeta('termMonths');
  @override
  late final GeneratedColumn<int> termMonths = GeneratedColumn<int>(
      'term_months', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _creditLimitMeta =
      const VerificationMeta('creditLimit');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> creditLimit =
      GeneratedColumn<String>('credit_limit', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<Decimal?>($LiabilitiesTable.$convertercreditLimitn);
  static const VerificationMeta _lenderMeta = const VerificationMeta('lender');
  @override
  late final GeneratedColumn<String> lender = GeneratedColumn<String>(
      'lender', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emiAmountMeta =
      const VerificationMeta('emiAmount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> emiAmount =
      GeneratedColumn<String>('emi_amount', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<Decimal?>($LiabilitiesTable.$converteremiAmountn);
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
      'due_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _instalmentsLeftMeta =
      const VerificationMeta('instalmentsLeft');
  @override
  late final GeneratedColumn<int> instalmentsLeft = GeneratedColumn<int>(
      'instalments_left', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statementDayMeta =
      const VerificationMeta('statementDay');
  @override
  late final GeneratedColumn<int> statementDay = GeneratedColumn<int>(
      'statement_day', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        name,
        kind,
        principal,
        aprPct,
        termMonths,
        createdAt,
        creditLimit,
        lender,
        emiAmount,
        dueDay,
        instalmentsLeft,
        statementDay
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'liabilities';
  @override
  VerificationContext validateIntegrity(Insertable<LiabilityRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    context.handle(_principalMeta, const VerificationResult.success());
    context.handle(_aprPctMeta, const VerificationResult.success());
    if (data.containsKey('term_months')) {
      context.handle(
          _termMonthsMeta,
          termMonths.isAcceptableOrUnknown(
              data['term_months']!, _termMonthsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    context.handle(_creditLimitMeta, const VerificationResult.success());
    if (data.containsKey('lender')) {
      context.handle(_lenderMeta,
          lender.isAcceptableOrUnknown(data['lender']!, _lenderMeta));
    }
    context.handle(_emiAmountMeta, const VerificationResult.success());
    if (data.containsKey('due_day')) {
      context.handle(_dueDayMeta,
          dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta));
    }
    if (data.containsKey('instalments_left')) {
      context.handle(
          _instalmentsLeftMeta,
          instalmentsLeft.isAcceptableOrUnknown(
              data['instalments_left']!, _instalmentsLeftMeta));
    }
    if (data.containsKey('statement_day')) {
      context.handle(
          _statementDayMeta,
          statementDay.isAcceptableOrUnknown(
              data['statement_day']!, _statementDayMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LiabilityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LiabilityRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      principal: $LiabilitiesTable.$converterprincipal.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}principal'])!),
      aprPct: $LiabilitiesTable.$converteraprPct.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}apr_pct'])!),
      termMonths: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}term_months']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      creditLimit: $LiabilitiesTable.$convertercreditLimitn.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}credit_limit'])),
      lender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lender']),
      emiAmount: $LiabilitiesTable.$converteremiAmountn.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}emi_amount'])),
      dueDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}due_day']),
      instalmentsLeft: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}instalments_left']),
      statementDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}statement_day']),
    );
  }

  @override
  $LiabilitiesTable createAlias(String alias) {
    return $LiabilitiesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterprincipal =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converteraprPct =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $convertercreditLimit =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $convertercreditLimitn =
      NullAwareTypeConverter.wrap($convertercreditLimit);
  static TypeConverter<Decimal, String> $converteremiAmount =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converteremiAmountn =
      NullAwareTypeConverter.wrap($converteremiAmount);
}

class LiabilityRow extends DataClass implements Insertable<LiabilityRow> {
  final String id;
  final String vaultId;
  final String name;
  final String kind;
  final Decimal principal;
  final Decimal aprPct;
  final int? termMonths;
  final int createdAt;
  final Decimal? creditLimit;
  final String? lender;
  final Decimal? emiAmount;
  final int? dueDay;
  final int? instalmentsLeft;
  final int? statementDay;
  const LiabilityRow(
      {required this.id,
      required this.vaultId,
      required this.name,
      required this.kind,
      required this.principal,
      required this.aprPct,
      this.termMonths,
      required this.createdAt,
      this.creditLimit,
      this.lender,
      this.emiAmount,
      this.dueDay,
      this.instalmentsLeft,
      this.statementDay});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    {
      map['principal'] = Variable<String>(
          $LiabilitiesTable.$converterprincipal.toSql(principal));
    }
    {
      map['apr_pct'] =
          Variable<String>($LiabilitiesTable.$converteraprPct.toSql(aprPct));
    }
    if (!nullToAbsent || termMonths != null) {
      map['term_months'] = Variable<int>(termMonths);
    }
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<String>(
          $LiabilitiesTable.$convertercreditLimitn.toSql(creditLimit));
    }
    if (!nullToAbsent || lender != null) {
      map['lender'] = Variable<String>(lender);
    }
    if (!nullToAbsent || emiAmount != null) {
      map['emi_amount'] = Variable<String>(
          $LiabilitiesTable.$converteremiAmountn.toSql(emiAmount));
    }
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || instalmentsLeft != null) {
      map['instalments_left'] = Variable<int>(instalmentsLeft);
    }
    if (!nullToAbsent || statementDay != null) {
      map['statement_day'] = Variable<int>(statementDay);
    }
    return map;
  }

  LiabilitiesCompanion toCompanion(bool nullToAbsent) {
    return LiabilitiesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      name: Value(name),
      kind: Value(kind),
      principal: Value(principal),
      aprPct: Value(aprPct),
      termMonths: termMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(termMonths),
      createdAt: Value(createdAt),
      creditLimit: creditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimit),
      lender:
          lender == null && nullToAbsent ? const Value.absent() : Value(lender),
      emiAmount: emiAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(emiAmount),
      dueDay:
          dueDay == null && nullToAbsent ? const Value.absent() : Value(dueDay),
      instalmentsLeft: instalmentsLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(instalmentsLeft),
      statementDay: statementDay == null && nullToAbsent
          ? const Value.absent()
          : Value(statementDay),
    );
  }

  factory LiabilityRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LiabilityRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      principal: serializer.fromJson<Decimal>(json['principal']),
      aprPct: serializer.fromJson<Decimal>(json['aprPct']),
      termMonths: serializer.fromJson<int?>(json['termMonths']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      creditLimit: serializer.fromJson<Decimal?>(json['creditLimit']),
      lender: serializer.fromJson<String?>(json['lender']),
      emiAmount: serializer.fromJson<Decimal?>(json['emiAmount']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      instalmentsLeft: serializer.fromJson<int?>(json['instalmentsLeft']),
      statementDay: serializer.fromJson<int?>(json['statementDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'principal': serializer.toJson<Decimal>(principal),
      'aprPct': serializer.toJson<Decimal>(aprPct),
      'termMonths': serializer.toJson<int?>(termMonths),
      'createdAt': serializer.toJson<int>(createdAt),
      'creditLimit': serializer.toJson<Decimal?>(creditLimit),
      'lender': serializer.toJson<String?>(lender),
      'emiAmount': serializer.toJson<Decimal?>(emiAmount),
      'dueDay': serializer.toJson<int?>(dueDay),
      'instalmentsLeft': serializer.toJson<int?>(instalmentsLeft),
      'statementDay': serializer.toJson<int?>(statementDay),
    };
  }

  LiabilityRow copyWith(
          {String? id,
          String? vaultId,
          String? name,
          String? kind,
          Decimal? principal,
          Decimal? aprPct,
          Value<int?> termMonths = const Value.absent(),
          int? createdAt,
          Value<Decimal?> creditLimit = const Value.absent(),
          Value<String?> lender = const Value.absent(),
          Value<Decimal?> emiAmount = const Value.absent(),
          Value<int?> dueDay = const Value.absent(),
          Value<int?> instalmentsLeft = const Value.absent(),
          Value<int?> statementDay = const Value.absent()}) =>
      LiabilityRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        principal: principal ?? this.principal,
        aprPct: aprPct ?? this.aprPct,
        termMonths: termMonths.present ? termMonths.value : this.termMonths,
        createdAt: createdAt ?? this.createdAt,
        creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
        lender: lender.present ? lender.value : this.lender,
        emiAmount: emiAmount.present ? emiAmount.value : this.emiAmount,
        dueDay: dueDay.present ? dueDay.value : this.dueDay,
        instalmentsLeft: instalmentsLeft.present
            ? instalmentsLeft.value
            : this.instalmentsLeft,
        statementDay:
            statementDay.present ? statementDay.value : this.statementDay,
      );
  LiabilityRow copyWithCompanion(LiabilitiesCompanion data) {
    return LiabilityRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      principal: data.principal.present ? data.principal.value : this.principal,
      aprPct: data.aprPct.present ? data.aprPct.value : this.aprPct,
      termMonths:
          data.termMonths.present ? data.termMonths.value : this.termMonths,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
      lender: data.lender.present ? data.lender.value : this.lender,
      emiAmount: data.emiAmount.present ? data.emiAmount.value : this.emiAmount,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      instalmentsLeft: data.instalmentsLeft.present
          ? data.instalmentsLeft.value
          : this.instalmentsLeft,
      statementDay: data.statementDay.present
          ? data.statementDay.value
          : this.statementDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LiabilityRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('principal: $principal, ')
          ..write('aprPct: $aprPct, ')
          ..write('termMonths: $termMonths, ')
          ..write('createdAt: $createdAt, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('lender: $lender, ')
          ..write('emiAmount: $emiAmount, ')
          ..write('dueDay: $dueDay, ')
          ..write('instalmentsLeft: $instalmentsLeft, ')
          ..write('statementDay: $statementDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      vaultId,
      name,
      kind,
      principal,
      aprPct,
      termMonths,
      createdAt,
      creditLimit,
      lender,
      emiAmount,
      dueDay,
      instalmentsLeft,
      statementDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LiabilityRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.principal == this.principal &&
          other.aprPct == this.aprPct &&
          other.termMonths == this.termMonths &&
          other.createdAt == this.createdAt &&
          other.creditLimit == this.creditLimit &&
          other.lender == this.lender &&
          other.emiAmount == this.emiAmount &&
          other.dueDay == this.dueDay &&
          other.instalmentsLeft == this.instalmentsLeft &&
          other.statementDay == this.statementDay);
}

class LiabilitiesCompanion extends UpdateCompanion<LiabilityRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> name;
  final Value<String> kind;
  final Value<Decimal> principal;
  final Value<Decimal> aprPct;
  final Value<int?> termMonths;
  final Value<int> createdAt;
  final Value<Decimal?> creditLimit;
  final Value<String?> lender;
  final Value<Decimal?> emiAmount;
  final Value<int?> dueDay;
  final Value<int?> instalmentsLeft;
  final Value<int?> statementDay;
  final Value<int> rowid;
  const LiabilitiesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.principal = const Value.absent(),
    this.aprPct = const Value.absent(),
    this.termMonths = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.lender = const Value.absent(),
    this.emiAmount = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.instalmentsLeft = const Value.absent(),
    this.statementDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LiabilitiesCompanion.insert({
    required String id,
    required String vaultId,
    required String name,
    required String kind,
    required Decimal principal,
    required Decimal aprPct,
    this.termMonths = const Value.absent(),
    required int createdAt,
    this.creditLimit = const Value.absent(),
    this.lender = const Value.absent(),
    this.emiAmount = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.instalmentsLeft = const Value.absent(),
    this.statementDay = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        name = Value(name),
        kind = Value(kind),
        principal = Value(principal),
        aprPct = Value(aprPct),
        createdAt = Value(createdAt);
  static Insertable<LiabilityRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? principal,
    Expression<String>? aprPct,
    Expression<int>? termMonths,
    Expression<int>? createdAt,
    Expression<String>? creditLimit,
    Expression<String>? lender,
    Expression<String>? emiAmount,
    Expression<int>? dueDay,
    Expression<int>? instalmentsLeft,
    Expression<int>? statementDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (principal != null) 'principal': principal,
      if (aprPct != null) 'apr_pct': aprPct,
      if (termMonths != null) 'term_months': termMonths,
      if (createdAt != null) 'created_at': createdAt,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (lender != null) 'lender': lender,
      if (emiAmount != null) 'emi_amount': emiAmount,
      if (dueDay != null) 'due_day': dueDay,
      if (instalmentsLeft != null) 'instalments_left': instalmentsLeft,
      if (statementDay != null) 'statement_day': statementDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LiabilitiesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? name,
      Value<String>? kind,
      Value<Decimal>? principal,
      Value<Decimal>? aprPct,
      Value<int?>? termMonths,
      Value<int>? createdAt,
      Value<Decimal?>? creditLimit,
      Value<String?>? lender,
      Value<Decimal?>? emiAmount,
      Value<int?>? dueDay,
      Value<int?>? instalmentsLeft,
      Value<int?>? statementDay,
      Value<int>? rowid}) {
    return LiabilitiesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      principal: principal ?? this.principal,
      aprPct: aprPct ?? this.aprPct,
      termMonths: termMonths ?? this.termMonths,
      createdAt: createdAt ?? this.createdAt,
      creditLimit: creditLimit ?? this.creditLimit,
      lender: lender ?? this.lender,
      emiAmount: emiAmount ?? this.emiAmount,
      dueDay: dueDay ?? this.dueDay,
      instalmentsLeft: instalmentsLeft ?? this.instalmentsLeft,
      statementDay: statementDay ?? this.statementDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (principal.present) {
      map['principal'] = Variable<String>(
          $LiabilitiesTable.$converterprincipal.toSql(principal.value));
    }
    if (aprPct.present) {
      map['apr_pct'] = Variable<String>(
          $LiabilitiesTable.$converteraprPct.toSql(aprPct.value));
    }
    if (termMonths.present) {
      map['term_months'] = Variable<int>(termMonths.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<String>(
          $LiabilitiesTable.$convertercreditLimitn.toSql(creditLimit.value));
    }
    if (lender.present) {
      map['lender'] = Variable<String>(lender.value);
    }
    if (emiAmount.present) {
      map['emi_amount'] = Variable<String>(
          $LiabilitiesTable.$converteremiAmountn.toSql(emiAmount.value));
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (instalmentsLeft.present) {
      map['instalments_left'] = Variable<int>(instalmentsLeft.value);
    }
    if (statementDay.present) {
      map['statement_day'] = Variable<int>(statementDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LiabilitiesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('principal: $principal, ')
          ..write('aprPct: $aprPct, ')
          ..write('termMonths: $termMonths, ')
          ..write('createdAt: $createdAt, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('lender: $lender, ')
          ..write('emiAmount: $emiAmount, ')
          ..write('dueDay: $dueDay, ')
          ..write('instalmentsLeft: $instalmentsLeft, ')
          ..write('statementDay: $statementDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, GoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalTypeMeta =
      const VerificationMeta('goalType');
  @override
  late final GeneratedColumn<String> goalType = GeneratedColumn<String>(
      'goal_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetAmountMeta =
      const VerificationMeta('targetAmount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> targetAmount =
      GeneratedColumn<String>('target_amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($GoalsTable.$convertertargetAmount);
  static const VerificationMeta _currentAmountMeta =
      const VerificationMeta('currentAmount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> currentAmount =
      GeneratedColumn<String>('current_amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($GoalsTable.$convertercurrentAmount);
  static const VerificationMeta _targetDateMeta =
      const VerificationMeta('targetDate');
  @override
  late final GeneratedColumn<int> targetDate = GeneratedColumn<int>(
      'target_date', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isAchievedMeta =
      const VerificationMeta('isAchieved');
  @override
  late final GeneratedColumn<bool> isAchieved = GeneratedColumn<bool>(
      'is_achieved', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_achieved" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        name,
        goalType,
        targetAmount,
        currentAmount,
        targetDate,
        notes,
        isAchieved,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(Insertable<GoalRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('goal_type')) {
      context.handle(_goalTypeMeta,
          goalType.isAcceptableOrUnknown(data['goal_type']!, _goalTypeMeta));
    } else if (isInserting) {
      context.missing(_goalTypeMeta);
    }
    context.handle(_targetAmountMeta, const VerificationResult.success());
    context.handle(_currentAmountMeta, const VerificationResult.success());
    if (data.containsKey('target_date')) {
      context.handle(
          _targetDateMeta,
          targetDate.isAcceptableOrUnknown(
              data['target_date']!, _targetDateMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_achieved')) {
      context.handle(
          _isAchievedMeta,
          isAchieved.isAcceptableOrUnknown(
              data['is_achieved']!, _isAchievedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      goalType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_type'])!,
      targetAmount: $GoalsTable.$convertertargetAmount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_amount'])!),
      currentAmount: $GoalsTable.$convertercurrentAmount.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}current_amount'])!),
      targetDate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target_date']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isAchieved: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_achieved'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $convertertargetAmount =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $convertercurrentAmount =
      const DecimalConverter();
}

class GoalRow extends DataClass implements Insertable<GoalRow> {
  final String id;
  final String vaultId;
  final String name;
  final String goalType;
  final Decimal targetAmount;
  final Decimal currentAmount;
  final int? targetDate;
  final String? notes;
  final bool isAchieved;
  final int createdAt;
  const GoalRow(
      {required this.id,
      required this.vaultId,
      required this.name,
      required this.goalType,
      required this.targetAmount,
      required this.currentAmount,
      this.targetDate,
      this.notes,
      required this.isAchieved,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['name'] = Variable<String>(name);
    map['goal_type'] = Variable<String>(goalType);
    {
      map['target_amount'] = Variable<String>(
          $GoalsTable.$convertertargetAmount.toSql(targetAmount));
    }
    {
      map['current_amount'] = Variable<String>(
          $GoalsTable.$convertercurrentAmount.toSql(currentAmount));
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<int>(targetDate);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_achieved'] = Variable<bool>(isAchieved);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      name: Value(name),
      goalType: Value(goalType),
      targetAmount: Value(targetAmount),
      currentAmount: Value(currentAmount),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isAchieved: Value(isAchieved),
      createdAt: Value(createdAt),
    );
  }

  factory GoalRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      name: serializer.fromJson<String>(json['name']),
      goalType: serializer.fromJson<String>(json['goalType']),
      targetAmount: serializer.fromJson<Decimal>(json['targetAmount']),
      currentAmount: serializer.fromJson<Decimal>(json['currentAmount']),
      targetDate: serializer.fromJson<int?>(json['targetDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      isAchieved: serializer.fromJson<bool>(json['isAchieved']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'name': serializer.toJson<String>(name),
      'goalType': serializer.toJson<String>(goalType),
      'targetAmount': serializer.toJson<Decimal>(targetAmount),
      'currentAmount': serializer.toJson<Decimal>(currentAmount),
      'targetDate': serializer.toJson<int?>(targetDate),
      'notes': serializer.toJson<String?>(notes),
      'isAchieved': serializer.toJson<bool>(isAchieved),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  GoalRow copyWith(
          {String? id,
          String? vaultId,
          String? name,
          String? goalType,
          Decimal? targetAmount,
          Decimal? currentAmount,
          Value<int?> targetDate = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          bool? isAchieved,
          int? createdAt}) =>
      GoalRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        name: name ?? this.name,
        goalType: goalType ?? this.goalType,
        targetAmount: targetAmount ?? this.targetAmount,
        currentAmount: currentAmount ?? this.currentAmount,
        targetDate: targetDate.present ? targetDate.value : this.targetDate,
        notes: notes.present ? notes.value : this.notes,
        isAchieved: isAchieved ?? this.isAchieved,
        createdAt: createdAt ?? this.createdAt,
      );
  GoalRow copyWithCompanion(GoalsCompanion data) {
    return GoalRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      name: data.name.present ? data.name.value : this.name,
      goalType: data.goalType.present ? data.goalType.value : this.goalType,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      currentAmount: data.currentAmount.present
          ? data.currentAmount.value
          : this.currentAmount,
      targetDate:
          data.targetDate.present ? data.targetDate.value : this.targetDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      isAchieved:
          data.isAchieved.present ? data.isAchieved.value : this.isAchieved,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('goalType: $goalType, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentAmount: $currentAmount, ')
          ..write('targetDate: $targetDate, ')
          ..write('notes: $notes, ')
          ..write('isAchieved: $isAchieved, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, name, goalType, targetAmount,
      currentAmount, targetDate, notes, isAchieved, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.name == this.name &&
          other.goalType == this.goalType &&
          other.targetAmount == this.targetAmount &&
          other.currentAmount == this.currentAmount &&
          other.targetDate == this.targetDate &&
          other.notes == this.notes &&
          other.isAchieved == this.isAchieved &&
          other.createdAt == this.createdAt);
}

class GoalsCompanion extends UpdateCompanion<GoalRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> name;
  final Value<String> goalType;
  final Value<Decimal> targetAmount;
  final Value<Decimal> currentAmount;
  final Value<int?> targetDate;
  final Value<String?> notes;
  final Value<bool> isAchieved;
  final Value<int> createdAt;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.name = const Value.absent(),
    this.goalType = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.currentAmount = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.isAchieved = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String vaultId,
    required String name,
    required String goalType,
    required Decimal targetAmount,
    required Decimal currentAmount,
    this.targetDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.isAchieved = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        name = Value(name),
        goalType = Value(goalType),
        targetAmount = Value(targetAmount),
        currentAmount = Value(currentAmount),
        createdAt = Value(createdAt);
  static Insertable<GoalRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? name,
    Expression<String>? goalType,
    Expression<String>? targetAmount,
    Expression<String>? currentAmount,
    Expression<int>? targetDate,
    Expression<String>? notes,
    Expression<bool>? isAchieved,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (name != null) 'name': name,
      if (goalType != null) 'goal_type': goalType,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (currentAmount != null) 'current_amount': currentAmount,
      if (targetDate != null) 'target_date': targetDate,
      if (notes != null) 'notes': notes,
      if (isAchieved != null) 'is_achieved': isAchieved,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? name,
      Value<String>? goalType,
      Value<Decimal>? targetAmount,
      Value<Decimal>? currentAmount,
      Value<int?>? targetDate,
      Value<String?>? notes,
      Value<bool>? isAchieved,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return GoalsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      name: name ?? this.name,
      goalType: goalType ?? this.goalType,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      notes: notes ?? this.notes,
      isAchieved: isAchieved ?? this.isAchieved,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (goalType.present) {
      map['goal_type'] = Variable<String>(goalType.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<String>(
          $GoalsTable.$convertertargetAmount.toSql(targetAmount.value));
    }
    if (currentAmount.present) {
      map['current_amount'] = Variable<String>(
          $GoalsTable.$convertercurrentAmount.toSql(currentAmount.value));
    }
    if (targetDate.present) {
      map['target_date'] = Variable<int>(targetDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isAchieved.present) {
      map['is_achieved'] = Variable<bool>(isAchieved.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('goalType: $goalType, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('currentAmount: $currentAmount, ')
          ..write('targetDate: $targetDate, ')
          ..write('notes: $notes, ')
          ..write('isAchieved: $isAchieved, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalContributionsTable extends GoalContributions
    with TableInfo<$GoalContributionsTable, GoalContributionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalContributionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES goals (id)'));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($GoalContributionsTable.$converteramount);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contributedAtMeta =
      const VerificationMeta('contributedAt');
  @override
  late final GeneratedColumn<int> contributedAt = GeneratedColumn<int>(
      'contributed_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, goalId, amount, note, contributedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_contributions';
  @override
  VerificationContext validateIntegrity(
      Insertable<GoalContributionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('contributed_at')) {
      context.handle(
          _contributedAtMeta,
          contributedAt.isAcceptableOrUnknown(
              data['contributed_at']!, _contributedAtMeta));
    } else if (isInserting) {
      context.missing(_contributedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalContributionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalContributionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id'])!,
      amount: $GoalContributionsTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      contributedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}contributed_at'])!,
    );
  }

  @override
  $GoalContributionsTable createAlias(String alias) {
    return $GoalContributionsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
}

class GoalContributionRow extends DataClass
    implements Insertable<GoalContributionRow> {
  final String id;
  final String goalId;
  final Decimal amount;
  final String? note;
  final int contributedAt;
  const GoalContributionRow(
      {required this.id,
      required this.goalId,
      required this.amount,
      this.note,
      required this.contributedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['goal_id'] = Variable<String>(goalId);
    {
      map['amount'] = Variable<String>(
          $GoalContributionsTable.$converteramount.toSql(amount));
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['contributed_at'] = Variable<int>(contributedAt);
    return map;
  }

  GoalContributionsCompanion toCompanion(bool nullToAbsent) {
    return GoalContributionsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      amount: Value(amount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      contributedAt: Value(contributedAt),
    );
  }

  factory GoalContributionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalContributionRow(
      id: serializer.fromJson<String>(json['id']),
      goalId: serializer.fromJson<String>(json['goalId']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      note: serializer.fromJson<String?>(json['note']),
      contributedAt: serializer.fromJson<int>(json['contributedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'goalId': serializer.toJson<String>(goalId),
      'amount': serializer.toJson<Decimal>(amount),
      'note': serializer.toJson<String?>(note),
      'contributedAt': serializer.toJson<int>(contributedAt),
    };
  }

  GoalContributionRow copyWith(
          {String? id,
          String? goalId,
          Decimal? amount,
          Value<String?> note = const Value.absent(),
          int? contributedAt}) =>
      GoalContributionRow(
        id: id ?? this.id,
        goalId: goalId ?? this.goalId,
        amount: amount ?? this.amount,
        note: note.present ? note.value : this.note,
        contributedAt: contributedAt ?? this.contributedAt,
      );
  GoalContributionRow copyWithCompanion(GoalContributionsCompanion data) {
    return GoalContributionRow(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
      contributedAt: data.contributedAt.present
          ? data.contributedAt.value
          : this.contributedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalContributionRow(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('contributedAt: $contributedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goalId, amount, note, contributedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalContributionRow &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.amount == this.amount &&
          other.note == this.note &&
          other.contributedAt == this.contributedAt);
}

class GoalContributionsCompanion extends UpdateCompanion<GoalContributionRow> {
  final Value<String> id;
  final Value<String> goalId;
  final Value<Decimal> amount;
  final Value<String?> note;
  final Value<int> contributedAt;
  final Value<int> rowid;
  const GoalContributionsCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.contributedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalContributionsCompanion.insert({
    required String id,
    required String goalId,
    required Decimal amount,
    this.note = const Value.absent(),
    required int contributedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        goalId = Value(goalId),
        amount = Value(amount),
        contributedAt = Value(contributedAt);
  static Insertable<GoalContributionRow> custom({
    Expression<String>? id,
    Expression<String>? goalId,
    Expression<String>? amount,
    Expression<String>? note,
    Expression<int>? contributedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (contributedAt != null) 'contributed_at': contributedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalContributionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? goalId,
      Value<Decimal>? amount,
      Value<String?>? note,
      Value<int>? contributedAt,
      Value<int>? rowid}) {
    return GoalContributionsCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      contributedAt: contributedAt ?? this.contributedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $GoalContributionsTable.$converteramount.toSql(amount.value));
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (contributedAt.present) {
      map['contributed_at'] = Variable<int>(contributedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalContributionsCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('contributedAt: $contributedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurringRulesTable extends RecurringRules
    with TableInfo<$RecurringRulesTable, RecurringRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($RecurringRulesTable.$converteramount);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES categories (id)'));
  static const VerificationMeta _merchantMeta =
      const VerificationMeta('merchant');
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
      'merchant', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nextRunMeta =
      const VerificationMeta('nextRun');
  @override
  late final GeneratedColumn<int> nextRun = GeneratedColumn<int>(
      'next_run', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
      'active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("active" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        amount,
        type,
        categoryId,
        merchant,
        note,
        accountId,
        frequency,
        nextRun,
        active
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_rules';
  @override
  VerificationContext validateIntegrity(Insertable<RecurringRuleRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('merchant')) {
      context.handle(_merchantMeta,
          merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('next_run')) {
      context.handle(_nextRunMeta,
          nextRun.isAcceptableOrUnknown(data['next_run']!, _nextRunMeta));
    } else if (isInserting) {
      context.missing(_nextRunMeta);
    }
    if (data.containsKey('active')) {
      context.handle(_activeMeta,
          active.isAcceptableOrUnknown(data['active']!, _activeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringRuleRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      amount: $RecurringRulesTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      merchant: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}merchant']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      nextRun: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}next_run'])!,
      active: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}active'])!,
    );
  }

  @override
  $RecurringRulesTable createAlias(String alias) {
    return $RecurringRulesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
}

class RecurringRuleRow extends DataClass
    implements Insertable<RecurringRuleRow> {
  final String id;
  final String vaultId;
  final Decimal amount;
  final String type;
  final String categoryId;
  final String? merchant;
  final String? note;
  final String? accountId;
  final String frequency;
  final int nextRun;
  final bool active;
  const RecurringRuleRow(
      {required this.id,
      required this.vaultId,
      required this.amount,
      required this.type,
      required this.categoryId,
      this.merchant,
      this.note,
      this.accountId,
      required this.frequency,
      required this.nextRun,
      required this.active});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    {
      map['amount'] =
          Variable<String>($RecurringRulesTable.$converteramount.toSql(amount));
    }
    map['type'] = Variable<String>(type);
    map['category_id'] = Variable<String>(categoryId);
    if (!nullToAbsent || merchant != null) {
      map['merchant'] = Variable<String>(merchant);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['frequency'] = Variable<String>(frequency);
    map['next_run'] = Variable<int>(nextRun);
    map['active'] = Variable<bool>(active);
    return map;
  }

  RecurringRulesCompanion toCompanion(bool nullToAbsent) {
    return RecurringRulesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      amount: Value(amount),
      type: Value(type),
      categoryId: Value(categoryId),
      merchant: merchant == null && nullToAbsent
          ? const Value.absent()
          : Value(merchant),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      frequency: Value(frequency),
      nextRun: Value(nextRun),
      active: Value(active),
    );
  }

  factory RecurringRuleRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringRuleRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      type: serializer.fromJson<String>(json['type']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      merchant: serializer.fromJson<String?>(json['merchant']),
      note: serializer.fromJson<String?>(json['note']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      frequency: serializer.fromJson<String>(json['frequency']),
      nextRun: serializer.fromJson<int>(json['nextRun']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'amount': serializer.toJson<Decimal>(amount),
      'type': serializer.toJson<String>(type),
      'categoryId': serializer.toJson<String>(categoryId),
      'merchant': serializer.toJson<String?>(merchant),
      'note': serializer.toJson<String?>(note),
      'accountId': serializer.toJson<String?>(accountId),
      'frequency': serializer.toJson<String>(frequency),
      'nextRun': serializer.toJson<int>(nextRun),
      'active': serializer.toJson<bool>(active),
    };
  }

  RecurringRuleRow copyWith(
          {String? id,
          String? vaultId,
          Decimal? amount,
          String? type,
          String? categoryId,
          Value<String?> merchant = const Value.absent(),
          Value<String?> note = const Value.absent(),
          Value<String?> accountId = const Value.absent(),
          String? frequency,
          int? nextRun,
          bool? active}) =>
      RecurringRuleRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        categoryId: categoryId ?? this.categoryId,
        merchant: merchant.present ? merchant.value : this.merchant,
        note: note.present ? note.value : this.note,
        accountId: accountId.present ? accountId.value : this.accountId,
        frequency: frequency ?? this.frequency,
        nextRun: nextRun ?? this.nextRun,
        active: active ?? this.active,
      );
  RecurringRuleRow copyWithCompanion(RecurringRulesCompanion data) {
    return RecurringRuleRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      amount: data.amount.present ? data.amount.value : this.amount,
      type: data.type.present ? data.type.value : this.type,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      note: data.note.present ? data.note.value : this.note,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      nextRun: data.nextRun.present ? data.nextRun.value : this.nextRun,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringRuleRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchant: $merchant, ')
          ..write('note: $note, ')
          ..write('accountId: $accountId, ')
          ..write('frequency: $frequency, ')
          ..write('nextRun: $nextRun, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, amount, type, categoryId,
      merchant, note, accountId, frequency, nextRun, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringRuleRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.amount == this.amount &&
          other.type == this.type &&
          other.categoryId == this.categoryId &&
          other.merchant == this.merchant &&
          other.note == this.note &&
          other.accountId == this.accountId &&
          other.frequency == this.frequency &&
          other.nextRun == this.nextRun &&
          other.active == this.active);
}

class RecurringRulesCompanion extends UpdateCompanion<RecurringRuleRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<Decimal> amount;
  final Value<String> type;
  final Value<String> categoryId;
  final Value<String?> merchant;
  final Value<String?> note;
  final Value<String?> accountId;
  final Value<String> frequency;
  final Value<int> nextRun;
  final Value<bool> active;
  final Value<int> rowid;
  const RecurringRulesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.amount = const Value.absent(),
    this.type = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.merchant = const Value.absent(),
    this.note = const Value.absent(),
    this.accountId = const Value.absent(),
    this.frequency = const Value.absent(),
    this.nextRun = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecurringRulesCompanion.insert({
    required String id,
    required String vaultId,
    required Decimal amount,
    required String type,
    required String categoryId,
    this.merchant = const Value.absent(),
    this.note = const Value.absent(),
    this.accountId = const Value.absent(),
    required String frequency,
    required int nextRun,
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        amount = Value(amount),
        type = Value(type),
        categoryId = Value(categoryId),
        frequency = Value(frequency),
        nextRun = Value(nextRun);
  static Insertable<RecurringRuleRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? amount,
    Expression<String>? type,
    Expression<String>? categoryId,
    Expression<String>? merchant,
    Expression<String>? note,
    Expression<String>? accountId,
    Expression<String>? frequency,
    Expression<int>? nextRun,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (amount != null) 'amount': amount,
      if (type != null) 'type': type,
      if (categoryId != null) 'category_id': categoryId,
      if (merchant != null) 'merchant': merchant,
      if (note != null) 'note': note,
      if (accountId != null) 'account_id': accountId,
      if (frequency != null) 'frequency': frequency,
      if (nextRun != null) 'next_run': nextRun,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecurringRulesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<Decimal>? amount,
      Value<String>? type,
      Value<String>? categoryId,
      Value<String?>? merchant,
      Value<String?>? note,
      Value<String?>? accountId,
      Value<String>? frequency,
      Value<int>? nextRun,
      Value<bool>? active,
      Value<int>? rowid}) {
    return RecurringRulesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      merchant: merchant ?? this.merchant,
      note: note ?? this.note,
      accountId: accountId ?? this.accountId,
      frequency: frequency ?? this.frequency,
      nextRun: nextRun ?? this.nextRun,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $RecurringRulesTable.$converteramount.toSql(amount.value));
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (nextRun.present) {
      map['next_run'] = Variable<int>(nextRun.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringRulesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchant: $merchant, ')
          ..write('note: $note, ')
          ..write('accountId: $accountId, ')
          ..write('frequency: $frequency, ')
          ..write('nextRun: $nextRun, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FxRatesTable extends FxRates with TableInfo<$FxRatesTable, FxRateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FxRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _baseCurrencyMeta =
      const VerificationMeta('baseCurrency');
  @override
  late final GeneratedColumn<String> baseCurrency = GeneratedColumn<String>(
      'base_currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quoteCurrencyMeta =
      const VerificationMeta('quoteCurrency');
  @override
  late final GeneratedColumn<String> quoteCurrency = GeneratedColumn<String>(
      'quote_currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> rate =
      GeneratedColumn<String>('rate', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($FxRatesTable.$converterrate);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, baseCurrency, quoteCurrency, rate, source, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fx_rates';
  @override
  VerificationContext validateIntegrity(Insertable<FxRateRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('base_currency')) {
      context.handle(
          _baseCurrencyMeta,
          baseCurrency.isAcceptableOrUnknown(
              data['base_currency']!, _baseCurrencyMeta));
    } else if (isInserting) {
      context.missing(_baseCurrencyMeta);
    }
    if (data.containsKey('quote_currency')) {
      context.handle(
          _quoteCurrencyMeta,
          quoteCurrency.isAcceptableOrUnknown(
              data['quote_currency']!, _quoteCurrencyMeta));
    } else if (isInserting) {
      context.missing(_quoteCurrencyMeta);
    }
    context.handle(_rateMeta, const VerificationResult.success());
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FxRateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FxRateRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      baseCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_currency'])!,
      quoteCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quote_currency'])!,
      rate: $FxRatesTable.$converterrate.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rate'])!),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $FxRatesTable createAlias(String alias) {
    return $FxRatesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterrate =
      const DecimalConverter();
}

class FxRateRow extends DataClass implements Insertable<FxRateRow> {
  final int id;
  final String baseCurrency;
  final String quoteCurrency;
  final Decimal rate;
  final String source;
  final int fetchedAt;
  const FxRateRow(
      {required this.id,
      required this.baseCurrency,
      required this.quoteCurrency,
      required this.rate,
      required this.source,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['base_currency'] = Variable<String>(baseCurrency);
    map['quote_currency'] = Variable<String>(quoteCurrency);
    {
      map['rate'] = Variable<String>($FxRatesTable.$converterrate.toSql(rate));
    }
    map['source'] = Variable<String>(source);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  FxRatesCompanion toCompanion(bool nullToAbsent) {
    return FxRatesCompanion(
      id: Value(id),
      baseCurrency: Value(baseCurrency),
      quoteCurrency: Value(quoteCurrency),
      rate: Value(rate),
      source: Value(source),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory FxRateRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FxRateRow(
      id: serializer.fromJson<int>(json['id']),
      baseCurrency: serializer.fromJson<String>(json['baseCurrency']),
      quoteCurrency: serializer.fromJson<String>(json['quoteCurrency']),
      rate: serializer.fromJson<Decimal>(json['rate']),
      source: serializer.fromJson<String>(json['source']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'baseCurrency': serializer.toJson<String>(baseCurrency),
      'quoteCurrency': serializer.toJson<String>(quoteCurrency),
      'rate': serializer.toJson<Decimal>(rate),
      'source': serializer.toJson<String>(source),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  FxRateRow copyWith(
          {int? id,
          String? baseCurrency,
          String? quoteCurrency,
          Decimal? rate,
          String? source,
          int? fetchedAt}) =>
      FxRateRow(
        id: id ?? this.id,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        quoteCurrency: quoteCurrency ?? this.quoteCurrency,
        rate: rate ?? this.rate,
        source: source ?? this.source,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  FxRateRow copyWithCompanion(FxRatesCompanion data) {
    return FxRateRow(
      id: data.id.present ? data.id.value : this.id,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      quoteCurrency: data.quoteCurrency.present
          ? data.quoteCurrency.value
          : this.quoteCurrency,
      rate: data.rate.present ? data.rate.value : this.rate,
      source: data.source.present ? data.source.value : this.source,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FxRateRow(')
          ..write('id: $id, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('quoteCurrency: $quoteCurrency, ')
          ..write('rate: $rate, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, baseCurrency, quoteCurrency, rate, source, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FxRateRow &&
          other.id == this.id &&
          other.baseCurrency == this.baseCurrency &&
          other.quoteCurrency == this.quoteCurrency &&
          other.rate == this.rate &&
          other.source == this.source &&
          other.fetchedAt == this.fetchedAt);
}

class FxRatesCompanion extends UpdateCompanion<FxRateRow> {
  final Value<int> id;
  final Value<String> baseCurrency;
  final Value<String> quoteCurrency;
  final Value<Decimal> rate;
  final Value<String> source;
  final Value<int> fetchedAt;
  const FxRatesCompanion({
    this.id = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.quoteCurrency = const Value.absent(),
    this.rate = const Value.absent(),
    this.source = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  FxRatesCompanion.insert({
    this.id = const Value.absent(),
    required String baseCurrency,
    required String quoteCurrency,
    required Decimal rate,
    required String source,
    required int fetchedAt,
  })  : baseCurrency = Value(baseCurrency),
        quoteCurrency = Value(quoteCurrency),
        rate = Value(rate),
        source = Value(source),
        fetchedAt = Value(fetchedAt);
  static Insertable<FxRateRow> custom({
    Expression<int>? id,
    Expression<String>? baseCurrency,
    Expression<String>? quoteCurrency,
    Expression<String>? rate,
    Expression<String>? source,
    Expression<int>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (quoteCurrency != null) 'quote_currency': quoteCurrency,
      if (rate != null) 'rate': rate,
      if (source != null) 'source': source,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  FxRatesCompanion copyWith(
      {Value<int>? id,
      Value<String>? baseCurrency,
      Value<String>? quoteCurrency,
      Value<Decimal>? rate,
      Value<String>? source,
      Value<int>? fetchedAt}) {
    return FxRatesCompanion(
      id: id ?? this.id,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      quoteCurrency: quoteCurrency ?? this.quoteCurrency,
      rate: rate ?? this.rate,
      source: source ?? this.source,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(baseCurrency.value);
    }
    if (quoteCurrency.present) {
      map['quote_currency'] = Variable<String>(quoteCurrency.value);
    }
    if (rate.present) {
      map['rate'] =
          Variable<String>($FxRatesTable.$converterrate.toSql(rate.value));
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FxRatesCompanion(')
          ..write('id: $id, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('quoteCurrency: $quoteCurrency, ')
          ..write('rate: $rate, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionFingerprintsTable extends TransactionFingerprints
    with TableInfo<$TransactionFingerprintsTable, TxnFingerprintRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionFingerprintsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fingerprintMeta =
      const VerificationMeta('fingerprint');
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
      'fingerprint', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [vaultId, fingerprint];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_fingerprints';
  @override
  VerificationContext validateIntegrity(Insertable<TxnFingerprintRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
          _fingerprintMeta,
          fingerprint.isAcceptableOrUnknown(
              data['fingerprint']!, _fingerprintMeta));
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {vaultId, fingerprint};
  @override
  TxnFingerprintRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TxnFingerprintRow(
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      fingerprint: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fingerprint'])!,
    );
  }

  @override
  $TransactionFingerprintsTable createAlias(String alias) {
    return $TransactionFingerprintsTable(attachedDatabase, alias);
  }
}

class TxnFingerprintRow extends DataClass
    implements Insertable<TxnFingerprintRow> {
  final String vaultId;
  final String fingerprint;
  const TxnFingerprintRow({required this.vaultId, required this.fingerprint});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vault_id'] = Variable<String>(vaultId);
    map['fingerprint'] = Variable<String>(fingerprint);
    return map;
  }

  TransactionFingerprintsCompanion toCompanion(bool nullToAbsent) {
    return TransactionFingerprintsCompanion(
      vaultId: Value(vaultId),
      fingerprint: Value(fingerprint),
    );
  }

  factory TxnFingerprintRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TxnFingerprintRow(
      vaultId: serializer.fromJson<String>(json['vaultId']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vaultId': serializer.toJson<String>(vaultId),
      'fingerprint': serializer.toJson<String>(fingerprint),
    };
  }

  TxnFingerprintRow copyWith({String? vaultId, String? fingerprint}) =>
      TxnFingerprintRow(
        vaultId: vaultId ?? this.vaultId,
        fingerprint: fingerprint ?? this.fingerprint,
      );
  TxnFingerprintRow copyWithCompanion(TransactionFingerprintsCompanion data) {
    return TxnFingerprintRow(
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      fingerprint:
          data.fingerprint.present ? data.fingerprint.value : this.fingerprint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TxnFingerprintRow(')
          ..write('vaultId: $vaultId, ')
          ..write('fingerprint: $fingerprint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(vaultId, fingerprint);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TxnFingerprintRow &&
          other.vaultId == this.vaultId &&
          other.fingerprint == this.fingerprint);
}

class TransactionFingerprintsCompanion
    extends UpdateCompanion<TxnFingerprintRow> {
  final Value<String> vaultId;
  final Value<String> fingerprint;
  final Value<int> rowid;
  const TransactionFingerprintsCompanion({
    this.vaultId = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionFingerprintsCompanion.insert({
    required String vaultId,
    required String fingerprint,
    this.rowid = const Value.absent(),
  })  : vaultId = Value(vaultId),
        fingerprint = Value(fingerprint);
  static Insertable<TxnFingerprintRow> custom({
    Expression<String>? vaultId,
    Expression<String>? fingerprint,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (vaultId != null) 'vault_id': vaultId,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionFingerprintsCompanion copyWith(
      {Value<String>? vaultId, Value<String>? fingerprint, Value<int>? rowid}) {
    return TransactionFingerprintsCompanion(
      vaultId: vaultId ?? this.vaultId,
      fingerprint: fingerprint ?? this.fingerprint,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionFingerprintsCompanion(')
          ..write('vaultId: $vaultId, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InsurancesTable extends Insurances
    with TableInfo<$InsurancesTable, InsuranceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsurancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _providerMeta =
      const VerificationMeta('provider');
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
      'provider', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _coverAmountMeta =
      const VerificationMeta('coverAmount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> coverAmount =
      GeneratedColumn<String>('cover_amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($InsurancesTable.$convertercoverAmount);
  static const VerificationMeta _premiumMeta =
      const VerificationMeta('premium');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> premium =
      GeneratedColumn<String>('premium', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($InsurancesTable.$converterpremium);
  static const VerificationMeta _renewalDateMeta =
      const VerificationMeta('renewalDate');
  @override
  late final GeneratedColumn<int> renewalDate = GeneratedColumn<int>(
      'renewal_date', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        name,
        type,
        provider,
        coverAmount,
        premium,
        renewalDate,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insurances';
  @override
  VerificationContext validateIntegrity(Insertable<InsuranceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(_providerMeta,
          provider.isAcceptableOrUnknown(data['provider']!, _providerMeta));
    }
    context.handle(_coverAmountMeta, const VerificationResult.success());
    context.handle(_premiumMeta, const VerificationResult.success());
    if (data.containsKey('renewal_date')) {
      context.handle(
          _renewalDateMeta,
          renewalDate.isAcceptableOrUnknown(
              data['renewal_date']!, _renewalDateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InsuranceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InsuranceRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      provider: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}provider']),
      coverAmount: $InsurancesTable.$convertercoverAmount.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}cover_amount'])!),
      premium: $InsurancesTable.$converterpremium.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}premium'])!),
      renewalDate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}renewal_date']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $InsurancesTable createAlias(String alias) {
    return $InsurancesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $convertercoverAmount =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterpremium =
      const DecimalConverter();
}

class InsuranceRow extends DataClass implements Insertable<InsuranceRow> {
  final String id;
  final String vaultId;
  final String name;
  final String type;
  final String? provider;
  final Decimal coverAmount;
  final Decimal premium;
  final int? renewalDate;
  final int createdAt;
  const InsuranceRow(
      {required this.id,
      required this.vaultId,
      required this.name,
      required this.type,
      this.provider,
      required this.coverAmount,
      required this.premium,
      this.renewalDate,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || provider != null) {
      map['provider'] = Variable<String>(provider);
    }
    {
      map['cover_amount'] = Variable<String>(
          $InsurancesTable.$convertercoverAmount.toSql(coverAmount));
    }
    {
      map['premium'] =
          Variable<String>($InsurancesTable.$converterpremium.toSql(premium));
    }
    if (!nullToAbsent || renewalDate != null) {
      map['renewal_date'] = Variable<int>(renewalDate);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  InsurancesCompanion toCompanion(bool nullToAbsent) {
    return InsurancesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      name: Value(name),
      type: Value(type),
      provider: provider == null && nullToAbsent
          ? const Value.absent()
          : Value(provider),
      coverAmount: Value(coverAmount),
      premium: Value(premium),
      renewalDate: renewalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(renewalDate),
      createdAt: Value(createdAt),
    );
  }

  factory InsuranceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InsuranceRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      provider: serializer.fromJson<String?>(json['provider']),
      coverAmount: serializer.fromJson<Decimal>(json['coverAmount']),
      premium: serializer.fromJson<Decimal>(json['premium']),
      renewalDate: serializer.fromJson<int?>(json['renewalDate']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'provider': serializer.toJson<String?>(provider),
      'coverAmount': serializer.toJson<Decimal>(coverAmount),
      'premium': serializer.toJson<Decimal>(premium),
      'renewalDate': serializer.toJson<int?>(renewalDate),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  InsuranceRow copyWith(
          {String? id,
          String? vaultId,
          String? name,
          String? type,
          Value<String?> provider = const Value.absent(),
          Decimal? coverAmount,
          Decimal? premium,
          Value<int?> renewalDate = const Value.absent(),
          int? createdAt}) =>
      InsuranceRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        name: name ?? this.name,
        type: type ?? this.type,
        provider: provider.present ? provider.value : this.provider,
        coverAmount: coverAmount ?? this.coverAmount,
        premium: premium ?? this.premium,
        renewalDate: renewalDate.present ? renewalDate.value : this.renewalDate,
        createdAt: createdAt ?? this.createdAt,
      );
  InsuranceRow copyWithCompanion(InsurancesCompanion data) {
    return InsuranceRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      provider: data.provider.present ? data.provider.value : this.provider,
      coverAmount:
          data.coverAmount.present ? data.coverAmount.value : this.coverAmount,
      premium: data.premium.present ? data.premium.value : this.premium,
      renewalDate:
          data.renewalDate.present ? data.renewalDate.value : this.renewalDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InsuranceRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('provider: $provider, ')
          ..write('coverAmount: $coverAmount, ')
          ..write('premium: $premium, ')
          ..write('renewalDate: $renewalDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, name, type, provider,
      coverAmount, premium, renewalDate, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InsuranceRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.name == this.name &&
          other.type == this.type &&
          other.provider == this.provider &&
          other.coverAmount == this.coverAmount &&
          other.premium == this.premium &&
          other.renewalDate == this.renewalDate &&
          other.createdAt == this.createdAt);
}

class InsurancesCompanion extends UpdateCompanion<InsuranceRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> name;
  final Value<String> type;
  final Value<String?> provider;
  final Value<Decimal> coverAmount;
  final Value<Decimal> premium;
  final Value<int?> renewalDate;
  final Value<int> createdAt;
  final Value<int> rowid;
  const InsurancesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.provider = const Value.absent(),
    this.coverAmount = const Value.absent(),
    this.premium = const Value.absent(),
    this.renewalDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InsurancesCompanion.insert({
    required String id,
    required String vaultId,
    required String name,
    required String type,
    this.provider = const Value.absent(),
    required Decimal coverAmount,
    required Decimal premium,
    this.renewalDate = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        name = Value(name),
        type = Value(type),
        coverAmount = Value(coverAmount),
        premium = Value(premium),
        createdAt = Value(createdAt);
  static Insertable<InsuranceRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? provider,
    Expression<String>? coverAmount,
    Expression<String>? premium,
    Expression<int>? renewalDate,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (provider != null) 'provider': provider,
      if (coverAmount != null) 'cover_amount': coverAmount,
      if (premium != null) 'premium': premium,
      if (renewalDate != null) 'renewal_date': renewalDate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InsurancesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? name,
      Value<String>? type,
      Value<String?>? provider,
      Value<Decimal>? coverAmount,
      Value<Decimal>? premium,
      Value<int?>? renewalDate,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return InsurancesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      name: name ?? this.name,
      type: type ?? this.type,
      provider: provider ?? this.provider,
      coverAmount: coverAmount ?? this.coverAmount,
      premium: premium ?? this.premium,
      renewalDate: renewalDate ?? this.renewalDate,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (coverAmount.present) {
      map['cover_amount'] = Variable<String>(
          $InsurancesTable.$convertercoverAmount.toSql(coverAmount.value));
    }
    if (premium.present) {
      map['premium'] = Variable<String>(
          $InsurancesTable.$converterpremium.toSql(premium.value));
    }
    if (renewalDate.present) {
      map['renewal_date'] = Variable<int>(renewalDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsurancesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('provider: $provider, ')
          ..write('coverAmount: $coverAmount, ')
          ..write('premium: $premium, ')
          ..write('renewalDate: $renewalDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NetWorthSnapshotsTable extends NetWorthSnapshots
    with TableInfo<$NetWorthSnapshotsTable, NetWorthSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NetWorthSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
      'date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _netWorthMeta =
      const VerificationMeta('netWorth');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> netWorth =
      GeneratedColumn<String>('net_worth', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($NetWorthSnapshotsTable.$converternetWorth);
  static const VerificationMeta _cashMeta = const VerificationMeta('cash');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> cash =
      GeneratedColumn<String>('cash', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($NetWorthSnapshotsTable.$convertercash);
  static const VerificationMeta _investmentsMeta =
      const VerificationMeta('investments');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> investments =
      GeneratedColumn<String>('investments', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>(
              $NetWorthSnapshotsTable.$converterinvestments);
  static const VerificationMeta _liabilitiesMeta =
      const VerificationMeta('liabilities');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> liabilities =
      GeneratedColumn<String>('liabilities', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>(
              $NetWorthSnapshotsTable.$converterliabilities);
  static const VerificationMeta _healthScoreMeta =
      const VerificationMeta('healthScore');
  @override
  late final GeneratedColumn<int> healthScore = GeneratedColumn<int>(
      'health_score', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _healthTrackedWeightMeta =
      const VerificationMeta('healthTrackedWeight');
  @override
  late final GeneratedColumn<int> healthTrackedWeight = GeneratedColumn<int>(
      'health_tracked_weight', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        date,
        netWorth,
        cash,
        investments,
        liabilities,
        healthScore,
        healthTrackedWeight
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'net_worth_snapshots';
  @override
  VerificationContext validateIntegrity(
      Insertable<NetWorthSnapshotRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    context.handle(_netWorthMeta, const VerificationResult.success());
    context.handle(_cashMeta, const VerificationResult.success());
    context.handle(_investmentsMeta, const VerificationResult.success());
    context.handle(_liabilitiesMeta, const VerificationResult.success());
    if (data.containsKey('health_score')) {
      context.handle(
          _healthScoreMeta,
          healthScore.isAcceptableOrUnknown(
              data['health_score']!, _healthScoreMeta));
    }
    if (data.containsKey('health_tracked_weight')) {
      context.handle(
          _healthTrackedWeightMeta,
          healthTrackedWeight.isAcceptableOrUnknown(
              data['health_tracked_weight']!, _healthTrackedWeightMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NetWorthSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NetWorthSnapshotRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}date'])!,
      netWorth: $NetWorthSnapshotsTable.$converternetWorth.fromSql(
          attachedDatabase.typeMapping
              .read(DriftSqlType.string, data['${effectivePrefix}net_worth'])!),
      cash: $NetWorthSnapshotsTable.$convertercash.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cash'])!),
      investments: $NetWorthSnapshotsTable.$converterinvestments.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}investments'])!),
      liabilities: $NetWorthSnapshotsTable.$converterliabilities.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}liabilities'])!),
      healthScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}health_score']),
      healthTrackedWeight: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}health_tracked_weight']),
    );
  }

  @override
  $NetWorthSnapshotsTable createAlias(String alias) {
    return $NetWorthSnapshotsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converternetWorth =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $convertercash =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterinvestments =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterliabilities =
      const DecimalConverter();
}

class NetWorthSnapshotRow extends DataClass
    implements Insertable<NetWorthSnapshotRow> {
  final String id;
  final String vaultId;
  final int date;
  final Decimal netWorth;
  final Decimal cash;
  final Decimal investments;
  final Decimal liabilities;

  /// The health score on this day, 0-100. **Nullable on purpose**: a day where
  /// nothing was tracked has no score, and storing 0 would turn "we could not
  /// judge this" into "you scored nothing" the moment it is read back into the
  /// Score screen's history chart.
  final int? healthScore;

  /// How much of the score's weight was tracked that day, 0-100. Without it a
  /// history point cannot be read honestly — 70 out of four categories and 70
  /// out of two are not the same number.
  final int? healthTrackedWeight;
  const NetWorthSnapshotRow(
      {required this.id,
      required this.vaultId,
      required this.date,
      required this.netWorth,
      required this.cash,
      required this.investments,
      required this.liabilities,
      this.healthScore,
      this.healthTrackedWeight});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['date'] = Variable<int>(date);
    {
      map['net_worth'] = Variable<String>(
          $NetWorthSnapshotsTable.$converternetWorth.toSql(netWorth));
    }
    {
      map['cash'] =
          Variable<String>($NetWorthSnapshotsTable.$convertercash.toSql(cash));
    }
    {
      map['investments'] = Variable<String>(
          $NetWorthSnapshotsTable.$converterinvestments.toSql(investments));
    }
    {
      map['liabilities'] = Variable<String>(
          $NetWorthSnapshotsTable.$converterliabilities.toSql(liabilities));
    }
    if (!nullToAbsent || healthScore != null) {
      map['health_score'] = Variable<int>(healthScore);
    }
    if (!nullToAbsent || healthTrackedWeight != null) {
      map['health_tracked_weight'] = Variable<int>(healthTrackedWeight);
    }
    return map;
  }

  NetWorthSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return NetWorthSnapshotsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      date: Value(date),
      netWorth: Value(netWorth),
      cash: Value(cash),
      investments: Value(investments),
      liabilities: Value(liabilities),
      healthScore: healthScore == null && nullToAbsent
          ? const Value.absent()
          : Value(healthScore),
      healthTrackedWeight: healthTrackedWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(healthTrackedWeight),
    );
  }

  factory NetWorthSnapshotRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NetWorthSnapshotRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      date: serializer.fromJson<int>(json['date']),
      netWorth: serializer.fromJson<Decimal>(json['netWorth']),
      cash: serializer.fromJson<Decimal>(json['cash']),
      investments: serializer.fromJson<Decimal>(json['investments']),
      liabilities: serializer.fromJson<Decimal>(json['liabilities']),
      healthScore: serializer.fromJson<int?>(json['healthScore']),
      healthTrackedWeight:
          serializer.fromJson<int?>(json['healthTrackedWeight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'date': serializer.toJson<int>(date),
      'netWorth': serializer.toJson<Decimal>(netWorth),
      'cash': serializer.toJson<Decimal>(cash),
      'investments': serializer.toJson<Decimal>(investments),
      'liabilities': serializer.toJson<Decimal>(liabilities),
      'healthScore': serializer.toJson<int?>(healthScore),
      'healthTrackedWeight': serializer.toJson<int?>(healthTrackedWeight),
    };
  }

  NetWorthSnapshotRow copyWith(
          {String? id,
          String? vaultId,
          int? date,
          Decimal? netWorth,
          Decimal? cash,
          Decimal? investments,
          Decimal? liabilities,
          Value<int?> healthScore = const Value.absent(),
          Value<int?> healthTrackedWeight = const Value.absent()}) =>
      NetWorthSnapshotRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        date: date ?? this.date,
        netWorth: netWorth ?? this.netWorth,
        cash: cash ?? this.cash,
        investments: investments ?? this.investments,
        liabilities: liabilities ?? this.liabilities,
        healthScore: healthScore.present ? healthScore.value : this.healthScore,
        healthTrackedWeight: healthTrackedWeight.present
            ? healthTrackedWeight.value
            : this.healthTrackedWeight,
      );
  NetWorthSnapshotRow copyWithCompanion(NetWorthSnapshotsCompanion data) {
    return NetWorthSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      date: data.date.present ? data.date.value : this.date,
      netWorth: data.netWorth.present ? data.netWorth.value : this.netWorth,
      cash: data.cash.present ? data.cash.value : this.cash,
      investments:
          data.investments.present ? data.investments.value : this.investments,
      liabilities:
          data.liabilities.present ? data.liabilities.value : this.liabilities,
      healthScore:
          data.healthScore.present ? data.healthScore.value : this.healthScore,
      healthTrackedWeight: data.healthTrackedWeight.present
          ? data.healthTrackedWeight.value
          : this.healthTrackedWeight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshotRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('date: $date, ')
          ..write('netWorth: $netWorth, ')
          ..write('cash: $cash, ')
          ..write('investments: $investments, ')
          ..write('liabilities: $liabilities, ')
          ..write('healthScore: $healthScore, ')
          ..write('healthTrackedWeight: $healthTrackedWeight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, date, netWorth, cash,
      investments, liabilities, healthScore, healthTrackedWeight);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NetWorthSnapshotRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.date == this.date &&
          other.netWorth == this.netWorth &&
          other.cash == this.cash &&
          other.investments == this.investments &&
          other.liabilities == this.liabilities &&
          other.healthScore == this.healthScore &&
          other.healthTrackedWeight == this.healthTrackedWeight);
}

class NetWorthSnapshotsCompanion extends UpdateCompanion<NetWorthSnapshotRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<int> date;
  final Value<Decimal> netWorth;
  final Value<Decimal> cash;
  final Value<Decimal> investments;
  final Value<Decimal> liabilities;
  final Value<int?> healthScore;
  final Value<int?> healthTrackedWeight;
  final Value<int> rowid;
  const NetWorthSnapshotsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.date = const Value.absent(),
    this.netWorth = const Value.absent(),
    this.cash = const Value.absent(),
    this.investments = const Value.absent(),
    this.liabilities = const Value.absent(),
    this.healthScore = const Value.absent(),
    this.healthTrackedWeight = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NetWorthSnapshotsCompanion.insert({
    required String id,
    required String vaultId,
    required int date,
    required Decimal netWorth,
    required Decimal cash,
    required Decimal investments,
    required Decimal liabilities,
    this.healthScore = const Value.absent(),
    this.healthTrackedWeight = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        date = Value(date),
        netWorth = Value(netWorth),
        cash = Value(cash),
        investments = Value(investments),
        liabilities = Value(liabilities);
  static Insertable<NetWorthSnapshotRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<int>? date,
    Expression<String>? netWorth,
    Expression<String>? cash,
    Expression<String>? investments,
    Expression<String>? liabilities,
    Expression<int>? healthScore,
    Expression<int>? healthTrackedWeight,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (date != null) 'date': date,
      if (netWorth != null) 'net_worth': netWorth,
      if (cash != null) 'cash': cash,
      if (investments != null) 'investments': investments,
      if (liabilities != null) 'liabilities': liabilities,
      if (healthScore != null) 'health_score': healthScore,
      if (healthTrackedWeight != null)
        'health_tracked_weight': healthTrackedWeight,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NetWorthSnapshotsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<int>? date,
      Value<Decimal>? netWorth,
      Value<Decimal>? cash,
      Value<Decimal>? investments,
      Value<Decimal>? liabilities,
      Value<int?>? healthScore,
      Value<int?>? healthTrackedWeight,
      Value<int>? rowid}) {
    return NetWorthSnapshotsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      date: date ?? this.date,
      netWorth: netWorth ?? this.netWorth,
      cash: cash ?? this.cash,
      investments: investments ?? this.investments,
      liabilities: liabilities ?? this.liabilities,
      healthScore: healthScore ?? this.healthScore,
      healthTrackedWeight: healthTrackedWeight ?? this.healthTrackedWeight,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (netWorth.present) {
      map['net_worth'] = Variable<String>(
          $NetWorthSnapshotsTable.$converternetWorth.toSql(netWorth.value));
    }
    if (cash.present) {
      map['cash'] = Variable<String>(
          $NetWorthSnapshotsTable.$convertercash.toSql(cash.value));
    }
    if (investments.present) {
      map['investments'] = Variable<String>($NetWorthSnapshotsTable
          .$converterinvestments
          .toSql(investments.value));
    }
    if (liabilities.present) {
      map['liabilities'] = Variable<String>($NetWorthSnapshotsTable
          .$converterliabilities
          .toSql(liabilities.value));
    }
    if (healthScore.present) {
      map['health_score'] = Variable<int>(healthScore.value);
    }
    if (healthTrackedWeight.present) {
      map['health_tracked_weight'] = Variable<int>(healthTrackedWeight.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('date: $date, ')
          ..write('netWorth: $netWorth, ')
          ..write('cash: $cash, ')
          ..write('investments: $investments, ')
          ..write('liabilities: $liabilities, ')
          ..write('healthScore: $healthScore, ')
          ..write('healthTrackedWeight: $healthTrackedWeight, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts
    with TableInfo<$AccountsTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subtypeMeta =
      const VerificationMeta('subtype');
  @override
  late final GeneratedColumn<String> subtype = GeneratedColumn<String>(
      'subtype', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('cash'));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INR'));
  static const VerificationMeta _openingBalanceMeta =
      const VerificationMeta('openingBalance');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> openingBalance =
      GeneratedColumn<String>('opening_balance', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('0'))
          .withConverter<Decimal>($AccountsTable.$converteropeningBalance);
  static const VerificationMeta _archivedMeta =
      const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
      'archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        name,
        type,
        subtype,
        currency,
        openingBalance,
        archived,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(Insertable<AccountRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('subtype')) {
      context.handle(_subtypeMeta,
          subtype.isAcceptableOrUnknown(data['subtype']!, _subtypeMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    context.handle(_openingBalanceMeta, const VerificationResult.success());
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta,
          archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      subtype: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subtype'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      openingBalance: $AccountsTable.$converteropeningBalance.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}opening_balance'])!),
      archived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteropeningBalance =
      const DecimalConverter();
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final String id;
  final String vaultId;
  final String name;
  final String type;
  final String subtype;
  final String currency;
  final Decimal openingBalance;
  final bool archived;
  final int createdAt;
  const AccountRow(
      {required this.id,
      required this.vaultId,
      required this.name,
      required this.type,
      required this.subtype,
      required this.currency,
      required this.openingBalance,
      required this.archived,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['subtype'] = Variable<String>(subtype);
    map['currency'] = Variable<String>(currency);
    {
      map['opening_balance'] = Variable<String>(
          $AccountsTable.$converteropeningBalance.toSql(openingBalance));
    }
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      name: Value(name),
      type: Value(type),
      subtype: Value(subtype),
      currency: Value(currency),
      openingBalance: Value(openingBalance),
      archived: Value(archived),
      createdAt: Value(createdAt),
    );
  }

  factory AccountRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      subtype: serializer.fromJson<String>(json['subtype']),
      currency: serializer.fromJson<String>(json['currency']),
      openingBalance: serializer.fromJson<Decimal>(json['openingBalance']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'subtype': serializer.toJson<String>(subtype),
      'currency': serializer.toJson<String>(currency),
      'openingBalance': serializer.toJson<Decimal>(openingBalance),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AccountRow copyWith(
          {String? id,
          String? vaultId,
          String? name,
          String? type,
          String? subtype,
          String? currency,
          Decimal? openingBalance,
          bool? archived,
          int? createdAt}) =>
      AccountRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        name: name ?? this.name,
        type: type ?? this.type,
        subtype: subtype ?? this.subtype,
        currency: currency ?? this.currency,
        openingBalance: openingBalance ?? this.openingBalance,
        archived: archived ?? this.archived,
        createdAt: createdAt ?? this.createdAt,
      );
  AccountRow copyWithCompanion(AccountsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      subtype: data.subtype.present ? data.subtype.value : this.subtype,
      currency: data.currency.present ? data.currency.value : this.currency,
      openingBalance: data.openingBalance.present
          ? data.openingBalance.value
          : this.openingBalance,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('subtype: $subtype, ')
          ..write('currency: $currency, ')
          ..write('openingBalance: $openingBalance, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, name, type, subtype, currency,
      openingBalance, archived, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.name == this.name &&
          other.type == this.type &&
          other.subtype == this.subtype &&
          other.currency == this.currency &&
          other.openingBalance == this.openingBalance &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<AccountRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> name;
  final Value<String> type;
  final Value<String> subtype;
  final Value<String> currency;
  final Value<Decimal> openingBalance;
  final Value<bool> archived;
  final Value<int> createdAt;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.subtype = const Value.absent(),
    this.currency = const Value.absent(),
    this.openingBalance = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String vaultId,
    required String name,
    required String type,
    this.subtype = const Value.absent(),
    this.currency = const Value.absent(),
    this.openingBalance = const Value.absent(),
    this.archived = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        name = Value(name),
        type = Value(type),
        createdAt = Value(createdAt);
  static Insertable<AccountRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? subtype,
    Expression<String>? currency,
    Expression<String>? openingBalance,
    Expression<bool>? archived,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (subtype != null) 'subtype': subtype,
      if (currency != null) 'currency': currency,
      if (openingBalance != null) 'opening_balance': openingBalance,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? name,
      Value<String>? type,
      Value<String>? subtype,
      Value<String>? currency,
      Value<Decimal>? openingBalance,
      Value<bool>? archived,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return AccountsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      name: name ?? this.name,
      type: type ?? this.type,
      subtype: subtype ?? this.subtype,
      currency: currency ?? this.currency,
      openingBalance: openingBalance ?? this.openingBalance,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (subtype.present) {
      map['subtype'] = Variable<String>(subtype.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (openingBalance.present) {
      map['opening_balance'] = Variable<String>(
          $AccountsTable.$converteropeningBalance.toSql(openingBalance.value));
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('subtype: $subtype, ')
          ..write('currency: $currency, ')
          ..write('openingBalance: $openingBalance, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PostingsTable extends Postings
    with TableInfo<$PostingsTable, PostingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entryIdMeta =
      const VerificationMeta('entryId');
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
      'entry_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES transactions (id)'));
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES accounts (id)'));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($PostingsTable.$converteramount);
  @override
  List<GeneratedColumn> get $columns =>
      [id, vaultId, entryId, accountId, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'postings';
  @override
  VerificationContext validateIntegrity(Insertable<PostingRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(_entryIdMeta,
          entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta));
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PostingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PostingRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      entryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_id'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      amount: $PostingsTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
    );
  }

  @override
  $PostingsTable createAlias(String alias) {
    return $PostingsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
}

class PostingRow extends DataClass implements Insertable<PostingRow> {
  final String id;
  final String vaultId;
  final String entryId;
  final String accountId;
  final Decimal amount;
  const PostingRow(
      {required this.id,
      required this.vaultId,
      required this.entryId,
      required this.accountId,
      required this.amount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['entry_id'] = Variable<String>(entryId);
    map['account_id'] = Variable<String>(accountId);
    {
      map['amount'] =
          Variable<String>($PostingsTable.$converteramount.toSql(amount));
    }
    return map;
  }

  PostingsCompanion toCompanion(bool nullToAbsent) {
    return PostingsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      entryId: Value(entryId),
      accountId: Value(accountId),
      amount: Value(amount),
    );
  }

  factory PostingRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PostingRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      entryId: serializer.fromJson<String>(json['entryId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      amount: serializer.fromJson<Decimal>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'entryId': serializer.toJson<String>(entryId),
      'accountId': serializer.toJson<String>(accountId),
      'amount': serializer.toJson<Decimal>(amount),
    };
  }

  PostingRow copyWith(
          {String? id,
          String? vaultId,
          String? entryId,
          String? accountId,
          Decimal? amount}) =>
      PostingRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        entryId: entryId ?? this.entryId,
        accountId: accountId ?? this.accountId,
        amount: amount ?? this.amount,
      );
  PostingRow copyWithCompanion(PostingsCompanion data) {
    return PostingRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PostingRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('entryId: $entryId, ')
          ..write('accountId: $accountId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, entryId, accountId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PostingRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.entryId == this.entryId &&
          other.accountId == this.accountId &&
          other.amount == this.amount);
}

class PostingsCompanion extends UpdateCompanion<PostingRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> entryId;
  final Value<String> accountId;
  final Value<Decimal> amount;
  final Value<int> rowid;
  const PostingsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PostingsCompanion.insert({
    required String id,
    required String vaultId,
    required String entryId,
    required String accountId,
    required Decimal amount,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        entryId = Value(entryId),
        accountId = Value(accountId),
        amount = Value(amount);
  static Insertable<PostingRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? entryId,
    Expression<String>? accountId,
    Expression<String>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (entryId != null) 'entry_id': entryId,
      if (accountId != null) 'account_id': accountId,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PostingsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? entryId,
      Value<String>? accountId,
      Value<Decimal>? amount,
      Value<int>? rowid}) {
    return PostingsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      entryId: entryId ?? this.entryId,
      accountId: accountId ?? this.accountId,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (amount.present) {
      map['amount'] =
          Variable<String>($PostingsTable.$converteramount.toSql(amount.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostingsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('entryId: $entryId, ')
          ..write('accountId: $accountId, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingCapturesTable extends PendingCaptures
    with TableInfo<$PendingCapturesTable, PendingCaptureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingCapturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($PendingCapturesTable.$converteramount);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _merchantMeta =
      const VerificationMeta('merchant');
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
      'merchant', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _occurredAtMeta =
      const VerificationMeta('occurredAt');
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
      'occurred_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _uncategorizedMeta =
      const VerificationMeta('uncategorized');
  @override
  late final GeneratedColumn<bool> uncategorized = GeneratedColumn<bool>(
      'uncategorized', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("uncategorized" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _fingerprintMeta =
      const VerificationMeta('fingerprint');
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
      'fingerprint', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _capturedAtMeta =
      const VerificationMeta('capturedAt');
  @override
  late final GeneratedColumn<int> capturedAt = GeneratedColumn<int>(
      'captured_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _confidenceMeta =
      const VerificationMeta('confidence');
  @override
  late final GeneratedColumn<int> confidence = GeneratedColumn<int>(
      'confidence', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _reasonCodesMeta =
      const VerificationMeta('reasonCodes');
  @override
  late final GeneratedColumn<String> reasonCodes = GeneratedColumn<String>(
      'reason_codes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _utrMeta = const VerificationMeta('utr');
  @override
  late final GeneratedColumn<String> utr = GeneratedColumn<String>(
      'utr', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountLast4Meta =
      const VerificationMeta('accountLast4');
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
      'account_last4', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _availableBalanceMeta =
      const VerificationMeta('availableBalance');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String>
      availableBalance = GeneratedColumn<String>(
              'available_balance', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<Decimal?>(
              $PendingCapturesTable.$converteravailableBalancen);
  static const VerificationMeta _instrumentMeta =
      const VerificationMeta('instrument');
  @override
  late final GeneratedColumn<String> instrument = GeneratedColumn<String>(
      'instrument', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _profileIdMeta =
      const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
      'profile_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _finalAmountMeta =
      const VerificationMeta('finalAmount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> finalAmount =
      GeneratedColumn<String>('final_amount', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<Decimal?>(
              $PendingCapturesTable.$converterfinalAmountn);
  static const VerificationMeta _decidedAtMeta =
      const VerificationMeta('decidedAt');
  @override
  late final GeneratedColumn<int> decidedAt = GeneratedColumn<int>(
      'decided_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _postedTxnIdMeta =
      const VerificationMeta('postedTxnId');
  @override
  late final GeneratedColumn<String> postedTxnId = GeneratedColumn<String>(
      'posted_txn_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        amount,
        type,
        merchant,
        occurredAt,
        source,
        uncategorized,
        fingerprint,
        capturedAt,
        status,
        confidence,
        reasonCodes,
        accountId,
        categoryId,
        utr,
        accountLast4,
        availableBalance,
        instrument,
        kind,
        profileId,
        finalAmount,
        decidedAt,
        postedTxnId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_captures';
  @override
  VerificationContext validateIntegrity(Insertable<PendingCaptureRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('merchant')) {
      context.handle(_merchantMeta,
          merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta));
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
          _occurredAtMeta,
          occurredAt.isAcceptableOrUnknown(
              data['occurred_at']!, _occurredAtMeta));
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('uncategorized')) {
      context.handle(
          _uncategorizedMeta,
          uncategorized.isAcceptableOrUnknown(
              data['uncategorized']!, _uncategorizedMeta));
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
          _fingerprintMeta,
          fingerprint.isAcceptableOrUnknown(
              data['fingerprint']!, _fingerprintMeta));
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
          _capturedAtMeta,
          capturedAt.isAcceptableOrUnknown(
              data['captured_at']!, _capturedAtMeta));
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('confidence')) {
      context.handle(
          _confidenceMeta,
          confidence.isAcceptableOrUnknown(
              data['confidence']!, _confidenceMeta));
    }
    if (data.containsKey('reason_codes')) {
      context.handle(
          _reasonCodesMeta,
          reasonCodes.isAcceptableOrUnknown(
              data['reason_codes']!, _reasonCodesMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('utr')) {
      context.handle(
          _utrMeta, utr.isAcceptableOrUnknown(data['utr']!, _utrMeta));
    }
    if (data.containsKey('account_last4')) {
      context.handle(
          _accountLast4Meta,
          accountLast4.isAcceptableOrUnknown(
              data['account_last4']!, _accountLast4Meta));
    }
    context.handle(_availableBalanceMeta, const VerificationResult.success());
    if (data.containsKey('instrument')) {
      context.handle(
          _instrumentMeta,
          instrument.isAcceptableOrUnknown(
              data['instrument']!, _instrumentMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta,
          profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    }
    context.handle(_finalAmountMeta, const VerificationResult.success());
    if (data.containsKey('decided_at')) {
      context.handle(_decidedAtMeta,
          decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta));
    }
    if (data.containsKey('posted_txn_id')) {
      context.handle(
          _postedTxnIdMeta,
          postedTxnId.isAcceptableOrUnknown(
              data['posted_txn_id']!, _postedTxnIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingCaptureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingCaptureRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      amount: $PendingCapturesTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      merchant: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}merchant']),
      occurredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}occurred_at'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      uncategorized: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}uncategorized'])!,
      fingerprint: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fingerprint'])!,
      capturedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}captured_at'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      confidence: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}confidence']),
      reasonCodes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason_codes']),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id']),
      utr: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}utr']),
      accountLast4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_last4']),
      availableBalance: $PendingCapturesTable.$converteravailableBalancen
          .fromSql(attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}available_balance'])),
      instrument: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instrument']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind']),
      profileId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}profile_id']),
      finalAmount: $PendingCapturesTable.$converterfinalAmountn.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}final_amount'])),
      decidedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}decided_at']),
      postedTxnId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}posted_txn_id']),
    );
  }

  @override
  $PendingCapturesTable createAlias(String alias) {
    return $PendingCapturesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converteravailableBalance =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converteravailableBalancen =
      NullAwareTypeConverter.wrap($converteravailableBalance);
  static TypeConverter<Decimal, String> $converterfinalAmount =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converterfinalAmountn =
      NullAwareTypeConverter.wrap($converterfinalAmount);
}

class PendingCaptureRow extends DataClass
    implements Insertable<PendingCaptureRow> {
  final String id;
  final String vaultId;

  /// The amount as parsed. A user correction goes to [finalAmount], so the
  /// parser's mistakes stay visible for tuning.
  final Decimal amount;
  final String type;
  final String? merchant;
  final int occurredAt;
  final String source;
  final bool uncategorized;
  final String fingerprint;
  final int capturedAt;

  /// pending | auto_posted | approved | edited_approved | rejected | reversed
  final String status;

  /// Router confidence, 0–100. Null for rows captured before v7.
  final int? confidence;

  /// Comma-separated [ReviewReason] keys explaining a review decision.
  final String? reasonCodes;
  final String? accountId;
  final String? categoryId;
  final String? utr;
  final String? accountLast4;
  final Decimal? availableBalance;
  final String? instrument;
  final String? kind;
  final String? profileId;
  final Decimal? finalAmount;
  final int? decidedAt;
  final String? postedTxnId;
  const PendingCaptureRow(
      {required this.id,
      required this.vaultId,
      required this.amount,
      required this.type,
      this.merchant,
      required this.occurredAt,
      required this.source,
      required this.uncategorized,
      required this.fingerprint,
      required this.capturedAt,
      required this.status,
      this.confidence,
      this.reasonCodes,
      this.accountId,
      this.categoryId,
      this.utr,
      this.accountLast4,
      this.availableBalance,
      this.instrument,
      this.kind,
      this.profileId,
      this.finalAmount,
      this.decidedAt,
      this.postedTxnId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    {
      map['amount'] = Variable<String>(
          $PendingCapturesTable.$converteramount.toSql(amount));
    }
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || merchant != null) {
      map['merchant'] = Variable<String>(merchant);
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    map['source'] = Variable<String>(source);
    map['uncategorized'] = Variable<bool>(uncategorized);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['captured_at'] = Variable<int>(capturedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<int>(confidence);
    }
    if (!nullToAbsent || reasonCodes != null) {
      map['reason_codes'] = Variable<String>(reasonCodes);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || utr != null) {
      map['utr'] = Variable<String>(utr);
    }
    if (!nullToAbsent || accountLast4 != null) {
      map['account_last4'] = Variable<String>(accountLast4);
    }
    if (!nullToAbsent || availableBalance != null) {
      map['available_balance'] = Variable<String>($PendingCapturesTable
          .$converteravailableBalancen
          .toSql(availableBalance));
    }
    if (!nullToAbsent || instrument != null) {
      map['instrument'] = Variable<String>(instrument);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || profileId != null) {
      map['profile_id'] = Variable<String>(profileId);
    }
    if (!nullToAbsent || finalAmount != null) {
      map['final_amount'] = Variable<String>(
          $PendingCapturesTable.$converterfinalAmountn.toSql(finalAmount));
    }
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<int>(decidedAt);
    }
    if (!nullToAbsent || postedTxnId != null) {
      map['posted_txn_id'] = Variable<String>(postedTxnId);
    }
    return map;
  }

  PendingCapturesCompanion toCompanion(bool nullToAbsent) {
    return PendingCapturesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      amount: Value(amount),
      type: Value(type),
      merchant: merchant == null && nullToAbsent
          ? const Value.absent()
          : Value(merchant),
      occurredAt: Value(occurredAt),
      source: Value(source),
      uncategorized: Value(uncategorized),
      fingerprint: Value(fingerprint),
      capturedAt: Value(capturedAt),
      status: Value(status),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      reasonCodes: reasonCodes == null && nullToAbsent
          ? const Value.absent()
          : Value(reasonCodes),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      utr: utr == null && nullToAbsent ? const Value.absent() : Value(utr),
      accountLast4: accountLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(accountLast4),
      availableBalance: availableBalance == null && nullToAbsent
          ? const Value.absent()
          : Value(availableBalance),
      instrument: instrument == null && nullToAbsent
          ? const Value.absent()
          : Value(instrument),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      profileId: profileId == null && nullToAbsent
          ? const Value.absent()
          : Value(profileId),
      finalAmount: finalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(finalAmount),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
      postedTxnId: postedTxnId == null && nullToAbsent
          ? const Value.absent()
          : Value(postedTxnId),
    );
  }

  factory PendingCaptureRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingCaptureRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      type: serializer.fromJson<String>(json['type']),
      merchant: serializer.fromJson<String?>(json['merchant']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      source: serializer.fromJson<String>(json['source']),
      uncategorized: serializer.fromJson<bool>(json['uncategorized']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      capturedAt: serializer.fromJson<int>(json['capturedAt']),
      status: serializer.fromJson<String>(json['status']),
      confidence: serializer.fromJson<int?>(json['confidence']),
      reasonCodes: serializer.fromJson<String?>(json['reasonCodes']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      utr: serializer.fromJson<String?>(json['utr']),
      accountLast4: serializer.fromJson<String?>(json['accountLast4']),
      availableBalance: serializer.fromJson<Decimal?>(json['availableBalance']),
      instrument: serializer.fromJson<String?>(json['instrument']),
      kind: serializer.fromJson<String?>(json['kind']),
      profileId: serializer.fromJson<String?>(json['profileId']),
      finalAmount: serializer.fromJson<Decimal?>(json['finalAmount']),
      decidedAt: serializer.fromJson<int?>(json['decidedAt']),
      postedTxnId: serializer.fromJson<String?>(json['postedTxnId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'amount': serializer.toJson<Decimal>(amount),
      'type': serializer.toJson<String>(type),
      'merchant': serializer.toJson<String?>(merchant),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'source': serializer.toJson<String>(source),
      'uncategorized': serializer.toJson<bool>(uncategorized),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'capturedAt': serializer.toJson<int>(capturedAt),
      'status': serializer.toJson<String>(status),
      'confidence': serializer.toJson<int?>(confidence),
      'reasonCodes': serializer.toJson<String?>(reasonCodes),
      'accountId': serializer.toJson<String?>(accountId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'utr': serializer.toJson<String?>(utr),
      'accountLast4': serializer.toJson<String?>(accountLast4),
      'availableBalance': serializer.toJson<Decimal?>(availableBalance),
      'instrument': serializer.toJson<String?>(instrument),
      'kind': serializer.toJson<String?>(kind),
      'profileId': serializer.toJson<String?>(profileId),
      'finalAmount': serializer.toJson<Decimal?>(finalAmount),
      'decidedAt': serializer.toJson<int?>(decidedAt),
      'postedTxnId': serializer.toJson<String?>(postedTxnId),
    };
  }

  PendingCaptureRow copyWith(
          {String? id,
          String? vaultId,
          Decimal? amount,
          String? type,
          Value<String?> merchant = const Value.absent(),
          int? occurredAt,
          String? source,
          bool? uncategorized,
          String? fingerprint,
          int? capturedAt,
          String? status,
          Value<int?> confidence = const Value.absent(),
          Value<String?> reasonCodes = const Value.absent(),
          Value<String?> accountId = const Value.absent(),
          Value<String?> categoryId = const Value.absent(),
          Value<String?> utr = const Value.absent(),
          Value<String?> accountLast4 = const Value.absent(),
          Value<Decimal?> availableBalance = const Value.absent(),
          Value<String?> instrument = const Value.absent(),
          Value<String?> kind = const Value.absent(),
          Value<String?> profileId = const Value.absent(),
          Value<Decimal?> finalAmount = const Value.absent(),
          Value<int?> decidedAt = const Value.absent(),
          Value<String?> postedTxnId = const Value.absent()}) =>
      PendingCaptureRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        merchant: merchant.present ? merchant.value : this.merchant,
        occurredAt: occurredAt ?? this.occurredAt,
        source: source ?? this.source,
        uncategorized: uncategorized ?? this.uncategorized,
        fingerprint: fingerprint ?? this.fingerprint,
        capturedAt: capturedAt ?? this.capturedAt,
        status: status ?? this.status,
        confidence: confidence.present ? confidence.value : this.confidence,
        reasonCodes: reasonCodes.present ? reasonCodes.value : this.reasonCodes,
        accountId: accountId.present ? accountId.value : this.accountId,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        utr: utr.present ? utr.value : this.utr,
        accountLast4:
            accountLast4.present ? accountLast4.value : this.accountLast4,
        availableBalance: availableBalance.present
            ? availableBalance.value
            : this.availableBalance,
        instrument: instrument.present ? instrument.value : this.instrument,
        kind: kind.present ? kind.value : this.kind,
        profileId: profileId.present ? profileId.value : this.profileId,
        finalAmount: finalAmount.present ? finalAmount.value : this.finalAmount,
        decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
        postedTxnId: postedTxnId.present ? postedTxnId.value : this.postedTxnId,
      );
  PendingCaptureRow copyWithCompanion(PendingCapturesCompanion data) {
    return PendingCaptureRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      amount: data.amount.present ? data.amount.value : this.amount,
      type: data.type.present ? data.type.value : this.type,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      occurredAt:
          data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
      source: data.source.present ? data.source.value : this.source,
      uncategorized: data.uncategorized.present
          ? data.uncategorized.value
          : this.uncategorized,
      fingerprint:
          data.fingerprint.present ? data.fingerprint.value : this.fingerprint,
      capturedAt:
          data.capturedAt.present ? data.capturedAt.value : this.capturedAt,
      status: data.status.present ? data.status.value : this.status,
      confidence:
          data.confidence.present ? data.confidence.value : this.confidence,
      reasonCodes:
          data.reasonCodes.present ? data.reasonCodes.value : this.reasonCodes,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      utr: data.utr.present ? data.utr.value : this.utr,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      availableBalance: data.availableBalance.present
          ? data.availableBalance.value
          : this.availableBalance,
      instrument:
          data.instrument.present ? data.instrument.value : this.instrument,
      kind: data.kind.present ? data.kind.value : this.kind,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      finalAmount:
          data.finalAmount.present ? data.finalAmount.value : this.finalAmount,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
      postedTxnId:
          data.postedTxnId.present ? data.postedTxnId.value : this.postedTxnId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingCaptureRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('merchant: $merchant, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('source: $source, ')
          ..write('uncategorized: $uncategorized, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('status: $status, ')
          ..write('confidence: $confidence, ')
          ..write('reasonCodes: $reasonCodes, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('utr: $utr, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('availableBalance: $availableBalance, ')
          ..write('instrument: $instrument, ')
          ..write('kind: $kind, ')
          ..write('profileId: $profileId, ')
          ..write('finalAmount: $finalAmount, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('postedTxnId: $postedTxnId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        vaultId,
        amount,
        type,
        merchant,
        occurredAt,
        source,
        uncategorized,
        fingerprint,
        capturedAt,
        status,
        confidence,
        reasonCodes,
        accountId,
        categoryId,
        utr,
        accountLast4,
        availableBalance,
        instrument,
        kind,
        profileId,
        finalAmount,
        decidedAt,
        postedTxnId
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingCaptureRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.amount == this.amount &&
          other.type == this.type &&
          other.merchant == this.merchant &&
          other.occurredAt == this.occurredAt &&
          other.source == this.source &&
          other.uncategorized == this.uncategorized &&
          other.fingerprint == this.fingerprint &&
          other.capturedAt == this.capturedAt &&
          other.status == this.status &&
          other.confidence == this.confidence &&
          other.reasonCodes == this.reasonCodes &&
          other.accountId == this.accountId &&
          other.categoryId == this.categoryId &&
          other.utr == this.utr &&
          other.accountLast4 == this.accountLast4 &&
          other.availableBalance == this.availableBalance &&
          other.instrument == this.instrument &&
          other.kind == this.kind &&
          other.profileId == this.profileId &&
          other.finalAmount == this.finalAmount &&
          other.decidedAt == this.decidedAt &&
          other.postedTxnId == this.postedTxnId);
}

class PendingCapturesCompanion extends UpdateCompanion<PendingCaptureRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<Decimal> amount;
  final Value<String> type;
  final Value<String?> merchant;
  final Value<int> occurredAt;
  final Value<String> source;
  final Value<bool> uncategorized;
  final Value<String> fingerprint;
  final Value<int> capturedAt;
  final Value<String> status;
  final Value<int?> confidence;
  final Value<String?> reasonCodes;
  final Value<String?> accountId;
  final Value<String?> categoryId;
  final Value<String?> utr;
  final Value<String?> accountLast4;
  final Value<Decimal?> availableBalance;
  final Value<String?> instrument;
  final Value<String?> kind;
  final Value<String?> profileId;
  final Value<Decimal?> finalAmount;
  final Value<int?> decidedAt;
  final Value<String?> postedTxnId;
  final Value<int> rowid;
  const PendingCapturesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.amount = const Value.absent(),
    this.type = const Value.absent(),
    this.merchant = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.source = const Value.absent(),
    this.uncategorized = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.confidence = const Value.absent(),
    this.reasonCodes = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.utr = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.availableBalance = const Value.absent(),
    this.instrument = const Value.absent(),
    this.kind = const Value.absent(),
    this.profileId = const Value.absent(),
    this.finalAmount = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.postedTxnId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingCapturesCompanion.insert({
    required String id,
    required String vaultId,
    required Decimal amount,
    required String type,
    this.merchant = const Value.absent(),
    required int occurredAt,
    required String source,
    this.uncategorized = const Value.absent(),
    required String fingerprint,
    required int capturedAt,
    this.status = const Value.absent(),
    this.confidence = const Value.absent(),
    this.reasonCodes = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.utr = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.availableBalance = const Value.absent(),
    this.instrument = const Value.absent(),
    this.kind = const Value.absent(),
    this.profileId = const Value.absent(),
    this.finalAmount = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.postedTxnId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        amount = Value(amount),
        type = Value(type),
        occurredAt = Value(occurredAt),
        source = Value(source),
        fingerprint = Value(fingerprint),
        capturedAt = Value(capturedAt);
  static Insertable<PendingCaptureRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? amount,
    Expression<String>? type,
    Expression<String>? merchant,
    Expression<int>? occurredAt,
    Expression<String>? source,
    Expression<bool>? uncategorized,
    Expression<String>? fingerprint,
    Expression<int>? capturedAt,
    Expression<String>? status,
    Expression<int>? confidence,
    Expression<String>? reasonCodes,
    Expression<String>? accountId,
    Expression<String>? categoryId,
    Expression<String>? utr,
    Expression<String>? accountLast4,
    Expression<String>? availableBalance,
    Expression<String>? instrument,
    Expression<String>? kind,
    Expression<String>? profileId,
    Expression<String>? finalAmount,
    Expression<int>? decidedAt,
    Expression<String>? postedTxnId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (amount != null) 'amount': amount,
      if (type != null) 'type': type,
      if (merchant != null) 'merchant': merchant,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (source != null) 'source': source,
      if (uncategorized != null) 'uncategorized': uncategorized,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (status != null) 'status': status,
      if (confidence != null) 'confidence': confidence,
      if (reasonCodes != null) 'reason_codes': reasonCodes,
      if (accountId != null) 'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (utr != null) 'utr': utr,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (availableBalance != null) 'available_balance': availableBalance,
      if (instrument != null) 'instrument': instrument,
      if (kind != null) 'kind': kind,
      if (profileId != null) 'profile_id': profileId,
      if (finalAmount != null) 'final_amount': finalAmount,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (postedTxnId != null) 'posted_txn_id': postedTxnId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingCapturesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<Decimal>? amount,
      Value<String>? type,
      Value<String?>? merchant,
      Value<int>? occurredAt,
      Value<String>? source,
      Value<bool>? uncategorized,
      Value<String>? fingerprint,
      Value<int>? capturedAt,
      Value<String>? status,
      Value<int?>? confidence,
      Value<String?>? reasonCodes,
      Value<String?>? accountId,
      Value<String?>? categoryId,
      Value<String?>? utr,
      Value<String?>? accountLast4,
      Value<Decimal?>? availableBalance,
      Value<String?>? instrument,
      Value<String?>? kind,
      Value<String?>? profileId,
      Value<Decimal?>? finalAmount,
      Value<int?>? decidedAt,
      Value<String?>? postedTxnId,
      Value<int>? rowid}) {
    return PendingCapturesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      merchant: merchant ?? this.merchant,
      occurredAt: occurredAt ?? this.occurredAt,
      source: source ?? this.source,
      uncategorized: uncategorized ?? this.uncategorized,
      fingerprint: fingerprint ?? this.fingerprint,
      capturedAt: capturedAt ?? this.capturedAt,
      status: status ?? this.status,
      confidence: confidence ?? this.confidence,
      reasonCodes: reasonCodes ?? this.reasonCodes,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      utr: utr ?? this.utr,
      accountLast4: accountLast4 ?? this.accountLast4,
      availableBalance: availableBalance ?? this.availableBalance,
      instrument: instrument ?? this.instrument,
      kind: kind ?? this.kind,
      profileId: profileId ?? this.profileId,
      finalAmount: finalAmount ?? this.finalAmount,
      decidedAt: decidedAt ?? this.decidedAt,
      postedTxnId: postedTxnId ?? this.postedTxnId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $PendingCapturesTable.$converteramount.toSql(amount.value));
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (uncategorized.present) {
      map['uncategorized'] = Variable<bool>(uncategorized.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<int>(capturedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<int>(confidence.value);
    }
    if (reasonCodes.present) {
      map['reason_codes'] = Variable<String>(reasonCodes.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (utr.present) {
      map['utr'] = Variable<String>(utr.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (availableBalance.present) {
      map['available_balance'] = Variable<String>($PendingCapturesTable
          .$converteravailableBalancen
          .toSql(availableBalance.value));
    }
    if (instrument.present) {
      map['instrument'] = Variable<String>(instrument.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (finalAmount.present) {
      map['final_amount'] = Variable<String>($PendingCapturesTable
          .$converterfinalAmountn
          .toSql(finalAmount.value));
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<int>(decidedAt.value);
    }
    if (postedTxnId.present) {
      map['posted_txn_id'] = Variable<String>(postedTxnId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingCapturesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('merchant: $merchant, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('source: $source, ')
          ..write('uncategorized: $uncategorized, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('status: $status, ')
          ..write('confidence: $confidence, ')
          ..write('reasonCodes: $reasonCodes, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('utr: $utr, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('availableBalance: $availableBalance, ')
          ..write('instrument: $instrument, ')
          ..write('kind: $kind, ')
          ..write('profileId: $profileId, ')
          ..write('finalAmount: $finalAmount, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('postedTxnId: $postedTxnId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CaptureAccountLinksTable extends CaptureAccountLinks
    with TableInfo<$CaptureAccountLinksTable, CaptureAccountLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaptureAccountLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _profileIdMeta =
      const VerificationMeta('profileId');
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
      'profile_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _last4Meta = const VerificationMeta('last4');
  @override
  late final GeneratedColumn<String> last4 = GeneratedColumn<String>(
      'last4', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _instrumentMeta =
      const VerificationMeta('instrument');
  @override
  late final GeneratedColumn<String> instrument = GeneratedColumn<String>(
      'instrument', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, vaultId, profileId, last4, instrument, accountId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'capture_account_links';
  @override
  VerificationContext validateIntegrity(
      Insertable<CaptureAccountLinkRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(_profileIdMeta,
          profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta));
    }
    if (data.containsKey('last4')) {
      context.handle(
          _last4Meta, last4.isAcceptableOrUnknown(data['last4']!, _last4Meta));
    } else if (isInserting) {
      context.missing(_last4Meta);
    }
    if (data.containsKey('instrument')) {
      context.handle(
          _instrumentMeta,
          instrument.isAcceptableOrUnknown(
              data['instrument']!, _instrumentMeta));
    } else if (isInserting) {
      context.missing(_instrumentMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {vaultId, profileId, last4, instrument},
      ];
  @override
  CaptureAccountLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaptureAccountLinkRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      profileId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}profile_id'])!,
      last4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last4'])!,
      instrument: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instrument'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CaptureAccountLinksTable createAlias(String alias) {
    return $CaptureAccountLinksTable(attachedDatabase, alias);
  }
}

class CaptureAccountLinkRow extends DataClass
    implements Insertable<CaptureAccountLinkRow> {
  final String id;
  final String vaultId;

  /// Matched bank profile id, or '' when the alert named no bank.
  final String profileId;
  final String last4;

  /// A [CaptureInstrument] key. A card and an account can share digits.
  final String instrument;
  final String accountId;
  final int createdAt;
  const CaptureAccountLinkRow(
      {required this.id,
      required this.vaultId,
      required this.profileId,
      required this.last4,
      required this.instrument,
      required this.accountId,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['profile_id'] = Variable<String>(profileId);
    map['last4'] = Variable<String>(last4);
    map['instrument'] = Variable<String>(instrument);
    map['account_id'] = Variable<String>(accountId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CaptureAccountLinksCompanion toCompanion(bool nullToAbsent) {
    return CaptureAccountLinksCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      profileId: Value(profileId),
      last4: Value(last4),
      instrument: Value(instrument),
      accountId: Value(accountId),
      createdAt: Value(createdAt),
    );
  }

  factory CaptureAccountLinkRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaptureAccountLinkRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      profileId: serializer.fromJson<String>(json['profileId']),
      last4: serializer.fromJson<String>(json['last4']),
      instrument: serializer.fromJson<String>(json['instrument']),
      accountId: serializer.fromJson<String>(json['accountId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'profileId': serializer.toJson<String>(profileId),
      'last4': serializer.toJson<String>(last4),
      'instrument': serializer.toJson<String>(instrument),
      'accountId': serializer.toJson<String>(accountId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CaptureAccountLinkRow copyWith(
          {String? id,
          String? vaultId,
          String? profileId,
          String? last4,
          String? instrument,
          String? accountId,
          int? createdAt}) =>
      CaptureAccountLinkRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        profileId: profileId ?? this.profileId,
        last4: last4 ?? this.last4,
        instrument: instrument ?? this.instrument,
        accountId: accountId ?? this.accountId,
        createdAt: createdAt ?? this.createdAt,
      );
  CaptureAccountLinkRow copyWithCompanion(CaptureAccountLinksCompanion data) {
    return CaptureAccountLinkRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      last4: data.last4.present ? data.last4.value : this.last4,
      instrument:
          data.instrument.present ? data.instrument.value : this.instrument,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaptureAccountLinkRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('profileId: $profileId, ')
          ..write('last4: $last4, ')
          ..write('instrument: $instrument, ')
          ..write('accountId: $accountId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, vaultId, profileId, last4, instrument, accountId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaptureAccountLinkRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.profileId == this.profileId &&
          other.last4 == this.last4 &&
          other.instrument == this.instrument &&
          other.accountId == this.accountId &&
          other.createdAt == this.createdAt);
}

class CaptureAccountLinksCompanion
    extends UpdateCompanion<CaptureAccountLinkRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> profileId;
  final Value<String> last4;
  final Value<String> instrument;
  final Value<String> accountId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CaptureAccountLinksCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.profileId = const Value.absent(),
    this.last4 = const Value.absent(),
    this.instrument = const Value.absent(),
    this.accountId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CaptureAccountLinksCompanion.insert({
    required String id,
    required String vaultId,
    this.profileId = const Value.absent(),
    required String last4,
    required String instrument,
    required String accountId,
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        last4 = Value(last4),
        instrument = Value(instrument),
        accountId = Value(accountId),
        createdAt = Value(createdAt);
  static Insertable<CaptureAccountLinkRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? profileId,
    Expression<String>? last4,
    Expression<String>? instrument,
    Expression<String>? accountId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (profileId != null) 'profile_id': profileId,
      if (last4 != null) 'last4': last4,
      if (instrument != null) 'instrument': instrument,
      if (accountId != null) 'account_id': accountId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CaptureAccountLinksCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? profileId,
      Value<String>? last4,
      Value<String>? instrument,
      Value<String>? accountId,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return CaptureAccountLinksCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      profileId: profileId ?? this.profileId,
      last4: last4 ?? this.last4,
      instrument: instrument ?? this.instrument,
      accountId: accountId ?? this.accountId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (last4.present) {
      map['last4'] = Variable<String>(last4.value);
    }
    if (instrument.present) {
      map['instrument'] = Variable<String>(instrument.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaptureAccountLinksCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('profileId: $profileId, ')
          ..write('last4: $last4, ')
          ..write('instrument: $instrument, ')
          ..write('accountId: $accountId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstrumentsTable extends Instruments
    with TableInfo<$InstrumentsTable, InstrumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstrumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
      'symbol', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isinMeta = const VerificationMeta('isin');
  @override
  late final GeneratedColumn<String> isin = GeneratedColumn<String>(
      'isin', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _exchangeMeta =
      const VerificationMeta('exchange');
  @override
  late final GeneratedColumn<String> exchange = GeneratedColumn<String>(
      'exchange', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _amcNameMeta =
      const VerificationMeta('amcName');
  @override
  late final GeneratedColumn<String> amcName = GeneratedColumn<String>(
      'amc_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _schemeCodeMeta =
      const VerificationMeta('schemeCode');
  @override
  late final GeneratedColumn<String> schemeCode = GeneratedColumn<String>(
      'scheme_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sectorCodeMeta =
      const VerificationMeta('sectorCode');
  @override
  late final GeneratedColumn<String> sectorCode = GeneratedColumn<String>(
      'sector_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _industryCodeMeta =
      const VerificationMeta('industryCode');
  @override
  late final GeneratedColumn<String> industryCode = GeneratedColumn<String>(
      'industry_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _marketCapBandMeta =
      const VerificationMeta('marketCapBand');
  @override
  late final GeneratedColumn<String> marketCapBand = GeneratedColumn<String>(
      'market_cap_band', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sectorOverrideMeta =
      const VerificationMeta('sectorOverride');
  @override
  late final GeneratedColumn<String> sectorOverride = GeneratedColumn<String>(
      'sector_override', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _industryOverrideMeta =
      const VerificationMeta('industryOverride');
  @override
  late final GeneratedColumn<String> industryOverride = GeneratedColumn<String>(
      'industry_override', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INR'));
  static const VerificationMeta _benchmarkIndexCodeMeta =
      const VerificationMeta('benchmarkIndexCode');
  @override
  late final GeneratedColumn<String> benchmarkIndexCode =
      GeneratedColumn<String>('benchmark_index_code', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        kind,
        name,
        symbol,
        isin,
        exchange,
        amcName,
        schemeCode,
        sectorCode,
        industryCode,
        marketCapBand,
        sectorOverride,
        industryOverride,
        currency,
        benchmarkIndexCode,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'instruments';
  @override
  VerificationContext validateIntegrity(Insertable<InstrumentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(_symbolMeta,
          symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta));
    }
    if (data.containsKey('isin')) {
      context.handle(
          _isinMeta, isin.isAcceptableOrUnknown(data['isin']!, _isinMeta));
    }
    if (data.containsKey('exchange')) {
      context.handle(_exchangeMeta,
          exchange.isAcceptableOrUnknown(data['exchange']!, _exchangeMeta));
    }
    if (data.containsKey('amc_name')) {
      context.handle(_amcNameMeta,
          amcName.isAcceptableOrUnknown(data['amc_name']!, _amcNameMeta));
    }
    if (data.containsKey('scheme_code')) {
      context.handle(
          _schemeCodeMeta,
          schemeCode.isAcceptableOrUnknown(
              data['scheme_code']!, _schemeCodeMeta));
    }
    if (data.containsKey('sector_code')) {
      context.handle(
          _sectorCodeMeta,
          sectorCode.isAcceptableOrUnknown(
              data['sector_code']!, _sectorCodeMeta));
    }
    if (data.containsKey('industry_code')) {
      context.handle(
          _industryCodeMeta,
          industryCode.isAcceptableOrUnknown(
              data['industry_code']!, _industryCodeMeta));
    }
    if (data.containsKey('market_cap_band')) {
      context.handle(
          _marketCapBandMeta,
          marketCapBand.isAcceptableOrUnknown(
              data['market_cap_band']!, _marketCapBandMeta));
    }
    if (data.containsKey('sector_override')) {
      context.handle(
          _sectorOverrideMeta,
          sectorOverride.isAcceptableOrUnknown(
              data['sector_override']!, _sectorOverrideMeta));
    }
    if (data.containsKey('industry_override')) {
      context.handle(
          _industryOverrideMeta,
          industryOverride.isAcceptableOrUnknown(
              data['industry_override']!, _industryOverrideMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('benchmark_index_code')) {
      context.handle(
          _benchmarkIndexCodeMeta,
          benchmarkIndexCode.isAcceptableOrUnknown(
              data['benchmark_index_code']!, _benchmarkIndexCodeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstrumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstrumentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      symbol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}symbol']),
      isin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}isin']),
      exchange: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exchange']),
      amcName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amc_name']),
      schemeCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scheme_code']),
      sectorCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sector_code']),
      industryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}industry_code']),
      marketCapBand: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}market_cap_band']),
      sectorOverride: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sector_override']),
      industryOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}industry_override']),
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      benchmarkIndexCode: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}benchmark_index_code']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $InstrumentsTable createAlias(String alias) {
    return $InstrumentsTable(attachedDatabase, alias);
  }
}

class InstrumentRow extends DataClass implements Insertable<InstrumentRow> {
  final String id;
  final String vaultId;

  /// Matches `AssetType.key`.
  final String kind;
  final String name;
  final String? symbol;
  final String? isin;
  final String? exchange;

  /// Mutual-fund identity.
  final String? amcName;
  final String? schemeCode;

  /// Classification from the bundled instrument master.
  final String? sectorCode;
  final String? industryCode;
  final String? marketCapBand;

  /// User corrections. These win over the bundled values and are never
  /// overwritten when the bundled asset is upgraded.
  final String? sectorOverride;
  final String? industryOverride;
  final String currency;
  final String? benchmarkIndexCode;
  final int createdAt;
  const InstrumentRow(
      {required this.id,
      required this.vaultId,
      required this.kind,
      required this.name,
      this.symbol,
      this.isin,
      this.exchange,
      this.amcName,
      this.schemeCode,
      this.sectorCode,
      this.industryCode,
      this.marketCapBand,
      this.sectorOverride,
      this.industryOverride,
      required this.currency,
      this.benchmarkIndexCode,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || symbol != null) {
      map['symbol'] = Variable<String>(symbol);
    }
    if (!nullToAbsent || isin != null) {
      map['isin'] = Variable<String>(isin);
    }
    if (!nullToAbsent || exchange != null) {
      map['exchange'] = Variable<String>(exchange);
    }
    if (!nullToAbsent || amcName != null) {
      map['amc_name'] = Variable<String>(amcName);
    }
    if (!nullToAbsent || schemeCode != null) {
      map['scheme_code'] = Variable<String>(schemeCode);
    }
    if (!nullToAbsent || sectorCode != null) {
      map['sector_code'] = Variable<String>(sectorCode);
    }
    if (!nullToAbsent || industryCode != null) {
      map['industry_code'] = Variable<String>(industryCode);
    }
    if (!nullToAbsent || marketCapBand != null) {
      map['market_cap_band'] = Variable<String>(marketCapBand);
    }
    if (!nullToAbsent || sectorOverride != null) {
      map['sector_override'] = Variable<String>(sectorOverride);
    }
    if (!nullToAbsent || industryOverride != null) {
      map['industry_override'] = Variable<String>(industryOverride);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || benchmarkIndexCode != null) {
      map['benchmark_index_code'] = Variable<String>(benchmarkIndexCode);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  InstrumentsCompanion toCompanion(bool nullToAbsent) {
    return InstrumentsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      kind: Value(kind),
      name: Value(name),
      symbol:
          symbol == null && nullToAbsent ? const Value.absent() : Value(symbol),
      isin: isin == null && nullToAbsent ? const Value.absent() : Value(isin),
      exchange: exchange == null && nullToAbsent
          ? const Value.absent()
          : Value(exchange),
      amcName: amcName == null && nullToAbsent
          ? const Value.absent()
          : Value(amcName),
      schemeCode: schemeCode == null && nullToAbsent
          ? const Value.absent()
          : Value(schemeCode),
      sectorCode: sectorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(sectorCode),
      industryCode: industryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(industryCode),
      marketCapBand: marketCapBand == null && nullToAbsent
          ? const Value.absent()
          : Value(marketCapBand),
      sectorOverride: sectorOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(sectorOverride),
      industryOverride: industryOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(industryOverride),
      currency: Value(currency),
      benchmarkIndexCode: benchmarkIndexCode == null && nullToAbsent
          ? const Value.absent()
          : Value(benchmarkIndexCode),
      createdAt: Value(createdAt),
    );
  }

  factory InstrumentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstrumentRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      symbol: serializer.fromJson<String?>(json['symbol']),
      isin: serializer.fromJson<String?>(json['isin']),
      exchange: serializer.fromJson<String?>(json['exchange']),
      amcName: serializer.fromJson<String?>(json['amcName']),
      schemeCode: serializer.fromJson<String?>(json['schemeCode']),
      sectorCode: serializer.fromJson<String?>(json['sectorCode']),
      industryCode: serializer.fromJson<String?>(json['industryCode']),
      marketCapBand: serializer.fromJson<String?>(json['marketCapBand']),
      sectorOverride: serializer.fromJson<String?>(json['sectorOverride']),
      industryOverride: serializer.fromJson<String?>(json['industryOverride']),
      currency: serializer.fromJson<String>(json['currency']),
      benchmarkIndexCode:
          serializer.fromJson<String?>(json['benchmarkIndexCode']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'symbol': serializer.toJson<String?>(symbol),
      'isin': serializer.toJson<String?>(isin),
      'exchange': serializer.toJson<String?>(exchange),
      'amcName': serializer.toJson<String?>(amcName),
      'schemeCode': serializer.toJson<String?>(schemeCode),
      'sectorCode': serializer.toJson<String?>(sectorCode),
      'industryCode': serializer.toJson<String?>(industryCode),
      'marketCapBand': serializer.toJson<String?>(marketCapBand),
      'sectorOverride': serializer.toJson<String?>(sectorOverride),
      'industryOverride': serializer.toJson<String?>(industryOverride),
      'currency': serializer.toJson<String>(currency),
      'benchmarkIndexCode': serializer.toJson<String?>(benchmarkIndexCode),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  InstrumentRow copyWith(
          {String? id,
          String? vaultId,
          String? kind,
          String? name,
          Value<String?> symbol = const Value.absent(),
          Value<String?> isin = const Value.absent(),
          Value<String?> exchange = const Value.absent(),
          Value<String?> amcName = const Value.absent(),
          Value<String?> schemeCode = const Value.absent(),
          Value<String?> sectorCode = const Value.absent(),
          Value<String?> industryCode = const Value.absent(),
          Value<String?> marketCapBand = const Value.absent(),
          Value<String?> sectorOverride = const Value.absent(),
          Value<String?> industryOverride = const Value.absent(),
          String? currency,
          Value<String?> benchmarkIndexCode = const Value.absent(),
          int? createdAt}) =>
      InstrumentRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        kind: kind ?? this.kind,
        name: name ?? this.name,
        symbol: symbol.present ? symbol.value : this.symbol,
        isin: isin.present ? isin.value : this.isin,
        exchange: exchange.present ? exchange.value : this.exchange,
        amcName: amcName.present ? amcName.value : this.amcName,
        schemeCode: schemeCode.present ? schemeCode.value : this.schemeCode,
        sectorCode: sectorCode.present ? sectorCode.value : this.sectorCode,
        industryCode:
            industryCode.present ? industryCode.value : this.industryCode,
        marketCapBand:
            marketCapBand.present ? marketCapBand.value : this.marketCapBand,
        sectorOverride:
            sectorOverride.present ? sectorOverride.value : this.sectorOverride,
        industryOverride: industryOverride.present
            ? industryOverride.value
            : this.industryOverride,
        currency: currency ?? this.currency,
        benchmarkIndexCode: benchmarkIndexCode.present
            ? benchmarkIndexCode.value
            : this.benchmarkIndexCode,
        createdAt: createdAt ?? this.createdAt,
      );
  InstrumentRow copyWithCompanion(InstrumentsCompanion data) {
    return InstrumentRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      isin: data.isin.present ? data.isin.value : this.isin,
      exchange: data.exchange.present ? data.exchange.value : this.exchange,
      amcName: data.amcName.present ? data.amcName.value : this.amcName,
      schemeCode:
          data.schemeCode.present ? data.schemeCode.value : this.schemeCode,
      sectorCode:
          data.sectorCode.present ? data.sectorCode.value : this.sectorCode,
      industryCode: data.industryCode.present
          ? data.industryCode.value
          : this.industryCode,
      marketCapBand: data.marketCapBand.present
          ? data.marketCapBand.value
          : this.marketCapBand,
      sectorOverride: data.sectorOverride.present
          ? data.sectorOverride.value
          : this.sectorOverride,
      industryOverride: data.industryOverride.present
          ? data.industryOverride.value
          : this.industryOverride,
      currency: data.currency.present ? data.currency.value : this.currency,
      benchmarkIndexCode: data.benchmarkIndexCode.present
          ? data.benchmarkIndexCode.value
          : this.benchmarkIndexCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstrumentRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('symbol: $symbol, ')
          ..write('isin: $isin, ')
          ..write('exchange: $exchange, ')
          ..write('amcName: $amcName, ')
          ..write('schemeCode: $schemeCode, ')
          ..write('sectorCode: $sectorCode, ')
          ..write('industryCode: $industryCode, ')
          ..write('marketCapBand: $marketCapBand, ')
          ..write('sectorOverride: $sectorOverride, ')
          ..write('industryOverride: $industryOverride, ')
          ..write('currency: $currency, ')
          ..write('benchmarkIndexCode: $benchmarkIndexCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      vaultId,
      kind,
      name,
      symbol,
      isin,
      exchange,
      amcName,
      schemeCode,
      sectorCode,
      industryCode,
      marketCapBand,
      sectorOverride,
      industryOverride,
      currency,
      benchmarkIndexCode,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstrumentRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.symbol == this.symbol &&
          other.isin == this.isin &&
          other.exchange == this.exchange &&
          other.amcName == this.amcName &&
          other.schemeCode == this.schemeCode &&
          other.sectorCode == this.sectorCode &&
          other.industryCode == this.industryCode &&
          other.marketCapBand == this.marketCapBand &&
          other.sectorOverride == this.sectorOverride &&
          other.industryOverride == this.industryOverride &&
          other.currency == this.currency &&
          other.benchmarkIndexCode == this.benchmarkIndexCode &&
          other.createdAt == this.createdAt);
}

class InstrumentsCompanion extends UpdateCompanion<InstrumentRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> kind;
  final Value<String> name;
  final Value<String?> symbol;
  final Value<String?> isin;
  final Value<String?> exchange;
  final Value<String?> amcName;
  final Value<String?> schemeCode;
  final Value<String?> sectorCode;
  final Value<String?> industryCode;
  final Value<String?> marketCapBand;
  final Value<String?> sectorOverride;
  final Value<String?> industryOverride;
  final Value<String> currency;
  final Value<String?> benchmarkIndexCode;
  final Value<int> createdAt;
  final Value<int> rowid;
  const InstrumentsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.symbol = const Value.absent(),
    this.isin = const Value.absent(),
    this.exchange = const Value.absent(),
    this.amcName = const Value.absent(),
    this.schemeCode = const Value.absent(),
    this.sectorCode = const Value.absent(),
    this.industryCode = const Value.absent(),
    this.marketCapBand = const Value.absent(),
    this.sectorOverride = const Value.absent(),
    this.industryOverride = const Value.absent(),
    this.currency = const Value.absent(),
    this.benchmarkIndexCode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstrumentsCompanion.insert({
    required String id,
    required String vaultId,
    required String kind,
    required String name,
    this.symbol = const Value.absent(),
    this.isin = const Value.absent(),
    this.exchange = const Value.absent(),
    this.amcName = const Value.absent(),
    this.schemeCode = const Value.absent(),
    this.sectorCode = const Value.absent(),
    this.industryCode = const Value.absent(),
    this.marketCapBand = const Value.absent(),
    this.sectorOverride = const Value.absent(),
    this.industryOverride = const Value.absent(),
    this.currency = const Value.absent(),
    this.benchmarkIndexCode = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        kind = Value(kind),
        name = Value(name),
        createdAt = Value(createdAt);
  static Insertable<InstrumentRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? symbol,
    Expression<String>? isin,
    Expression<String>? exchange,
    Expression<String>? amcName,
    Expression<String>? schemeCode,
    Expression<String>? sectorCode,
    Expression<String>? industryCode,
    Expression<String>? marketCapBand,
    Expression<String>? sectorOverride,
    Expression<String>? industryOverride,
    Expression<String>? currency,
    Expression<String>? benchmarkIndexCode,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (symbol != null) 'symbol': symbol,
      if (isin != null) 'isin': isin,
      if (exchange != null) 'exchange': exchange,
      if (amcName != null) 'amc_name': amcName,
      if (schemeCode != null) 'scheme_code': schemeCode,
      if (sectorCode != null) 'sector_code': sectorCode,
      if (industryCode != null) 'industry_code': industryCode,
      if (marketCapBand != null) 'market_cap_band': marketCapBand,
      if (sectorOverride != null) 'sector_override': sectorOverride,
      if (industryOverride != null) 'industry_override': industryOverride,
      if (currency != null) 'currency': currency,
      if (benchmarkIndexCode != null)
        'benchmark_index_code': benchmarkIndexCode,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstrumentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? kind,
      Value<String>? name,
      Value<String?>? symbol,
      Value<String?>? isin,
      Value<String?>? exchange,
      Value<String?>? amcName,
      Value<String?>? schemeCode,
      Value<String?>? sectorCode,
      Value<String?>? industryCode,
      Value<String?>? marketCapBand,
      Value<String?>? sectorOverride,
      Value<String?>? industryOverride,
      Value<String>? currency,
      Value<String?>? benchmarkIndexCode,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return InstrumentsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      isin: isin ?? this.isin,
      exchange: exchange ?? this.exchange,
      amcName: amcName ?? this.amcName,
      schemeCode: schemeCode ?? this.schemeCode,
      sectorCode: sectorCode ?? this.sectorCode,
      industryCode: industryCode ?? this.industryCode,
      marketCapBand: marketCapBand ?? this.marketCapBand,
      sectorOverride: sectorOverride ?? this.sectorOverride,
      industryOverride: industryOverride ?? this.industryOverride,
      currency: currency ?? this.currency,
      benchmarkIndexCode: benchmarkIndexCode ?? this.benchmarkIndexCode,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (isin.present) {
      map['isin'] = Variable<String>(isin.value);
    }
    if (exchange.present) {
      map['exchange'] = Variable<String>(exchange.value);
    }
    if (amcName.present) {
      map['amc_name'] = Variable<String>(amcName.value);
    }
    if (schemeCode.present) {
      map['scheme_code'] = Variable<String>(schemeCode.value);
    }
    if (sectorCode.present) {
      map['sector_code'] = Variable<String>(sectorCode.value);
    }
    if (industryCode.present) {
      map['industry_code'] = Variable<String>(industryCode.value);
    }
    if (marketCapBand.present) {
      map['market_cap_band'] = Variable<String>(marketCapBand.value);
    }
    if (sectorOverride.present) {
      map['sector_override'] = Variable<String>(sectorOverride.value);
    }
    if (industryOverride.present) {
      map['industry_override'] = Variable<String>(industryOverride.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (benchmarkIndexCode.present) {
      map['benchmark_index_code'] = Variable<String>(benchmarkIndexCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstrumentsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('symbol: $symbol, ')
          ..write('isin: $isin, ')
          ..write('exchange: $exchange, ')
          ..write('amcName: $amcName, ')
          ..write('schemeCode: $schemeCode, ')
          ..write('sectorCode: $sectorCode, ')
          ..write('industryCode: $industryCode, ')
          ..write('marketCapBand: $marketCapBand, ')
          ..write('sectorOverride: $sectorOverride, ')
          ..write('industryOverride: $industryOverride, ')
          ..write('currency: $currency, ')
          ..write('benchmarkIndexCode: $benchmarkIndexCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TradesTable extends Trades with TableInfo<$TradesTable, TradeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TradesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _instrumentIdMeta =
      const VerificationMeta('instrumentId');
  @override
  late final GeneratedColumn<String> instrumentId = GeneratedColumn<String>(
      'instrument_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES instruments (id)'));
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES accounts (id)'));
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
      'side', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> quantity =
      GeneratedColumn<String>('quantity', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($TradesTable.$converterquantity);
  static const VerificationMeta _pricePerUnitMeta =
      const VerificationMeta('pricePerUnit');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> pricePerUnit =
      GeneratedColumn<String>('price_per_unit', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($TradesTable.$converterpricePerUnit);
  static const VerificationMeta _brokerageMeta =
      const VerificationMeta('brokerage');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> brokerage =
      GeneratedColumn<String>('brokerage', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('0'))
          .withConverter<Decimal>($TradesTable.$converterbrokerage);
  static const VerificationMeta _sttMeta = const VerificationMeta('stt');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> stt =
      GeneratedColumn<String>('stt', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('0'))
          .withConverter<Decimal>($TradesTable.$converterstt);
  static const VerificationMeta _stampDutyMeta =
      const VerificationMeta('stampDuty');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> stampDuty =
      GeneratedColumn<String>('stamp_duty', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('0'))
          .withConverter<Decimal>($TradesTable.$converterstampDuty);
  static const VerificationMeta _gstMeta = const VerificationMeta('gst');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> gst =
      GeneratedColumn<String>('gst', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('0'))
          .withConverter<Decimal>($TradesTable.$convertergst);
  static const VerificationMeta _otherChargesMeta =
      const VerificationMeta('otherCharges');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> otherCharges =
      GeneratedColumn<String>('other_charges', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('0'))
          .withConverter<Decimal>($TradesTable.$converterotherCharges);
  static const VerificationMeta _tradeDateMeta =
      const VerificationMeta('tradeDate');
  @override
  late final GeneratedColumn<int> tradeDate = GeneratedColumn<int>(
      'trade_date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _folioNumberMeta =
      const VerificationMeta('folioNumber');
  @override
  late final GeneratedColumn<String> folioNumber = GeneratedColumn<String>(
      'folio_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('manual'));
  static const VerificationMeta _confidenceMeta =
      const VerificationMeta('confidence');
  @override
  late final GeneratedColumn<int> confidence = GeneratedColumn<int>(
      'confidence', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isReviewedMeta =
      const VerificationMeta('isReviewed');
  @override
  late final GeneratedColumn<bool> isReviewed = GeneratedColumn<bool>(
      'is_reviewed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_reviewed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        instrumentId,
        accountId,
        side,
        quantity,
        pricePerUnit,
        brokerage,
        stt,
        stampDuty,
        gst,
        otherCharges,
        tradeDate,
        folioNumber,
        source,
        confidence,
        isReviewed,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trades';
  @override
  VerificationContext validateIntegrity(Insertable<TradeRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('instrument_id')) {
      context.handle(
          _instrumentIdMeta,
          instrumentId.isAcceptableOrUnknown(
              data['instrument_id']!, _instrumentIdMeta));
    } else if (isInserting) {
      context.missing(_instrumentIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    }
    if (data.containsKey('side')) {
      context.handle(
          _sideMeta, side.isAcceptableOrUnknown(data['side']!, _sideMeta));
    } else if (isInserting) {
      context.missing(_sideMeta);
    }
    context.handle(_quantityMeta, const VerificationResult.success());
    context.handle(_pricePerUnitMeta, const VerificationResult.success());
    context.handle(_brokerageMeta, const VerificationResult.success());
    context.handle(_sttMeta, const VerificationResult.success());
    context.handle(_stampDutyMeta, const VerificationResult.success());
    context.handle(_gstMeta, const VerificationResult.success());
    context.handle(_otherChargesMeta, const VerificationResult.success());
    if (data.containsKey('trade_date')) {
      context.handle(_tradeDateMeta,
          tradeDate.isAcceptableOrUnknown(data['trade_date']!, _tradeDateMeta));
    } else if (isInserting) {
      context.missing(_tradeDateMeta);
    }
    if (data.containsKey('folio_number')) {
      context.handle(
          _folioNumberMeta,
          folioNumber.isAcceptableOrUnknown(
              data['folio_number']!, _folioNumberMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('confidence')) {
      context.handle(
          _confidenceMeta,
          confidence.isAcceptableOrUnknown(
              data['confidence']!, _confidenceMeta));
    }
    if (data.containsKey('is_reviewed')) {
      context.handle(
          _isReviewedMeta,
          isReviewed.isAcceptableOrUnknown(
              data['is_reviewed']!, _isReviewedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TradeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TradeRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      instrumentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instrument_id'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id']),
      side: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}side'])!,
      quantity: $TradesTable.$converterquantity.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quantity'])!),
      pricePerUnit: $TradesTable.$converterpricePerUnit.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}price_per_unit'])!),
      brokerage: $TradesTable.$converterbrokerage.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}brokerage'])!),
      stt: $TradesTable.$converterstt.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stt'])!),
      stampDuty: $TradesTable.$converterstampDuty.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stamp_duty'])!),
      gst: $TradesTable.$convertergst.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gst'])!),
      otherCharges: $TradesTable.$converterotherCharges.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}other_charges'])!),
      tradeDate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}trade_date'])!,
      folioNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}folio_number']),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      confidence: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}confidence']),
      isReviewed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_reviewed'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $TradesTable createAlias(String alias) {
    return $TradesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterquantity =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterpricePerUnit =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterbrokerage =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterstt =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterstampDuty =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $convertergst =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterotherCharges =
      const DecimalConverter();
}

class TradeRow extends DataClass implements Insertable<TradeRow> {
  final String id;
  final String vaultId;
  final String instrumentId;

  /// Broker / demat account this trade belongs to. Nullable because legacy
  /// backfilled rows and quick manual entries may not name one.
  final String? accountId;
  final String side;
  final Decimal quantity;
  final Decimal pricePerUnit;

  /// Charges, broken out so cost basis matches the broker's own figure.
  /// Cost basis = quantity × pricePerUnit + these.
  final Decimal brokerage;
  final Decimal stt;
  final Decimal stampDuty;
  final Decimal gst;
  final Decimal otherCharges;
  final int tradeDate;
  final String? folioNumber;

  /// manual | csv | cas | cams | api
  final String source;

  /// Parser confidence 0-100; null for hand-entered rows.
  final int? confidence;

  /// False until the user has confirmed an imported or backfilled row. Nothing
  /// unreviewed should be presented as an authoritative number.
  final bool isReviewed;
  final int createdAt;
  const TradeRow(
      {required this.id,
      required this.vaultId,
      required this.instrumentId,
      this.accountId,
      required this.side,
      required this.quantity,
      required this.pricePerUnit,
      required this.brokerage,
      required this.stt,
      required this.stampDuty,
      required this.gst,
      required this.otherCharges,
      required this.tradeDate,
      this.folioNumber,
      required this.source,
      this.confidence,
      required this.isReviewed,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['instrument_id'] = Variable<String>(instrumentId);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['side'] = Variable<String>(side);
    {
      map['quantity'] =
          Variable<String>($TradesTable.$converterquantity.toSql(quantity));
    }
    {
      map['price_per_unit'] = Variable<String>(
          $TradesTable.$converterpricePerUnit.toSql(pricePerUnit));
    }
    {
      map['brokerage'] =
          Variable<String>($TradesTable.$converterbrokerage.toSql(brokerage));
    }
    {
      map['stt'] = Variable<String>($TradesTable.$converterstt.toSql(stt));
    }
    {
      map['stamp_duty'] =
          Variable<String>($TradesTable.$converterstampDuty.toSql(stampDuty));
    }
    {
      map['gst'] = Variable<String>($TradesTable.$convertergst.toSql(gst));
    }
    {
      map['other_charges'] = Variable<String>(
          $TradesTable.$converterotherCharges.toSql(otherCharges));
    }
    map['trade_date'] = Variable<int>(tradeDate);
    if (!nullToAbsent || folioNumber != null) {
      map['folio_number'] = Variable<String>(folioNumber);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<int>(confidence);
    }
    map['is_reviewed'] = Variable<bool>(isReviewed);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TradesCompanion toCompanion(bool nullToAbsent) {
    return TradesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      instrumentId: Value(instrumentId),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      side: Value(side),
      quantity: Value(quantity),
      pricePerUnit: Value(pricePerUnit),
      brokerage: Value(brokerage),
      stt: Value(stt),
      stampDuty: Value(stampDuty),
      gst: Value(gst),
      otherCharges: Value(otherCharges),
      tradeDate: Value(tradeDate),
      folioNumber: folioNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(folioNumber),
      source: Value(source),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      isReviewed: Value(isReviewed),
      createdAt: Value(createdAt),
    );
  }

  factory TradeRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TradeRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      instrumentId: serializer.fromJson<String>(json['instrumentId']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      side: serializer.fromJson<String>(json['side']),
      quantity: serializer.fromJson<Decimal>(json['quantity']),
      pricePerUnit: serializer.fromJson<Decimal>(json['pricePerUnit']),
      brokerage: serializer.fromJson<Decimal>(json['brokerage']),
      stt: serializer.fromJson<Decimal>(json['stt']),
      stampDuty: serializer.fromJson<Decimal>(json['stampDuty']),
      gst: serializer.fromJson<Decimal>(json['gst']),
      otherCharges: serializer.fromJson<Decimal>(json['otherCharges']),
      tradeDate: serializer.fromJson<int>(json['tradeDate']),
      folioNumber: serializer.fromJson<String?>(json['folioNumber']),
      source: serializer.fromJson<String>(json['source']),
      confidence: serializer.fromJson<int?>(json['confidence']),
      isReviewed: serializer.fromJson<bool>(json['isReviewed']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'instrumentId': serializer.toJson<String>(instrumentId),
      'accountId': serializer.toJson<String?>(accountId),
      'side': serializer.toJson<String>(side),
      'quantity': serializer.toJson<Decimal>(quantity),
      'pricePerUnit': serializer.toJson<Decimal>(pricePerUnit),
      'brokerage': serializer.toJson<Decimal>(brokerage),
      'stt': serializer.toJson<Decimal>(stt),
      'stampDuty': serializer.toJson<Decimal>(stampDuty),
      'gst': serializer.toJson<Decimal>(gst),
      'otherCharges': serializer.toJson<Decimal>(otherCharges),
      'tradeDate': serializer.toJson<int>(tradeDate),
      'folioNumber': serializer.toJson<String?>(folioNumber),
      'source': serializer.toJson<String>(source),
      'confidence': serializer.toJson<int?>(confidence),
      'isReviewed': serializer.toJson<bool>(isReviewed),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  TradeRow copyWith(
          {String? id,
          String? vaultId,
          String? instrumentId,
          Value<String?> accountId = const Value.absent(),
          String? side,
          Decimal? quantity,
          Decimal? pricePerUnit,
          Decimal? brokerage,
          Decimal? stt,
          Decimal? stampDuty,
          Decimal? gst,
          Decimal? otherCharges,
          int? tradeDate,
          Value<String?> folioNumber = const Value.absent(),
          String? source,
          Value<int?> confidence = const Value.absent(),
          bool? isReviewed,
          int? createdAt}) =>
      TradeRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        instrumentId: instrumentId ?? this.instrumentId,
        accountId: accountId.present ? accountId.value : this.accountId,
        side: side ?? this.side,
        quantity: quantity ?? this.quantity,
        pricePerUnit: pricePerUnit ?? this.pricePerUnit,
        brokerage: brokerage ?? this.brokerage,
        stt: stt ?? this.stt,
        stampDuty: stampDuty ?? this.stampDuty,
        gst: gst ?? this.gst,
        otherCharges: otherCharges ?? this.otherCharges,
        tradeDate: tradeDate ?? this.tradeDate,
        folioNumber: folioNumber.present ? folioNumber.value : this.folioNumber,
        source: source ?? this.source,
        confidence: confidence.present ? confidence.value : this.confidence,
        isReviewed: isReviewed ?? this.isReviewed,
        createdAt: createdAt ?? this.createdAt,
      );
  TradeRow copyWithCompanion(TradesCompanion data) {
    return TradeRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      instrumentId: data.instrumentId.present
          ? data.instrumentId.value
          : this.instrumentId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      side: data.side.present ? data.side.value : this.side,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      pricePerUnit: data.pricePerUnit.present
          ? data.pricePerUnit.value
          : this.pricePerUnit,
      brokerage: data.brokerage.present ? data.brokerage.value : this.brokerage,
      stt: data.stt.present ? data.stt.value : this.stt,
      stampDuty: data.stampDuty.present ? data.stampDuty.value : this.stampDuty,
      gst: data.gst.present ? data.gst.value : this.gst,
      otherCharges: data.otherCharges.present
          ? data.otherCharges.value
          : this.otherCharges,
      tradeDate: data.tradeDate.present ? data.tradeDate.value : this.tradeDate,
      folioNumber:
          data.folioNumber.present ? data.folioNumber.value : this.folioNumber,
      source: data.source.present ? data.source.value : this.source,
      confidence:
          data.confidence.present ? data.confidence.value : this.confidence,
      isReviewed:
          data.isReviewed.present ? data.isReviewed.value : this.isReviewed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TradeRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('accountId: $accountId, ')
          ..write('side: $side, ')
          ..write('quantity: $quantity, ')
          ..write('pricePerUnit: $pricePerUnit, ')
          ..write('brokerage: $brokerage, ')
          ..write('stt: $stt, ')
          ..write('stampDuty: $stampDuty, ')
          ..write('gst: $gst, ')
          ..write('otherCharges: $otherCharges, ')
          ..write('tradeDate: $tradeDate, ')
          ..write('folioNumber: $folioNumber, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('isReviewed: $isReviewed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      vaultId,
      instrumentId,
      accountId,
      side,
      quantity,
      pricePerUnit,
      brokerage,
      stt,
      stampDuty,
      gst,
      otherCharges,
      tradeDate,
      folioNumber,
      source,
      confidence,
      isReviewed,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TradeRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.instrumentId == this.instrumentId &&
          other.accountId == this.accountId &&
          other.side == this.side &&
          other.quantity == this.quantity &&
          other.pricePerUnit == this.pricePerUnit &&
          other.brokerage == this.brokerage &&
          other.stt == this.stt &&
          other.stampDuty == this.stampDuty &&
          other.gst == this.gst &&
          other.otherCharges == this.otherCharges &&
          other.tradeDate == this.tradeDate &&
          other.folioNumber == this.folioNumber &&
          other.source == this.source &&
          other.confidence == this.confidence &&
          other.isReviewed == this.isReviewed &&
          other.createdAt == this.createdAt);
}

class TradesCompanion extends UpdateCompanion<TradeRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> instrumentId;
  final Value<String?> accountId;
  final Value<String> side;
  final Value<Decimal> quantity;
  final Value<Decimal> pricePerUnit;
  final Value<Decimal> brokerage;
  final Value<Decimal> stt;
  final Value<Decimal> stampDuty;
  final Value<Decimal> gst;
  final Value<Decimal> otherCharges;
  final Value<int> tradeDate;
  final Value<String?> folioNumber;
  final Value<String> source;
  final Value<int?> confidence;
  final Value<bool> isReviewed;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TradesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.instrumentId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.side = const Value.absent(),
    this.quantity = const Value.absent(),
    this.pricePerUnit = const Value.absent(),
    this.brokerage = const Value.absent(),
    this.stt = const Value.absent(),
    this.stampDuty = const Value.absent(),
    this.gst = const Value.absent(),
    this.otherCharges = const Value.absent(),
    this.tradeDate = const Value.absent(),
    this.folioNumber = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.isReviewed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TradesCompanion.insert({
    required String id,
    required String vaultId,
    required String instrumentId,
    this.accountId = const Value.absent(),
    required String side,
    required Decimal quantity,
    required Decimal pricePerUnit,
    this.brokerage = const Value.absent(),
    this.stt = const Value.absent(),
    this.stampDuty = const Value.absent(),
    this.gst = const Value.absent(),
    this.otherCharges = const Value.absent(),
    required int tradeDate,
    this.folioNumber = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.isReviewed = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        instrumentId = Value(instrumentId),
        side = Value(side),
        quantity = Value(quantity),
        pricePerUnit = Value(pricePerUnit),
        tradeDate = Value(tradeDate),
        createdAt = Value(createdAt);
  static Insertable<TradeRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? instrumentId,
    Expression<String>? accountId,
    Expression<String>? side,
    Expression<String>? quantity,
    Expression<String>? pricePerUnit,
    Expression<String>? brokerage,
    Expression<String>? stt,
    Expression<String>? stampDuty,
    Expression<String>? gst,
    Expression<String>? otherCharges,
    Expression<int>? tradeDate,
    Expression<String>? folioNumber,
    Expression<String>? source,
    Expression<int>? confidence,
    Expression<bool>? isReviewed,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (instrumentId != null) 'instrument_id': instrumentId,
      if (accountId != null) 'account_id': accountId,
      if (side != null) 'side': side,
      if (quantity != null) 'quantity': quantity,
      if (pricePerUnit != null) 'price_per_unit': pricePerUnit,
      if (brokerage != null) 'brokerage': brokerage,
      if (stt != null) 'stt': stt,
      if (stampDuty != null) 'stamp_duty': stampDuty,
      if (gst != null) 'gst': gst,
      if (otherCharges != null) 'other_charges': otherCharges,
      if (tradeDate != null) 'trade_date': tradeDate,
      if (folioNumber != null) 'folio_number': folioNumber,
      if (source != null) 'source': source,
      if (confidence != null) 'confidence': confidence,
      if (isReviewed != null) 'is_reviewed': isReviewed,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TradesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? instrumentId,
      Value<String?>? accountId,
      Value<String>? side,
      Value<Decimal>? quantity,
      Value<Decimal>? pricePerUnit,
      Value<Decimal>? brokerage,
      Value<Decimal>? stt,
      Value<Decimal>? stampDuty,
      Value<Decimal>? gst,
      Value<Decimal>? otherCharges,
      Value<int>? tradeDate,
      Value<String?>? folioNumber,
      Value<String>? source,
      Value<int?>? confidence,
      Value<bool>? isReviewed,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return TradesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      instrumentId: instrumentId ?? this.instrumentId,
      accountId: accountId ?? this.accountId,
      side: side ?? this.side,
      quantity: quantity ?? this.quantity,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      brokerage: brokerage ?? this.brokerage,
      stt: stt ?? this.stt,
      stampDuty: stampDuty ?? this.stampDuty,
      gst: gst ?? this.gst,
      otherCharges: otherCharges ?? this.otherCharges,
      tradeDate: tradeDate ?? this.tradeDate,
      folioNumber: folioNumber ?? this.folioNumber,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      isReviewed: isReviewed ?? this.isReviewed,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (instrumentId.present) {
      map['instrument_id'] = Variable<String>(instrumentId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<String>(
          $TradesTable.$converterquantity.toSql(quantity.value));
    }
    if (pricePerUnit.present) {
      map['price_per_unit'] = Variable<String>(
          $TradesTable.$converterpricePerUnit.toSql(pricePerUnit.value));
    }
    if (brokerage.present) {
      map['brokerage'] = Variable<String>(
          $TradesTable.$converterbrokerage.toSql(brokerage.value));
    }
    if (stt.present) {
      map['stt'] =
          Variable<String>($TradesTable.$converterstt.toSql(stt.value));
    }
    if (stampDuty.present) {
      map['stamp_duty'] = Variable<String>(
          $TradesTable.$converterstampDuty.toSql(stampDuty.value));
    }
    if (gst.present) {
      map['gst'] =
          Variable<String>($TradesTable.$convertergst.toSql(gst.value));
    }
    if (otherCharges.present) {
      map['other_charges'] = Variable<String>(
          $TradesTable.$converterotherCharges.toSql(otherCharges.value));
    }
    if (tradeDate.present) {
      map['trade_date'] = Variable<int>(tradeDate.value);
    }
    if (folioNumber.present) {
      map['folio_number'] = Variable<String>(folioNumber.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<int>(confidence.value);
    }
    if (isReviewed.present) {
      map['is_reviewed'] = Variable<bool>(isReviewed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TradesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('accountId: $accountId, ')
          ..write('side: $side, ')
          ..write('quantity: $quantity, ')
          ..write('pricePerUnit: $pricePerUnit, ')
          ..write('brokerage: $brokerage, ')
          ..write('stt: $stt, ')
          ..write('stampDuty: $stampDuty, ')
          ..write('gst: $gst, ')
          ..write('otherCharges: $otherCharges, ')
          ..write('tradeDate: $tradeDate, ')
          ..write('folioNumber: $folioNumber, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('isReviewed: $isReviewed, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstrumentPricesTable extends InstrumentPrices
    with TableInfo<$InstrumentPricesTable, InstrumentPriceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstrumentPricesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _instrumentIdMeta =
      const VerificationMeta('instrumentId');
  @override
  late final GeneratedColumn<String> instrumentId = GeneratedColumn<String>(
      'instrument_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES instruments (id)'));
  static const VerificationMeta _asOfMeta = const VerificationMeta('asOf');
  @override
  late final GeneratedColumn<int> asOf = GeneratedColumn<int>(
      'as_of', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> price =
      GeneratedColumn<String>('price', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($InstrumentPricesTable.$converterprice);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, vaultId, instrumentId, asOf, price, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'instrument_prices';
  @override
  VerificationContext validateIntegrity(Insertable<InstrumentPriceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('instrument_id')) {
      context.handle(
          _instrumentIdMeta,
          instrumentId.isAcceptableOrUnknown(
              data['instrument_id']!, _instrumentIdMeta));
    } else if (isInserting) {
      context.missing(_instrumentIdMeta);
    }
    if (data.containsKey('as_of')) {
      context.handle(
          _asOfMeta, asOf.isAcceptableOrUnknown(data['as_of']!, _asOfMeta));
    } else if (isInserting) {
      context.missing(_asOfMeta);
    }
    context.handle(_priceMeta, const VerificationResult.success());
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstrumentPriceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstrumentPriceRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      instrumentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instrument_id'])!,
      asOf: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}as_of'])!,
      price: $InstrumentPricesTable.$converterprice.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}price'])!),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
    );
  }

  @override
  $InstrumentPricesTable createAlias(String alias) {
    return $InstrumentPricesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterprice =
      const DecimalConverter();
}

class InstrumentPriceRow extends DataClass
    implements Insertable<InstrumentPriceRow> {
  final String id;
  final String vaultId;
  final String instrumentId;
  final int asOf;
  final Decimal price;

  /// manual | amfi | yahoo | alphavantage | twelvedata | cache
  final String source;
  const InstrumentPriceRow(
      {required this.id,
      required this.vaultId,
      required this.instrumentId,
      required this.asOf,
      required this.price,
      required this.source});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['instrument_id'] = Variable<String>(instrumentId);
    map['as_of'] = Variable<int>(asOf);
    {
      map['price'] =
          Variable<String>($InstrumentPricesTable.$converterprice.toSql(price));
    }
    map['source'] = Variable<String>(source);
    return map;
  }

  InstrumentPricesCompanion toCompanion(bool nullToAbsent) {
    return InstrumentPricesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      instrumentId: Value(instrumentId),
      asOf: Value(asOf),
      price: Value(price),
      source: Value(source),
    );
  }

  factory InstrumentPriceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstrumentPriceRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      instrumentId: serializer.fromJson<String>(json['instrumentId']),
      asOf: serializer.fromJson<int>(json['asOf']),
      price: serializer.fromJson<Decimal>(json['price']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'instrumentId': serializer.toJson<String>(instrumentId),
      'asOf': serializer.toJson<int>(asOf),
      'price': serializer.toJson<Decimal>(price),
      'source': serializer.toJson<String>(source),
    };
  }

  InstrumentPriceRow copyWith(
          {String? id,
          String? vaultId,
          String? instrumentId,
          int? asOf,
          Decimal? price,
          String? source}) =>
      InstrumentPriceRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        instrumentId: instrumentId ?? this.instrumentId,
        asOf: asOf ?? this.asOf,
        price: price ?? this.price,
        source: source ?? this.source,
      );
  InstrumentPriceRow copyWithCompanion(InstrumentPricesCompanion data) {
    return InstrumentPriceRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      instrumentId: data.instrumentId.present
          ? data.instrumentId.value
          : this.instrumentId,
      asOf: data.asOf.present ? data.asOf.value : this.asOf,
      price: data.price.present ? data.price.value : this.price,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstrumentPriceRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('asOf: $asOf, ')
          ..write('price: $price, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vaultId, instrumentId, asOf, price, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstrumentPriceRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.instrumentId == this.instrumentId &&
          other.asOf == this.asOf &&
          other.price == this.price &&
          other.source == this.source);
}

class InstrumentPricesCompanion extends UpdateCompanion<InstrumentPriceRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> instrumentId;
  final Value<int> asOf;
  final Value<Decimal> price;
  final Value<String> source;
  final Value<int> rowid;
  const InstrumentPricesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.instrumentId = const Value.absent(),
    this.asOf = const Value.absent(),
    this.price = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstrumentPricesCompanion.insert({
    required String id,
    required String vaultId,
    required String instrumentId,
    required int asOf,
    required Decimal price,
    required String source,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        instrumentId = Value(instrumentId),
        asOf = Value(asOf),
        price = Value(price),
        source = Value(source);
  static Insertable<InstrumentPriceRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? instrumentId,
    Expression<int>? asOf,
    Expression<String>? price,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (instrumentId != null) 'instrument_id': instrumentId,
      if (asOf != null) 'as_of': asOf,
      if (price != null) 'price': price,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstrumentPricesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? instrumentId,
      Value<int>? asOf,
      Value<Decimal>? price,
      Value<String>? source,
      Value<int>? rowid}) {
    return InstrumentPricesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      instrumentId: instrumentId ?? this.instrumentId,
      asOf: asOf ?? this.asOf,
      price: price ?? this.price,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (instrumentId.present) {
      map['instrument_id'] = Variable<String>(instrumentId.value);
    }
    if (asOf.present) {
      map['as_of'] = Variable<int>(asOf.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(
          $InstrumentPricesTable.$converterprice.toSql(price.value));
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
    return (StringBuffer('InstrumentPricesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('asOf: $asOf, ')
          ..write('price: $price, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DividendsTable extends Dividends
    with TableInfo<$DividendsTable, DividendRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DividendsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _instrumentIdMeta =
      const VerificationMeta('instrumentId');
  @override
  late final GeneratedColumn<String> instrumentId = GeneratedColumn<String>(
      'instrument_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES instruments (id)'));
  static const VerificationMeta _paidOnMeta = const VerificationMeta('paidOn');
  @override
  late final GeneratedColumn<int> paidOn = GeneratedColumn<int>(
      'paid_on', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($DividendsTable.$converteramount);
  static const VerificationMeta _taxDeductedMeta =
      const VerificationMeta('taxDeducted');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> taxDeducted =
      GeneratedColumn<String>('tax_deducted', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('0'))
          .withConverter<Decimal>($DividendsTable.$convertertaxDeducted);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('dividend'));
  static const VerificationMeta _txnIdMeta = const VerificationMeta('txnId');
  @override
  late final GeneratedColumn<String> txnId = GeneratedColumn<String>(
      'txn_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES transactions (id)'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, vaultId, instrumentId, paidOn, amount, taxDeducted, kind, txnId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dividends';
  @override
  VerificationContext validateIntegrity(Insertable<DividendRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('instrument_id')) {
      context.handle(
          _instrumentIdMeta,
          instrumentId.isAcceptableOrUnknown(
              data['instrument_id']!, _instrumentIdMeta));
    } else if (isInserting) {
      context.missing(_instrumentIdMeta);
    }
    if (data.containsKey('paid_on')) {
      context.handle(_paidOnMeta,
          paidOn.isAcceptableOrUnknown(data['paid_on']!, _paidOnMeta));
    } else if (isInserting) {
      context.missing(_paidOnMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    context.handle(_taxDeductedMeta, const VerificationResult.success());
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('txn_id')) {
      context.handle(
          _txnIdMeta, txnId.isAcceptableOrUnknown(data['txn_id']!, _txnIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DividendRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DividendRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      instrumentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instrument_id'])!,
      paidOn: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paid_on'])!,
      amount: $DividendsTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      taxDeducted: $DividendsTable.$convertertaxDeducted.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}tax_deducted'])!),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      txnId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}txn_id']),
    );
  }

  @override
  $DividendsTable createAlias(String alias) {
    return $DividendsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $convertertaxDeducted =
      const DecimalConverter();
}

class DividendRow extends DataClass implements Insertable<DividendRow> {
  final String id;
  final String vaultId;
  final String instrumentId;
  final int paidOn;
  final Decimal amount;
  final Decimal taxDeducted;
  final String kind;

  /// The income transaction this was posted as, so cash flow and the portfolio
  /// view never disagree.
  final String? txnId;
  const DividendRow(
      {required this.id,
      required this.vaultId,
      required this.instrumentId,
      required this.paidOn,
      required this.amount,
      required this.taxDeducted,
      required this.kind,
      this.txnId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['instrument_id'] = Variable<String>(instrumentId);
    map['paid_on'] = Variable<int>(paidOn);
    {
      map['amount'] =
          Variable<String>($DividendsTable.$converteramount.toSql(amount));
    }
    {
      map['tax_deducted'] = Variable<String>(
          $DividendsTable.$convertertaxDeducted.toSql(taxDeducted));
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || txnId != null) {
      map['txn_id'] = Variable<String>(txnId);
    }
    return map;
  }

  DividendsCompanion toCompanion(bool nullToAbsent) {
    return DividendsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      instrumentId: Value(instrumentId),
      paidOn: Value(paidOn),
      amount: Value(amount),
      taxDeducted: Value(taxDeducted),
      kind: Value(kind),
      txnId:
          txnId == null && nullToAbsent ? const Value.absent() : Value(txnId),
    );
  }

  factory DividendRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DividendRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      instrumentId: serializer.fromJson<String>(json['instrumentId']),
      paidOn: serializer.fromJson<int>(json['paidOn']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      taxDeducted: serializer.fromJson<Decimal>(json['taxDeducted']),
      kind: serializer.fromJson<String>(json['kind']),
      txnId: serializer.fromJson<String?>(json['txnId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'instrumentId': serializer.toJson<String>(instrumentId),
      'paidOn': serializer.toJson<int>(paidOn),
      'amount': serializer.toJson<Decimal>(amount),
      'taxDeducted': serializer.toJson<Decimal>(taxDeducted),
      'kind': serializer.toJson<String>(kind),
      'txnId': serializer.toJson<String?>(txnId),
    };
  }

  DividendRow copyWith(
          {String? id,
          String? vaultId,
          String? instrumentId,
          int? paidOn,
          Decimal? amount,
          Decimal? taxDeducted,
          String? kind,
          Value<String?> txnId = const Value.absent()}) =>
      DividendRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        instrumentId: instrumentId ?? this.instrumentId,
        paidOn: paidOn ?? this.paidOn,
        amount: amount ?? this.amount,
        taxDeducted: taxDeducted ?? this.taxDeducted,
        kind: kind ?? this.kind,
        txnId: txnId.present ? txnId.value : this.txnId,
      );
  DividendRow copyWithCompanion(DividendsCompanion data) {
    return DividendRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      instrumentId: data.instrumentId.present
          ? data.instrumentId.value
          : this.instrumentId,
      paidOn: data.paidOn.present ? data.paidOn.value : this.paidOn,
      amount: data.amount.present ? data.amount.value : this.amount,
      taxDeducted:
          data.taxDeducted.present ? data.taxDeducted.value : this.taxDeducted,
      kind: data.kind.present ? data.kind.value : this.kind,
      txnId: data.txnId.present ? data.txnId.value : this.txnId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DividendRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('paidOn: $paidOn, ')
          ..write('amount: $amount, ')
          ..write('taxDeducted: $taxDeducted, ')
          ..write('kind: $kind, ')
          ..write('txnId: $txnId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, vaultId, instrumentId, paidOn, amount, taxDeducted, kind, txnId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DividendRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.instrumentId == this.instrumentId &&
          other.paidOn == this.paidOn &&
          other.amount == this.amount &&
          other.taxDeducted == this.taxDeducted &&
          other.kind == this.kind &&
          other.txnId == this.txnId);
}

class DividendsCompanion extends UpdateCompanion<DividendRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> instrumentId;
  final Value<int> paidOn;
  final Value<Decimal> amount;
  final Value<Decimal> taxDeducted;
  final Value<String> kind;
  final Value<String?> txnId;
  final Value<int> rowid;
  const DividendsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.instrumentId = const Value.absent(),
    this.paidOn = const Value.absent(),
    this.amount = const Value.absent(),
    this.taxDeducted = const Value.absent(),
    this.kind = const Value.absent(),
    this.txnId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DividendsCompanion.insert({
    required String id,
    required String vaultId,
    required String instrumentId,
    required int paidOn,
    required Decimal amount,
    this.taxDeducted = const Value.absent(),
    this.kind = const Value.absent(),
    this.txnId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        instrumentId = Value(instrumentId),
        paidOn = Value(paidOn),
        amount = Value(amount);
  static Insertable<DividendRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? instrumentId,
    Expression<int>? paidOn,
    Expression<String>? amount,
    Expression<String>? taxDeducted,
    Expression<String>? kind,
    Expression<String>? txnId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (instrumentId != null) 'instrument_id': instrumentId,
      if (paidOn != null) 'paid_on': paidOn,
      if (amount != null) 'amount': amount,
      if (taxDeducted != null) 'tax_deducted': taxDeducted,
      if (kind != null) 'kind': kind,
      if (txnId != null) 'txn_id': txnId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DividendsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? instrumentId,
      Value<int>? paidOn,
      Value<Decimal>? amount,
      Value<Decimal>? taxDeducted,
      Value<String>? kind,
      Value<String?>? txnId,
      Value<int>? rowid}) {
    return DividendsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      instrumentId: instrumentId ?? this.instrumentId,
      paidOn: paidOn ?? this.paidOn,
      amount: amount ?? this.amount,
      taxDeducted: taxDeducted ?? this.taxDeducted,
      kind: kind ?? this.kind,
      txnId: txnId ?? this.txnId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (instrumentId.present) {
      map['instrument_id'] = Variable<String>(instrumentId.value);
    }
    if (paidOn.present) {
      map['paid_on'] = Variable<int>(paidOn.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $DividendsTable.$converteramount.toSql(amount.value));
    }
    if (taxDeducted.present) {
      map['tax_deducted'] = Variable<String>(
          $DividendsTable.$convertertaxDeducted.toSql(taxDeducted.value));
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (txnId.present) {
      map['txn_id'] = Variable<String>(txnId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DividendsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('paidOn: $paidOn, ')
          ..write('amount: $amount, ')
          ..write('taxDeducted: $taxDeducted, ')
          ..write('kind: $kind, ')
          ..write('txnId: $txnId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FundHoldingsTable extends FundHoldings
    with TableInfo<$FundHoldingsTable, FundHoldingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FundHoldingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _schemeCodeMeta =
      const VerificationMeta('schemeCode');
  @override
  late final GeneratedColumn<String> schemeCode = GeneratedColumn<String>(
      'scheme_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _underlyingIsinMeta =
      const VerificationMeta('underlyingIsin');
  @override
  late final GeneratedColumn<String> underlyingIsin = GeneratedColumn<String>(
      'underlying_isin', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _weightBpsMeta =
      const VerificationMeta('weightBps');
  @override
  late final GeneratedColumn<int> weightBps = GeneratedColumn<int>(
      'weight_bps', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _asOfMeta = const VerificationMeta('asOf');
  @override
  late final GeneratedColumn<int> asOf = GeneratedColumn<int>(
      'as_of', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, schemeCode, underlyingIsin, weightBps, asOf];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fund_holdings';
  @override
  VerificationContext validateIntegrity(Insertable<FundHoldingRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scheme_code')) {
      context.handle(
          _schemeCodeMeta,
          schemeCode.isAcceptableOrUnknown(
              data['scheme_code']!, _schemeCodeMeta));
    } else if (isInserting) {
      context.missing(_schemeCodeMeta);
    }
    if (data.containsKey('underlying_isin')) {
      context.handle(
          _underlyingIsinMeta,
          underlyingIsin.isAcceptableOrUnknown(
              data['underlying_isin']!, _underlyingIsinMeta));
    } else if (isInserting) {
      context.missing(_underlyingIsinMeta);
    }
    if (data.containsKey('weight_bps')) {
      context.handle(_weightBpsMeta,
          weightBps.isAcceptableOrUnknown(data['weight_bps']!, _weightBpsMeta));
    } else if (isInserting) {
      context.missing(_weightBpsMeta);
    }
    if (data.containsKey('as_of')) {
      context.handle(
          _asOfMeta, asOf.isAcceptableOrUnknown(data['as_of']!, _asOfMeta));
    } else if (isInserting) {
      context.missing(_asOfMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FundHoldingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FundHoldingRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      schemeCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scheme_code'])!,
      underlyingIsin: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}underlying_isin'])!,
      weightBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}weight_bps'])!,
      asOf: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}as_of'])!,
    );
  }

  @override
  $FundHoldingsTable createAlias(String alias) {
    return $FundHoldingsTable(attachedDatabase, alias);
  }
}

class FundHoldingRow extends DataClass implements Insertable<FundHoldingRow> {
  final String id;
  final String schemeCode;
  final String underlyingIsin;

  /// Weight in basis points (1% = 100), so no floating point is involved.
  final int weightBps;
  final int asOf;
  const FundHoldingRow(
      {required this.id,
      required this.schemeCode,
      required this.underlyingIsin,
      required this.weightBps,
      required this.asOf});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scheme_code'] = Variable<String>(schemeCode);
    map['underlying_isin'] = Variable<String>(underlyingIsin);
    map['weight_bps'] = Variable<int>(weightBps);
    map['as_of'] = Variable<int>(asOf);
    return map;
  }

  FundHoldingsCompanion toCompanion(bool nullToAbsent) {
    return FundHoldingsCompanion(
      id: Value(id),
      schemeCode: Value(schemeCode),
      underlyingIsin: Value(underlyingIsin),
      weightBps: Value(weightBps),
      asOf: Value(asOf),
    );
  }

  factory FundHoldingRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FundHoldingRow(
      id: serializer.fromJson<String>(json['id']),
      schemeCode: serializer.fromJson<String>(json['schemeCode']),
      underlyingIsin: serializer.fromJson<String>(json['underlyingIsin']),
      weightBps: serializer.fromJson<int>(json['weightBps']),
      asOf: serializer.fromJson<int>(json['asOf']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'schemeCode': serializer.toJson<String>(schemeCode),
      'underlyingIsin': serializer.toJson<String>(underlyingIsin),
      'weightBps': serializer.toJson<int>(weightBps),
      'asOf': serializer.toJson<int>(asOf),
    };
  }

  FundHoldingRow copyWith(
          {String? id,
          String? schemeCode,
          String? underlyingIsin,
          int? weightBps,
          int? asOf}) =>
      FundHoldingRow(
        id: id ?? this.id,
        schemeCode: schemeCode ?? this.schemeCode,
        underlyingIsin: underlyingIsin ?? this.underlyingIsin,
        weightBps: weightBps ?? this.weightBps,
        asOf: asOf ?? this.asOf,
      );
  FundHoldingRow copyWithCompanion(FundHoldingsCompanion data) {
    return FundHoldingRow(
      id: data.id.present ? data.id.value : this.id,
      schemeCode:
          data.schemeCode.present ? data.schemeCode.value : this.schemeCode,
      underlyingIsin: data.underlyingIsin.present
          ? data.underlyingIsin.value
          : this.underlyingIsin,
      weightBps: data.weightBps.present ? data.weightBps.value : this.weightBps,
      asOf: data.asOf.present ? data.asOf.value : this.asOf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FundHoldingRow(')
          ..write('id: $id, ')
          ..write('schemeCode: $schemeCode, ')
          ..write('underlyingIsin: $underlyingIsin, ')
          ..write('weightBps: $weightBps, ')
          ..write('asOf: $asOf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, schemeCode, underlyingIsin, weightBps, asOf);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FundHoldingRow &&
          other.id == this.id &&
          other.schemeCode == this.schemeCode &&
          other.underlyingIsin == this.underlyingIsin &&
          other.weightBps == this.weightBps &&
          other.asOf == this.asOf);
}

class FundHoldingsCompanion extends UpdateCompanion<FundHoldingRow> {
  final Value<String> id;
  final Value<String> schemeCode;
  final Value<String> underlyingIsin;
  final Value<int> weightBps;
  final Value<int> asOf;
  final Value<int> rowid;
  const FundHoldingsCompanion({
    this.id = const Value.absent(),
    this.schemeCode = const Value.absent(),
    this.underlyingIsin = const Value.absent(),
    this.weightBps = const Value.absent(),
    this.asOf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FundHoldingsCompanion.insert({
    required String id,
    required String schemeCode,
    required String underlyingIsin,
    required int weightBps,
    required int asOf,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        schemeCode = Value(schemeCode),
        underlyingIsin = Value(underlyingIsin),
        weightBps = Value(weightBps),
        asOf = Value(asOf);
  static Insertable<FundHoldingRow> custom({
    Expression<String>? id,
    Expression<String>? schemeCode,
    Expression<String>? underlyingIsin,
    Expression<int>? weightBps,
    Expression<int>? asOf,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (schemeCode != null) 'scheme_code': schemeCode,
      if (underlyingIsin != null) 'underlying_isin': underlyingIsin,
      if (weightBps != null) 'weight_bps': weightBps,
      if (asOf != null) 'as_of': asOf,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FundHoldingsCompanion copyWith(
      {Value<String>? id,
      Value<String>? schemeCode,
      Value<String>? underlyingIsin,
      Value<int>? weightBps,
      Value<int>? asOf,
      Value<int>? rowid}) {
    return FundHoldingsCompanion(
      id: id ?? this.id,
      schemeCode: schemeCode ?? this.schemeCode,
      underlyingIsin: underlyingIsin ?? this.underlyingIsin,
      weightBps: weightBps ?? this.weightBps,
      asOf: asOf ?? this.asOf,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (schemeCode.present) {
      map['scheme_code'] = Variable<String>(schemeCode.value);
    }
    if (underlyingIsin.present) {
      map['underlying_isin'] = Variable<String>(underlyingIsin.value);
    }
    if (weightBps.present) {
      map['weight_bps'] = Variable<int>(weightBps.value);
    }
    if (asOf.present) {
      map['as_of'] = Variable<int>(asOf.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FundHoldingsCompanion(')
          ..write('id: $id, ')
          ..write('schemeCode: $schemeCode, ')
          ..write('underlyingIsin: $underlyingIsin, ')
          ..write('weightBps: $weightBps, ')
          ..write('asOf: $asOf, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BenchmarkSeriesTable extends BenchmarkSeries
    with TableInfo<$BenchmarkSeriesTable, BenchmarkPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BenchmarkSeriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _indexCodeMeta =
      const VerificationMeta('indexCode');
  @override
  late final GeneratedColumn<String> indexCode = GeneratedColumn<String>(
      'index_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _onDateMeta = const VerificationMeta('onDate');
  @override
  late final GeneratedColumn<int> onDate = GeneratedColumn<int>(
      'on_date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _closeValueMeta =
      const VerificationMeta('closeValue');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> closeValue =
      GeneratedColumn<String>('close_value', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($BenchmarkSeriesTable.$convertercloseValue);
  @override
  List<GeneratedColumn> get $columns => [id, indexCode, onDate, closeValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'benchmark_series';
  @override
  VerificationContext validateIntegrity(Insertable<BenchmarkPointRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('index_code')) {
      context.handle(_indexCodeMeta,
          indexCode.isAcceptableOrUnknown(data['index_code']!, _indexCodeMeta));
    } else if (isInserting) {
      context.missing(_indexCodeMeta);
    }
    if (data.containsKey('on_date')) {
      context.handle(_onDateMeta,
          onDate.isAcceptableOrUnknown(data['on_date']!, _onDateMeta));
    } else if (isInserting) {
      context.missing(_onDateMeta);
    }
    context.handle(_closeValueMeta, const VerificationResult.success());
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BenchmarkPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BenchmarkPointRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      indexCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}index_code'])!,
      onDate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}on_date'])!,
      closeValue: $BenchmarkSeriesTable.$convertercloseValue.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}close_value'])!),
    );
  }

  @override
  $BenchmarkSeriesTable createAlias(String alias) {
    return $BenchmarkSeriesTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $convertercloseValue =
      const DecimalConverter();
}

class BenchmarkPointRow extends DataClass
    implements Insertable<BenchmarkPointRow> {
  final String id;
  final String indexCode;
  final int onDate;
  final Decimal closeValue;
  const BenchmarkPointRow(
      {required this.id,
      required this.indexCode,
      required this.onDate,
      required this.closeValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['index_code'] = Variable<String>(indexCode);
    map['on_date'] = Variable<int>(onDate);
    {
      map['close_value'] = Variable<String>(
          $BenchmarkSeriesTable.$convertercloseValue.toSql(closeValue));
    }
    return map;
  }

  BenchmarkSeriesCompanion toCompanion(bool nullToAbsent) {
    return BenchmarkSeriesCompanion(
      id: Value(id),
      indexCode: Value(indexCode),
      onDate: Value(onDate),
      closeValue: Value(closeValue),
    );
  }

  factory BenchmarkPointRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BenchmarkPointRow(
      id: serializer.fromJson<String>(json['id']),
      indexCode: serializer.fromJson<String>(json['indexCode']),
      onDate: serializer.fromJson<int>(json['onDate']),
      closeValue: serializer.fromJson<Decimal>(json['closeValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'indexCode': serializer.toJson<String>(indexCode),
      'onDate': serializer.toJson<int>(onDate),
      'closeValue': serializer.toJson<Decimal>(closeValue),
    };
  }

  BenchmarkPointRow copyWith(
          {String? id, String? indexCode, int? onDate, Decimal? closeValue}) =>
      BenchmarkPointRow(
        id: id ?? this.id,
        indexCode: indexCode ?? this.indexCode,
        onDate: onDate ?? this.onDate,
        closeValue: closeValue ?? this.closeValue,
      );
  BenchmarkPointRow copyWithCompanion(BenchmarkSeriesCompanion data) {
    return BenchmarkPointRow(
      id: data.id.present ? data.id.value : this.id,
      indexCode: data.indexCode.present ? data.indexCode.value : this.indexCode,
      onDate: data.onDate.present ? data.onDate.value : this.onDate,
      closeValue:
          data.closeValue.present ? data.closeValue.value : this.closeValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BenchmarkPointRow(')
          ..write('id: $id, ')
          ..write('indexCode: $indexCode, ')
          ..write('onDate: $onDate, ')
          ..write('closeValue: $closeValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, indexCode, onDate, closeValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BenchmarkPointRow &&
          other.id == this.id &&
          other.indexCode == this.indexCode &&
          other.onDate == this.onDate &&
          other.closeValue == this.closeValue);
}

class BenchmarkSeriesCompanion extends UpdateCompanion<BenchmarkPointRow> {
  final Value<String> id;
  final Value<String> indexCode;
  final Value<int> onDate;
  final Value<Decimal> closeValue;
  final Value<int> rowid;
  const BenchmarkSeriesCompanion({
    this.id = const Value.absent(),
    this.indexCode = const Value.absent(),
    this.onDate = const Value.absent(),
    this.closeValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BenchmarkSeriesCompanion.insert({
    required String id,
    required String indexCode,
    required int onDate,
    required Decimal closeValue,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        indexCode = Value(indexCode),
        onDate = Value(onDate),
        closeValue = Value(closeValue);
  static Insertable<BenchmarkPointRow> custom({
    Expression<String>? id,
    Expression<String>? indexCode,
    Expression<int>? onDate,
    Expression<String>? closeValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (indexCode != null) 'index_code': indexCode,
      if (onDate != null) 'on_date': onDate,
      if (closeValue != null) 'close_value': closeValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BenchmarkSeriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? indexCode,
      Value<int>? onDate,
      Value<Decimal>? closeValue,
      Value<int>? rowid}) {
    return BenchmarkSeriesCompanion(
      id: id ?? this.id,
      indexCode: indexCode ?? this.indexCode,
      onDate: onDate ?? this.onDate,
      closeValue: closeValue ?? this.closeValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (indexCode.present) {
      map['index_code'] = Variable<String>(indexCode.value);
    }
    if (onDate.present) {
      map['on_date'] = Variable<int>(onDate.value);
    }
    if (closeValue.present) {
      map['close_value'] = Variable<String>(
          $BenchmarkSeriesTable.$convertercloseValue.toSql(closeValue.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BenchmarkSeriesCompanion(')
          ..write('id: $id, ')
          ..write('indexCode: $indexCode, ')
          ..write('onDate: $onDate, ')
          ..write('closeValue: $closeValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationDeliveriesTable extends NotificationDeliveries
    with TableInfo<$NotificationDeliveriesTable, NotificationDeliveryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationDeliveriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dedupeKeyMeta =
      const VerificationMeta('dedupeKey');
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
      'dedupe_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deepLinkMeta =
      const VerificationMeta('deepLink');
  @override
  late final GeneratedColumn<String> deepLink = GeneratedColumn<String>(
      'deep_link', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _scheduledForMeta =
      const VerificationMeta('scheduledFor');
  @override
  late final GeneratedColumn<int> scheduledFor = GeneratedColumn<int>(
      'scheduled_for', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _firedAtMeta =
      const VerificationMeta('firedAt');
  @override
  late final GeneratedColumn<int> firedAt = GeneratedColumn<int>(
      'fired_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<int> readAt = GeneratedColumn<int>(
      'read_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        dedupeKey,
        category,
        title,
        body,
        deepLink,
        scheduledFor,
        firedAt,
        readAt,
        source
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_deliveries';
  @override
  VerificationContext validateIntegrity(
      Insertable<NotificationDeliveryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('dedupe_key')) {
      context.handle(_dedupeKeyMeta,
          dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta));
    } else if (isInserting) {
      context.missing(_dedupeKeyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('deep_link')) {
      context.handle(_deepLinkMeta,
          deepLink.isAcceptableOrUnknown(data['deep_link']!, _deepLinkMeta));
    }
    if (data.containsKey('scheduled_for')) {
      context.handle(
          _scheduledForMeta,
          scheduledFor.isAcceptableOrUnknown(
              data['scheduled_for']!, _scheduledForMeta));
    }
    if (data.containsKey('fired_at')) {
      context.handle(_firedAtMeta,
          firedAt.isAcceptableOrUnknown(data['fired_at']!, _firedAtMeta));
    } else if (isInserting) {
      context.missing(_firedAtMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(_readAtMeta,
          readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationDeliveryRow map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationDeliveryRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      dedupeKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dedupe_key'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      deepLink: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deep_link']),
      scheduledFor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}scheduled_for']),
      firedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fired_at'])!,
      readAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}read_at']),
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
    );
  }

  @override
  $NotificationDeliveriesTable createAlias(String alias) {
    return $NotificationDeliveriesTable(attachedDatabase, alias);
  }
}

class NotificationDeliveryRow extends DataClass
    implements Insertable<NotificationDeliveryRow> {
  final String id;
  final String vaultId;

  /// The planner's stable identity for this notification. Indexed by the
  /// cooldown lookup, and the key `NotificationService` cancels alarms under.
  final String dedupeKey;

  /// A [NotifyCategory] wire name: budget | bills | renewals | goals | market | digest.
  final String category;
  final String title;
  final String body;
  final String? deepLink;

  /// When it was meant to fire, for one handed to the OS ahead of time. Null for
  /// anything shown immediately.
  final int? scheduledFor;
  final int firedAt;
  final int? readAt;

  /// scheduled | immediate | digest.
  final String source;
  const NotificationDeliveryRow(
      {required this.id,
      required this.vaultId,
      required this.dedupeKey,
      required this.category,
      required this.title,
      required this.body,
      this.deepLink,
      this.scheduledFor,
      required this.firedAt,
      this.readAt,
      required this.source});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['dedupe_key'] = Variable<String>(dedupeKey);
    map['category'] = Variable<String>(category);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || deepLink != null) {
      map['deep_link'] = Variable<String>(deepLink);
    }
    if (!nullToAbsent || scheduledFor != null) {
      map['scheduled_for'] = Variable<int>(scheduledFor);
    }
    map['fired_at'] = Variable<int>(firedAt);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<int>(readAt);
    }
    map['source'] = Variable<String>(source);
    return map;
  }

  NotificationDeliveriesCompanion toCompanion(bool nullToAbsent) {
    return NotificationDeliveriesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      dedupeKey: Value(dedupeKey),
      category: Value(category),
      title: Value(title),
      body: Value(body),
      deepLink: deepLink == null && nullToAbsent
          ? const Value.absent()
          : Value(deepLink),
      scheduledFor: scheduledFor == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledFor),
      firedAt: Value(firedAt),
      readAt:
          readAt == null && nullToAbsent ? const Value.absent() : Value(readAt),
      source: Value(source),
    );
  }

  factory NotificationDeliveryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationDeliveryRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      dedupeKey: serializer.fromJson<String>(json['dedupeKey']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      deepLink: serializer.fromJson<String?>(json['deepLink']),
      scheduledFor: serializer.fromJson<int?>(json['scheduledFor']),
      firedAt: serializer.fromJson<int>(json['firedAt']),
      readAt: serializer.fromJson<int?>(json['readAt']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'dedupeKey': serializer.toJson<String>(dedupeKey),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'deepLink': serializer.toJson<String?>(deepLink),
      'scheduledFor': serializer.toJson<int?>(scheduledFor),
      'firedAt': serializer.toJson<int>(firedAt),
      'readAt': serializer.toJson<int?>(readAt),
      'source': serializer.toJson<String>(source),
    };
  }

  NotificationDeliveryRow copyWith(
          {String? id,
          String? vaultId,
          String? dedupeKey,
          String? category,
          String? title,
          String? body,
          Value<String?> deepLink = const Value.absent(),
          Value<int?> scheduledFor = const Value.absent(),
          int? firedAt,
          Value<int?> readAt = const Value.absent(),
          String? source}) =>
      NotificationDeliveryRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        dedupeKey: dedupeKey ?? this.dedupeKey,
        category: category ?? this.category,
        title: title ?? this.title,
        body: body ?? this.body,
        deepLink: deepLink.present ? deepLink.value : this.deepLink,
        scheduledFor:
            scheduledFor.present ? scheduledFor.value : this.scheduledFor,
        firedAt: firedAt ?? this.firedAt,
        readAt: readAt.present ? readAt.value : this.readAt,
        source: source ?? this.source,
      );
  NotificationDeliveryRow copyWithCompanion(
      NotificationDeliveriesCompanion data) {
    return NotificationDeliveryRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      deepLink: data.deepLink.present ? data.deepLink.value : this.deepLink,
      scheduledFor: data.scheduledFor.present
          ? data.scheduledFor.value
          : this.scheduledFor,
      firedAt: data.firedAt.present ? data.firedAt.value : this.firedAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationDeliveryRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('deepLink: $deepLink, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('firedAt: $firedAt, ')
          ..write('readAt: $readAt, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, dedupeKey, category, title, body,
      deepLink, scheduledFor, firedAt, readAt, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationDeliveryRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.dedupeKey == this.dedupeKey &&
          other.category == this.category &&
          other.title == this.title &&
          other.body == this.body &&
          other.deepLink == this.deepLink &&
          other.scheduledFor == this.scheduledFor &&
          other.firedAt == this.firedAt &&
          other.readAt == this.readAt &&
          other.source == this.source);
}

class NotificationDeliveriesCompanion
    extends UpdateCompanion<NotificationDeliveryRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> dedupeKey;
  final Value<String> category;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> deepLink;
  final Value<int?> scheduledFor;
  final Value<int> firedAt;
  final Value<int?> readAt;
  final Value<String> source;
  final Value<int> rowid;
  const NotificationDeliveriesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.deepLink = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.firedAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationDeliveriesCompanion.insert({
    required String id,
    required String vaultId,
    required String dedupeKey,
    required String category,
    required String title,
    required String body,
    this.deepLink = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    required int firedAt,
    this.readAt = const Value.absent(),
    required String source,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        dedupeKey = Value(dedupeKey),
        category = Value(category),
        title = Value(title),
        body = Value(body),
        firedAt = Value(firedAt),
        source = Value(source);
  static Insertable<NotificationDeliveryRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? dedupeKey,
    Expression<String>? category,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? deepLink,
    Expression<int>? scheduledFor,
    Expression<int>? firedAt,
    Expression<int>? readAt,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (deepLink != null) 'deep_link': deepLink,
      if (scheduledFor != null) 'scheduled_for': scheduledFor,
      if (firedAt != null) 'fired_at': firedAt,
      if (readAt != null) 'read_at': readAt,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationDeliveriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? dedupeKey,
      Value<String>? category,
      Value<String>? title,
      Value<String>? body,
      Value<String?>? deepLink,
      Value<int?>? scheduledFor,
      Value<int>? firedAt,
      Value<int?>? readAt,
      Value<String>? source,
      Value<int>? rowid}) {
    return NotificationDeliveriesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      category: category ?? this.category,
      title: title ?? this.title,
      body: body ?? this.body,
      deepLink: deepLink ?? this.deepLink,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      firedAt: firedAt ?? this.firedAt,
      readAt: readAt ?? this.readAt,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (deepLink.present) {
      map['deep_link'] = Variable<String>(deepLink.value);
    }
    if (scheduledFor.present) {
      map['scheduled_for'] = Variable<int>(scheduledFor.value);
    }
    if (firedAt.present) {
      map['fired_at'] = Variable<int>(firedAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<int>(readAt.value);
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
    return (StringBuffer('NotificationDeliveriesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('deepLink: $deepLink, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('firedAt: $firedAt, ')
          ..write('readAt: $readAt, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AllocationTargetsTable extends AllocationTargets
    with TableInfo<$AllocationTargetsTable, AllocationTargetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllocationTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _groupKeyMeta =
      const VerificationMeta('groupKey');
  @override
  late final GeneratedColumn<String> groupKey = GeneratedColumn<String>(
      'group_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetPctMeta =
      const VerificationMeta('targetPct');
  @override
  late final GeneratedColumn<int> targetPct = GeneratedColumn<int>(
      'target_pct', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [vaultId, groupKey, targetPct, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocation_targets';
  @override
  VerificationContext validateIntegrity(
      Insertable<AllocationTargetRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('group_key')) {
      context.handle(_groupKeyMeta,
          groupKey.isAcceptableOrUnknown(data['group_key']!, _groupKeyMeta));
    } else if (isInserting) {
      context.missing(_groupKeyMeta);
    }
    if (data.containsKey('target_pct')) {
      context.handle(_targetPctMeta,
          targetPct.isAcceptableOrUnknown(data['target_pct']!, _targetPctMeta));
    } else if (isInserting) {
      context.missing(_targetPctMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {vaultId, groupKey};
  @override
  AllocationTargetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllocationTargetRow(
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      groupKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}group_key'])!,
      targetPct: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target_pct'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AllocationTargetsTable createAlias(String alias) {
    return $AllocationTargetsTable(attachedDatabase, alias);
  }
}

class AllocationTargetRow extends DataClass
    implements Insertable<AllocationTargetRow> {
  final String vaultId;

  /// `AssetGroup.name` — equity | debt | gold | realEstate | retirement | crypto | cash.
  final String groupKey;
  final int targetPct;
  final int updatedAt;
  const AllocationTargetRow(
      {required this.vaultId,
      required this.groupKey,
      required this.targetPct,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vault_id'] = Variable<String>(vaultId);
    map['group_key'] = Variable<String>(groupKey);
    map['target_pct'] = Variable<int>(targetPct);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AllocationTargetsCompanion toCompanion(bool nullToAbsent) {
    return AllocationTargetsCompanion(
      vaultId: Value(vaultId),
      groupKey: Value(groupKey),
      targetPct: Value(targetPct),
      updatedAt: Value(updatedAt),
    );
  }

  factory AllocationTargetRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllocationTargetRow(
      vaultId: serializer.fromJson<String>(json['vaultId']),
      groupKey: serializer.fromJson<String>(json['groupKey']),
      targetPct: serializer.fromJson<int>(json['targetPct']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vaultId': serializer.toJson<String>(vaultId),
      'groupKey': serializer.toJson<String>(groupKey),
      'targetPct': serializer.toJson<int>(targetPct),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AllocationTargetRow copyWith(
          {String? vaultId,
          String? groupKey,
          int? targetPct,
          int? updatedAt}) =>
      AllocationTargetRow(
        vaultId: vaultId ?? this.vaultId,
        groupKey: groupKey ?? this.groupKey,
        targetPct: targetPct ?? this.targetPct,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AllocationTargetRow copyWithCompanion(AllocationTargetsCompanion data) {
    return AllocationTargetRow(
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      groupKey: data.groupKey.present ? data.groupKey.value : this.groupKey,
      targetPct: data.targetPct.present ? data.targetPct.value : this.targetPct,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllocationTargetRow(')
          ..write('vaultId: $vaultId, ')
          ..write('groupKey: $groupKey, ')
          ..write('targetPct: $targetPct, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(vaultId, groupKey, targetPct, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllocationTargetRow &&
          other.vaultId == this.vaultId &&
          other.groupKey == this.groupKey &&
          other.targetPct == this.targetPct &&
          other.updatedAt == this.updatedAt);
}

class AllocationTargetsCompanion extends UpdateCompanion<AllocationTargetRow> {
  final Value<String> vaultId;
  final Value<String> groupKey;
  final Value<int> targetPct;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AllocationTargetsCompanion({
    this.vaultId = const Value.absent(),
    this.groupKey = const Value.absent(),
    this.targetPct = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationTargetsCompanion.insert({
    required String vaultId,
    required String groupKey,
    required int targetPct,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : vaultId = Value(vaultId),
        groupKey = Value(groupKey),
        targetPct = Value(targetPct),
        updatedAt = Value(updatedAt);
  static Insertable<AllocationTargetRow> custom({
    Expression<String>? vaultId,
    Expression<String>? groupKey,
    Expression<int>? targetPct,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (vaultId != null) 'vault_id': vaultId,
      if (groupKey != null) 'group_key': groupKey,
      if (targetPct != null) 'target_pct': targetPct,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationTargetsCompanion copyWith(
      {Value<String>? vaultId,
      Value<String>? groupKey,
      Value<int>? targetPct,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return AllocationTargetsCompanion(
      vaultId: vaultId ?? this.vaultId,
      groupKey: groupKey ?? this.groupKey,
      targetPct: targetPct ?? this.targetPct,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (groupKey.present) {
      map['group_key'] = Variable<String>(groupKey.value);
    }
    if (targetPct.present) {
      map['target_pct'] = Variable<int>(targetPct.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationTargetsCompanion(')
          ..write('vaultId: $vaultId, ')
          ..write('groupKey: $groupKey, ')
          ..write('targetPct: $targetPct, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SipPlansTable extends SipPlans
    with TableInfo<$SipPlansTable, SipPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SipPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _instrumentIdMeta =
      const VerificationMeta('instrumentId');
  @override
  late final GeneratedColumn<String> instrumentId = GeneratedColumn<String>(
      'instrument_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES instruments (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assetTypeMeta =
      const VerificationMeta('assetType');
  @override
  late final GeneratedColumn<String> assetType = GeneratedColumn<String>(
      'asset_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($SipPlansTable.$converteramount);
  static const VerificationMeta _dayOfMonthMeta =
      const VerificationMeta('dayOfMonth');
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
      'day_of_month', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stepUpPctMeta =
      const VerificationMeta('stepUpPct');
  @override
  late final GeneratedColumn<int> stepUpPct = GeneratedColumn<int>(
      'step_up_pct', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _stepUpEveryMeta =
      const VerificationMeta('stepUpEvery');
  @override
  late final GeneratedColumn<int> stepUpEvery = GeneratedColumn<int>(
      'step_up_every', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _stepUpCapMeta =
      const VerificationMeta('stepUpCap');
  @override
  late final GeneratedColumn<String> stepUpCap = GeneratedColumn<String>(
      'step_up_cap', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _remindMeta = const VerificationMeta('remind');
  @override
  late final GeneratedColumn<bool> remind = GeneratedColumn<bool>(
      'remind', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("remind" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
      'active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        instrumentId,
        name,
        assetType,
        amount,
        dayOfMonth,
        startDate,
        stepUpPct,
        stepUpEvery,
        stepUpCap,
        remind,
        active,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sip_plans';
  @override
  VerificationContext validateIntegrity(Insertable<SipPlanRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('instrument_id')) {
      context.handle(
          _instrumentIdMeta,
          instrumentId.isAcceptableOrUnknown(
              data['instrument_id']!, _instrumentIdMeta));
    } else if (isInserting) {
      context.missing(_instrumentIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('asset_type')) {
      context.handle(_assetTypeMeta,
          assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta));
    } else if (isInserting) {
      context.missing(_assetTypeMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    if (data.containsKey('day_of_month')) {
      context.handle(
          _dayOfMonthMeta,
          dayOfMonth.isAcceptableOrUnknown(
              data['day_of_month']!, _dayOfMonthMeta));
    } else if (isInserting) {
      context.missing(_dayOfMonthMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('step_up_pct')) {
      context.handle(
          _stepUpPctMeta,
          stepUpPct.isAcceptableOrUnknown(
              data['step_up_pct']!, _stepUpPctMeta));
    }
    if (data.containsKey('step_up_every')) {
      context.handle(
          _stepUpEveryMeta,
          stepUpEvery.isAcceptableOrUnknown(
              data['step_up_every']!, _stepUpEveryMeta));
    }
    if (data.containsKey('step_up_cap')) {
      context.handle(
          _stepUpCapMeta,
          stepUpCap.isAcceptableOrUnknown(
              data['step_up_cap']!, _stepUpCapMeta));
    }
    if (data.containsKey('remind')) {
      context.handle(_remindMeta,
          remind.isAcceptableOrUnknown(data['remind']!, _remindMeta));
    }
    if (data.containsKey('active')) {
      context.handle(_activeMeta,
          active.isAcceptableOrUnknown(data['active']!, _activeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SipPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SipPlanRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      instrumentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instrument_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      assetType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asset_type'])!,
      amount: $SipPlansTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      dayOfMonth: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_of_month'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      stepUpPct: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}step_up_pct'])!,
      stepUpEvery: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}step_up_every']),
      stepUpCap: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}step_up_cap']),
      remind: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}remind'])!,
      active: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SipPlansTable createAlias(String alias) {
    return $SipPlansTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
}

class SipPlanRow extends DataClass implements Insertable<SipPlanRow> {
  final String id;
  final String vaultId;
  final String instrumentId;
  final String name;

  /// `AssetType.key` of the instrument, copied so the SIP mix needs no join.
  final String assetType;
  final Decimal amount;
  final int dayOfMonth;

  /// `YYYY-MM-DD`. A calendar date, not an instant: a 5th-of-month SIP must
  /// stay the 5th in every timezone.
  final String startDate;
  final int stepUpPct;

  /// Months between step-ups (1, 3, 6, 12). Null = every April, as before v13.
  final int? stepUpEvery;

  /// The most the instalment steps up to, a decimal string. Null = no cap.
  final String? stepUpCap;
  final bool remind;
  final bool active;
  final int createdAt;
  const SipPlanRow(
      {required this.id,
      required this.vaultId,
      required this.instrumentId,
      required this.name,
      required this.assetType,
      required this.amount,
      required this.dayOfMonth,
      required this.startDate,
      required this.stepUpPct,
      this.stepUpEvery,
      this.stepUpCap,
      required this.remind,
      required this.active,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['instrument_id'] = Variable<String>(instrumentId);
    map['name'] = Variable<String>(name);
    map['asset_type'] = Variable<String>(assetType);
    {
      map['amount'] =
          Variable<String>($SipPlansTable.$converteramount.toSql(amount));
    }
    map['day_of_month'] = Variable<int>(dayOfMonth);
    map['start_date'] = Variable<String>(startDate);
    map['step_up_pct'] = Variable<int>(stepUpPct);
    if (!nullToAbsent || stepUpEvery != null) {
      map['step_up_every'] = Variable<int>(stepUpEvery);
    }
    if (!nullToAbsent || stepUpCap != null) {
      map['step_up_cap'] = Variable<String>(stepUpCap);
    }
    map['remind'] = Variable<bool>(remind);
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SipPlansCompanion toCompanion(bool nullToAbsent) {
    return SipPlansCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      instrumentId: Value(instrumentId),
      name: Value(name),
      assetType: Value(assetType),
      amount: Value(amount),
      dayOfMonth: Value(dayOfMonth),
      startDate: Value(startDate),
      stepUpPct: Value(stepUpPct),
      stepUpEvery: stepUpEvery == null && nullToAbsent
          ? const Value.absent()
          : Value(stepUpEvery),
      stepUpCap: stepUpCap == null && nullToAbsent
          ? const Value.absent()
          : Value(stepUpCap),
      remind: Value(remind),
      active: Value(active),
      createdAt: Value(createdAt),
    );
  }

  factory SipPlanRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SipPlanRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      instrumentId: serializer.fromJson<String>(json['instrumentId']),
      name: serializer.fromJson<String>(json['name']),
      assetType: serializer.fromJson<String>(json['assetType']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      dayOfMonth: serializer.fromJson<int>(json['dayOfMonth']),
      startDate: serializer.fromJson<String>(json['startDate']),
      stepUpPct: serializer.fromJson<int>(json['stepUpPct']),
      stepUpEvery: serializer.fromJson<int?>(json['stepUpEvery']),
      stepUpCap: serializer.fromJson<String?>(json['stepUpCap']),
      remind: serializer.fromJson<bool>(json['remind']),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'instrumentId': serializer.toJson<String>(instrumentId),
      'name': serializer.toJson<String>(name),
      'assetType': serializer.toJson<String>(assetType),
      'amount': serializer.toJson<Decimal>(amount),
      'dayOfMonth': serializer.toJson<int>(dayOfMonth),
      'startDate': serializer.toJson<String>(startDate),
      'stepUpPct': serializer.toJson<int>(stepUpPct),
      'stepUpEvery': serializer.toJson<int?>(stepUpEvery),
      'stepUpCap': serializer.toJson<String?>(stepUpCap),
      'remind': serializer.toJson<bool>(remind),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SipPlanRow copyWith(
          {String? id,
          String? vaultId,
          String? instrumentId,
          String? name,
          String? assetType,
          Decimal? amount,
          int? dayOfMonth,
          String? startDate,
          int? stepUpPct,
          Value<int?> stepUpEvery = const Value.absent(),
          Value<String?> stepUpCap = const Value.absent(),
          bool? remind,
          bool? active,
          int? createdAt}) =>
      SipPlanRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        instrumentId: instrumentId ?? this.instrumentId,
        name: name ?? this.name,
        assetType: assetType ?? this.assetType,
        amount: amount ?? this.amount,
        dayOfMonth: dayOfMonth ?? this.dayOfMonth,
        startDate: startDate ?? this.startDate,
        stepUpPct: stepUpPct ?? this.stepUpPct,
        stepUpEvery: stepUpEvery.present ? stepUpEvery.value : this.stepUpEvery,
        stepUpCap: stepUpCap.present ? stepUpCap.value : this.stepUpCap,
        remind: remind ?? this.remind,
        active: active ?? this.active,
        createdAt: createdAt ?? this.createdAt,
      );
  SipPlanRow copyWithCompanion(SipPlansCompanion data) {
    return SipPlanRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      instrumentId: data.instrumentId.present
          ? data.instrumentId.value
          : this.instrumentId,
      name: data.name.present ? data.name.value : this.name,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      amount: data.amount.present ? data.amount.value : this.amount,
      dayOfMonth:
          data.dayOfMonth.present ? data.dayOfMonth.value : this.dayOfMonth,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      stepUpPct: data.stepUpPct.present ? data.stepUpPct.value : this.stepUpPct,
      stepUpEvery:
          data.stepUpEvery.present ? data.stepUpEvery.value : this.stepUpEvery,
      stepUpCap: data.stepUpCap.present ? data.stepUpCap.value : this.stepUpCap,
      remind: data.remind.present ? data.remind.value : this.remind,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SipPlanRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('name: $name, ')
          ..write('assetType: $assetType, ')
          ..write('amount: $amount, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('startDate: $startDate, ')
          ..write('stepUpPct: $stepUpPct, ')
          ..write('stepUpEvery: $stepUpEvery, ')
          ..write('stepUpCap: $stepUpCap, ')
          ..write('remind: $remind, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      vaultId,
      instrumentId,
      name,
      assetType,
      amount,
      dayOfMonth,
      startDate,
      stepUpPct,
      stepUpEvery,
      stepUpCap,
      remind,
      active,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SipPlanRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.instrumentId == this.instrumentId &&
          other.name == this.name &&
          other.assetType == this.assetType &&
          other.amount == this.amount &&
          other.dayOfMonth == this.dayOfMonth &&
          other.startDate == this.startDate &&
          other.stepUpPct == this.stepUpPct &&
          other.stepUpEvery == this.stepUpEvery &&
          other.stepUpCap == this.stepUpCap &&
          other.remind == this.remind &&
          other.active == this.active &&
          other.createdAt == this.createdAt);
}

class SipPlansCompanion extends UpdateCompanion<SipPlanRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> instrumentId;
  final Value<String> name;
  final Value<String> assetType;
  final Value<Decimal> amount;
  final Value<int> dayOfMonth;
  final Value<String> startDate;
  final Value<int> stepUpPct;
  final Value<int?> stepUpEvery;
  final Value<String?> stepUpCap;
  final Value<bool> remind;
  final Value<bool> active;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SipPlansCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.instrumentId = const Value.absent(),
    this.name = const Value.absent(),
    this.assetType = const Value.absent(),
    this.amount = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.startDate = const Value.absent(),
    this.stepUpPct = const Value.absent(),
    this.stepUpEvery = const Value.absent(),
    this.stepUpCap = const Value.absent(),
    this.remind = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SipPlansCompanion.insert({
    required String id,
    required String vaultId,
    required String instrumentId,
    required String name,
    required String assetType,
    required Decimal amount,
    required int dayOfMonth,
    required String startDate,
    this.stepUpPct = const Value.absent(),
    this.stepUpEvery = const Value.absent(),
    this.stepUpCap = const Value.absent(),
    this.remind = const Value.absent(),
    this.active = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        instrumentId = Value(instrumentId),
        name = Value(name),
        assetType = Value(assetType),
        amount = Value(amount),
        dayOfMonth = Value(dayOfMonth),
        startDate = Value(startDate),
        createdAt = Value(createdAt);
  static Insertable<SipPlanRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? instrumentId,
    Expression<String>? name,
    Expression<String>? assetType,
    Expression<String>? amount,
    Expression<int>? dayOfMonth,
    Expression<String>? startDate,
    Expression<int>? stepUpPct,
    Expression<int>? stepUpEvery,
    Expression<String>? stepUpCap,
    Expression<bool>? remind,
    Expression<bool>? active,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (instrumentId != null) 'instrument_id': instrumentId,
      if (name != null) 'name': name,
      if (assetType != null) 'asset_type': assetType,
      if (amount != null) 'amount': amount,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (startDate != null) 'start_date': startDate,
      if (stepUpPct != null) 'step_up_pct': stepUpPct,
      if (stepUpEvery != null) 'step_up_every': stepUpEvery,
      if (stepUpCap != null) 'step_up_cap': stepUpCap,
      if (remind != null) 'remind': remind,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SipPlansCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? instrumentId,
      Value<String>? name,
      Value<String>? assetType,
      Value<Decimal>? amount,
      Value<int>? dayOfMonth,
      Value<String>? startDate,
      Value<int>? stepUpPct,
      Value<int?>? stepUpEvery,
      Value<String?>? stepUpCap,
      Value<bool>? remind,
      Value<bool>? active,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return SipPlansCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      instrumentId: instrumentId ?? this.instrumentId,
      name: name ?? this.name,
      assetType: assetType ?? this.assetType,
      amount: amount ?? this.amount,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      startDate: startDate ?? this.startDate,
      stepUpPct: stepUpPct ?? this.stepUpPct,
      stepUpEvery: stepUpEvery ?? this.stepUpEvery,
      stepUpCap: stepUpCap ?? this.stepUpCap,
      remind: remind ?? this.remind,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (instrumentId.present) {
      map['instrument_id'] = Variable<String>(instrumentId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (amount.present) {
      map['amount'] =
          Variable<String>($SipPlansTable.$converteramount.toSql(amount.value));
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (stepUpPct.present) {
      map['step_up_pct'] = Variable<int>(stepUpPct.value);
    }
    if (stepUpEvery.present) {
      map['step_up_every'] = Variable<int>(stepUpEvery.value);
    }
    if (stepUpCap.present) {
      map['step_up_cap'] = Variable<String>(stepUpCap.value);
    }
    if (remind.present) {
      map['remind'] = Variable<bool>(remind.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SipPlansCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('name: $name, ')
          ..write('assetType: $assetType, ')
          ..write('amount: $amount, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('startDate: $startDate, ')
          ..write('stepUpPct: $stepUpPct, ')
          ..write('stepUpEvery: $stepUpEvery, ')
          ..write('stepUpCap: $stepUpCap, ')
          ..write('remind: $remind, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SipInstalmentsTable extends SipInstalments
    with TableInfo<$SipInstalmentsTable, SipInstalmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SipInstalmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sipIdMeta = const VerificationMeta('sipId');
  @override
  late final GeneratedColumn<String> sipId = GeneratedColumn<String>(
      'sip_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES sip_plans (id)'));
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'due_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($SipInstalmentsTable.$converteramount);
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> units =
      GeneratedColumn<String>('units', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<Decimal?>($SipInstalmentsTable.$converterunitsn);
  static const VerificationMeta _navMeta = const VerificationMeta('nav');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal?, String> nav =
      GeneratedColumn<String>('nav', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<Decimal?>($SipInstalmentsTable.$converternavn);
  static const VerificationMeta _tradeIdMeta =
      const VerificationMeta('tradeId');
  @override
  late final GeneratedColumn<String> tradeId = GeneratedColumn<String>(
      'trade_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _decidedAtMeta =
      const VerificationMeta('decidedAt');
  @override
  late final GeneratedColumn<int> decidedAt = GeneratedColumn<int>(
      'decided_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        sipId,
        dueDate,
        status,
        amount,
        units,
        nav,
        tradeId,
        decidedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sip_instalments';
  @override
  VerificationContext validateIntegrity(Insertable<SipInstalmentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('sip_id')) {
      context.handle(
          _sipIdMeta, sipId.isAcceptableOrUnknown(data['sip_id']!, _sipIdMeta));
    } else if (isInserting) {
      context.missing(_sipIdMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    context.handle(_unitsMeta, const VerificationResult.success());
    context.handle(_navMeta, const VerificationResult.success());
    if (data.containsKey('trade_id')) {
      context.handle(_tradeIdMeta,
          tradeId.isAcceptableOrUnknown(data['trade_id']!, _tradeIdMeta));
    }
    if (data.containsKey('decided_at')) {
      context.handle(_decidedAtMeta,
          decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta));
    } else if (isInserting) {
      context.missing(_decidedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {sipId, dueDate},
      ];
  @override
  SipInstalmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SipInstalmentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      sipId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sip_id'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due_date'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      amount: $SipInstalmentsTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      units: $SipInstalmentsTable.$converterunitsn.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}units'])),
      nav: $SipInstalmentsTable.$converternavn.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nav'])),
      tradeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}trade_id']),
      decidedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}decided_at'])!,
    );
  }

  @override
  $SipInstalmentsTable createAlias(String alias) {
    return $SipInstalmentsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
  static TypeConverter<Decimal, String> $converterunits =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converterunitsn =
      NullAwareTypeConverter.wrap($converterunits);
  static TypeConverter<Decimal, String> $converternav =
      const DecimalConverter();
  static TypeConverter<Decimal?, String?> $converternavn =
      NullAwareTypeConverter.wrap($converternav);
}

class SipInstalmentRow extends DataClass
    implements Insertable<SipInstalmentRow> {
  final String id;
  final String vaultId;
  final String sipId;

  /// `YYYY-MM-DD`.
  final String dueDate;
  final String status;
  final Decimal amount;
  final Decimal? units;
  final Decimal? nav;

  /// The buy this created, so Undo deletes exactly that trade.
  final String? tradeId;
  final int decidedAt;
  const SipInstalmentRow(
      {required this.id,
      required this.vaultId,
      required this.sipId,
      required this.dueDate,
      required this.status,
      required this.amount,
      this.units,
      this.nav,
      this.tradeId,
      required this.decidedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['sip_id'] = Variable<String>(sipId);
    map['due_date'] = Variable<String>(dueDate);
    map['status'] = Variable<String>(status);
    {
      map['amount'] =
          Variable<String>($SipInstalmentsTable.$converteramount.toSql(amount));
    }
    if (!nullToAbsent || units != null) {
      map['units'] =
          Variable<String>($SipInstalmentsTable.$converterunitsn.toSql(units));
    }
    if (!nullToAbsent || nav != null) {
      map['nav'] =
          Variable<String>($SipInstalmentsTable.$converternavn.toSql(nav));
    }
    if (!nullToAbsent || tradeId != null) {
      map['trade_id'] = Variable<String>(tradeId);
    }
    map['decided_at'] = Variable<int>(decidedAt);
    return map;
  }

  SipInstalmentsCompanion toCompanion(bool nullToAbsent) {
    return SipInstalmentsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      sipId: Value(sipId),
      dueDate: Value(dueDate),
      status: Value(status),
      amount: Value(amount),
      units:
          units == null && nullToAbsent ? const Value.absent() : Value(units),
      nav: nav == null && nullToAbsent ? const Value.absent() : Value(nav),
      tradeId: tradeId == null && nullToAbsent
          ? const Value.absent()
          : Value(tradeId),
      decidedAt: Value(decidedAt),
    );
  }

  factory SipInstalmentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SipInstalmentRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      sipId: serializer.fromJson<String>(json['sipId']),
      dueDate: serializer.fromJson<String>(json['dueDate']),
      status: serializer.fromJson<String>(json['status']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      units: serializer.fromJson<Decimal?>(json['units']),
      nav: serializer.fromJson<Decimal?>(json['nav']),
      tradeId: serializer.fromJson<String?>(json['tradeId']),
      decidedAt: serializer.fromJson<int>(json['decidedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'sipId': serializer.toJson<String>(sipId),
      'dueDate': serializer.toJson<String>(dueDate),
      'status': serializer.toJson<String>(status),
      'amount': serializer.toJson<Decimal>(amount),
      'units': serializer.toJson<Decimal?>(units),
      'nav': serializer.toJson<Decimal?>(nav),
      'tradeId': serializer.toJson<String?>(tradeId),
      'decidedAt': serializer.toJson<int>(decidedAt),
    };
  }

  SipInstalmentRow copyWith(
          {String? id,
          String? vaultId,
          String? sipId,
          String? dueDate,
          String? status,
          Decimal? amount,
          Value<Decimal?> units = const Value.absent(),
          Value<Decimal?> nav = const Value.absent(),
          Value<String?> tradeId = const Value.absent(),
          int? decidedAt}) =>
      SipInstalmentRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        sipId: sipId ?? this.sipId,
        dueDate: dueDate ?? this.dueDate,
        status: status ?? this.status,
        amount: amount ?? this.amount,
        units: units.present ? units.value : this.units,
        nav: nav.present ? nav.value : this.nav,
        tradeId: tradeId.present ? tradeId.value : this.tradeId,
        decidedAt: decidedAt ?? this.decidedAt,
      );
  SipInstalmentRow copyWithCompanion(SipInstalmentsCompanion data) {
    return SipInstalmentRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      sipId: data.sipId.present ? data.sipId.value : this.sipId,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      status: data.status.present ? data.status.value : this.status,
      amount: data.amount.present ? data.amount.value : this.amount,
      units: data.units.present ? data.units.value : this.units,
      nav: data.nav.present ? data.nav.value : this.nav,
      tradeId: data.tradeId.present ? data.tradeId.value : this.tradeId,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SipInstalmentRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('sipId: $sipId, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('units: $units, ')
          ..write('nav: $nav, ')
          ..write('tradeId: $tradeId, ')
          ..write('decidedAt: $decidedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, sipId, dueDate, status, amount,
      units, nav, tradeId, decidedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SipInstalmentRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.sipId == this.sipId &&
          other.dueDate == this.dueDate &&
          other.status == this.status &&
          other.amount == this.amount &&
          other.units == this.units &&
          other.nav == this.nav &&
          other.tradeId == this.tradeId &&
          other.decidedAt == this.decidedAt);
}

class SipInstalmentsCompanion extends UpdateCompanion<SipInstalmentRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> sipId;
  final Value<String> dueDate;
  final Value<String> status;
  final Value<Decimal> amount;
  final Value<Decimal?> units;
  final Value<Decimal?> nav;
  final Value<String?> tradeId;
  final Value<int> decidedAt;
  final Value<int> rowid;
  const SipInstalmentsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.sipId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.status = const Value.absent(),
    this.amount = const Value.absent(),
    this.units = const Value.absent(),
    this.nav = const Value.absent(),
    this.tradeId = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SipInstalmentsCompanion.insert({
    required String id,
    required String vaultId,
    required String sipId,
    required String dueDate,
    required String status,
    required Decimal amount,
    this.units = const Value.absent(),
    this.nav = const Value.absent(),
    this.tradeId = const Value.absent(),
    required int decidedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        sipId = Value(sipId),
        dueDate = Value(dueDate),
        status = Value(status),
        amount = Value(amount),
        decidedAt = Value(decidedAt);
  static Insertable<SipInstalmentRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? sipId,
    Expression<String>? dueDate,
    Expression<String>? status,
    Expression<String>? amount,
    Expression<String>? units,
    Expression<String>? nav,
    Expression<String>? tradeId,
    Expression<int>? decidedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (sipId != null) 'sip_id': sipId,
      if (dueDate != null) 'due_date': dueDate,
      if (status != null) 'status': status,
      if (amount != null) 'amount': amount,
      if (units != null) 'units': units,
      if (nav != null) 'nav': nav,
      if (tradeId != null) 'trade_id': tradeId,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SipInstalmentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? sipId,
      Value<String>? dueDate,
      Value<String>? status,
      Value<Decimal>? amount,
      Value<Decimal?>? units,
      Value<Decimal?>? nav,
      Value<String?>? tradeId,
      Value<int>? decidedAt,
      Value<int>? rowid}) {
    return SipInstalmentsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      sipId: sipId ?? this.sipId,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      units: units ?? this.units,
      nav: nav ?? this.nav,
      tradeId: tradeId ?? this.tradeId,
      decidedAt: decidedAt ?? this.decidedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (sipId.present) {
      map['sip_id'] = Variable<String>(sipId.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $SipInstalmentsTable.$converteramount.toSql(amount.value));
    }
    if (units.present) {
      map['units'] = Variable<String>(
          $SipInstalmentsTable.$converterunitsn.toSql(units.value));
    }
    if (nav.present) {
      map['nav'] = Variable<String>(
          $SipInstalmentsTable.$converternavn.toSql(nav.value));
    }
    if (tradeId.present) {
      map['trade_id'] = Variable<String>(tradeId.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<int>(decidedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SipInstalmentsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('sipId: $sipId, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('units: $units, ')
          ..write('nav: $nav, ')
          ..write('tradeId: $tradeId, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryRulesTable extends CategoryRules
    with TableInfo<$CategoryRulesTable, CategoryRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _patternMeta =
      const VerificationMeta('pattern');
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
      'pattern', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
      'category_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _appliesToMeta =
      const VerificationMeta('appliesTo');
  @override
  late final GeneratedColumn<String> appliesTo = GeneratedColumn<String>(
      'applies_to', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, vaultId, pattern, categoryId, appliesTo, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_rules';
  @override
  VerificationContext validateIntegrity(Insertable<CategoryRuleRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('pattern')) {
      context.handle(_patternMeta,
          pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta));
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('applies_to')) {
      context.handle(_appliesToMeta,
          appliesTo.isAcceptableOrUnknown(data['applies_to']!, _appliesToMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRuleRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      pattern: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pattern'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_id'])!,
      appliesTo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}applies_to']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CategoryRulesTable createAlias(String alias) {
    return $CategoryRulesTable(attachedDatabase, alias);
  }
}

class CategoryRuleRow extends DataClass implements Insertable<CategoryRuleRow> {
  final String id;
  final String vaultId;
  final String pattern;
  final String categoryId;

  /// 'expense' | 'income', or null for either.
  final String? appliesTo;
  final int createdAt;
  const CategoryRuleRow(
      {required this.id,
      required this.vaultId,
      required this.pattern,
      required this.categoryId,
      this.appliesTo,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['pattern'] = Variable<String>(pattern);
    map['category_id'] = Variable<String>(categoryId);
    if (!nullToAbsent || appliesTo != null) {
      map['applies_to'] = Variable<String>(appliesTo);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CategoryRulesCompanion toCompanion(bool nullToAbsent) {
    return CategoryRulesCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      pattern: Value(pattern),
      categoryId: Value(categoryId),
      appliesTo: appliesTo == null && nullToAbsent
          ? const Value.absent()
          : Value(appliesTo),
      createdAt: Value(createdAt),
    );
  }

  factory CategoryRuleRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRuleRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      pattern: serializer.fromJson<String>(json['pattern']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      appliesTo: serializer.fromJson<String?>(json['appliesTo']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'pattern': serializer.toJson<String>(pattern),
      'categoryId': serializer.toJson<String>(categoryId),
      'appliesTo': serializer.toJson<String?>(appliesTo),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CategoryRuleRow copyWith(
          {String? id,
          String? vaultId,
          String? pattern,
          String? categoryId,
          Value<String?> appliesTo = const Value.absent(),
          int? createdAt}) =>
      CategoryRuleRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        pattern: pattern ?? this.pattern,
        categoryId: categoryId ?? this.categoryId,
        appliesTo: appliesTo.present ? appliesTo.value : this.appliesTo,
        createdAt: createdAt ?? this.createdAt,
      );
  CategoryRuleRow copyWithCompanion(CategoryRulesCompanion data) {
    return CategoryRuleRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      appliesTo: data.appliesTo.present ? data.appliesTo.value : this.appliesTo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRuleRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('pattern: $pattern, ')
          ..write('categoryId: $categoryId, ')
          ..write('appliesTo: $appliesTo, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vaultId, pattern, categoryId, appliesTo, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRuleRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.pattern == this.pattern &&
          other.categoryId == this.categoryId &&
          other.appliesTo == this.appliesTo &&
          other.createdAt == this.createdAt);
}

class CategoryRulesCompanion extends UpdateCompanion<CategoryRuleRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> pattern;
  final Value<String> categoryId;
  final Value<String?> appliesTo;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CategoryRulesCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.pattern = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.appliesTo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryRulesCompanion.insert({
    required String id,
    required String vaultId,
    required String pattern,
    required String categoryId,
    this.appliesTo = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        pattern = Value(pattern),
        categoryId = Value(categoryId),
        createdAt = Value(createdAt);
  static Insertable<CategoryRuleRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? pattern,
    Expression<String>? categoryId,
    Expression<String>? appliesTo,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (pattern != null) 'pattern': pattern,
      if (categoryId != null) 'category_id': categoryId,
      if (appliesTo != null) 'applies_to': appliesTo,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryRulesCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? pattern,
      Value<String>? categoryId,
      Value<String?>? appliesTo,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return CategoryRulesCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      pattern: pattern ?? this.pattern,
      categoryId: categoryId ?? this.categoryId,
      appliesTo: appliesTo ?? this.appliesTo,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (appliesTo.present) {
      map['applies_to'] = Variable<String>(appliesTo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRulesCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('pattern: $pattern, ')
          ..write('categoryId: $categoryId, ')
          ..write('appliesTo: $appliesTo, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransfersTable extends Transfers
    with TableInfo<$TransfersTable, TransferRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($TransfersTable.$converteramount);
  static const VerificationMeta _fromAccountIdMeta =
      const VerificationMeta('fromAccountId');
  @override
  late final GeneratedColumn<String> fromAccountId = GeneratedColumn<String>(
      'from_account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _toAccountIdMeta =
      const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
      'to_account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
      'date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _clearedMeta =
      const VerificationMeta('cleared');
  @override
  late final GeneratedColumn<bool> cleared = GeneratedColumn<bool>(
      'cleared', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("cleared" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _splitBillIdMeta =
      const VerificationMeta('splitBillId');
  @override
  late final GeneratedColumn<String> splitBillId = GeneratedColumn<String>(
      'split_bill_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        amount,
        fromAccountId,
        toAccountId,
        date,
        note,
        createdAt,
        updatedAt,
        cleared,
        splitBillId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transfers';
  @override
  VerificationContext validateIntegrity(Insertable<TransferRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    if (data.containsKey('from_account_id')) {
      context.handle(
          _fromAccountIdMeta,
          fromAccountId.isAcceptableOrUnknown(
              data['from_account_id']!, _fromAccountIdMeta));
    } else if (isInserting) {
      context.missing(_fromAccountIdMeta);
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
          _toAccountIdMeta,
          toAccountId.isAcceptableOrUnknown(
              data['to_account_id']!, _toAccountIdMeta));
    } else if (isInserting) {
      context.missing(_toAccountIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('cleared')) {
      context.handle(_clearedMeta,
          cleared.isAcceptableOrUnknown(data['cleared']!, _clearedMeta));
    }
    if (data.containsKey('split_bill_id')) {
      context.handle(
          _splitBillIdMeta,
          splitBillId.isAcceptableOrUnknown(
              data['split_bill_id']!, _splitBillIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransferRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransferRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      amount: $TransfersTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      fromAccountId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}from_account_id'])!,
      toAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_account_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}date'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
      cleared: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}cleared'])!,
      splitBillId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}split_bill_id']),
    );
  }

  @override
  $TransfersTable createAlias(String alias) {
    return $TransfersTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
}

class TransferRow extends DataClass implements Insertable<TransferRow> {
  final String id;
  final String vaultId;
  final Decimal amount;
  final String fromAccountId;
  final String toAccountId;
  final int date;
  final String? note;
  final int createdAt;
  final int? updatedAt;
  final bool cleared;

  /// The split bill this is one person's share of (schema v15); null for an
  /// ordinary transfer.
  final String? splitBillId;
  const TransferRow(
      {required this.id,
      required this.vaultId,
      required this.amount,
      required this.fromAccountId,
      required this.toAccountId,
      required this.date,
      this.note,
      required this.createdAt,
      this.updatedAt,
      required this.cleared,
      this.splitBillId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    {
      map['amount'] =
          Variable<String>($TransfersTable.$converteramount.toSql(amount));
    }
    map['from_account_id'] = Variable<String>(fromAccountId);
    map['to_account_id'] = Variable<String>(toAccountId);
    map['date'] = Variable<int>(date);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    map['cleared'] = Variable<bool>(cleared);
    if (!nullToAbsent || splitBillId != null) {
      map['split_bill_id'] = Variable<String>(splitBillId);
    }
    return map;
  }

  TransfersCompanion toCompanion(bool nullToAbsent) {
    return TransfersCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      amount: Value(amount),
      fromAccountId: Value(fromAccountId),
      toAccountId: Value(toAccountId),
      date: Value(date),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      cleared: Value(cleared),
      splitBillId: splitBillId == null && nullToAbsent
          ? const Value.absent()
          : Value(splitBillId),
    );
  }

  factory TransferRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransferRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      fromAccountId: serializer.fromJson<String>(json['fromAccountId']),
      toAccountId: serializer.fromJson<String>(json['toAccountId']),
      date: serializer.fromJson<int>(json['date']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
      cleared: serializer.fromJson<bool>(json['cleared']),
      splitBillId: serializer.fromJson<String?>(json['splitBillId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'amount': serializer.toJson<Decimal>(amount),
      'fromAccountId': serializer.toJson<String>(fromAccountId),
      'toAccountId': serializer.toJson<String>(toAccountId),
      'date': serializer.toJson<int>(date),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int?>(updatedAt),
      'cleared': serializer.toJson<bool>(cleared),
      'splitBillId': serializer.toJson<String?>(splitBillId),
    };
  }

  TransferRow copyWith(
          {String? id,
          String? vaultId,
          Decimal? amount,
          String? fromAccountId,
          String? toAccountId,
          int? date,
          Value<String?> note = const Value.absent(),
          int? createdAt,
          Value<int?> updatedAt = const Value.absent(),
          bool? cleared,
          Value<String?> splitBillId = const Value.absent()}) =>
      TransferRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        amount: amount ?? this.amount,
        fromAccountId: fromAccountId ?? this.fromAccountId,
        toAccountId: toAccountId ?? this.toAccountId,
        date: date ?? this.date,
        note: note.present ? note.value : this.note,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
        cleared: cleared ?? this.cleared,
        splitBillId: splitBillId.present ? splitBillId.value : this.splitBillId,
      );
  TransferRow copyWithCompanion(TransfersCompanion data) {
    return TransferRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      amount: data.amount.present ? data.amount.value : this.amount,
      fromAccountId: data.fromAccountId.present
          ? data.fromAccountId.value
          : this.fromAccountId,
      toAccountId:
          data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      cleared: data.cleared.present ? data.cleared.value : this.cleared,
      splitBillId:
          data.splitBillId.present ? data.splitBillId.value : this.splitBillId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransferRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('fromAccountId: $fromAccountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('cleared: $cleared, ')
          ..write('splitBillId: $splitBillId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vaultId, amount, fromAccountId,
      toAccountId, date, note, createdAt, updatedAt, cleared, splitBillId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransferRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.amount == this.amount &&
          other.fromAccountId == this.fromAccountId &&
          other.toAccountId == this.toAccountId &&
          other.date == this.date &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.cleared == this.cleared &&
          other.splitBillId == this.splitBillId);
}

class TransfersCompanion extends UpdateCompanion<TransferRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<Decimal> amount;
  final Value<String> fromAccountId;
  final Value<String> toAccountId;
  final Value<int> date;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int?> updatedAt;
  final Value<bool> cleared;
  final Value<String?> splitBillId;
  final Value<int> rowid;
  const TransfersCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.amount = const Value.absent(),
    this.fromAccountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.cleared = const Value.absent(),
    this.splitBillId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransfersCompanion.insert({
    required String id,
    required String vaultId,
    required Decimal amount,
    required String fromAccountId,
    required String toAccountId,
    required int date,
    this.note = const Value.absent(),
    required int createdAt,
    this.updatedAt = const Value.absent(),
    this.cleared = const Value.absent(),
    this.splitBillId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        amount = Value(amount),
        fromAccountId = Value(fromAccountId),
        toAccountId = Value(toAccountId),
        date = Value(date),
        createdAt = Value(createdAt);
  static Insertable<TransferRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? amount,
    Expression<String>? fromAccountId,
    Expression<String>? toAccountId,
    Expression<int>? date,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<bool>? cleared,
    Expression<String>? splitBillId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (amount != null) 'amount': amount,
      if (fromAccountId != null) 'from_account_id': fromAccountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (cleared != null) 'cleared': cleared,
      if (splitBillId != null) 'split_bill_id': splitBillId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransfersCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<Decimal>? amount,
      Value<String>? fromAccountId,
      Value<String>? toAccountId,
      Value<int>? date,
      Value<String?>? note,
      Value<int>? createdAt,
      Value<int?>? updatedAt,
      Value<bool>? cleared,
      Value<String?>? splitBillId,
      Value<int>? rowid}) {
    return TransfersCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      amount: amount ?? this.amount,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cleared: cleared ?? this.cleared,
      splitBillId: splitBillId ?? this.splitBillId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $TransfersTable.$converteramount.toSql(amount.value));
    }
    if (fromAccountId.present) {
      map['from_account_id'] = Variable<String>(fromAccountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (cleared.present) {
      map['cleared'] = Variable<bool>(cleared.value);
    }
    if (splitBillId.present) {
      map['split_bill_id'] = Variable<String>(splitBillId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransfersCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('amount: $amount, ')
          ..write('fromAccountId: $fromAccountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('cleared: $cleared, ')
          ..write('splitBillId: $splitBillId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SplitBillsTable extends SplitBills
    with TableInfo<$SplitBillsTable, SplitBillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitBillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vaultIdMeta =
      const VerificationMeta('vaultId');
  @override
  late final GeneratedColumn<String> vaultId = GeneratedColumn<String>(
      'vault_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> amount =
      GeneratedColumn<String>('amount', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Decimal>($SplitBillsTable.$converteramount);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
      'account_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _txnIdMeta = const VerificationMeta('txnId');
  @override
  late final GeneratedColumn<String> txnId = GeneratedColumn<String>(
      'txn_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
      'date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vaultId,
        title,
        amount,
        accountId,
        txnId,
        date,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'split_bills';
  @override
  VerificationContext validateIntegrity(Insertable<SplitBillRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vault_id')) {
      context.handle(_vaultIdMeta,
          vaultId.isAcceptableOrUnknown(data['vault_id']!, _vaultIdMeta));
    } else if (isInserting) {
      context.missing(_vaultIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    context.handle(_amountMeta, const VerificationResult.success());
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('txn_id')) {
      context.handle(
          _txnIdMeta, txnId.isAcceptableOrUnknown(data['txn_id']!, _txnIdMeta));
    } else if (isInserting) {
      context.missing(_txnIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitBillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitBillRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      vaultId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vault_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      amount: $SplitBillsTable.$converteramount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amount'])!),
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      txnId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}txn_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}date'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $SplitBillsTable createAlias(String alias) {
    return $SplitBillsTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converteramount =
      const DecimalConverter();
}

class SplitBillRow extends DataClass implements Insertable<SplitBillRow> {
  final String id;
  final String vaultId;
  final String title;

  /// The whole bill, which is what the bank alert shows.
  final Decimal amount;
  final String accountId;

  /// The id of your own share. Kept even when you had no share (so no such
  /// transaction exists), because a captured payment is undone by this id.
  final String txnId;
  final int date;
  final int createdAt;
  final int? updatedAt;
  const SplitBillRow(
      {required this.id,
      required this.vaultId,
      required this.title,
      required this.amount,
      required this.accountId,
      required this.txnId,
      required this.date,
      required this.createdAt,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vault_id'] = Variable<String>(vaultId);
    map['title'] = Variable<String>(title);
    {
      map['amount'] =
          Variable<String>($SplitBillsTable.$converteramount.toSql(amount));
    }
    map['account_id'] = Variable<String>(accountId);
    map['txn_id'] = Variable<String>(txnId);
    map['date'] = Variable<int>(date);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    return map;
  }

  SplitBillsCompanion toCompanion(bool nullToAbsent) {
    return SplitBillsCompanion(
      id: Value(id),
      vaultId: Value(vaultId),
      title: Value(title),
      amount: Value(amount),
      accountId: Value(accountId),
      txnId: Value(txnId),
      date: Value(date),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory SplitBillRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitBillRow(
      id: serializer.fromJson<String>(json['id']),
      vaultId: serializer.fromJson<String>(json['vaultId']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<Decimal>(json['amount']),
      accountId: serializer.fromJson<String>(json['accountId']),
      txnId: serializer.fromJson<String>(json['txnId']),
      date: serializer.fromJson<int>(json['date']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vaultId': serializer.toJson<String>(vaultId),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<Decimal>(amount),
      'accountId': serializer.toJson<String>(accountId),
      'txnId': serializer.toJson<String>(txnId),
      'date': serializer.toJson<int>(date),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int?>(updatedAt),
    };
  }

  SplitBillRow copyWith(
          {String? id,
          String? vaultId,
          String? title,
          Decimal? amount,
          String? accountId,
          String? txnId,
          int? date,
          int? createdAt,
          Value<int?> updatedAt = const Value.absent()}) =>
      SplitBillRow(
        id: id ?? this.id,
        vaultId: vaultId ?? this.vaultId,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        accountId: accountId ?? this.accountId,
        txnId: txnId ?? this.txnId,
        date: date ?? this.date,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  SplitBillRow copyWithCompanion(SplitBillsCompanion data) {
    return SplitBillRow(
      id: data.id.present ? data.id.value : this.id,
      vaultId: data.vaultId.present ? data.vaultId.value : this.vaultId,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      txnId: data.txnId.present ? data.txnId.value : this.txnId,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitBillRow(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('txnId: $txnId, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, vaultId, title, amount, accountId, txnId, date, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitBillRow &&
          other.id == this.id &&
          other.vaultId == this.vaultId &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.accountId == this.accountId &&
          other.txnId == this.txnId &&
          other.date == this.date &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SplitBillsCompanion extends UpdateCompanion<SplitBillRow> {
  final Value<String> id;
  final Value<String> vaultId;
  final Value<String> title;
  final Value<Decimal> amount;
  final Value<String> accountId;
  final Value<String> txnId;
  final Value<int> date;
  final Value<int> createdAt;
  final Value<int?> updatedAt;
  final Value<int> rowid;
  const SplitBillsCompanion({
    this.id = const Value.absent(),
    this.vaultId = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.accountId = const Value.absent(),
    this.txnId = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SplitBillsCompanion.insert({
    required String id,
    required String vaultId,
    required String title,
    required Decimal amount,
    required String accountId,
    required String txnId,
    required int date,
    required int createdAt,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        vaultId = Value(vaultId),
        title = Value(title),
        amount = Value(amount),
        accountId = Value(accountId),
        txnId = Value(txnId),
        date = Value(date),
        createdAt = Value(createdAt);
  static Insertable<SplitBillRow> custom({
    Expression<String>? id,
    Expression<String>? vaultId,
    Expression<String>? title,
    Expression<String>? amount,
    Expression<String>? accountId,
    Expression<String>? txnId,
    Expression<int>? date,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vaultId != null) 'vault_id': vaultId,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (accountId != null) 'account_id': accountId,
      if (txnId != null) 'txn_id': txnId,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SplitBillsCompanion copyWith(
      {Value<String>? id,
      Value<String>? vaultId,
      Value<String>? title,
      Value<Decimal>? amount,
      Value<String>? accountId,
      Value<String>? txnId,
      Value<int>? date,
      Value<int>? createdAt,
      Value<int?>? updatedAt,
      Value<int>? rowid}) {
    return SplitBillsCompanion(
      id: id ?? this.id,
      vaultId: vaultId ?? this.vaultId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      accountId: accountId ?? this.accountId,
      txnId: txnId ?? this.txnId,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vaultId.present) {
      map['vault_id'] = Variable<String>(vaultId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
          $SplitBillsTable.$converteramount.toSql(amount.value));
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (txnId.present) {
      map['txn_id'] = Variable<String>(txnId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitBillsCompanion(')
          ..write('id: $id, ')
          ..write('vaultId: $vaultId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('txnId: $txnId, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $MerchantAliasesTable merchantAliases =
      $MerchantAliasesTable(this);
  late final $HoldingsTable holdings = $HoldingsTable(this);
  late final $LiabilitiesTable liabilities = $LiabilitiesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $GoalContributionsTable goalContributions =
      $GoalContributionsTable(this);
  late final $RecurringRulesTable recurringRules = $RecurringRulesTable(this);
  late final $FxRatesTable fxRates = $FxRatesTable(this);
  late final $TransactionFingerprintsTable transactionFingerprints =
      $TransactionFingerprintsTable(this);
  late final $InsurancesTable insurances = $InsurancesTable(this);
  late final $NetWorthSnapshotsTable netWorthSnapshots =
      $NetWorthSnapshotsTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $PostingsTable postings = $PostingsTable(this);
  late final $PendingCapturesTable pendingCaptures =
      $PendingCapturesTable(this);
  late final $CaptureAccountLinksTable captureAccountLinks =
      $CaptureAccountLinksTable(this);
  late final $InstrumentsTable instruments = $InstrumentsTable(this);
  late final $TradesTable trades = $TradesTable(this);
  late final $InstrumentPricesTable instrumentPrices =
      $InstrumentPricesTable(this);
  late final $DividendsTable dividends = $DividendsTable(this);
  late final $FundHoldingsTable fundHoldings = $FundHoldingsTable(this);
  late final $BenchmarkSeriesTable benchmarkSeries =
      $BenchmarkSeriesTable(this);
  late final $NotificationDeliveriesTable notificationDeliveries =
      $NotificationDeliveriesTable(this);
  late final $AllocationTargetsTable allocationTargets =
      $AllocationTargetsTable(this);
  late final $SipPlansTable sipPlans = $SipPlansTable(this);
  late final $SipInstalmentsTable sipInstalments = $SipInstalmentsTable(this);
  late final $CategoryRulesTable categoryRules = $CategoryRulesTable(this);
  late final $TransfersTable transfers = $TransfersTable(this);
  late final $SplitBillsTable splitBills = $SplitBillsTable(this);
  late final TransactionDao transactionDao =
      TransactionDao(this as AppDatabase);
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  late final BudgetDao budgetDao = BudgetDao(this as AppDatabase);
  late final MerchantAliasDao merchantAliasDao =
      MerchantAliasDao(this as AppDatabase);
  late final LiabilityDao liabilityDao = LiabilityDao(this as AppDatabase);
  late final FingerprintDao fingerprintDao =
      FingerprintDao(this as AppDatabase);
  late final FxRateDao fxRateDao = FxRateDao(this as AppDatabase);
  late final GoalDao goalDao = GoalDao(this as AppDatabase);
  late final RecurringDao recurringDao = RecurringDao(this as AppDatabase);
  late final InsuranceDao insuranceDao = InsuranceDao(this as AppDatabase);
  late final SnapshotDao snapshotDao = SnapshotDao(this as AppDatabase);
  late final AccountDao accountDao = AccountDao(this as AppDatabase);
  late final PostingDao postingDao = PostingDao(this as AppDatabase);
  late final PendingCaptureDao pendingCaptureDao =
      PendingCaptureDao(this as AppDatabase);
  late final NotificationDeliveryDao notificationDeliveryDao =
      NotificationDeliveryDao(this as AppDatabase);
  late final PortfolioDao portfolioDao = PortfolioDao(this as AppDatabase);
  late final SipDao sipDao = SipDao(this as AppDatabase);
  late final CategoryRuleDao categoryRuleDao =
      CategoryRuleDao(this as AppDatabase);
  late final TransferDao transferDao = TransferDao(this as AppDatabase);
  late final SplitBillDao splitBillDao = SplitBillDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        categories,
        transactions,
        budgets,
        merchantAliases,
        holdings,
        liabilities,
        goals,
        goalContributions,
        recurringRules,
        fxRates,
        transactionFingerprints,
        insurances,
        netWorthSnapshots,
        accounts,
        postings,
        pendingCaptures,
        captureAccountLinks,
        instruments,
        trades,
        instrumentPrices,
        dividends,
        fundHoldings,
        benchmarkSeries,
        notificationDeliveries,
        allocationTargets,
        sipPlans,
        sipInstalments,
        categoryRules,
        transfers,
        splitBills
      ];
}

typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String vaultId,
  required String name,
  Value<int?> iconCodepoint,
  Value<String?> kind,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> name,
  Value<int?> iconCodepoint,
  Value<String?> kind,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTable, List<TransactionRow>>
      _transactionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.transactions,
              aliasName: $_aliasNameGenerator(
                  db.categories.id, db.transactions.categoryId));

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.categoryId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BudgetsTable, List<BudgetRow>> _budgetsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.budgets,
          aliasName:
              $_aliasNameGenerator(db.categories.id, db.budgets.categoryId));

  $$BudgetsTableProcessedTableManager get budgetsRefs {
    final manager = $$BudgetsTableTableManager($_db, $_db.budgets)
        .filter((f) => f.categoryId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_budgetsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MerchantAliasesTable, List<MerchantAliasRow>>
      _merchantAliasesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.merchantAliases,
              aliasName: $_aliasNameGenerator(
                  db.categories.id, db.merchantAliases.categoryId));

  $$MerchantAliasesTableProcessedTableManager get merchantAliasesRefs {
    final manager =
        $$MerchantAliasesTableTableManager($_db, $_db.merchantAliases)
            .filter((f) => f.categoryId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_merchantAliasesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RecurringRulesTable, List<RecurringRuleRow>>
      _recurringRulesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.recurringRules,
              aliasName: $_aliasNameGenerator(
                  db.categories.id, db.recurringRules.categoryId));

  $$RecurringRulesTableProcessedTableManager get recurringRulesRefs {
    final manager = $$RecurringRulesTableTableManager($_db, $_db.recurringRules)
        .filter((f) => f.categoryId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_recurringRulesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get iconCodepoint => $composableBuilder(
      column: $table.iconCodepoint, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  Expression<bool> transactionsRefs(
      Expression<bool> Function($$TransactionsTableFilterComposer f) f) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> budgetsRefs(
      Expression<bool> Function($$BudgetsTableFilterComposer f) f) {
    final $$BudgetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.budgets,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BudgetsTableFilterComposer(
              $db: $db,
              $table: $db.budgets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> merchantAliasesRefs(
      Expression<bool> Function($$MerchantAliasesTableFilterComposer f) f) {
    final $$MerchantAliasesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.merchantAliases,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MerchantAliasesTableFilterComposer(
              $db: $db,
              $table: $db.merchantAliases,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> recurringRulesRefs(
      Expression<bool> Function($$RecurringRulesTableFilterComposer f) f) {
    final $$RecurringRulesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.recurringRules,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecurringRulesTableFilterComposer(
              $db: $db,
              $table: $db.recurringRules,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get iconCodepoint => $composableBuilder(
      column: $table.iconCodepoint,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get iconCodepoint => $composableBuilder(
      column: $table.iconCodepoint, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableAnnotationComposer a) f) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> budgetsRefs<T extends Object>(
      Expression<T> Function($$BudgetsTableAnnotationComposer a) f) {
    final $$BudgetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.budgets,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BudgetsTableAnnotationComposer(
              $db: $db,
              $table: $db.budgets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> merchantAliasesRefs<T extends Object>(
      Expression<T> Function($$MerchantAliasesTableAnnotationComposer a) f) {
    final $$MerchantAliasesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.merchantAliases,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MerchantAliasesTableAnnotationComposer(
              $db: $db,
              $table: $db.merchantAliases,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> recurringRulesRefs<T extends Object>(
      Expression<T> Function($$RecurringRulesTableAnnotationComposer a) f) {
    final $$RecurringRulesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.recurringRules,
        getReferencedColumn: (t) => t.categoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RecurringRulesTableAnnotationComposer(
              $db: $db,
              $table: $db.recurringRules,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CategoriesTable,
    CategoryRow,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (CategoryRow, $$CategoriesTableReferences),
    CategoryRow,
    PrefetchHooks Function(
        {bool transactionsRefs,
        bool budgetsRefs,
        bool merchantAliasesRefs,
        bool recurringRulesRefs})> {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int?> iconCodepoint = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion(
            id: id,
            vaultId: vaultId,
            name: name,
            iconCodepoint: iconCodepoint,
            kind: kind,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String name,
            Value<int?> iconCodepoint = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriesCompanion.insert(
            id: id,
            vaultId: vaultId,
            name: name,
            iconCodepoint: iconCodepoint,
            kind: kind,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CategoriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {transactionsRefs = false,
              budgetsRefs = false,
              merchantAliasesRefs = false,
              recurringRulesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionsRefs) db.transactions,
                if (budgetsRefs) db.budgets,
                if (merchantAliasesRefs) db.merchantAliases,
                if (recurringRulesRefs) db.recurringRules
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CategoriesTableReferences
                            ._transactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .transactionsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items),
                  if (budgetsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$CategoriesTableReferences._budgetsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .budgetsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items),
                  if (merchantAliasesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CategoriesTableReferences
                            ._merchantAliasesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .merchantAliasesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items),
                  if (recurringRulesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CategoriesTableReferences
                            ._recurringRulesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CategoriesTableReferences(db, table, p0)
                                .recurringRulesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.categoryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CategoriesTable,
    CategoryRow,
    $$CategoriesTableFilterComposer,
    $$CategoriesTableOrderingComposer,
    $$CategoriesTableAnnotationComposer,
    $$CategoriesTableCreateCompanionBuilder,
    $$CategoriesTableUpdateCompanionBuilder,
    (CategoryRow, $$CategoriesTableReferences),
    CategoryRow,
    PrefetchHooks Function(
        {bool transactionsRefs,
        bool budgetsRefs,
        bool merchantAliasesRefs,
        bool recurringRulesRefs})>;
typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion
    Function({
  required String id,
  required String vaultId,
  required Decimal amount,
  required String type,
  required String categoryId,
  Value<String?> merchant,
  Value<String?> note,
  Value<String?> accountId,
  Value<String?> attachmentRef,
  Value<String?> source,
  Value<String?> captureId,
  required int date,
  required int createdAt,
  Value<int> rowid,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<Decimal> amount,
  Value<String> type,
  Value<String> categoryId,
  Value<String?> merchant,
  Value<String?> note,
  Value<String?> accountId,
  Value<String?> attachmentRef,
  Value<String?> source,
  Value<String?> captureId,
  Value<int> date,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$TransactionsTableReferences
    extends BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias(
          $_aliasNameGenerator(db.transactions.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager? get categoryId {
    if ($_item.categoryId == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.id($_item.categoryId!));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PostingsTable, List<PostingRow>>
      _postingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.postings,
          aliasName:
              $_aliasNameGenerator(db.transactions.id, db.postings.entryId));

  $$PostingsTableProcessedTableManager get postingsRefs {
    final manager = $$PostingsTableTableManager($_db, $_db.postings)
        .filter((f) => f.entryId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_postingsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DividendsTable, List<DividendRow>>
      _dividendsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.dividends,
              aliasName:
                  $_aliasNameGenerator(db.transactions.id, db.dividends.txnId));

  $$DividendsTableProcessedTableManager get dividendsRefs {
    final manager = $$DividendsTableTableManager($_db, $_db.dividends)
        .filter((f) => f.txnId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_dividendsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get merchant => $composableBuilder(
      column: $table.merchant, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get attachmentRef => $composableBuilder(
      column: $table.attachmentRef, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get captureId => $composableBuilder(
      column: $table.captureId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> postingsRefs(
      Expression<bool> Function($$PostingsTableFilterComposer f) f) {
    final $$PostingsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.postings,
        getReferencedColumn: (t) => t.entryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PostingsTableFilterComposer(
              $db: $db,
              $table: $db.postings,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> dividendsRefs(
      Expression<bool> Function($$DividendsTableFilterComposer f) f) {
    final $$DividendsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dividends,
        getReferencedColumn: (t) => t.txnId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DividendsTableFilterComposer(
              $db: $db,
              $table: $db.dividends,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get merchant => $composableBuilder(
      column: $table.merchant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get attachmentRef => $composableBuilder(
      column: $table.attachmentRef,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get captureId => $composableBuilder(
      column: $table.captureId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get attachmentRef => $composableBuilder(
      column: $table.attachmentRef, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get captureId =>
      $composableBuilder(column: $table.captureId, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> postingsRefs<T extends Object>(
      Expression<T> Function($$PostingsTableAnnotationComposer a) f) {
    final $$PostingsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.postings,
        getReferencedColumn: (t) => t.entryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PostingsTableAnnotationComposer(
              $db: $db,
              $table: $db.postings,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> dividendsRefs<T extends Object>(
      Expression<T> Function($$DividendsTableAnnotationComposer a) f) {
    final $$DividendsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dividends,
        getReferencedColumn: (t) => t.txnId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DividendsTableAnnotationComposer(
              $db: $db,
              $table: $db.dividends,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$TransactionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionsTable,
    TransactionRow,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (TransactionRow, $$TransactionsTableReferences),
    TransactionRow,
    PrefetchHooks Function(
        {bool categoryId, bool postingsRefs, bool dividendsRefs})> {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<String?> merchant = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> attachmentRef = const Value.absent(),
            Value<String?> source = const Value.absent(),
            Value<String?> captureId = const Value.absent(),
            Value<int> date = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion(
            id: id,
            vaultId: vaultId,
            amount: amount,
            type: type,
            categoryId: categoryId,
            merchant: merchant,
            note: note,
            accountId: accountId,
            attachmentRef: attachmentRef,
            source: source,
            captureId: captureId,
            date: date,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required Decimal amount,
            required String type,
            required String categoryId,
            Value<String?> merchant = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> attachmentRef = const Value.absent(),
            Value<String?> source = const Value.absent(),
            Value<String?> captureId = const Value.absent(),
            required int date,
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion.insert(
            id: id,
            vaultId: vaultId,
            amount: amount,
            type: type,
            categoryId: categoryId,
            merchant: merchant,
            note: note,
            accountId: accountId,
            attachmentRef: attachmentRef,
            source: source,
            captureId: captureId,
            date: date,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$TransactionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {categoryId = false,
              postingsRefs = false,
              dividendsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (postingsRefs) db.postings,
                if (dividendsRefs) db.dividends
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
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$TransactionsTableReferences._categoryIdTable(db),
                    referencedColumn:
                        $$TransactionsTableReferences._categoryIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (postingsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$TransactionsTableReferences
                            ._postingsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TransactionsTableReferences(db, table, p0)
                                .postingsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.entryId == item.id),
                        typedResults: items),
                  if (dividendsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$TransactionsTableReferences
                            ._dividendsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TransactionsTableReferences(db, table, p0)
                                .dividendsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.txnId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$TransactionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransactionsTable,
    TransactionRow,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (TransactionRow, $$TransactionsTableReferences),
    TransactionRow,
    PrefetchHooks Function(
        {bool categoryId, bool postingsRefs, bool dividendsRefs})>;
typedef $$BudgetsTableCreateCompanionBuilder = BudgetsCompanion Function({
  required String id,
  required String vaultId,
  required String categoryId,
  Value<String> periodType,
  required Decimal amountLimit,
  Value<bool> rolloverEnabled,
  Value<int> alertThresholdPct,
  required int createdAt,
  Value<int> rowid,
});
typedef $$BudgetsTableUpdateCompanionBuilder = BudgetsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> categoryId,
  Value<String> periodType,
  Value<Decimal> amountLimit,
  Value<bool> rolloverEnabled,
  Value<int> alertThresholdPct,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$BudgetsTableReferences
    extends BaseReferences<_$AppDatabase, $BudgetsTable, BudgetRow> {
  $$BudgetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias(
          $_aliasNameGenerator(db.budgets.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager? get categoryId {
    if ($_item.categoryId == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.id($_item.categoryId!));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get periodType => $composableBuilder(
      column: $table.periodType, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amountLimit =>
      $composableBuilder(
          column: $table.amountLimit,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get rolloverEnabled => $composableBuilder(
      column: $table.rolloverEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get alertThresholdPct => $composableBuilder(
      column: $table.alertThresholdPct,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get periodType => $composableBuilder(
      column: $table.periodType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amountLimit => $composableBuilder(
      column: $table.amountLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get rolloverEnabled => $composableBuilder(
      column: $table.rolloverEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get alertThresholdPct => $composableBuilder(
      column: $table.alertThresholdPct,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get periodType => $composableBuilder(
      column: $table.periodType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amountLimit =>
      $composableBuilder(
          column: $table.amountLimit, builder: (column) => column);

  GeneratedColumn<bool> get rolloverEnabled => $composableBuilder(
      column: $table.rolloverEnabled, builder: (column) => column);

  GeneratedColumn<int> get alertThresholdPct => $composableBuilder(
      column: $table.alertThresholdPct, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BudgetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BudgetsTable,
    BudgetRow,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (BudgetRow, $$BudgetsTableReferences),
    BudgetRow,
    PrefetchHooks Function({bool categoryId})> {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<String> periodType = const Value.absent(),
            Value<Decimal> amountLimit = const Value.absent(),
            Value<bool> rolloverEnabled = const Value.absent(),
            Value<int> alertThresholdPct = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsCompanion(
            id: id,
            vaultId: vaultId,
            categoryId: categoryId,
            periodType: periodType,
            amountLimit: amountLimit,
            rolloverEnabled: rolloverEnabled,
            alertThresholdPct: alertThresholdPct,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String categoryId,
            Value<String> periodType = const Value.absent(),
            required Decimal amountLimit,
            Value<bool> rolloverEnabled = const Value.absent(),
            Value<int> alertThresholdPct = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BudgetsCompanion.insert(
            id: id,
            vaultId: vaultId,
            categoryId: categoryId,
            periodType: periodType,
            amountLimit: amountLimit,
            rolloverEnabled: rolloverEnabled,
            alertThresholdPct: alertThresholdPct,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$BudgetsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$BudgetsTableReferences._categoryIdTable(db),
                    referencedColumn:
                        $$BudgetsTableReferences._categoryIdTable(db).id,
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

typedef $$BudgetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BudgetsTable,
    BudgetRow,
    $$BudgetsTableFilterComposer,
    $$BudgetsTableOrderingComposer,
    $$BudgetsTableAnnotationComposer,
    $$BudgetsTableCreateCompanionBuilder,
    $$BudgetsTableUpdateCompanionBuilder,
    (BudgetRow, $$BudgetsTableReferences),
    BudgetRow,
    PrefetchHooks Function({bool categoryId})>;
typedef $$MerchantAliasesTableCreateCompanionBuilder = MerchantAliasesCompanion
    Function({
  required String id,
  required String vaultId,
  required String merchantPattern,
  required String categoryId,
  Value<int> hitCount,
  Value<int> rowid,
});
typedef $$MerchantAliasesTableUpdateCompanionBuilder = MerchantAliasesCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> merchantPattern,
  Value<String> categoryId,
  Value<int> hitCount,
  Value<int> rowid,
});

final class $$MerchantAliasesTableReferences extends BaseReferences<
    _$AppDatabase, $MerchantAliasesTable, MerchantAliasRow> {
  $$MerchantAliasesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias($_aliasNameGenerator(
          db.merchantAliases.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager? get categoryId {
    if ($_item.categoryId == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.id($_item.categoryId!));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MerchantAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $MerchantAliasesTable> {
  $$MerchantAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get merchantPattern => $composableBuilder(
      column: $table.merchantPattern,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hitCount => $composableBuilder(
      column: $table.hitCount, builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MerchantAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $MerchantAliasesTable> {
  $$MerchantAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get merchantPattern => $composableBuilder(
      column: $table.merchantPattern,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hitCount => $composableBuilder(
      column: $table.hitCount, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MerchantAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MerchantAliasesTable> {
  $$MerchantAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get merchantPattern => $composableBuilder(
      column: $table.merchantPattern, builder: (column) => column);

  GeneratedColumn<int> get hitCount =>
      $composableBuilder(column: $table.hitCount, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MerchantAliasesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MerchantAliasesTable,
    MerchantAliasRow,
    $$MerchantAliasesTableFilterComposer,
    $$MerchantAliasesTableOrderingComposer,
    $$MerchantAliasesTableAnnotationComposer,
    $$MerchantAliasesTableCreateCompanionBuilder,
    $$MerchantAliasesTableUpdateCompanionBuilder,
    (MerchantAliasRow, $$MerchantAliasesTableReferences),
    MerchantAliasRow,
    PrefetchHooks Function({bool categoryId})> {
  $$MerchantAliasesTableTableManager(
      _$AppDatabase db, $MerchantAliasesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MerchantAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MerchantAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> merchantPattern = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<int> hitCount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MerchantAliasesCompanion(
            id: id,
            vaultId: vaultId,
            merchantPattern: merchantPattern,
            categoryId: categoryId,
            hitCount: hitCount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String merchantPattern,
            required String categoryId,
            Value<int> hitCount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MerchantAliasesCompanion.insert(
            id: id,
            vaultId: vaultId,
            merchantPattern: merchantPattern,
            categoryId: categoryId,
            hitCount: hitCount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MerchantAliasesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$MerchantAliasesTableReferences._categoryIdTable(db),
                    referencedColumn: $$MerchantAliasesTableReferences
                        ._categoryIdTable(db)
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

typedef $$MerchantAliasesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MerchantAliasesTable,
    MerchantAliasRow,
    $$MerchantAliasesTableFilterComposer,
    $$MerchantAliasesTableOrderingComposer,
    $$MerchantAliasesTableAnnotationComposer,
    $$MerchantAliasesTableCreateCompanionBuilder,
    $$MerchantAliasesTableUpdateCompanionBuilder,
    (MerchantAliasRow, $$MerchantAliasesTableReferences),
    MerchantAliasRow,
    PrefetchHooks Function({bool categoryId})>;
typedef $$HoldingsTableCreateCompanionBuilder = HoldingsCompanion Function({
  required String id,
  required String vaultId,
  required String symbol,
  Value<String> exchange,
  required Decimal quantity,
  required Decimal avgCost,
  required int firstPurchaseDate,
  Value<String> assetType,
  Value<String> currency,
  Value<Decimal?> lastPrice,
  Value<int> rowid,
});
typedef $$HoldingsTableUpdateCompanionBuilder = HoldingsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> symbol,
  Value<String> exchange,
  Value<Decimal> quantity,
  Value<Decimal> avgCost,
  Value<int> firstPurchaseDate,
  Value<String> assetType,
  Value<String> currency,
  Value<Decimal?> lastPrice,
  Value<int> rowid,
});

class $$HoldingsTableFilterComposer
    extends Composer<_$AppDatabase, $HoldingsTable> {
  $$HoldingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exchange => $composableBuilder(
      column: $table.exchange, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get quantity =>
      $composableBuilder(
          column: $table.quantity,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get avgCost =>
      $composableBuilder(
          column: $table.avgCost,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get firstPurchaseDate => $composableBuilder(
      column: $table.firstPurchaseDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get lastPrice =>
      $composableBuilder(
          column: $table.lastPrice,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$HoldingsTableOrderingComposer
    extends Composer<_$AppDatabase, $HoldingsTable> {
  $$HoldingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exchange => $composableBuilder(
      column: $table.exchange, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avgCost => $composableBuilder(
      column: $table.avgCost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get firstPurchaseDate => $composableBuilder(
      column: $table.firstPurchaseDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastPrice => $composableBuilder(
      column: $table.lastPrice, builder: (column) => ColumnOrderings(column));
}

class $$HoldingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HoldingsTable> {
  $$HoldingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get exchange =>
      $composableBuilder(column: $table.exchange, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get avgCost =>
      $composableBuilder(column: $table.avgCost, builder: (column) => column);

  GeneratedColumn<int> get firstPurchaseDate => $composableBuilder(
      column: $table.firstPurchaseDate, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get lastPrice =>
      $composableBuilder(column: $table.lastPrice, builder: (column) => column);
}

class $$HoldingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HoldingsTable,
    HoldingRow,
    $$HoldingsTableFilterComposer,
    $$HoldingsTableOrderingComposer,
    $$HoldingsTableAnnotationComposer,
    $$HoldingsTableCreateCompanionBuilder,
    $$HoldingsTableUpdateCompanionBuilder,
    (HoldingRow, BaseReferences<_$AppDatabase, $HoldingsTable, HoldingRow>),
    HoldingRow,
    PrefetchHooks Function()> {
  $$HoldingsTableTableManager(_$AppDatabase db, $HoldingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HoldingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HoldingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HoldingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> symbol = const Value.absent(),
            Value<String> exchange = const Value.absent(),
            Value<Decimal> quantity = const Value.absent(),
            Value<Decimal> avgCost = const Value.absent(),
            Value<int> firstPurchaseDate = const Value.absent(),
            Value<String> assetType = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<Decimal?> lastPrice = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HoldingsCompanion(
            id: id,
            vaultId: vaultId,
            symbol: symbol,
            exchange: exchange,
            quantity: quantity,
            avgCost: avgCost,
            firstPurchaseDate: firstPurchaseDate,
            assetType: assetType,
            currency: currency,
            lastPrice: lastPrice,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String symbol,
            Value<String> exchange = const Value.absent(),
            required Decimal quantity,
            required Decimal avgCost,
            required int firstPurchaseDate,
            Value<String> assetType = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<Decimal?> lastPrice = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HoldingsCompanion.insert(
            id: id,
            vaultId: vaultId,
            symbol: symbol,
            exchange: exchange,
            quantity: quantity,
            avgCost: avgCost,
            firstPurchaseDate: firstPurchaseDate,
            assetType: assetType,
            currency: currency,
            lastPrice: lastPrice,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HoldingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HoldingsTable,
    HoldingRow,
    $$HoldingsTableFilterComposer,
    $$HoldingsTableOrderingComposer,
    $$HoldingsTableAnnotationComposer,
    $$HoldingsTableCreateCompanionBuilder,
    $$HoldingsTableUpdateCompanionBuilder,
    (HoldingRow, BaseReferences<_$AppDatabase, $HoldingsTable, HoldingRow>),
    HoldingRow,
    PrefetchHooks Function()>;
typedef $$LiabilitiesTableCreateCompanionBuilder = LiabilitiesCompanion
    Function({
  required String id,
  required String vaultId,
  required String name,
  required String kind,
  required Decimal principal,
  required Decimal aprPct,
  Value<int?> termMonths,
  required int createdAt,
  Value<Decimal?> creditLimit,
  Value<String?> lender,
  Value<Decimal?> emiAmount,
  Value<int?> dueDay,
  Value<int?> instalmentsLeft,
  Value<int?> statementDay,
  Value<int> rowid,
});
typedef $$LiabilitiesTableUpdateCompanionBuilder = LiabilitiesCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> name,
  Value<String> kind,
  Value<Decimal> principal,
  Value<Decimal> aprPct,
  Value<int?> termMonths,
  Value<int> createdAt,
  Value<Decimal?> creditLimit,
  Value<String?> lender,
  Value<Decimal?> emiAmount,
  Value<int?> dueDay,
  Value<int?> instalmentsLeft,
  Value<int?> statementDay,
  Value<int> rowid,
});

class $$LiabilitiesTableFilterComposer
    extends Composer<_$AppDatabase, $LiabilitiesTable> {
  $$LiabilitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get principal =>
      $composableBuilder(
          column: $table.principal,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get aprPct =>
      $composableBuilder(
          column: $table.aprPct,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get termMonths => $composableBuilder(
      column: $table.termMonths, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get creditLimit =>
      $composableBuilder(
          column: $table.creditLimit,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get lender => $composableBuilder(
      column: $table.lender, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get emiAmount =>
      $composableBuilder(
          column: $table.emiAmount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get dueDay => $composableBuilder(
      column: $table.dueDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get instalmentsLeft => $composableBuilder(
      column: $table.instalmentsLeft,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get statementDay => $composableBuilder(
      column: $table.statementDay, builder: (column) => ColumnFilters(column));
}

class $$LiabilitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $LiabilitiesTable> {
  $$LiabilitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get principal => $composableBuilder(
      column: $table.principal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aprPct => $composableBuilder(
      column: $table.aprPct, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get termMonths => $composableBuilder(
      column: $table.termMonths, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lender => $composableBuilder(
      column: $table.lender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emiAmount => $composableBuilder(
      column: $table.emiAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dueDay => $composableBuilder(
      column: $table.dueDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get instalmentsLeft => $composableBuilder(
      column: $table.instalmentsLeft,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get statementDay => $composableBuilder(
      column: $table.statementDay,
      builder: (column) => ColumnOrderings(column));
}

class $$LiabilitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LiabilitiesTable> {
  $$LiabilitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get principal =>
      $composableBuilder(column: $table.principal, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get aprPct =>
      $composableBuilder(column: $table.aprPct, builder: (column) => column);

  GeneratedColumn<int> get termMonths => $composableBuilder(
      column: $table.termMonths, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get creditLimit =>
      $composableBuilder(
          column: $table.creditLimit, builder: (column) => column);

  GeneratedColumn<String> get lender =>
      $composableBuilder(column: $table.lender, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get emiAmount =>
      $composableBuilder(column: $table.emiAmount, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get instalmentsLeft => $composableBuilder(
      column: $table.instalmentsLeft, builder: (column) => column);

  GeneratedColumn<int> get statementDay => $composableBuilder(
      column: $table.statementDay, builder: (column) => column);
}

class $$LiabilitiesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LiabilitiesTable,
    LiabilityRow,
    $$LiabilitiesTableFilterComposer,
    $$LiabilitiesTableOrderingComposer,
    $$LiabilitiesTableAnnotationComposer,
    $$LiabilitiesTableCreateCompanionBuilder,
    $$LiabilitiesTableUpdateCompanionBuilder,
    (
      LiabilityRow,
      BaseReferences<_$AppDatabase, $LiabilitiesTable, LiabilityRow>
    ),
    LiabilityRow,
    PrefetchHooks Function()> {
  $$LiabilitiesTableTableManager(_$AppDatabase db, $LiabilitiesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LiabilitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LiabilitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LiabilitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<Decimal> principal = const Value.absent(),
            Value<Decimal> aprPct = const Value.absent(),
            Value<int?> termMonths = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<Decimal?> creditLimit = const Value.absent(),
            Value<String?> lender = const Value.absent(),
            Value<Decimal?> emiAmount = const Value.absent(),
            Value<int?> dueDay = const Value.absent(),
            Value<int?> instalmentsLeft = const Value.absent(),
            Value<int?> statementDay = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LiabilitiesCompanion(
            id: id,
            vaultId: vaultId,
            name: name,
            kind: kind,
            principal: principal,
            aprPct: aprPct,
            termMonths: termMonths,
            createdAt: createdAt,
            creditLimit: creditLimit,
            lender: lender,
            emiAmount: emiAmount,
            dueDay: dueDay,
            instalmentsLeft: instalmentsLeft,
            statementDay: statementDay,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String name,
            required String kind,
            required Decimal principal,
            required Decimal aprPct,
            Value<int?> termMonths = const Value.absent(),
            required int createdAt,
            Value<Decimal?> creditLimit = const Value.absent(),
            Value<String?> lender = const Value.absent(),
            Value<Decimal?> emiAmount = const Value.absent(),
            Value<int?> dueDay = const Value.absent(),
            Value<int?> instalmentsLeft = const Value.absent(),
            Value<int?> statementDay = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LiabilitiesCompanion.insert(
            id: id,
            vaultId: vaultId,
            name: name,
            kind: kind,
            principal: principal,
            aprPct: aprPct,
            termMonths: termMonths,
            createdAt: createdAt,
            creditLimit: creditLimit,
            lender: lender,
            emiAmount: emiAmount,
            dueDay: dueDay,
            instalmentsLeft: instalmentsLeft,
            statementDay: statementDay,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LiabilitiesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LiabilitiesTable,
    LiabilityRow,
    $$LiabilitiesTableFilterComposer,
    $$LiabilitiesTableOrderingComposer,
    $$LiabilitiesTableAnnotationComposer,
    $$LiabilitiesTableCreateCompanionBuilder,
    $$LiabilitiesTableUpdateCompanionBuilder,
    (
      LiabilityRow,
      BaseReferences<_$AppDatabase, $LiabilitiesTable, LiabilityRow>
    ),
    LiabilityRow,
    PrefetchHooks Function()>;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  required String id,
  required String vaultId,
  required String name,
  required String goalType,
  required Decimal targetAmount,
  required Decimal currentAmount,
  Value<int?> targetDate,
  Value<String?> notes,
  Value<bool> isAchieved,
  required int createdAt,
  Value<int> rowid,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> name,
  Value<String> goalType,
  Value<Decimal> targetAmount,
  Value<Decimal> currentAmount,
  Value<int?> targetDate,
  Value<String?> notes,
  Value<bool> isAchieved,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, GoalRow> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GoalContributionsTable, List<GoalContributionRow>>
      _goalContributionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.goalContributions,
              aliasName: $_aliasNameGenerator(
                  db.goals.id, db.goalContributions.goalId));

  $$GoalContributionsTableProcessedTableManager get goalContributionsRefs {
    final manager =
        $$GoalContributionsTableTableManager($_db, $_db.goalContributions)
            .filter((f) => f.goalId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_goalContributionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get targetAmount =>
      $composableBuilder(
          column: $table.targetAmount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get currentAmount =>
      $composableBuilder(
          column: $table.currentAmount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isAchieved => $composableBuilder(
      column: $table.isAchieved, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> goalContributionsRefs(
      Expression<bool> Function($$GoalContributionsTableFilterComposer f) f) {
    final $$GoalContributionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.goalContributions,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalContributionsTableFilterComposer(
              $db: $db,
              $table: $db.goalContributions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetAmount => $composableBuilder(
      column: $table.targetAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currentAmount => $composableBuilder(
      column: $table.currentAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isAchieved => $composableBuilder(
      column: $table.isAchieved, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get goalType =>
      $composableBuilder(column: $table.goalType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get targetAmount =>
      $composableBuilder(
          column: $table.targetAmount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get currentAmount =>
      $composableBuilder(
          column: $table.currentAmount, builder: (column) => column);

  GeneratedColumn<int> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isAchieved => $composableBuilder(
      column: $table.isAchieved, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> goalContributionsRefs<T extends Object>(
      Expression<T> Function($$GoalContributionsTableAnnotationComposer a) f) {
    final $$GoalContributionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.goalContributions,
            getReferencedColumn: (t) => t.goalId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$GoalContributionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.goalContributions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$GoalsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GoalsTable,
    GoalRow,
    $$GoalsTableFilterComposer,
    $$GoalsTableOrderingComposer,
    $$GoalsTableAnnotationComposer,
    $$GoalsTableCreateCompanionBuilder,
    $$GoalsTableUpdateCompanionBuilder,
    (GoalRow, $$GoalsTableReferences),
    GoalRow,
    PrefetchHooks Function({bool goalContributionsRefs})> {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> goalType = const Value.absent(),
            Value<Decimal> targetAmount = const Value.absent(),
            Value<Decimal> currentAmount = const Value.absent(),
            Value<int?> targetDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isAchieved = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalsCompanion(
            id: id,
            vaultId: vaultId,
            name: name,
            goalType: goalType,
            targetAmount: targetAmount,
            currentAmount: currentAmount,
            targetDate: targetDate,
            notes: notes,
            isAchieved: isAchieved,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String name,
            required String goalType,
            required Decimal targetAmount,
            required Decimal currentAmount,
            Value<int?> targetDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isAchieved = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalsCompanion.insert(
            id: id,
            vaultId: vaultId,
            name: name,
            goalType: goalType,
            targetAmount: targetAmount,
            currentAmount: currentAmount,
            targetDate: targetDate,
            notes: notes,
            isAchieved: isAchieved,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$GoalsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({goalContributionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (goalContributionsRefs) db.goalContributions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (goalContributionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$GoalsTableReferences
                            ._goalContributionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GoalsTableReferences(db, table, p0)
                                .goalContributionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.goalId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$GoalsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GoalsTable,
    GoalRow,
    $$GoalsTableFilterComposer,
    $$GoalsTableOrderingComposer,
    $$GoalsTableAnnotationComposer,
    $$GoalsTableCreateCompanionBuilder,
    $$GoalsTableUpdateCompanionBuilder,
    (GoalRow, $$GoalsTableReferences),
    GoalRow,
    PrefetchHooks Function({bool goalContributionsRefs})>;
typedef $$GoalContributionsTableCreateCompanionBuilder
    = GoalContributionsCompanion Function({
  required String id,
  required String goalId,
  required Decimal amount,
  Value<String?> note,
  required int contributedAt,
  Value<int> rowid,
});
typedef $$GoalContributionsTableUpdateCompanionBuilder
    = GoalContributionsCompanion Function({
  Value<String> id,
  Value<String> goalId,
  Value<Decimal> amount,
  Value<String?> note,
  Value<int> contributedAt,
  Value<int> rowid,
});

final class $$GoalContributionsTableReferences extends BaseReferences<
    _$AppDatabase, $GoalContributionsTable, GoalContributionRow> {
  $$GoalContributionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $GoalsTable _goalIdTable(_$AppDatabase db) => db.goals.createAlias(
      $_aliasNameGenerator(db.goalContributions.goalId, db.goals.id));

  $$GoalsTableProcessedTableManager? get goalId {
    if ($_item.goalId == null) return null;
    final manager = $$GoalsTableTableManager($_db, $_db.goals)
        .filter((f) => f.id($_item.goalId!));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$GoalContributionsTableFilterComposer
    extends Composer<_$AppDatabase, $GoalContributionsTable> {
  $$GoalContributionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get contributedAt => $composableBuilder(
      column: $table.contributedAt, builder: (column) => ColumnFilters(column));

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goals,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableFilterComposer(
              $db: $db,
              $table: $db.goals,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$GoalContributionsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalContributionsTable> {
  $$GoalContributionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get contributedAt => $composableBuilder(
      column: $table.contributedAt,
      builder: (column) => ColumnOrderings(column));

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goals,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableOrderingComposer(
              $db: $db,
              $table: $db.goals,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$GoalContributionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalContributionsTable> {
  $$GoalContributionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get contributedAt => $composableBuilder(
      column: $table.contributedAt, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.goals,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalsTableAnnotationComposer(
              $db: $db,
              $table: $db.goals,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$GoalContributionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GoalContributionsTable,
    GoalContributionRow,
    $$GoalContributionsTableFilterComposer,
    $$GoalContributionsTableOrderingComposer,
    $$GoalContributionsTableAnnotationComposer,
    $$GoalContributionsTableCreateCompanionBuilder,
    $$GoalContributionsTableUpdateCompanionBuilder,
    (GoalContributionRow, $$GoalContributionsTableReferences),
    GoalContributionRow,
    PrefetchHooks Function({bool goalId})> {
  $$GoalContributionsTableTableManager(
      _$AppDatabase db, $GoalContributionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalContributionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalContributionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalContributionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> goalId = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> contributedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalContributionsCompanion(
            id: id,
            goalId: goalId,
            amount: amount,
            note: note,
            contributedAt: contributedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String goalId,
            required Decimal amount,
            Value<String?> note = const Value.absent(),
            required int contributedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalContributionsCompanion.insert(
            id: id,
            goalId: goalId,
            amount: amount,
            note: note,
            contributedAt: contributedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$GoalContributionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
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
                if (goalId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.goalId,
                    referencedTable:
                        $$GoalContributionsTableReferences._goalIdTable(db),
                    referencedColumn:
                        $$GoalContributionsTableReferences._goalIdTable(db).id,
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

typedef $$GoalContributionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GoalContributionsTable,
    GoalContributionRow,
    $$GoalContributionsTableFilterComposer,
    $$GoalContributionsTableOrderingComposer,
    $$GoalContributionsTableAnnotationComposer,
    $$GoalContributionsTableCreateCompanionBuilder,
    $$GoalContributionsTableUpdateCompanionBuilder,
    (GoalContributionRow, $$GoalContributionsTableReferences),
    GoalContributionRow,
    PrefetchHooks Function({bool goalId})>;
typedef $$RecurringRulesTableCreateCompanionBuilder = RecurringRulesCompanion
    Function({
  required String id,
  required String vaultId,
  required Decimal amount,
  required String type,
  required String categoryId,
  Value<String?> merchant,
  Value<String?> note,
  Value<String?> accountId,
  required String frequency,
  required int nextRun,
  Value<bool> active,
  Value<int> rowid,
});
typedef $$RecurringRulesTableUpdateCompanionBuilder = RecurringRulesCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<Decimal> amount,
  Value<String> type,
  Value<String> categoryId,
  Value<String?> merchant,
  Value<String?> note,
  Value<String?> accountId,
  Value<String> frequency,
  Value<int> nextRun,
  Value<bool> active,
  Value<int> rowid,
});

final class $$RecurringRulesTableReferences extends BaseReferences<
    _$AppDatabase, $RecurringRulesTable, RecurringRuleRow> {
  $$RecurringRulesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias(
          $_aliasNameGenerator(db.recurringRules.categoryId, db.categories.id));

  $$CategoriesTableProcessedTableManager? get categoryId {
    if ($_item.categoryId == null) return null;
    final manager = $$CategoriesTableTableManager($_db, $_db.categories)
        .filter((f) => f.id($_item.categoryId!));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RecurringRulesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringRulesTable> {
  $$RecurringRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get merchant => $composableBuilder(
      column: $table.merchant, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextRun => $composableBuilder(
      column: $table.nextRun, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnFilters(column));

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableFilterComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RecurringRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringRulesTable> {
  $$RecurringRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get merchant => $composableBuilder(
      column: $table.merchant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextRun => $composableBuilder(
      column: $table.nextRun, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnOrderings(column));

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableOrderingComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RecurringRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringRulesTable> {
  $$RecurringRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<int> get nextRun =>
      $composableBuilder(column: $table.nextRun, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.categoryId,
        referencedTable: $db.categories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CategoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.categories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RecurringRulesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RecurringRulesTable,
    RecurringRuleRow,
    $$RecurringRulesTableFilterComposer,
    $$RecurringRulesTableOrderingComposer,
    $$RecurringRulesTableAnnotationComposer,
    $$RecurringRulesTableCreateCompanionBuilder,
    $$RecurringRulesTableUpdateCompanionBuilder,
    (RecurringRuleRow, $$RecurringRulesTableReferences),
    RecurringRuleRow,
    PrefetchHooks Function({bool categoryId})> {
  $$RecurringRulesTableTableManager(
      _$AppDatabase db, $RecurringRulesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<String?> merchant = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<int> nextRun = const Value.absent(),
            Value<bool> active = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringRulesCompanion(
            id: id,
            vaultId: vaultId,
            amount: amount,
            type: type,
            categoryId: categoryId,
            merchant: merchant,
            note: note,
            accountId: accountId,
            frequency: frequency,
            nextRun: nextRun,
            active: active,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required Decimal amount,
            required String type,
            required String categoryId,
            Value<String?> merchant = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            required String frequency,
            required int nextRun,
            Value<bool> active = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RecurringRulesCompanion.insert(
            id: id,
            vaultId: vaultId,
            amount: amount,
            type: type,
            categoryId: categoryId,
            merchant: merchant,
            note: note,
            accountId: accountId,
            frequency: frequency,
            nextRun: nextRun,
            active: active,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$RecurringRulesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                if (categoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.categoryId,
                    referencedTable:
                        $$RecurringRulesTableReferences._categoryIdTable(db),
                    referencedColumn:
                        $$RecurringRulesTableReferences._categoryIdTable(db).id,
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

typedef $$RecurringRulesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RecurringRulesTable,
    RecurringRuleRow,
    $$RecurringRulesTableFilterComposer,
    $$RecurringRulesTableOrderingComposer,
    $$RecurringRulesTableAnnotationComposer,
    $$RecurringRulesTableCreateCompanionBuilder,
    $$RecurringRulesTableUpdateCompanionBuilder,
    (RecurringRuleRow, $$RecurringRulesTableReferences),
    RecurringRuleRow,
    PrefetchHooks Function({bool categoryId})>;
typedef $$FxRatesTableCreateCompanionBuilder = FxRatesCompanion Function({
  Value<int> id,
  required String baseCurrency,
  required String quoteCurrency,
  required Decimal rate,
  required String source,
  required int fetchedAt,
});
typedef $$FxRatesTableUpdateCompanionBuilder = FxRatesCompanion Function({
  Value<int> id,
  Value<String> baseCurrency,
  Value<String> quoteCurrency,
  Value<Decimal> rate,
  Value<String> source,
  Value<int> fetchedAt,
});

class $$FxRatesTableFilterComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get rate =>
      $composableBuilder(
          column: $table.rate,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$FxRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rate => $composableBuilder(
      column: $table.rate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$FxRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FxRatesTable> {
  $$FxRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => column);

  GeneratedColumn<String> get quoteCurrency => $composableBuilder(
      column: $table.quoteCurrency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$FxRatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FxRatesTable,
    FxRateRow,
    $$FxRatesTableFilterComposer,
    $$FxRatesTableOrderingComposer,
    $$FxRatesTableAnnotationComposer,
    $$FxRatesTableCreateCompanionBuilder,
    $$FxRatesTableUpdateCompanionBuilder,
    (FxRateRow, BaseReferences<_$AppDatabase, $FxRatesTable, FxRateRow>),
    FxRateRow,
    PrefetchHooks Function()> {
  $$FxRatesTableTableManager(_$AppDatabase db, $FxRatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FxRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FxRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FxRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<String> quoteCurrency = const Value.absent(),
            Value<Decimal> rate = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
          }) =>
              FxRatesCompanion(
            id: id,
            baseCurrency: baseCurrency,
            quoteCurrency: quoteCurrency,
            rate: rate,
            source: source,
            fetchedAt: fetchedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String baseCurrency,
            required String quoteCurrency,
            required Decimal rate,
            required String source,
            required int fetchedAt,
          }) =>
              FxRatesCompanion.insert(
            id: id,
            baseCurrency: baseCurrency,
            quoteCurrency: quoteCurrency,
            rate: rate,
            source: source,
            fetchedAt: fetchedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FxRatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FxRatesTable,
    FxRateRow,
    $$FxRatesTableFilterComposer,
    $$FxRatesTableOrderingComposer,
    $$FxRatesTableAnnotationComposer,
    $$FxRatesTableCreateCompanionBuilder,
    $$FxRatesTableUpdateCompanionBuilder,
    (FxRateRow, BaseReferences<_$AppDatabase, $FxRatesTable, FxRateRow>),
    FxRateRow,
    PrefetchHooks Function()>;
typedef $$TransactionFingerprintsTableCreateCompanionBuilder
    = TransactionFingerprintsCompanion Function({
  required String vaultId,
  required String fingerprint,
  Value<int> rowid,
});
typedef $$TransactionFingerprintsTableUpdateCompanionBuilder
    = TransactionFingerprintsCompanion Function({
  Value<String> vaultId,
  Value<String> fingerprint,
  Value<int> rowid,
});

class $$TransactionFingerprintsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionFingerprintsTable> {
  $$TransactionFingerprintsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => ColumnFilters(column));
}

class $$TransactionFingerprintsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionFingerprintsTable> {
  $$TransactionFingerprintsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => ColumnOrderings(column));
}

class $$TransactionFingerprintsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionFingerprintsTable> {
  $$TransactionFingerprintsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => column);
}

class $$TransactionFingerprintsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionFingerprintsTable,
    TxnFingerprintRow,
    $$TransactionFingerprintsTableFilterComposer,
    $$TransactionFingerprintsTableOrderingComposer,
    $$TransactionFingerprintsTableAnnotationComposer,
    $$TransactionFingerprintsTableCreateCompanionBuilder,
    $$TransactionFingerprintsTableUpdateCompanionBuilder,
    (
      TxnFingerprintRow,
      BaseReferences<_$AppDatabase, $TransactionFingerprintsTable,
          TxnFingerprintRow>
    ),
    TxnFingerprintRow,
    PrefetchHooks Function()> {
  $$TransactionFingerprintsTableTableManager(
      _$AppDatabase db, $TransactionFingerprintsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionFingerprintsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionFingerprintsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionFingerprintsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> vaultId = const Value.absent(),
            Value<String> fingerprint = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionFingerprintsCompanion(
            vaultId: vaultId,
            fingerprint: fingerprint,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String vaultId,
            required String fingerprint,
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionFingerprintsCompanion.insert(
            vaultId: vaultId,
            fingerprint: fingerprint,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionFingerprintsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $TransactionFingerprintsTable,
        TxnFingerprintRow,
        $$TransactionFingerprintsTableFilterComposer,
        $$TransactionFingerprintsTableOrderingComposer,
        $$TransactionFingerprintsTableAnnotationComposer,
        $$TransactionFingerprintsTableCreateCompanionBuilder,
        $$TransactionFingerprintsTableUpdateCompanionBuilder,
        (
          TxnFingerprintRow,
          BaseReferences<_$AppDatabase, $TransactionFingerprintsTable,
              TxnFingerprintRow>
        ),
        TxnFingerprintRow,
        PrefetchHooks Function()>;
typedef $$InsurancesTableCreateCompanionBuilder = InsurancesCompanion Function({
  required String id,
  required String vaultId,
  required String name,
  required String type,
  Value<String?> provider,
  required Decimal coverAmount,
  required Decimal premium,
  Value<int?> renewalDate,
  required int createdAt,
  Value<int> rowid,
});
typedef $$InsurancesTableUpdateCompanionBuilder = InsurancesCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> name,
  Value<String> type,
  Value<String?> provider,
  Value<Decimal> coverAmount,
  Value<Decimal> premium,
  Value<int?> renewalDate,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$InsurancesTableFilterComposer
    extends Composer<_$AppDatabase, $InsurancesTable> {
  $$InsurancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get provider => $composableBuilder(
      column: $table.provider, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get coverAmount =>
      $composableBuilder(
          column: $table.coverAmount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get premium =>
      $composableBuilder(
          column: $table.premium,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get renewalDate => $composableBuilder(
      column: $table.renewalDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$InsurancesTableOrderingComposer
    extends Composer<_$AppDatabase, $InsurancesTable> {
  $$InsurancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get provider => $composableBuilder(
      column: $table.provider, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverAmount => $composableBuilder(
      column: $table.coverAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get premium => $composableBuilder(
      column: $table.premium, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get renewalDate => $composableBuilder(
      column: $table.renewalDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$InsurancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsurancesTable> {
  $$InsurancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get coverAmount =>
      $composableBuilder(
          column: $table.coverAmount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get premium =>
      $composableBuilder(column: $table.premium, builder: (column) => column);

  GeneratedColumn<int> get renewalDate => $composableBuilder(
      column: $table.renewalDate, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$InsurancesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InsurancesTable,
    InsuranceRow,
    $$InsurancesTableFilterComposer,
    $$InsurancesTableOrderingComposer,
    $$InsurancesTableAnnotationComposer,
    $$InsurancesTableCreateCompanionBuilder,
    $$InsurancesTableUpdateCompanionBuilder,
    (
      InsuranceRow,
      BaseReferences<_$AppDatabase, $InsurancesTable, InsuranceRow>
    ),
    InsuranceRow,
    PrefetchHooks Function()> {
  $$InsurancesTableTableManager(_$AppDatabase db, $InsurancesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsurancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsurancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsurancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> provider = const Value.absent(),
            Value<Decimal> coverAmount = const Value.absent(),
            Value<Decimal> premium = const Value.absent(),
            Value<int?> renewalDate = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InsurancesCompanion(
            id: id,
            vaultId: vaultId,
            name: name,
            type: type,
            provider: provider,
            coverAmount: coverAmount,
            premium: premium,
            renewalDate: renewalDate,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String name,
            required String type,
            Value<String?> provider = const Value.absent(),
            required Decimal coverAmount,
            required Decimal premium,
            Value<int?> renewalDate = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InsurancesCompanion.insert(
            id: id,
            vaultId: vaultId,
            name: name,
            type: type,
            provider: provider,
            coverAmount: coverAmount,
            premium: premium,
            renewalDate: renewalDate,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$InsurancesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InsurancesTable,
    InsuranceRow,
    $$InsurancesTableFilterComposer,
    $$InsurancesTableOrderingComposer,
    $$InsurancesTableAnnotationComposer,
    $$InsurancesTableCreateCompanionBuilder,
    $$InsurancesTableUpdateCompanionBuilder,
    (
      InsuranceRow,
      BaseReferences<_$AppDatabase, $InsurancesTable, InsuranceRow>
    ),
    InsuranceRow,
    PrefetchHooks Function()>;
typedef $$NetWorthSnapshotsTableCreateCompanionBuilder
    = NetWorthSnapshotsCompanion Function({
  required String id,
  required String vaultId,
  required int date,
  required Decimal netWorth,
  required Decimal cash,
  required Decimal investments,
  required Decimal liabilities,
  Value<int?> healthScore,
  Value<int?> healthTrackedWeight,
  Value<int> rowid,
});
typedef $$NetWorthSnapshotsTableUpdateCompanionBuilder
    = NetWorthSnapshotsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<int> date,
  Value<Decimal> netWorth,
  Value<Decimal> cash,
  Value<Decimal> investments,
  Value<Decimal> liabilities,
  Value<int?> healthScore,
  Value<int?> healthTrackedWeight,
  Value<int> rowid,
});

class $$NetWorthSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTable> {
  $$NetWorthSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get netWorth =>
      $composableBuilder(
          column: $table.netWorth,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get cash =>
      $composableBuilder(
          column: $table.cash,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get investments =>
      $composableBuilder(
          column: $table.investments,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get liabilities =>
      $composableBuilder(
          column: $table.liabilities,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get healthTrackedWeight => $composableBuilder(
      column: $table.healthTrackedWeight,
      builder: (column) => ColumnFilters(column));
}

class $$NetWorthSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTable> {
  $$NetWorthSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get netWorth => $composableBuilder(
      column: $table.netWorth, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cash => $composableBuilder(
      column: $table.cash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get investments => $composableBuilder(
      column: $table.investments, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get liabilities => $composableBuilder(
      column: $table.liabilities, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get healthTrackedWeight => $composableBuilder(
      column: $table.healthTrackedWeight,
      builder: (column) => ColumnOrderings(column));
}

class $$NetWorthSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NetWorthSnapshotsTable> {
  $$NetWorthSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get netWorth =>
      $composableBuilder(column: $table.netWorth, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get cash =>
      $composableBuilder(column: $table.cash, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get investments =>
      $composableBuilder(
          column: $table.investments, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get liabilities =>
      $composableBuilder(
          column: $table.liabilities, builder: (column) => column);

  GeneratedColumn<int> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => column);

  GeneratedColumn<int> get healthTrackedWeight => $composableBuilder(
      column: $table.healthTrackedWeight, builder: (column) => column);
}

class $$NetWorthSnapshotsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NetWorthSnapshotsTable,
    NetWorthSnapshotRow,
    $$NetWorthSnapshotsTableFilterComposer,
    $$NetWorthSnapshotsTableOrderingComposer,
    $$NetWorthSnapshotsTableAnnotationComposer,
    $$NetWorthSnapshotsTableCreateCompanionBuilder,
    $$NetWorthSnapshotsTableUpdateCompanionBuilder,
    (
      NetWorthSnapshotRow,
      BaseReferences<_$AppDatabase, $NetWorthSnapshotsTable,
          NetWorthSnapshotRow>
    ),
    NetWorthSnapshotRow,
    PrefetchHooks Function()> {
  $$NetWorthSnapshotsTableTableManager(
      _$AppDatabase db, $NetWorthSnapshotsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NetWorthSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NetWorthSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NetWorthSnapshotsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<int> date = const Value.absent(),
            Value<Decimal> netWorth = const Value.absent(),
            Value<Decimal> cash = const Value.absent(),
            Value<Decimal> investments = const Value.absent(),
            Value<Decimal> liabilities = const Value.absent(),
            Value<int?> healthScore = const Value.absent(),
            Value<int?> healthTrackedWeight = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NetWorthSnapshotsCompanion(
            id: id,
            vaultId: vaultId,
            date: date,
            netWorth: netWorth,
            cash: cash,
            investments: investments,
            liabilities: liabilities,
            healthScore: healthScore,
            healthTrackedWeight: healthTrackedWeight,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required int date,
            required Decimal netWorth,
            required Decimal cash,
            required Decimal investments,
            required Decimal liabilities,
            Value<int?> healthScore = const Value.absent(),
            Value<int?> healthTrackedWeight = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NetWorthSnapshotsCompanion.insert(
            id: id,
            vaultId: vaultId,
            date: date,
            netWorth: netWorth,
            cash: cash,
            investments: investments,
            liabilities: liabilities,
            healthScore: healthScore,
            healthTrackedWeight: healthTrackedWeight,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NetWorthSnapshotsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NetWorthSnapshotsTable,
    NetWorthSnapshotRow,
    $$NetWorthSnapshotsTableFilterComposer,
    $$NetWorthSnapshotsTableOrderingComposer,
    $$NetWorthSnapshotsTableAnnotationComposer,
    $$NetWorthSnapshotsTableCreateCompanionBuilder,
    $$NetWorthSnapshotsTableUpdateCompanionBuilder,
    (
      NetWorthSnapshotRow,
      BaseReferences<_$AppDatabase, $NetWorthSnapshotsTable,
          NetWorthSnapshotRow>
    ),
    NetWorthSnapshotRow,
    PrefetchHooks Function()>;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String vaultId,
  required String name,
  required String type,
  Value<String> subtype,
  Value<String> currency,
  Value<Decimal> openingBalance,
  Value<bool> archived,
  required int createdAt,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> name,
  Value<String> type,
  Value<String> subtype,
  Value<String> currency,
  Value<Decimal> openingBalance,
  Value<bool> archived,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, AccountRow> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PostingsTable, List<PostingRow>>
      _postingsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.postings,
              aliasName:
                  $_aliasNameGenerator(db.accounts.id, db.postings.accountId));

  $$PostingsTableProcessedTableManager get postingsRefs {
    final manager = $$PostingsTableTableManager($_db, $_db.postings)
        .filter((f) => f.accountId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_postingsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$TradesTable, List<TradeRow>> _tradesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.trades,
          aliasName: $_aliasNameGenerator(db.accounts.id, db.trades.accountId));

  $$TradesTableProcessedTableManager get tradesRefs {
    final manager = $$TradesTableTableManager($_db, $_db.trades)
        .filter((f) => f.accountId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_tradesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subtype => $composableBuilder(
      column: $table.subtype, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get openingBalance =>
      $composableBuilder(
          column: $table.openingBalance,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> postingsRefs(
      Expression<bool> Function($$PostingsTableFilterComposer f) f) {
    final $$PostingsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.postings,
        getReferencedColumn: (t) => t.accountId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PostingsTableFilterComposer(
              $db: $db,
              $table: $db.postings,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> tradesRefs(
      Expression<bool> Function($$TradesTableFilterComposer f) f) {
    final $$TradesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.trades,
        getReferencedColumn: (t) => t.accountId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TradesTableFilterComposer(
              $db: $db,
              $table: $db.trades,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subtype => $composableBuilder(
      column: $table.subtype, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get openingBalance => $composableBuilder(
      column: $table.openingBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get subtype =>
      $composableBuilder(column: $table.subtype, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get openingBalance =>
      $composableBuilder(
          column: $table.openingBalance, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> postingsRefs<T extends Object>(
      Expression<T> Function($$PostingsTableAnnotationComposer a) f) {
    final $$PostingsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.postings,
        getReferencedColumn: (t) => t.accountId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PostingsTableAnnotationComposer(
              $db: $db,
              $table: $db.postings,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> tradesRefs<T extends Object>(
      Expression<T> Function($$TradesTableAnnotationComposer a) f) {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.trades,
        getReferencedColumn: (t) => t.accountId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TradesTableAnnotationComposer(
              $db: $db,
              $table: $db.trades,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AccountsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AccountsTable,
    AccountRow,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (AccountRow, $$AccountsTableReferences),
    AccountRow,
    PrefetchHooks Function({bool postingsRefs, bool tradesRefs})> {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> subtype = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<Decimal> openingBalance = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AccountsCompanion(
            id: id,
            vaultId: vaultId,
            name: name,
            type: type,
            subtype: subtype,
            currency: currency,
            openingBalance: openingBalance,
            archived: archived,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String name,
            required String type,
            Value<String> subtype = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<Decimal> openingBalance = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AccountsCompanion.insert(
            id: id,
            vaultId: vaultId,
            name: name,
            type: type,
            subtype: subtype,
            currency: currency,
            openingBalance: openingBalance,
            archived: archived,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$AccountsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({postingsRefs = false, tradesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (postingsRefs) db.postings,
                if (tradesRefs) db.trades
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (postingsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$AccountsTableReferences._postingsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AccountsTableReferences(db, table, p0)
                                .postingsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.accountId == item.id),
                        typedResults: items),
                  if (tradesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$AccountsTableReferences._tradesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AccountsTableReferences(db, table, p0).tradesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.accountId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$AccountsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AccountsTable,
    AccountRow,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (AccountRow, $$AccountsTableReferences),
    AccountRow,
    PrefetchHooks Function({bool postingsRefs, bool tradesRefs})>;
typedef $$PostingsTableCreateCompanionBuilder = PostingsCompanion Function({
  required String id,
  required String vaultId,
  required String entryId,
  required String accountId,
  required Decimal amount,
  Value<int> rowid,
});
typedef $$PostingsTableUpdateCompanionBuilder = PostingsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> entryId,
  Value<String> accountId,
  Value<Decimal> amount,
  Value<int> rowid,
});

final class $$PostingsTableReferences
    extends BaseReferences<_$AppDatabase, $PostingsTable, PostingRow> {
  $$PostingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TransactionsTable _entryIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
          $_aliasNameGenerator(db.postings.entryId, db.transactions.id));

  $$TransactionsTableProcessedTableManager? get entryId {
    if ($_item.entryId == null) return null;
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.id($_item.entryId!));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $AccountsTable _accountIdTable(_$AppDatabase db) => db.accounts
      .createAlias($_aliasNameGenerator(db.postings.accountId, db.accounts.id));

  $$AccountsTableProcessedTableManager? get accountId {
    if ($_item.accountId == null) return null;
    final manager = $$AccountsTableTableManager($_db, $_db.accounts)
        .filter((f) => f.id($_item.accountId!));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PostingsTableFilterComposer
    extends Composer<_$AppDatabase, $PostingsTable> {
  $$PostingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  $$TransactionsTableFilterComposer get entryId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.accountId,
        referencedTable: $db.accounts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AccountsTableFilterComposer(
              $db: $db,
              $table: $db.accounts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PostingsTableOrderingComposer
    extends Composer<_$AppDatabase, $PostingsTable> {
  $$PostingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  $$TransactionsTableOrderingComposer get entryId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableOrderingComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.accountId,
        referencedTable: $db.accounts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AccountsTableOrderingComposer(
              $db: $db,
              $table: $db.accounts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PostingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PostingsTable> {
  $$PostingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$TransactionsTableAnnotationComposer get entryId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.entryId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.accountId,
        referencedTable: $db.accounts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AccountsTableAnnotationComposer(
              $db: $db,
              $table: $db.accounts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PostingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PostingsTable,
    PostingRow,
    $$PostingsTableFilterComposer,
    $$PostingsTableOrderingComposer,
    $$PostingsTableAnnotationComposer,
    $$PostingsTableCreateCompanionBuilder,
    $$PostingsTableUpdateCompanionBuilder,
    (PostingRow, $$PostingsTableReferences),
    PostingRow,
    PrefetchHooks Function({bool entryId, bool accountId})> {
  $$PostingsTableTableManager(_$AppDatabase db, $PostingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PostingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PostingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PostingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> entryId = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PostingsCompanion(
            id: id,
            vaultId: vaultId,
            entryId: entryId,
            accountId: accountId,
            amount: amount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String entryId,
            required String accountId,
            required Decimal amount,
            Value<int> rowid = const Value.absent(),
          }) =>
              PostingsCompanion.insert(
            id: id,
            vaultId: vaultId,
            entryId: entryId,
            accountId: accountId,
            amount: amount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$PostingsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({entryId = false, accountId = false}) {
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
                if (entryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.entryId,
                    referencedTable:
                        $$PostingsTableReferences._entryIdTable(db),
                    referencedColumn:
                        $$PostingsTableReferences._entryIdTable(db).id,
                  ) as T;
                }
                if (accountId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.accountId,
                    referencedTable:
                        $$PostingsTableReferences._accountIdTable(db),
                    referencedColumn:
                        $$PostingsTableReferences._accountIdTable(db).id,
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

typedef $$PostingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PostingsTable,
    PostingRow,
    $$PostingsTableFilterComposer,
    $$PostingsTableOrderingComposer,
    $$PostingsTableAnnotationComposer,
    $$PostingsTableCreateCompanionBuilder,
    $$PostingsTableUpdateCompanionBuilder,
    (PostingRow, $$PostingsTableReferences),
    PostingRow,
    PrefetchHooks Function({bool entryId, bool accountId})>;
typedef $$PendingCapturesTableCreateCompanionBuilder = PendingCapturesCompanion
    Function({
  required String id,
  required String vaultId,
  required Decimal amount,
  required String type,
  Value<String?> merchant,
  required int occurredAt,
  required String source,
  Value<bool> uncategorized,
  required String fingerprint,
  required int capturedAt,
  Value<String> status,
  Value<int?> confidence,
  Value<String?> reasonCodes,
  Value<String?> accountId,
  Value<String?> categoryId,
  Value<String?> utr,
  Value<String?> accountLast4,
  Value<Decimal?> availableBalance,
  Value<String?> instrument,
  Value<String?> kind,
  Value<String?> profileId,
  Value<Decimal?> finalAmount,
  Value<int?> decidedAt,
  Value<String?> postedTxnId,
  Value<int> rowid,
});
typedef $$PendingCapturesTableUpdateCompanionBuilder = PendingCapturesCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<Decimal> amount,
  Value<String> type,
  Value<String?> merchant,
  Value<int> occurredAt,
  Value<String> source,
  Value<bool> uncategorized,
  Value<String> fingerprint,
  Value<int> capturedAt,
  Value<String> status,
  Value<int?> confidence,
  Value<String?> reasonCodes,
  Value<String?> accountId,
  Value<String?> categoryId,
  Value<String?> utr,
  Value<String?> accountLast4,
  Value<Decimal?> availableBalance,
  Value<String?> instrument,
  Value<String?> kind,
  Value<String?> profileId,
  Value<Decimal?> finalAmount,
  Value<int?> decidedAt,
  Value<String?> postedTxnId,
  Value<int> rowid,
});

class $$PendingCapturesTableFilterComposer
    extends Composer<_$AppDatabase, $PendingCapturesTable> {
  $$PendingCapturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get merchant => $composableBuilder(
      column: $table.merchant, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get uncategorized => $composableBuilder(
      column: $table.uncategorized, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reasonCodes => $composableBuilder(
      column: $table.reasonCodes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get utr => $composableBuilder(
      column: $table.utr, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String>
      get availableBalance => $composableBuilder(
          column: $table.availableBalance,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get instrument => $composableBuilder(
      column: $table.instrument, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileId => $composableBuilder(
      column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get finalAmount =>
      $composableBuilder(
          column: $table.finalAmount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get decidedAt => $composableBuilder(
      column: $table.decidedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get postedTxnId => $composableBuilder(
      column: $table.postedTxnId, builder: (column) => ColumnFilters(column));
}

class $$PendingCapturesTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingCapturesTable> {
  $$PendingCapturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get merchant => $composableBuilder(
      column: $table.merchant, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get uncategorized => $composableBuilder(
      column: $table.uncategorized,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reasonCodes => $composableBuilder(
      column: $table.reasonCodes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get utr => $composableBuilder(
      column: $table.utr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get availableBalance => $composableBuilder(
      column: $table.availableBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get instrument => $composableBuilder(
      column: $table.instrument, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileId => $composableBuilder(
      column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get finalAmount => $composableBuilder(
      column: $table.finalAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get decidedAt => $composableBuilder(
      column: $table.decidedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get postedTxnId => $composableBuilder(
      column: $table.postedTxnId, builder: (column) => ColumnOrderings(column));
}

class $$PendingCapturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingCapturesTable> {
  $$PendingCapturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get uncategorized => $composableBuilder(
      column: $table.uncategorized, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
      column: $table.fingerprint, builder: (column) => column);

  GeneratedColumn<int> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => column);

  GeneratedColumn<String> get reasonCodes => $composableBuilder(
      column: $table.reasonCodes, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get utr =>
      $composableBuilder(column: $table.utr, builder: (column) => column);

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get availableBalance =>
      $composableBuilder(
          column: $table.availableBalance, builder: (column) => column);

  GeneratedColumn<String> get instrument => $composableBuilder(
      column: $table.instrument, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get finalAmount =>
      $composableBuilder(
          column: $table.finalAmount, builder: (column) => column);

  GeneratedColumn<int> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  GeneratedColumn<String> get postedTxnId => $composableBuilder(
      column: $table.postedTxnId, builder: (column) => column);
}

class $$PendingCapturesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PendingCapturesTable,
    PendingCaptureRow,
    $$PendingCapturesTableFilterComposer,
    $$PendingCapturesTableOrderingComposer,
    $$PendingCapturesTableAnnotationComposer,
    $$PendingCapturesTableCreateCompanionBuilder,
    $$PendingCapturesTableUpdateCompanionBuilder,
    (
      PendingCaptureRow,
      BaseReferences<_$AppDatabase, $PendingCapturesTable, PendingCaptureRow>
    ),
    PendingCaptureRow,
    PrefetchHooks Function()> {
  $$PendingCapturesTableTableManager(
      _$AppDatabase db, $PendingCapturesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingCapturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingCapturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingCapturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> merchant = const Value.absent(),
            Value<int> occurredAt = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<bool> uncategorized = const Value.absent(),
            Value<String> fingerprint = const Value.absent(),
            Value<int> capturedAt = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> confidence = const Value.absent(),
            Value<String?> reasonCodes = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> utr = const Value.absent(),
            Value<String?> accountLast4 = const Value.absent(),
            Value<Decimal?> availableBalance = const Value.absent(),
            Value<String?> instrument = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<String?> profileId = const Value.absent(),
            Value<Decimal?> finalAmount = const Value.absent(),
            Value<int?> decidedAt = const Value.absent(),
            Value<String?> postedTxnId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingCapturesCompanion(
            id: id,
            vaultId: vaultId,
            amount: amount,
            type: type,
            merchant: merchant,
            occurredAt: occurredAt,
            source: source,
            uncategorized: uncategorized,
            fingerprint: fingerprint,
            capturedAt: capturedAt,
            status: status,
            confidence: confidence,
            reasonCodes: reasonCodes,
            accountId: accountId,
            categoryId: categoryId,
            utr: utr,
            accountLast4: accountLast4,
            availableBalance: availableBalance,
            instrument: instrument,
            kind: kind,
            profileId: profileId,
            finalAmount: finalAmount,
            decidedAt: decidedAt,
            postedTxnId: postedTxnId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required Decimal amount,
            required String type,
            Value<String?> merchant = const Value.absent(),
            required int occurredAt,
            required String source,
            Value<bool> uncategorized = const Value.absent(),
            required String fingerprint,
            required int capturedAt,
            Value<String> status = const Value.absent(),
            Value<int?> confidence = const Value.absent(),
            Value<String?> reasonCodes = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String?> categoryId = const Value.absent(),
            Value<String?> utr = const Value.absent(),
            Value<String?> accountLast4 = const Value.absent(),
            Value<Decimal?> availableBalance = const Value.absent(),
            Value<String?> instrument = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<String?> profileId = const Value.absent(),
            Value<Decimal?> finalAmount = const Value.absent(),
            Value<int?> decidedAt = const Value.absent(),
            Value<String?> postedTxnId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PendingCapturesCompanion.insert(
            id: id,
            vaultId: vaultId,
            amount: amount,
            type: type,
            merchant: merchant,
            occurredAt: occurredAt,
            source: source,
            uncategorized: uncategorized,
            fingerprint: fingerprint,
            capturedAt: capturedAt,
            status: status,
            confidence: confidence,
            reasonCodes: reasonCodes,
            accountId: accountId,
            categoryId: categoryId,
            utr: utr,
            accountLast4: accountLast4,
            availableBalance: availableBalance,
            instrument: instrument,
            kind: kind,
            profileId: profileId,
            finalAmount: finalAmount,
            decidedAt: decidedAt,
            postedTxnId: postedTxnId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PendingCapturesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PendingCapturesTable,
    PendingCaptureRow,
    $$PendingCapturesTableFilterComposer,
    $$PendingCapturesTableOrderingComposer,
    $$PendingCapturesTableAnnotationComposer,
    $$PendingCapturesTableCreateCompanionBuilder,
    $$PendingCapturesTableUpdateCompanionBuilder,
    (
      PendingCaptureRow,
      BaseReferences<_$AppDatabase, $PendingCapturesTable, PendingCaptureRow>
    ),
    PendingCaptureRow,
    PrefetchHooks Function()>;
typedef $$CaptureAccountLinksTableCreateCompanionBuilder
    = CaptureAccountLinksCompanion Function({
  required String id,
  required String vaultId,
  Value<String> profileId,
  required String last4,
  required String instrument,
  required String accountId,
  required int createdAt,
  Value<int> rowid,
});
typedef $$CaptureAccountLinksTableUpdateCompanionBuilder
    = CaptureAccountLinksCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> profileId,
  Value<String> last4,
  Value<String> instrument,
  Value<String> accountId,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$CaptureAccountLinksTableFilterComposer
    extends Composer<_$AppDatabase, $CaptureAccountLinksTable> {
  $$CaptureAccountLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get profileId => $composableBuilder(
      column: $table.profileId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get last4 => $composableBuilder(
      column: $table.last4, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get instrument => $composableBuilder(
      column: $table.instrument, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CaptureAccountLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $CaptureAccountLinksTable> {
  $$CaptureAccountLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get profileId => $composableBuilder(
      column: $table.profileId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get last4 => $composableBuilder(
      column: $table.last4, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get instrument => $composableBuilder(
      column: $table.instrument, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CaptureAccountLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CaptureAccountLinksTable> {
  $$CaptureAccountLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get last4 =>
      $composableBuilder(column: $table.last4, builder: (column) => column);

  GeneratedColumn<String> get instrument => $composableBuilder(
      column: $table.instrument, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CaptureAccountLinksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CaptureAccountLinksTable,
    CaptureAccountLinkRow,
    $$CaptureAccountLinksTableFilterComposer,
    $$CaptureAccountLinksTableOrderingComposer,
    $$CaptureAccountLinksTableAnnotationComposer,
    $$CaptureAccountLinksTableCreateCompanionBuilder,
    $$CaptureAccountLinksTableUpdateCompanionBuilder,
    (
      CaptureAccountLinkRow,
      BaseReferences<_$AppDatabase, $CaptureAccountLinksTable,
          CaptureAccountLinkRow>
    ),
    CaptureAccountLinkRow,
    PrefetchHooks Function()> {
  $$CaptureAccountLinksTableTableManager(
      _$AppDatabase db, $CaptureAccountLinksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CaptureAccountLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CaptureAccountLinksTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CaptureAccountLinksTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> profileId = const Value.absent(),
            Value<String> last4 = const Value.absent(),
            Value<String> instrument = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CaptureAccountLinksCompanion(
            id: id,
            vaultId: vaultId,
            profileId: profileId,
            last4: last4,
            instrument: instrument,
            accountId: accountId,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            Value<String> profileId = const Value.absent(),
            required String last4,
            required String instrument,
            required String accountId,
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CaptureAccountLinksCompanion.insert(
            id: id,
            vaultId: vaultId,
            profileId: profileId,
            last4: last4,
            instrument: instrument,
            accountId: accountId,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CaptureAccountLinksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CaptureAccountLinksTable,
    CaptureAccountLinkRow,
    $$CaptureAccountLinksTableFilterComposer,
    $$CaptureAccountLinksTableOrderingComposer,
    $$CaptureAccountLinksTableAnnotationComposer,
    $$CaptureAccountLinksTableCreateCompanionBuilder,
    $$CaptureAccountLinksTableUpdateCompanionBuilder,
    (
      CaptureAccountLinkRow,
      BaseReferences<_$AppDatabase, $CaptureAccountLinksTable,
          CaptureAccountLinkRow>
    ),
    CaptureAccountLinkRow,
    PrefetchHooks Function()>;
typedef $$InstrumentsTableCreateCompanionBuilder = InstrumentsCompanion
    Function({
  required String id,
  required String vaultId,
  required String kind,
  required String name,
  Value<String?> symbol,
  Value<String?> isin,
  Value<String?> exchange,
  Value<String?> amcName,
  Value<String?> schemeCode,
  Value<String?> sectorCode,
  Value<String?> industryCode,
  Value<String?> marketCapBand,
  Value<String?> sectorOverride,
  Value<String?> industryOverride,
  Value<String> currency,
  Value<String?> benchmarkIndexCode,
  required int createdAt,
  Value<int> rowid,
});
typedef $$InstrumentsTableUpdateCompanionBuilder = InstrumentsCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> kind,
  Value<String> name,
  Value<String?> symbol,
  Value<String?> isin,
  Value<String?> exchange,
  Value<String?> amcName,
  Value<String?> schemeCode,
  Value<String?> sectorCode,
  Value<String?> industryCode,
  Value<String?> marketCapBand,
  Value<String?> sectorOverride,
  Value<String?> industryOverride,
  Value<String> currency,
  Value<String?> benchmarkIndexCode,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$InstrumentsTableReferences
    extends BaseReferences<_$AppDatabase, $InstrumentsTable, InstrumentRow> {
  $$InstrumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TradesTable, List<TradeRow>> _tradesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.trades,
          aliasName:
              $_aliasNameGenerator(db.instruments.id, db.trades.instrumentId));

  $$TradesTableProcessedTableManager get tradesRefs {
    final manager = $$TradesTableTableManager($_db, $_db.trades)
        .filter((f) => f.instrumentId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_tradesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$InstrumentPricesTable, List<InstrumentPriceRow>>
      _instrumentPricesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.instrumentPrices,
              aliasName: $_aliasNameGenerator(
                  db.instruments.id, db.instrumentPrices.instrumentId));

  $$InstrumentPricesTableProcessedTableManager get instrumentPricesRefs {
    final manager =
        $$InstrumentPricesTableTableManager($_db, $_db.instrumentPrices)
            .filter((f) => f.instrumentId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_instrumentPricesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DividendsTable, List<DividendRow>>
      _dividendsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.dividends,
              aliasName: $_aliasNameGenerator(
                  db.instruments.id, db.dividends.instrumentId));

  $$DividendsTableProcessedTableManager get dividendsRefs {
    final manager = $$DividendsTableTableManager($_db, $_db.dividends)
        .filter((f) => f.instrumentId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_dividendsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SipPlansTable, List<SipPlanRow>>
      _sipPlansRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.sipPlans,
              aliasName: $_aliasNameGenerator(
                  db.instruments.id, db.sipPlans.instrumentId));

  $$SipPlansTableProcessedTableManager get sipPlansRefs {
    final manager = $$SipPlansTableTableManager($_db, $_db.sipPlans)
        .filter((f) => f.instrumentId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_sipPlansRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$InstrumentsTableFilterComposer
    extends Composer<_$AppDatabase, $InstrumentsTable> {
  $$InstrumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get isin => $composableBuilder(
      column: $table.isin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exchange => $composableBuilder(
      column: $table.exchange, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get amcName => $composableBuilder(
      column: $table.amcName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get schemeCode => $composableBuilder(
      column: $table.schemeCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sectorCode => $composableBuilder(
      column: $table.sectorCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get industryCode => $composableBuilder(
      column: $table.industryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get marketCapBand => $composableBuilder(
      column: $table.marketCapBand, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sectorOverride => $composableBuilder(
      column: $table.sectorOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get industryOverride => $composableBuilder(
      column: $table.industryOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get benchmarkIndexCode => $composableBuilder(
      column: $table.benchmarkIndexCode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> tradesRefs(
      Expression<bool> Function($$TradesTableFilterComposer f) f) {
    final $$TradesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.trades,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TradesTableFilterComposer(
              $db: $db,
              $table: $db.trades,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> instrumentPricesRefs(
      Expression<bool> Function($$InstrumentPricesTableFilterComposer f) f) {
    final $$InstrumentPricesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.instrumentPrices,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentPricesTableFilterComposer(
              $db: $db,
              $table: $db.instrumentPrices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> dividendsRefs(
      Expression<bool> Function($$DividendsTableFilterComposer f) f) {
    final $$DividendsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dividends,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DividendsTableFilterComposer(
              $db: $db,
              $table: $db.dividends,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> sipPlansRefs(
      Expression<bool> Function($$SipPlansTableFilterComposer f) f) {
    final $$SipPlansTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sipPlans,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SipPlansTableFilterComposer(
              $db: $db,
              $table: $db.sipPlans,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$InstrumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InstrumentsTable> {
  $$InstrumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get symbol => $composableBuilder(
      column: $table.symbol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get isin => $composableBuilder(
      column: $table.isin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exchange => $composableBuilder(
      column: $table.exchange, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amcName => $composableBuilder(
      column: $table.amcName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get schemeCode => $composableBuilder(
      column: $table.schemeCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sectorCode => $composableBuilder(
      column: $table.sectorCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get industryCode => $composableBuilder(
      column: $table.industryCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get marketCapBand => $composableBuilder(
      column: $table.marketCapBand,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sectorOverride => $composableBuilder(
      column: $table.sectorOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get industryOverride => $composableBuilder(
      column: $table.industryOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get benchmarkIndexCode => $composableBuilder(
      column: $table.benchmarkIndexCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$InstrumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstrumentsTable> {
  $$InstrumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get isin =>
      $composableBuilder(column: $table.isin, builder: (column) => column);

  GeneratedColumn<String> get exchange =>
      $composableBuilder(column: $table.exchange, builder: (column) => column);

  GeneratedColumn<String> get amcName =>
      $composableBuilder(column: $table.amcName, builder: (column) => column);

  GeneratedColumn<String> get schemeCode => $composableBuilder(
      column: $table.schemeCode, builder: (column) => column);

  GeneratedColumn<String> get sectorCode => $composableBuilder(
      column: $table.sectorCode, builder: (column) => column);

  GeneratedColumn<String> get industryCode => $composableBuilder(
      column: $table.industryCode, builder: (column) => column);

  GeneratedColumn<String> get marketCapBand => $composableBuilder(
      column: $table.marketCapBand, builder: (column) => column);

  GeneratedColumn<String> get sectorOverride => $composableBuilder(
      column: $table.sectorOverride, builder: (column) => column);

  GeneratedColumn<String> get industryOverride => $composableBuilder(
      column: $table.industryOverride, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get benchmarkIndexCode => $composableBuilder(
      column: $table.benchmarkIndexCode, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> tradesRefs<T extends Object>(
      Expression<T> Function($$TradesTableAnnotationComposer a) f) {
    final $$TradesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.trades,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TradesTableAnnotationComposer(
              $db: $db,
              $table: $db.trades,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> instrumentPricesRefs<T extends Object>(
      Expression<T> Function($$InstrumentPricesTableAnnotationComposer a) f) {
    final $$InstrumentPricesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.instrumentPrices,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentPricesTableAnnotationComposer(
              $db: $db,
              $table: $db.instrumentPrices,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> dividendsRefs<T extends Object>(
      Expression<T> Function($$DividendsTableAnnotationComposer a) f) {
    final $$DividendsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.dividends,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DividendsTableAnnotationComposer(
              $db: $db,
              $table: $db.dividends,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> sipPlansRefs<T extends Object>(
      Expression<T> Function($$SipPlansTableAnnotationComposer a) f) {
    final $$SipPlansTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sipPlans,
        getReferencedColumn: (t) => t.instrumentId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SipPlansTableAnnotationComposer(
              $db: $db,
              $table: $db.sipPlans,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$InstrumentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InstrumentsTable,
    InstrumentRow,
    $$InstrumentsTableFilterComposer,
    $$InstrumentsTableOrderingComposer,
    $$InstrumentsTableAnnotationComposer,
    $$InstrumentsTableCreateCompanionBuilder,
    $$InstrumentsTableUpdateCompanionBuilder,
    (InstrumentRow, $$InstrumentsTableReferences),
    InstrumentRow,
    PrefetchHooks Function(
        {bool tradesRefs,
        bool instrumentPricesRefs,
        bool dividendsRefs,
        bool sipPlansRefs})> {
  $$InstrumentsTableTableManager(_$AppDatabase db, $InstrumentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstrumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstrumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstrumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> symbol = const Value.absent(),
            Value<String?> isin = const Value.absent(),
            Value<String?> exchange = const Value.absent(),
            Value<String?> amcName = const Value.absent(),
            Value<String?> schemeCode = const Value.absent(),
            Value<String?> sectorCode = const Value.absent(),
            Value<String?> industryCode = const Value.absent(),
            Value<String?> marketCapBand = const Value.absent(),
            Value<String?> sectorOverride = const Value.absent(),
            Value<String?> industryOverride = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> benchmarkIndexCode = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InstrumentsCompanion(
            id: id,
            vaultId: vaultId,
            kind: kind,
            name: name,
            symbol: symbol,
            isin: isin,
            exchange: exchange,
            amcName: amcName,
            schemeCode: schemeCode,
            sectorCode: sectorCode,
            industryCode: industryCode,
            marketCapBand: marketCapBand,
            sectorOverride: sectorOverride,
            industryOverride: industryOverride,
            currency: currency,
            benchmarkIndexCode: benchmarkIndexCode,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String kind,
            required String name,
            Value<String?> symbol = const Value.absent(),
            Value<String?> isin = const Value.absent(),
            Value<String?> exchange = const Value.absent(),
            Value<String?> amcName = const Value.absent(),
            Value<String?> schemeCode = const Value.absent(),
            Value<String?> sectorCode = const Value.absent(),
            Value<String?> industryCode = const Value.absent(),
            Value<String?> marketCapBand = const Value.absent(),
            Value<String?> sectorOverride = const Value.absent(),
            Value<String?> industryOverride = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> benchmarkIndexCode = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InstrumentsCompanion.insert(
            id: id,
            vaultId: vaultId,
            kind: kind,
            name: name,
            symbol: symbol,
            isin: isin,
            exchange: exchange,
            amcName: amcName,
            schemeCode: schemeCode,
            sectorCode: sectorCode,
            industryCode: industryCode,
            marketCapBand: marketCapBand,
            sectorOverride: sectorOverride,
            industryOverride: industryOverride,
            currency: currency,
            benchmarkIndexCode: benchmarkIndexCode,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$InstrumentsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {tradesRefs = false,
              instrumentPricesRefs = false,
              dividendsRefs = false,
              sipPlansRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (tradesRefs) db.trades,
                if (instrumentPricesRefs) db.instrumentPrices,
                if (dividendsRefs) db.dividends,
                if (sipPlansRefs) db.sipPlans
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tradesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$InstrumentsTableReferences._tradesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InstrumentsTableReferences(db, table, p0)
                                .tradesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.instrumentId == item.id),
                        typedResults: items),
                  if (instrumentPricesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$InstrumentsTableReferences
                            ._instrumentPricesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InstrumentsTableReferences(db, table, p0)
                                .instrumentPricesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.instrumentId == item.id),
                        typedResults: items),
                  if (dividendsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$InstrumentsTableReferences
                            ._dividendsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InstrumentsTableReferences(db, table, p0)
                                .dividendsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.instrumentId == item.id),
                        typedResults: items),
                  if (sipPlansRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$InstrumentsTableReferences._sipPlansRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$InstrumentsTableReferences(db, table, p0)
                                .sipPlansRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.instrumentId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$InstrumentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InstrumentsTable,
    InstrumentRow,
    $$InstrumentsTableFilterComposer,
    $$InstrumentsTableOrderingComposer,
    $$InstrumentsTableAnnotationComposer,
    $$InstrumentsTableCreateCompanionBuilder,
    $$InstrumentsTableUpdateCompanionBuilder,
    (InstrumentRow, $$InstrumentsTableReferences),
    InstrumentRow,
    PrefetchHooks Function(
        {bool tradesRefs,
        bool instrumentPricesRefs,
        bool dividendsRefs,
        bool sipPlansRefs})>;
typedef $$TradesTableCreateCompanionBuilder = TradesCompanion Function({
  required String id,
  required String vaultId,
  required String instrumentId,
  Value<String?> accountId,
  required String side,
  required Decimal quantity,
  required Decimal pricePerUnit,
  Value<Decimal> brokerage,
  Value<Decimal> stt,
  Value<Decimal> stampDuty,
  Value<Decimal> gst,
  Value<Decimal> otherCharges,
  required int tradeDate,
  Value<String?> folioNumber,
  Value<String> source,
  Value<int?> confidence,
  Value<bool> isReviewed,
  required int createdAt,
  Value<int> rowid,
});
typedef $$TradesTableUpdateCompanionBuilder = TradesCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> instrumentId,
  Value<String?> accountId,
  Value<String> side,
  Value<Decimal> quantity,
  Value<Decimal> pricePerUnit,
  Value<Decimal> brokerage,
  Value<Decimal> stt,
  Value<Decimal> stampDuty,
  Value<Decimal> gst,
  Value<Decimal> otherCharges,
  Value<int> tradeDate,
  Value<String?> folioNumber,
  Value<String> source,
  Value<int?> confidence,
  Value<bool> isReviewed,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$TradesTableReferences
    extends BaseReferences<_$AppDatabase, $TradesTable, TradeRow> {
  $$TradesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InstrumentsTable _instrumentIdTable(_$AppDatabase db) =>
      db.instruments.createAlias(
          $_aliasNameGenerator(db.trades.instrumentId, db.instruments.id));

  $$InstrumentsTableProcessedTableManager? get instrumentId {
    if ($_item.instrumentId == null) return null;
    final manager = $$InstrumentsTableTableManager($_db, $_db.instruments)
        .filter((f) => f.id($_item.instrumentId!));
    final item = $_typedResult.readTableOrNull(_instrumentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $AccountsTable _accountIdTable(_$AppDatabase db) => db.accounts
      .createAlias($_aliasNameGenerator(db.trades.accountId, db.accounts.id));

  $$AccountsTableProcessedTableManager? get accountId {
    if ($_item.accountId == null) return null;
    final manager = $$AccountsTableTableManager($_db, $_db.accounts)
        .filter((f) => f.id($_item.accountId!));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$TradesTableFilterComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get side => $composableBuilder(
      column: $table.side, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get quantity =>
      $composableBuilder(
          column: $table.quantity,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get pricePerUnit =>
      $composableBuilder(
          column: $table.pricePerUnit,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get brokerage =>
      $composableBuilder(
          column: $table.brokerage,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get stt =>
      $composableBuilder(
          column: $table.stt,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get stampDuty =>
      $composableBuilder(
          column: $table.stampDuty,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get gst =>
      $composableBuilder(
          column: $table.gst,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get otherCharges =>
      $composableBuilder(
          column: $table.otherCharges,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get tradeDate => $composableBuilder(
      column: $table.tradeDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get folioNumber => $composableBuilder(
      column: $table.folioNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isReviewed => $composableBuilder(
      column: $table.isReviewed, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$InstrumentsTableFilterComposer get instrumentId {
    final $$InstrumentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableFilterComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.accountId,
        referencedTable: $db.accounts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AccountsTableFilterComposer(
              $db: $db,
              $table: $db.accounts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TradesTableOrderingComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get side => $composableBuilder(
      column: $table.side, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pricePerUnit => $composableBuilder(
      column: $table.pricePerUnit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get brokerage => $composableBuilder(
      column: $table.brokerage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stt => $composableBuilder(
      column: $table.stt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stampDuty => $composableBuilder(
      column: $table.stampDuty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gst => $composableBuilder(
      column: $table.gst, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get otherCharges => $composableBuilder(
      column: $table.otherCharges,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tradeDate => $composableBuilder(
      column: $table.tradeDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get folioNumber => $composableBuilder(
      column: $table.folioNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isReviewed => $composableBuilder(
      column: $table.isReviewed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$InstrumentsTableOrderingComposer get instrumentId {
    final $$InstrumentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableOrderingComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.accountId,
        referencedTable: $db.accounts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AccountsTableOrderingComposer(
              $db: $db,
              $table: $db.accounts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TradesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TradesTable> {
  $$TradesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get pricePerUnit =>
      $composableBuilder(
          column: $table.pricePerUnit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get brokerage =>
      $composableBuilder(column: $table.brokerage, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get stt =>
      $composableBuilder(column: $table.stt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get stampDuty =>
      $composableBuilder(column: $table.stampDuty, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get gst =>
      $composableBuilder(column: $table.gst, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get otherCharges =>
      $composableBuilder(
          column: $table.otherCharges, builder: (column) => column);

  GeneratedColumn<int> get tradeDate =>
      $composableBuilder(column: $table.tradeDate, builder: (column) => column);

  GeneratedColumn<String> get folioNumber => $composableBuilder(
      column: $table.folioNumber, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => column);

  GeneratedColumn<bool> get isReviewed => $composableBuilder(
      column: $table.isReviewed, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$InstrumentsTableAnnotationComposer get instrumentId {
    final $$InstrumentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableAnnotationComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.accountId,
        referencedTable: $db.accounts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AccountsTableAnnotationComposer(
              $db: $db,
              $table: $db.accounts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TradesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TradesTable,
    TradeRow,
    $$TradesTableFilterComposer,
    $$TradesTableOrderingComposer,
    $$TradesTableAnnotationComposer,
    $$TradesTableCreateCompanionBuilder,
    $$TradesTableUpdateCompanionBuilder,
    (TradeRow, $$TradesTableReferences),
    TradeRow,
    PrefetchHooks Function({bool instrumentId, bool accountId})> {
  $$TradesTableTableManager(_$AppDatabase db, $TradesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TradesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TradesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TradesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> instrumentId = const Value.absent(),
            Value<String?> accountId = const Value.absent(),
            Value<String> side = const Value.absent(),
            Value<Decimal> quantity = const Value.absent(),
            Value<Decimal> pricePerUnit = const Value.absent(),
            Value<Decimal> brokerage = const Value.absent(),
            Value<Decimal> stt = const Value.absent(),
            Value<Decimal> stampDuty = const Value.absent(),
            Value<Decimal> gst = const Value.absent(),
            Value<Decimal> otherCharges = const Value.absent(),
            Value<int> tradeDate = const Value.absent(),
            Value<String?> folioNumber = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<int?> confidence = const Value.absent(),
            Value<bool> isReviewed = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TradesCompanion(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            accountId: accountId,
            side: side,
            quantity: quantity,
            pricePerUnit: pricePerUnit,
            brokerage: brokerage,
            stt: stt,
            stampDuty: stampDuty,
            gst: gst,
            otherCharges: otherCharges,
            tradeDate: tradeDate,
            folioNumber: folioNumber,
            source: source,
            confidence: confidence,
            isReviewed: isReviewed,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String instrumentId,
            Value<String?> accountId = const Value.absent(),
            required String side,
            required Decimal quantity,
            required Decimal pricePerUnit,
            Value<Decimal> brokerage = const Value.absent(),
            Value<Decimal> stt = const Value.absent(),
            Value<Decimal> stampDuty = const Value.absent(),
            Value<Decimal> gst = const Value.absent(),
            Value<Decimal> otherCharges = const Value.absent(),
            required int tradeDate,
            Value<String?> folioNumber = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<int?> confidence = const Value.absent(),
            Value<bool> isReviewed = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TradesCompanion.insert(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            accountId: accountId,
            side: side,
            quantity: quantity,
            pricePerUnit: pricePerUnit,
            brokerage: brokerage,
            stt: stt,
            stampDuty: stampDuty,
            gst: gst,
            otherCharges: otherCharges,
            tradeDate: tradeDate,
            folioNumber: folioNumber,
            source: source,
            confidence: confidence,
            isReviewed: isReviewed,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$TradesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({instrumentId = false, accountId = false}) {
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
                if (instrumentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.instrumentId,
                    referencedTable:
                        $$TradesTableReferences._instrumentIdTable(db),
                    referencedColumn:
                        $$TradesTableReferences._instrumentIdTable(db).id,
                  ) as T;
                }
                if (accountId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.accountId,
                    referencedTable:
                        $$TradesTableReferences._accountIdTable(db),
                    referencedColumn:
                        $$TradesTableReferences._accountIdTable(db).id,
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

typedef $$TradesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TradesTable,
    TradeRow,
    $$TradesTableFilterComposer,
    $$TradesTableOrderingComposer,
    $$TradesTableAnnotationComposer,
    $$TradesTableCreateCompanionBuilder,
    $$TradesTableUpdateCompanionBuilder,
    (TradeRow, $$TradesTableReferences),
    TradeRow,
    PrefetchHooks Function({bool instrumentId, bool accountId})>;
typedef $$InstrumentPricesTableCreateCompanionBuilder
    = InstrumentPricesCompanion Function({
  required String id,
  required String vaultId,
  required String instrumentId,
  required int asOf,
  required Decimal price,
  required String source,
  Value<int> rowid,
});
typedef $$InstrumentPricesTableUpdateCompanionBuilder
    = InstrumentPricesCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> instrumentId,
  Value<int> asOf,
  Value<Decimal> price,
  Value<String> source,
  Value<int> rowid,
});

final class $$InstrumentPricesTableReferences extends BaseReferences<
    _$AppDatabase, $InstrumentPricesTable, InstrumentPriceRow> {
  $$InstrumentPricesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $InstrumentsTable _instrumentIdTable(_$AppDatabase db) =>
      db.instruments.createAlias($_aliasNameGenerator(
          db.instrumentPrices.instrumentId, db.instruments.id));

  $$InstrumentsTableProcessedTableManager? get instrumentId {
    if ($_item.instrumentId == null) return null;
    final manager = $$InstrumentsTableTableManager($_db, $_db.instruments)
        .filter((f) => f.id($_item.instrumentId!));
    final item = $_typedResult.readTableOrNull(_instrumentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$InstrumentPricesTableFilterComposer
    extends Composer<_$AppDatabase, $InstrumentPricesTable> {
  $$InstrumentPricesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get asOf => $composableBuilder(
      column: $table.asOf, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get price =>
      $composableBuilder(
          column: $table.price,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  $$InstrumentsTableFilterComposer get instrumentId {
    final $$InstrumentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableFilterComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InstrumentPricesTableOrderingComposer
    extends Composer<_$AppDatabase, $InstrumentPricesTable> {
  $$InstrumentPricesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get asOf => $composableBuilder(
      column: $table.asOf, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  $$InstrumentsTableOrderingComposer get instrumentId {
    final $$InstrumentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableOrderingComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InstrumentPricesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstrumentPricesTable> {
  $$InstrumentPricesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<int> get asOf =>
      $composableBuilder(column: $table.asOf, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$InstrumentsTableAnnotationComposer get instrumentId {
    final $$InstrumentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableAnnotationComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InstrumentPricesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InstrumentPricesTable,
    InstrumentPriceRow,
    $$InstrumentPricesTableFilterComposer,
    $$InstrumentPricesTableOrderingComposer,
    $$InstrumentPricesTableAnnotationComposer,
    $$InstrumentPricesTableCreateCompanionBuilder,
    $$InstrumentPricesTableUpdateCompanionBuilder,
    (InstrumentPriceRow, $$InstrumentPricesTableReferences),
    InstrumentPriceRow,
    PrefetchHooks Function({bool instrumentId})> {
  $$InstrumentPricesTableTableManager(
      _$AppDatabase db, $InstrumentPricesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstrumentPricesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstrumentPricesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstrumentPricesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> instrumentId = const Value.absent(),
            Value<int> asOf = const Value.absent(),
            Value<Decimal> price = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InstrumentPricesCompanion(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            asOf: asOf,
            price: price,
            source: source,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String instrumentId,
            required int asOf,
            required Decimal price,
            required String source,
            Value<int> rowid = const Value.absent(),
          }) =>
              InstrumentPricesCompanion.insert(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            asOf: asOf,
            price: price,
            source: source,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$InstrumentPricesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({instrumentId = false}) {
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
                if (instrumentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.instrumentId,
                    referencedTable: $$InstrumentPricesTableReferences
                        ._instrumentIdTable(db),
                    referencedColumn: $$InstrumentPricesTableReferences
                        ._instrumentIdTable(db)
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

typedef $$InstrumentPricesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InstrumentPricesTable,
    InstrumentPriceRow,
    $$InstrumentPricesTableFilterComposer,
    $$InstrumentPricesTableOrderingComposer,
    $$InstrumentPricesTableAnnotationComposer,
    $$InstrumentPricesTableCreateCompanionBuilder,
    $$InstrumentPricesTableUpdateCompanionBuilder,
    (InstrumentPriceRow, $$InstrumentPricesTableReferences),
    InstrumentPriceRow,
    PrefetchHooks Function({bool instrumentId})>;
typedef $$DividendsTableCreateCompanionBuilder = DividendsCompanion Function({
  required String id,
  required String vaultId,
  required String instrumentId,
  required int paidOn,
  required Decimal amount,
  Value<Decimal> taxDeducted,
  Value<String> kind,
  Value<String?> txnId,
  Value<int> rowid,
});
typedef $$DividendsTableUpdateCompanionBuilder = DividendsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> instrumentId,
  Value<int> paidOn,
  Value<Decimal> amount,
  Value<Decimal> taxDeducted,
  Value<String> kind,
  Value<String?> txnId,
  Value<int> rowid,
});

final class $$DividendsTableReferences
    extends BaseReferences<_$AppDatabase, $DividendsTable, DividendRow> {
  $$DividendsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InstrumentsTable _instrumentIdTable(_$AppDatabase db) =>
      db.instruments.createAlias(
          $_aliasNameGenerator(db.dividends.instrumentId, db.instruments.id));

  $$InstrumentsTableProcessedTableManager? get instrumentId {
    if ($_item.instrumentId == null) return null;
    final manager = $$InstrumentsTableTableManager($_db, $_db.instruments)
        .filter((f) => f.id($_item.instrumentId!));
    final item = $_typedResult.readTableOrNull(_instrumentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $TransactionsTable _txnIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
          $_aliasNameGenerator(db.dividends.txnId, db.transactions.id));

  $$TransactionsTableProcessedTableManager? get txnId {
    if ($_item.txnId == null) return null;
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.id($_item.txnId!));
    final item = $_typedResult.readTableOrNull(_txnIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DividendsTableFilterComposer
    extends Composer<_$AppDatabase, $DividendsTable> {
  $$DividendsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paidOn => $composableBuilder(
      column: $table.paidOn, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get taxDeducted =>
      $composableBuilder(
          column: $table.taxDeducted,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  $$InstrumentsTableFilterComposer get instrumentId {
    final $$InstrumentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableFilterComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableFilterComposer get txnId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.txnId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DividendsTableOrderingComposer
    extends Composer<_$AppDatabase, $DividendsTable> {
  $$DividendsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paidOn => $composableBuilder(
      column: $table.paidOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxDeducted => $composableBuilder(
      column: $table.taxDeducted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  $$InstrumentsTableOrderingComposer get instrumentId {
    final $$InstrumentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableOrderingComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableOrderingComposer get txnId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.txnId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableOrderingComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DividendsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DividendsTable> {
  $$DividendsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<int> get paidOn =>
      $composableBuilder(column: $table.paidOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get taxDeducted =>
      $composableBuilder(
          column: $table.taxDeducted, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  $$InstrumentsTableAnnotationComposer get instrumentId {
    final $$InstrumentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableAnnotationComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TransactionsTableAnnotationComposer get txnId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.txnId,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DividendsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DividendsTable,
    DividendRow,
    $$DividendsTableFilterComposer,
    $$DividendsTableOrderingComposer,
    $$DividendsTableAnnotationComposer,
    $$DividendsTableCreateCompanionBuilder,
    $$DividendsTableUpdateCompanionBuilder,
    (DividendRow, $$DividendsTableReferences),
    DividendRow,
    PrefetchHooks Function({bool instrumentId, bool txnId})> {
  $$DividendsTableTableManager(_$AppDatabase db, $DividendsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DividendsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DividendsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DividendsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> instrumentId = const Value.absent(),
            Value<int> paidOn = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<Decimal> taxDeducted = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> txnId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DividendsCompanion(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            paidOn: paidOn,
            amount: amount,
            taxDeducted: taxDeducted,
            kind: kind,
            txnId: txnId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String instrumentId,
            required int paidOn,
            required Decimal amount,
            Value<Decimal> taxDeducted = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> txnId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DividendsCompanion.insert(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            paidOn: paidOn,
            amount: amount,
            taxDeducted: taxDeducted,
            kind: kind,
            txnId: txnId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$DividendsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({instrumentId = false, txnId = false}) {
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
                if (instrumentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.instrumentId,
                    referencedTable:
                        $$DividendsTableReferences._instrumentIdTable(db),
                    referencedColumn:
                        $$DividendsTableReferences._instrumentIdTable(db).id,
                  ) as T;
                }
                if (txnId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.txnId,
                    referencedTable: $$DividendsTableReferences._txnIdTable(db),
                    referencedColumn:
                        $$DividendsTableReferences._txnIdTable(db).id,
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

typedef $$DividendsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DividendsTable,
    DividendRow,
    $$DividendsTableFilterComposer,
    $$DividendsTableOrderingComposer,
    $$DividendsTableAnnotationComposer,
    $$DividendsTableCreateCompanionBuilder,
    $$DividendsTableUpdateCompanionBuilder,
    (DividendRow, $$DividendsTableReferences),
    DividendRow,
    PrefetchHooks Function({bool instrumentId, bool txnId})>;
typedef $$FundHoldingsTableCreateCompanionBuilder = FundHoldingsCompanion
    Function({
  required String id,
  required String schemeCode,
  required String underlyingIsin,
  required int weightBps,
  required int asOf,
  Value<int> rowid,
});
typedef $$FundHoldingsTableUpdateCompanionBuilder = FundHoldingsCompanion
    Function({
  Value<String> id,
  Value<String> schemeCode,
  Value<String> underlyingIsin,
  Value<int> weightBps,
  Value<int> asOf,
  Value<int> rowid,
});

class $$FundHoldingsTableFilterComposer
    extends Composer<_$AppDatabase, $FundHoldingsTable> {
  $$FundHoldingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get schemeCode => $composableBuilder(
      column: $table.schemeCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get underlyingIsin => $composableBuilder(
      column: $table.underlyingIsin,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get weightBps => $composableBuilder(
      column: $table.weightBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get asOf => $composableBuilder(
      column: $table.asOf, builder: (column) => ColumnFilters(column));
}

class $$FundHoldingsTableOrderingComposer
    extends Composer<_$AppDatabase, $FundHoldingsTable> {
  $$FundHoldingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get schemeCode => $composableBuilder(
      column: $table.schemeCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get underlyingIsin => $composableBuilder(
      column: $table.underlyingIsin,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get weightBps => $composableBuilder(
      column: $table.weightBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get asOf => $composableBuilder(
      column: $table.asOf, builder: (column) => ColumnOrderings(column));
}

class $$FundHoldingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FundHoldingsTable> {
  $$FundHoldingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get schemeCode => $composableBuilder(
      column: $table.schemeCode, builder: (column) => column);

  GeneratedColumn<String> get underlyingIsin => $composableBuilder(
      column: $table.underlyingIsin, builder: (column) => column);

  GeneratedColumn<int> get weightBps =>
      $composableBuilder(column: $table.weightBps, builder: (column) => column);

  GeneratedColumn<int> get asOf =>
      $composableBuilder(column: $table.asOf, builder: (column) => column);
}

class $$FundHoldingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FundHoldingsTable,
    FundHoldingRow,
    $$FundHoldingsTableFilterComposer,
    $$FundHoldingsTableOrderingComposer,
    $$FundHoldingsTableAnnotationComposer,
    $$FundHoldingsTableCreateCompanionBuilder,
    $$FundHoldingsTableUpdateCompanionBuilder,
    (
      FundHoldingRow,
      BaseReferences<_$AppDatabase, $FundHoldingsTable, FundHoldingRow>
    ),
    FundHoldingRow,
    PrefetchHooks Function()> {
  $$FundHoldingsTableTableManager(_$AppDatabase db, $FundHoldingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FundHoldingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FundHoldingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FundHoldingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> schemeCode = const Value.absent(),
            Value<String> underlyingIsin = const Value.absent(),
            Value<int> weightBps = const Value.absent(),
            Value<int> asOf = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FundHoldingsCompanion(
            id: id,
            schemeCode: schemeCode,
            underlyingIsin: underlyingIsin,
            weightBps: weightBps,
            asOf: asOf,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String schemeCode,
            required String underlyingIsin,
            required int weightBps,
            required int asOf,
            Value<int> rowid = const Value.absent(),
          }) =>
              FundHoldingsCompanion.insert(
            id: id,
            schemeCode: schemeCode,
            underlyingIsin: underlyingIsin,
            weightBps: weightBps,
            asOf: asOf,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FundHoldingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FundHoldingsTable,
    FundHoldingRow,
    $$FundHoldingsTableFilterComposer,
    $$FundHoldingsTableOrderingComposer,
    $$FundHoldingsTableAnnotationComposer,
    $$FundHoldingsTableCreateCompanionBuilder,
    $$FundHoldingsTableUpdateCompanionBuilder,
    (
      FundHoldingRow,
      BaseReferences<_$AppDatabase, $FundHoldingsTable, FundHoldingRow>
    ),
    FundHoldingRow,
    PrefetchHooks Function()>;
typedef $$BenchmarkSeriesTableCreateCompanionBuilder = BenchmarkSeriesCompanion
    Function({
  required String id,
  required String indexCode,
  required int onDate,
  required Decimal closeValue,
  Value<int> rowid,
});
typedef $$BenchmarkSeriesTableUpdateCompanionBuilder = BenchmarkSeriesCompanion
    Function({
  Value<String> id,
  Value<String> indexCode,
  Value<int> onDate,
  Value<Decimal> closeValue,
  Value<int> rowid,
});

class $$BenchmarkSeriesTableFilterComposer
    extends Composer<_$AppDatabase, $BenchmarkSeriesTable> {
  $$BenchmarkSeriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get indexCode => $composableBuilder(
      column: $table.indexCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get onDate => $composableBuilder(
      column: $table.onDate, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get closeValue =>
      $composableBuilder(
          column: $table.closeValue,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$BenchmarkSeriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BenchmarkSeriesTable> {
  $$BenchmarkSeriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get indexCode => $composableBuilder(
      column: $table.indexCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get onDate => $composableBuilder(
      column: $table.onDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get closeValue => $composableBuilder(
      column: $table.closeValue, builder: (column) => ColumnOrderings(column));
}

class $$BenchmarkSeriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BenchmarkSeriesTable> {
  $$BenchmarkSeriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get indexCode =>
      $composableBuilder(column: $table.indexCode, builder: (column) => column);

  GeneratedColumn<int> get onDate =>
      $composableBuilder(column: $table.onDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get closeValue =>
      $composableBuilder(
          column: $table.closeValue, builder: (column) => column);
}

class $$BenchmarkSeriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BenchmarkSeriesTable,
    BenchmarkPointRow,
    $$BenchmarkSeriesTableFilterComposer,
    $$BenchmarkSeriesTableOrderingComposer,
    $$BenchmarkSeriesTableAnnotationComposer,
    $$BenchmarkSeriesTableCreateCompanionBuilder,
    $$BenchmarkSeriesTableUpdateCompanionBuilder,
    (
      BenchmarkPointRow,
      BaseReferences<_$AppDatabase, $BenchmarkSeriesTable, BenchmarkPointRow>
    ),
    BenchmarkPointRow,
    PrefetchHooks Function()> {
  $$BenchmarkSeriesTableTableManager(
      _$AppDatabase db, $BenchmarkSeriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BenchmarkSeriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BenchmarkSeriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BenchmarkSeriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> indexCode = const Value.absent(),
            Value<int> onDate = const Value.absent(),
            Value<Decimal> closeValue = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BenchmarkSeriesCompanion(
            id: id,
            indexCode: indexCode,
            onDate: onDate,
            closeValue: closeValue,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String indexCode,
            required int onDate,
            required Decimal closeValue,
            Value<int> rowid = const Value.absent(),
          }) =>
              BenchmarkSeriesCompanion.insert(
            id: id,
            indexCode: indexCode,
            onDate: onDate,
            closeValue: closeValue,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BenchmarkSeriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BenchmarkSeriesTable,
    BenchmarkPointRow,
    $$BenchmarkSeriesTableFilterComposer,
    $$BenchmarkSeriesTableOrderingComposer,
    $$BenchmarkSeriesTableAnnotationComposer,
    $$BenchmarkSeriesTableCreateCompanionBuilder,
    $$BenchmarkSeriesTableUpdateCompanionBuilder,
    (
      BenchmarkPointRow,
      BaseReferences<_$AppDatabase, $BenchmarkSeriesTable, BenchmarkPointRow>
    ),
    BenchmarkPointRow,
    PrefetchHooks Function()>;
typedef $$NotificationDeliveriesTableCreateCompanionBuilder
    = NotificationDeliveriesCompanion Function({
  required String id,
  required String vaultId,
  required String dedupeKey,
  required String category,
  required String title,
  required String body,
  Value<String?> deepLink,
  Value<int?> scheduledFor,
  required int firedAt,
  Value<int?> readAt,
  required String source,
  Value<int> rowid,
});
typedef $$NotificationDeliveriesTableUpdateCompanionBuilder
    = NotificationDeliveriesCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> dedupeKey,
  Value<String> category,
  Value<String> title,
  Value<String> body,
  Value<String?> deepLink,
  Value<int?> scheduledFor,
  Value<int> firedAt,
  Value<int?> readAt,
  Value<String> source,
  Value<int> rowid,
});

class $$NotificationDeliveriesTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationDeliveriesTable> {
  $$NotificationDeliveriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dedupeKey => $composableBuilder(
      column: $table.dedupeKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deepLink => $composableBuilder(
      column: $table.deepLink, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get scheduledFor => $composableBuilder(
      column: $table.scheduledFor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get firedAt => $composableBuilder(
      column: $table.firedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));
}

class $$NotificationDeliveriesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationDeliveriesTable> {
  $$NotificationDeliveriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dedupeKey => $composableBuilder(
      column: $table.dedupeKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deepLink => $composableBuilder(
      column: $table.deepLink, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get scheduledFor => $composableBuilder(
      column: $table.scheduledFor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get firedAt => $composableBuilder(
      column: $table.firedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get readAt => $composableBuilder(
      column: $table.readAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));
}

class $$NotificationDeliveriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationDeliveriesTable> {
  $$NotificationDeliveriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get dedupeKey =>
      $composableBuilder(column: $table.dedupeKey, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get deepLink =>
      $composableBuilder(column: $table.deepLink, builder: (column) => column);

  GeneratedColumn<int> get scheduledFor => $composableBuilder(
      column: $table.scheduledFor, builder: (column) => column);

  GeneratedColumn<int> get firedAt =>
      $composableBuilder(column: $table.firedAt, builder: (column) => column);

  GeneratedColumn<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$NotificationDeliveriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationDeliveriesTable,
    NotificationDeliveryRow,
    $$NotificationDeliveriesTableFilterComposer,
    $$NotificationDeliveriesTableOrderingComposer,
    $$NotificationDeliveriesTableAnnotationComposer,
    $$NotificationDeliveriesTableCreateCompanionBuilder,
    $$NotificationDeliveriesTableUpdateCompanionBuilder,
    (
      NotificationDeliveryRow,
      BaseReferences<_$AppDatabase, $NotificationDeliveriesTable,
          NotificationDeliveryRow>
    ),
    NotificationDeliveryRow,
    PrefetchHooks Function()> {
  $$NotificationDeliveriesTableTableManager(
      _$AppDatabase db, $NotificationDeliveriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationDeliveriesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationDeliveriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationDeliveriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> dedupeKey = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String?> deepLink = const Value.absent(),
            Value<int?> scheduledFor = const Value.absent(),
            Value<int> firedAt = const Value.absent(),
            Value<int?> readAt = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationDeliveriesCompanion(
            id: id,
            vaultId: vaultId,
            dedupeKey: dedupeKey,
            category: category,
            title: title,
            body: body,
            deepLink: deepLink,
            scheduledFor: scheduledFor,
            firedAt: firedAt,
            readAt: readAt,
            source: source,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String dedupeKey,
            required String category,
            required String title,
            required String body,
            Value<String?> deepLink = const Value.absent(),
            Value<int?> scheduledFor = const Value.absent(),
            required int firedAt,
            Value<int?> readAt = const Value.absent(),
            required String source,
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationDeliveriesCompanion.insert(
            id: id,
            vaultId: vaultId,
            dedupeKey: dedupeKey,
            category: category,
            title: title,
            body: body,
            deepLink: deepLink,
            scheduledFor: scheduledFor,
            firedAt: firedAt,
            readAt: readAt,
            source: source,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NotificationDeliveriesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $NotificationDeliveriesTable,
        NotificationDeliveryRow,
        $$NotificationDeliveriesTableFilterComposer,
        $$NotificationDeliveriesTableOrderingComposer,
        $$NotificationDeliveriesTableAnnotationComposer,
        $$NotificationDeliveriesTableCreateCompanionBuilder,
        $$NotificationDeliveriesTableUpdateCompanionBuilder,
        (
          NotificationDeliveryRow,
          BaseReferences<_$AppDatabase, $NotificationDeliveriesTable,
              NotificationDeliveryRow>
        ),
        NotificationDeliveryRow,
        PrefetchHooks Function()>;
typedef $$AllocationTargetsTableCreateCompanionBuilder
    = AllocationTargetsCompanion Function({
  required String vaultId,
  required String groupKey,
  required int targetPct,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$AllocationTargetsTableUpdateCompanionBuilder
    = AllocationTargetsCompanion Function({
  Value<String> vaultId,
  Value<String> groupKey,
  Value<int> targetPct,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$AllocationTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $AllocationTargetsTable> {
  $$AllocationTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get groupKey => $composableBuilder(
      column: $table.groupKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetPct => $composableBuilder(
      column: $table.targetPct, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AllocationTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AllocationTargetsTable> {
  $$AllocationTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groupKey => $composableBuilder(
      column: $table.groupKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetPct => $composableBuilder(
      column: $table.targetPct, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AllocationTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AllocationTargetsTable> {
  $$AllocationTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get groupKey =>
      $composableBuilder(column: $table.groupKey, builder: (column) => column);

  GeneratedColumn<int> get targetPct =>
      $composableBuilder(column: $table.targetPct, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AllocationTargetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AllocationTargetsTable,
    AllocationTargetRow,
    $$AllocationTargetsTableFilterComposer,
    $$AllocationTargetsTableOrderingComposer,
    $$AllocationTargetsTableAnnotationComposer,
    $$AllocationTargetsTableCreateCompanionBuilder,
    $$AllocationTargetsTableUpdateCompanionBuilder,
    (
      AllocationTargetRow,
      BaseReferences<_$AppDatabase, $AllocationTargetsTable,
          AllocationTargetRow>
    ),
    AllocationTargetRow,
    PrefetchHooks Function()> {
  $$AllocationTargetsTableTableManager(
      _$AppDatabase db, $AllocationTargetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllocationTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllocationTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllocationTargetsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> vaultId = const Value.absent(),
            Value<String> groupKey = const Value.absent(),
            Value<int> targetPct = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AllocationTargetsCompanion(
            vaultId: vaultId,
            groupKey: groupKey,
            targetPct: targetPct,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String vaultId,
            required String groupKey,
            required int targetPct,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AllocationTargetsCompanion.insert(
            vaultId: vaultId,
            groupKey: groupKey,
            targetPct: targetPct,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AllocationTargetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AllocationTargetsTable,
    AllocationTargetRow,
    $$AllocationTargetsTableFilterComposer,
    $$AllocationTargetsTableOrderingComposer,
    $$AllocationTargetsTableAnnotationComposer,
    $$AllocationTargetsTableCreateCompanionBuilder,
    $$AllocationTargetsTableUpdateCompanionBuilder,
    (
      AllocationTargetRow,
      BaseReferences<_$AppDatabase, $AllocationTargetsTable,
          AllocationTargetRow>
    ),
    AllocationTargetRow,
    PrefetchHooks Function()>;
typedef $$SipPlansTableCreateCompanionBuilder = SipPlansCompanion Function({
  required String id,
  required String vaultId,
  required String instrumentId,
  required String name,
  required String assetType,
  required Decimal amount,
  required int dayOfMonth,
  required String startDate,
  Value<int> stepUpPct,
  Value<int?> stepUpEvery,
  Value<String?> stepUpCap,
  Value<bool> remind,
  Value<bool> active,
  required int createdAt,
  Value<int> rowid,
});
typedef $$SipPlansTableUpdateCompanionBuilder = SipPlansCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> instrumentId,
  Value<String> name,
  Value<String> assetType,
  Value<Decimal> amount,
  Value<int> dayOfMonth,
  Value<String> startDate,
  Value<int> stepUpPct,
  Value<int?> stepUpEvery,
  Value<String?> stepUpCap,
  Value<bool> remind,
  Value<bool> active,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$SipPlansTableReferences
    extends BaseReferences<_$AppDatabase, $SipPlansTable, SipPlanRow> {
  $$SipPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InstrumentsTable _instrumentIdTable(_$AppDatabase db) =>
      db.instruments.createAlias(
          $_aliasNameGenerator(db.sipPlans.instrumentId, db.instruments.id));

  $$InstrumentsTableProcessedTableManager? get instrumentId {
    if ($_item.instrumentId == null) return null;
    final manager = $$InstrumentsTableTableManager($_db, $_db.instruments)
        .filter((f) => f.id($_item.instrumentId!));
    final item = $_typedResult.readTableOrNull(_instrumentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SipInstalmentsTable, List<SipInstalmentRow>>
      _sipInstalmentsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.sipInstalments,
              aliasName: $_aliasNameGenerator(
                  db.sipPlans.id, db.sipInstalments.sipId));

  $$SipInstalmentsTableProcessedTableManager get sipInstalmentsRefs {
    final manager = $$SipInstalmentsTableTableManager($_db, $_db.sipInstalments)
        .filter((f) => f.sipId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_sipInstalmentsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SipPlansTableFilterComposer
    extends Composer<_$AppDatabase, $SipPlansTable> {
  $$SipPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
      column: $table.dayOfMonth, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepUpPct => $composableBuilder(
      column: $table.stepUpPct, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepUpEvery => $composableBuilder(
      column: $table.stepUpEvery, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stepUpCap => $composableBuilder(
      column: $table.stepUpCap, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get remind => $composableBuilder(
      column: $table.remind, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$InstrumentsTableFilterComposer get instrumentId {
    final $$InstrumentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableFilterComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> sipInstalmentsRefs(
      Expression<bool> Function($$SipInstalmentsTableFilterComposer f) f) {
    final $$SipInstalmentsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sipInstalments,
        getReferencedColumn: (t) => t.sipId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SipInstalmentsTableFilterComposer(
              $db: $db,
              $table: $db.sipInstalments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SipPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $SipPlansTable> {
  $$SipPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
      column: $table.dayOfMonth, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepUpPct => $composableBuilder(
      column: $table.stepUpPct, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepUpEvery => $composableBuilder(
      column: $table.stepUpEvery, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stepUpCap => $composableBuilder(
      column: $table.stepUpCap, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get remind => $composableBuilder(
      column: $table.remind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$InstrumentsTableOrderingComposer get instrumentId {
    final $$InstrumentsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableOrderingComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SipPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $SipPlansTable> {
  $$SipPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
      column: $table.dayOfMonth, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get stepUpPct =>
      $composableBuilder(column: $table.stepUpPct, builder: (column) => column);

  GeneratedColumn<int> get stepUpEvery => $composableBuilder(
      column: $table.stepUpEvery, builder: (column) => column);

  GeneratedColumn<String> get stepUpCap =>
      $composableBuilder(column: $table.stepUpCap, builder: (column) => column);

  GeneratedColumn<bool> get remind =>
      $composableBuilder(column: $table.remind, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$InstrumentsTableAnnotationComposer get instrumentId {
    final $$InstrumentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.instrumentId,
        referencedTable: $db.instruments,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InstrumentsTableAnnotationComposer(
              $db: $db,
              $table: $db.instruments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> sipInstalmentsRefs<T extends Object>(
      Expression<T> Function($$SipInstalmentsTableAnnotationComposer a) f) {
    final $$SipInstalmentsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sipInstalments,
        getReferencedColumn: (t) => t.sipId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SipInstalmentsTableAnnotationComposer(
              $db: $db,
              $table: $db.sipInstalments,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SipPlansTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SipPlansTable,
    SipPlanRow,
    $$SipPlansTableFilterComposer,
    $$SipPlansTableOrderingComposer,
    $$SipPlansTableAnnotationComposer,
    $$SipPlansTableCreateCompanionBuilder,
    $$SipPlansTableUpdateCompanionBuilder,
    (SipPlanRow, $$SipPlansTableReferences),
    SipPlanRow,
    PrefetchHooks Function({bool instrumentId, bool sipInstalmentsRefs})> {
  $$SipPlansTableTableManager(_$AppDatabase db, $SipPlansTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SipPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SipPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SipPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> instrumentId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> assetType = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<int> dayOfMonth = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<int> stepUpPct = const Value.absent(),
            Value<int?> stepUpEvery = const Value.absent(),
            Value<String?> stepUpCap = const Value.absent(),
            Value<bool> remind = const Value.absent(),
            Value<bool> active = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SipPlansCompanion(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            name: name,
            assetType: assetType,
            amount: amount,
            dayOfMonth: dayOfMonth,
            startDate: startDate,
            stepUpPct: stepUpPct,
            stepUpEvery: stepUpEvery,
            stepUpCap: stepUpCap,
            remind: remind,
            active: active,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String instrumentId,
            required String name,
            required String assetType,
            required Decimal amount,
            required int dayOfMonth,
            required String startDate,
            Value<int> stepUpPct = const Value.absent(),
            Value<int?> stepUpEvery = const Value.absent(),
            Value<String?> stepUpCap = const Value.absent(),
            Value<bool> remind = const Value.absent(),
            Value<bool> active = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SipPlansCompanion.insert(
            id: id,
            vaultId: vaultId,
            instrumentId: instrumentId,
            name: name,
            assetType: assetType,
            amount: amount,
            dayOfMonth: dayOfMonth,
            startDate: startDate,
            stepUpPct: stepUpPct,
            stepUpEvery: stepUpEvery,
            stepUpCap: stepUpCap,
            remind: remind,
            active: active,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SipPlansTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {instrumentId = false, sipInstalmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sipInstalmentsRefs) db.sipInstalments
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
                if (instrumentId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.instrumentId,
                    referencedTable:
                        $$SipPlansTableReferences._instrumentIdTable(db),
                    referencedColumn:
                        $$SipPlansTableReferences._instrumentIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sipInstalmentsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$SipPlansTableReferences
                            ._sipInstalmentsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SipPlansTableReferences(db, table, p0)
                                .sipInstalmentsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.sipId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SipPlansTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SipPlansTable,
    SipPlanRow,
    $$SipPlansTableFilterComposer,
    $$SipPlansTableOrderingComposer,
    $$SipPlansTableAnnotationComposer,
    $$SipPlansTableCreateCompanionBuilder,
    $$SipPlansTableUpdateCompanionBuilder,
    (SipPlanRow, $$SipPlansTableReferences),
    SipPlanRow,
    PrefetchHooks Function({bool instrumentId, bool sipInstalmentsRefs})>;
typedef $$SipInstalmentsTableCreateCompanionBuilder = SipInstalmentsCompanion
    Function({
  required String id,
  required String vaultId,
  required String sipId,
  required String dueDate,
  required String status,
  required Decimal amount,
  Value<Decimal?> units,
  Value<Decimal?> nav,
  Value<String?> tradeId,
  required int decidedAt,
  Value<int> rowid,
});
typedef $$SipInstalmentsTableUpdateCompanionBuilder = SipInstalmentsCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> sipId,
  Value<String> dueDate,
  Value<String> status,
  Value<Decimal> amount,
  Value<Decimal?> units,
  Value<Decimal?> nav,
  Value<String?> tradeId,
  Value<int> decidedAt,
  Value<int> rowid,
});

final class $$SipInstalmentsTableReferences extends BaseReferences<
    _$AppDatabase, $SipInstalmentsTable, SipInstalmentRow> {
  $$SipInstalmentsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $SipPlansTable _sipIdTable(_$AppDatabase db) =>
      db.sipPlans.createAlias(
          $_aliasNameGenerator(db.sipInstalments.sipId, db.sipPlans.id));

  $$SipPlansTableProcessedTableManager? get sipId {
    if ($_item.sipId == null) return null;
    final manager = $$SipPlansTableTableManager($_db, $_db.sipPlans)
        .filter((f) => f.id($_item.sipId!));
    final item = $_typedResult.readTableOrNull(_sipIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SipInstalmentsTableFilterComposer
    extends Composer<_$AppDatabase, $SipInstalmentsTable> {
  $$SipInstalmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get units =>
      $composableBuilder(
          column: $table.units,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Decimal?, Decimal, String> get nav =>
      $composableBuilder(
          column: $table.nav,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get tradeId => $composableBuilder(
      column: $table.tradeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get decidedAt => $composableBuilder(
      column: $table.decidedAt, builder: (column) => ColumnFilters(column));

  $$SipPlansTableFilterComposer get sipId {
    final $$SipPlansTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sipId,
        referencedTable: $db.sipPlans,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SipPlansTableFilterComposer(
              $db: $db,
              $table: $db.sipPlans,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SipInstalmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $SipInstalmentsTable> {
  $$SipInstalmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get units => $composableBuilder(
      column: $table.units, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nav => $composableBuilder(
      column: $table.nav, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tradeId => $composableBuilder(
      column: $table.tradeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get decidedAt => $composableBuilder(
      column: $table.decidedAt, builder: (column) => ColumnOrderings(column));

  $$SipPlansTableOrderingComposer get sipId {
    final $$SipPlansTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sipId,
        referencedTable: $db.sipPlans,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SipPlansTableOrderingComposer(
              $db: $db,
              $table: $db.sipPlans,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SipInstalmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SipInstalmentsTable> {
  $$SipInstalmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal?, String> get nav =>
      $composableBuilder(column: $table.nav, builder: (column) => column);

  GeneratedColumn<String> get tradeId =>
      $composableBuilder(column: $table.tradeId, builder: (column) => column);

  GeneratedColumn<int> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  $$SipPlansTableAnnotationComposer get sipId {
    final $$SipPlansTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sipId,
        referencedTable: $db.sipPlans,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SipPlansTableAnnotationComposer(
              $db: $db,
              $table: $db.sipPlans,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SipInstalmentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SipInstalmentsTable,
    SipInstalmentRow,
    $$SipInstalmentsTableFilterComposer,
    $$SipInstalmentsTableOrderingComposer,
    $$SipInstalmentsTableAnnotationComposer,
    $$SipInstalmentsTableCreateCompanionBuilder,
    $$SipInstalmentsTableUpdateCompanionBuilder,
    (SipInstalmentRow, $$SipInstalmentsTableReferences),
    SipInstalmentRow,
    PrefetchHooks Function({bool sipId})> {
  $$SipInstalmentsTableTableManager(
      _$AppDatabase db, $SipInstalmentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SipInstalmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SipInstalmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SipInstalmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> sipId = const Value.absent(),
            Value<String> dueDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<Decimal?> units = const Value.absent(),
            Value<Decimal?> nav = const Value.absent(),
            Value<String?> tradeId = const Value.absent(),
            Value<int> decidedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SipInstalmentsCompanion(
            id: id,
            vaultId: vaultId,
            sipId: sipId,
            dueDate: dueDate,
            status: status,
            amount: amount,
            units: units,
            nav: nav,
            tradeId: tradeId,
            decidedAt: decidedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String sipId,
            required String dueDate,
            required String status,
            required Decimal amount,
            Value<Decimal?> units = const Value.absent(),
            Value<Decimal?> nav = const Value.absent(),
            Value<String?> tradeId = const Value.absent(),
            required int decidedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SipInstalmentsCompanion.insert(
            id: id,
            vaultId: vaultId,
            sipId: sipId,
            dueDate: dueDate,
            status: status,
            amount: amount,
            units: units,
            nav: nav,
            tradeId: tradeId,
            decidedAt: decidedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SipInstalmentsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({sipId = false}) {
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
                if (sipId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sipId,
                    referencedTable:
                        $$SipInstalmentsTableReferences._sipIdTable(db),
                    referencedColumn:
                        $$SipInstalmentsTableReferences._sipIdTable(db).id,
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

typedef $$SipInstalmentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SipInstalmentsTable,
    SipInstalmentRow,
    $$SipInstalmentsTableFilterComposer,
    $$SipInstalmentsTableOrderingComposer,
    $$SipInstalmentsTableAnnotationComposer,
    $$SipInstalmentsTableCreateCompanionBuilder,
    $$SipInstalmentsTableUpdateCompanionBuilder,
    (SipInstalmentRow, $$SipInstalmentsTableReferences),
    SipInstalmentRow,
    PrefetchHooks Function({bool sipId})>;
typedef $$CategoryRulesTableCreateCompanionBuilder = CategoryRulesCompanion
    Function({
  required String id,
  required String vaultId,
  required String pattern,
  required String categoryId,
  Value<String?> appliesTo,
  required int createdAt,
  Value<int> rowid,
});
typedef $$CategoryRulesTableUpdateCompanionBuilder = CategoryRulesCompanion
    Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> pattern,
  Value<String> categoryId,
  Value<String?> appliesTo,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$CategoryRulesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryRulesTable> {
  $$CategoryRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pattern => $composableBuilder(
      column: $table.pattern, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appliesTo => $composableBuilder(
      column: $table.appliesTo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CategoryRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryRulesTable> {
  $$CategoryRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pattern => $composableBuilder(
      column: $table.pattern, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appliesTo => $composableBuilder(
      column: $table.appliesTo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CategoryRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryRulesTable> {
  $$CategoryRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get appliesTo =>
      $composableBuilder(column: $table.appliesTo, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CategoryRulesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CategoryRulesTable,
    CategoryRuleRow,
    $$CategoryRulesTableFilterComposer,
    $$CategoryRulesTableOrderingComposer,
    $$CategoryRulesTableAnnotationComposer,
    $$CategoryRulesTableCreateCompanionBuilder,
    $$CategoryRulesTableUpdateCompanionBuilder,
    (
      CategoryRuleRow,
      BaseReferences<_$AppDatabase, $CategoryRulesTable, CategoryRuleRow>
    ),
    CategoryRuleRow,
    PrefetchHooks Function()> {
  $$CategoryRulesTableTableManager(_$AppDatabase db, $CategoryRulesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> pattern = const Value.absent(),
            Value<String> categoryId = const Value.absent(),
            Value<String?> appliesTo = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoryRulesCompanion(
            id: id,
            vaultId: vaultId,
            pattern: pattern,
            categoryId: categoryId,
            appliesTo: appliesTo,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String pattern,
            required String categoryId,
            Value<String?> appliesTo = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoryRulesCompanion.insert(
            id: id,
            vaultId: vaultId,
            pattern: pattern,
            categoryId: categoryId,
            appliesTo: appliesTo,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CategoryRulesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CategoryRulesTable,
    CategoryRuleRow,
    $$CategoryRulesTableFilterComposer,
    $$CategoryRulesTableOrderingComposer,
    $$CategoryRulesTableAnnotationComposer,
    $$CategoryRulesTableCreateCompanionBuilder,
    $$CategoryRulesTableUpdateCompanionBuilder,
    (
      CategoryRuleRow,
      BaseReferences<_$AppDatabase, $CategoryRulesTable, CategoryRuleRow>
    ),
    CategoryRuleRow,
    PrefetchHooks Function()>;
typedef $$TransfersTableCreateCompanionBuilder = TransfersCompanion Function({
  required String id,
  required String vaultId,
  required Decimal amount,
  required String fromAccountId,
  required String toAccountId,
  required int date,
  Value<String?> note,
  required int createdAt,
  Value<int?> updatedAt,
  Value<bool> cleared,
  Value<String?> splitBillId,
  Value<int> rowid,
});
typedef $$TransfersTableUpdateCompanionBuilder = TransfersCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<Decimal> amount,
  Value<String> fromAccountId,
  Value<String> toAccountId,
  Value<int> date,
  Value<String?> note,
  Value<int> createdAt,
  Value<int?> updatedAt,
  Value<bool> cleared,
  Value<String?> splitBillId,
  Value<int> rowid,
});

class $$TransfersTableFilterComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get fromAccountId => $composableBuilder(
      column: $table.fromAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get cleared => $composableBuilder(
      column: $table.cleared, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get splitBillId => $composableBuilder(
      column: $table.splitBillId, builder: (column) => ColumnFilters(column));
}

class $$TransfersTableOrderingComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fromAccountId => $composableBuilder(
      column: $table.fromAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get cleared => $composableBuilder(
      column: $table.cleared, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get splitBillId => $composableBuilder(
      column: $table.splitBillId, builder: (column) => ColumnOrderings(column));
}

class $$TransfersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransfersTable> {
  $$TransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get fromAccountId => $composableBuilder(
      column: $table.fromAccountId, builder: (column) => column);

  GeneratedColumn<String> get toAccountId => $composableBuilder(
      column: $table.toAccountId, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get cleared =>
      $composableBuilder(column: $table.cleared, builder: (column) => column);

  GeneratedColumn<String> get splitBillId => $composableBuilder(
      column: $table.splitBillId, builder: (column) => column);
}

class $$TransfersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransfersTable,
    TransferRow,
    $$TransfersTableFilterComposer,
    $$TransfersTableOrderingComposer,
    $$TransfersTableAnnotationComposer,
    $$TransfersTableCreateCompanionBuilder,
    $$TransfersTableUpdateCompanionBuilder,
    (TransferRow, BaseReferences<_$AppDatabase, $TransfersTable, TransferRow>),
    TransferRow,
    PrefetchHooks Function()> {
  $$TransfersTableTableManager(_$AppDatabase db, $TransfersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransfersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransfersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<String> fromAccountId = const Value.absent(),
            Value<String> toAccountId = const Value.absent(),
            Value<int> date = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<bool> cleared = const Value.absent(),
            Value<String?> splitBillId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransfersCompanion(
            id: id,
            vaultId: vaultId,
            amount: amount,
            fromAccountId: fromAccountId,
            toAccountId: toAccountId,
            date: date,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
            cleared: cleared,
            splitBillId: splitBillId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required Decimal amount,
            required String fromAccountId,
            required String toAccountId,
            required int date,
            Value<String?> note = const Value.absent(),
            required int createdAt,
            Value<int?> updatedAt = const Value.absent(),
            Value<bool> cleared = const Value.absent(),
            Value<String?> splitBillId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransfersCompanion.insert(
            id: id,
            vaultId: vaultId,
            amount: amount,
            fromAccountId: fromAccountId,
            toAccountId: toAccountId,
            date: date,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
            cleared: cleared,
            splitBillId: splitBillId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransfersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransfersTable,
    TransferRow,
    $$TransfersTableFilterComposer,
    $$TransfersTableOrderingComposer,
    $$TransfersTableAnnotationComposer,
    $$TransfersTableCreateCompanionBuilder,
    $$TransfersTableUpdateCompanionBuilder,
    (TransferRow, BaseReferences<_$AppDatabase, $TransfersTable, TransferRow>),
    TransferRow,
    PrefetchHooks Function()>;
typedef $$SplitBillsTableCreateCompanionBuilder = SplitBillsCompanion Function({
  required String id,
  required String vaultId,
  required String title,
  required Decimal amount,
  required String accountId,
  required String txnId,
  required int date,
  required int createdAt,
  Value<int?> updatedAt,
  Value<int> rowid,
});
typedef $$SplitBillsTableUpdateCompanionBuilder = SplitBillsCompanion Function({
  Value<String> id,
  Value<String> vaultId,
  Value<String> title,
  Value<Decimal> amount,
  Value<String> accountId,
  Value<String> txnId,
  Value<int> date,
  Value<int> createdAt,
  Value<int?> updatedAt,
  Value<int> rowid,
});

class $$SplitBillsTableFilterComposer
    extends Composer<_$AppDatabase, $SplitBillsTable> {
  $$SplitBillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get amount =>
      $composableBuilder(
          column: $table.amount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get txnId => $composableBuilder(
      column: $table.txnId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SplitBillsTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitBillsTable> {
  $$SplitBillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaultId => $composableBuilder(
      column: $table.vaultId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get txnId => $composableBuilder(
      column: $table.txnId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SplitBillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitBillsTable> {
  $$SplitBillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vaultId =>
      $composableBuilder(column: $table.vaultId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get txnId =>
      $composableBuilder(column: $table.txnId, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SplitBillsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SplitBillsTable,
    SplitBillRow,
    $$SplitBillsTableFilterComposer,
    $$SplitBillsTableOrderingComposer,
    $$SplitBillsTableAnnotationComposer,
    $$SplitBillsTableCreateCompanionBuilder,
    $$SplitBillsTableUpdateCompanionBuilder,
    (
      SplitBillRow,
      BaseReferences<_$AppDatabase, $SplitBillsTable, SplitBillRow>
    ),
    SplitBillRow,
    PrefetchHooks Function()> {
  $$SplitBillsTableTableManager(_$AppDatabase db, $SplitBillsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitBillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitBillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitBillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> vaultId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<Decimal> amount = const Value.absent(),
            Value<String> accountId = const Value.absent(),
            Value<String> txnId = const Value.absent(),
            Value<int> date = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SplitBillsCompanion(
            id: id,
            vaultId: vaultId,
            title: title,
            amount: amount,
            accountId: accountId,
            txnId: txnId,
            date: date,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String vaultId,
            required String title,
            required Decimal amount,
            required String accountId,
            required String txnId,
            required int date,
            required int createdAt,
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SplitBillsCompanion.insert(
            id: id,
            vaultId: vaultId,
            title: title,
            amount: amount,
            accountId: accountId,
            txnId: txnId,
            date: date,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SplitBillsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SplitBillsTable,
    SplitBillRow,
    $$SplitBillsTableFilterComposer,
    $$SplitBillsTableOrderingComposer,
    $$SplitBillsTableAnnotationComposer,
    $$SplitBillsTableCreateCompanionBuilder,
    $$SplitBillsTableUpdateCompanionBuilder,
    (
      SplitBillRow,
      BaseReferences<_$AppDatabase, $SplitBillsTable, SplitBillRow>
    ),
    SplitBillRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$MerchantAliasesTableTableManager get merchantAliases =>
      $$MerchantAliasesTableTableManager(_db, _db.merchantAliases);
  $$HoldingsTableTableManager get holdings =>
      $$HoldingsTableTableManager(_db, _db.holdings);
  $$LiabilitiesTableTableManager get liabilities =>
      $$LiabilitiesTableTableManager(_db, _db.liabilities);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$GoalContributionsTableTableManager get goalContributions =>
      $$GoalContributionsTableTableManager(_db, _db.goalContributions);
  $$RecurringRulesTableTableManager get recurringRules =>
      $$RecurringRulesTableTableManager(_db, _db.recurringRules);
  $$FxRatesTableTableManager get fxRates =>
      $$FxRatesTableTableManager(_db, _db.fxRates);
  $$TransactionFingerprintsTableTableManager get transactionFingerprints =>
      $$TransactionFingerprintsTableTableManager(
          _db, _db.transactionFingerprints);
  $$InsurancesTableTableManager get insurances =>
      $$InsurancesTableTableManager(_db, _db.insurances);
  $$NetWorthSnapshotsTableTableManager get netWorthSnapshots =>
      $$NetWorthSnapshotsTableTableManager(_db, _db.netWorthSnapshots);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$PostingsTableTableManager get postings =>
      $$PostingsTableTableManager(_db, _db.postings);
  $$PendingCapturesTableTableManager get pendingCaptures =>
      $$PendingCapturesTableTableManager(_db, _db.pendingCaptures);
  $$CaptureAccountLinksTableTableManager get captureAccountLinks =>
      $$CaptureAccountLinksTableTableManager(_db, _db.captureAccountLinks);
  $$InstrumentsTableTableManager get instruments =>
      $$InstrumentsTableTableManager(_db, _db.instruments);
  $$TradesTableTableManager get trades =>
      $$TradesTableTableManager(_db, _db.trades);
  $$InstrumentPricesTableTableManager get instrumentPrices =>
      $$InstrumentPricesTableTableManager(_db, _db.instrumentPrices);
  $$DividendsTableTableManager get dividends =>
      $$DividendsTableTableManager(_db, _db.dividends);
  $$FundHoldingsTableTableManager get fundHoldings =>
      $$FundHoldingsTableTableManager(_db, _db.fundHoldings);
  $$BenchmarkSeriesTableTableManager get benchmarkSeries =>
      $$BenchmarkSeriesTableTableManager(_db, _db.benchmarkSeries);
  $$NotificationDeliveriesTableTableManager get notificationDeliveries =>
      $$NotificationDeliveriesTableTableManager(
          _db, _db.notificationDeliveries);
  $$AllocationTargetsTableTableManager get allocationTargets =>
      $$AllocationTargetsTableTableManager(_db, _db.allocationTargets);
  $$SipPlansTableTableManager get sipPlans =>
      $$SipPlansTableTableManager(_db, _db.sipPlans);
  $$SipInstalmentsTableTableManager get sipInstalments =>
      $$SipInstalmentsTableTableManager(_db, _db.sipInstalments);
  $$CategoryRulesTableTableManager get categoryRules =>
      $$CategoryRulesTableTableManager(_db, _db.categoryRules);
  $$TransfersTableTableManager get transfers =>
      $$TransfersTableTableManager(_db, _db.transfers);
  $$SplitBillsTableTableManager get splitBills =>
      $$SplitBillsTableTableManager(_db, _db.splitBills);
}
