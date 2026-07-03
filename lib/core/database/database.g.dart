// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String key;
  final String value;
  const AppMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaData copyWith({String? key, String? value}) =>
      AppMetaData(key: key ?? this.key, value: value ?? this.value);
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MembersTable extends Members with TableInfo<$MembersTable, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _identifierMeta = const VerificationMeta(
    'identifier',
  );
  @override
  late final GeneratedColumn<String> identifier = GeneratedColumn<String>(
    'identifier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _winsMeta = const VerificationMeta('wins');
  @override
  late final GeneratedColumn<int> wins = GeneratedColumn<int>(
    'wins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lossesMeta = const VerificationMeta('losses');
  @override
  late final GeneratedColumn<int> losses = GeneratedColumn<int>(
    'losses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    identifier,
    createdAt,
    wins,
    losses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<Member> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('identifier')) {
      context.handle(
        _identifierMeta,
        identifier.isAcceptableOrUnknown(data['identifier']!, _identifierMeta),
      );
    } else if (isInserting) {
      context.missing(_identifierMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('wins')) {
      context.handle(
        _winsMeta,
        wins.isAcceptableOrUnknown(data['wins']!, _winsMeta),
      );
    }
    if (data.containsKey('losses')) {
      context.handle(
        _lossesMeta,
        losses.isAcceptableOrUnknown(data['losses']!, _lossesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      identifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}identifier'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      wins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wins'],
      )!,
      losses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}losses'],
      )!,
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class Member extends DataClass implements Insertable<Member> {
  final int id;
  final String name;
  final String identifier;
  final DateTime createdAt;

  /// All-time bets won. Incremented when a resolved Competition names this
  /// member the winner, or a resolved Proposition names their side the
  /// winner. Decremented again if that resolution is ever undone.
  final int wins;

  /// All-time bets lost. Incremented for every other Competition participant,
  /// or every member of a Proposition's losing side, when a bet resolves.
  final int losses;
  const Member({
    required this.id,
    required this.name,
    required this.identifier,
    required this.createdAt,
    required this.wins,
    required this.losses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['identifier'] = Variable<String>(identifier);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['wins'] = Variable<int>(wins);
    map['losses'] = Variable<int>(losses);
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      name: Value(name),
      identifier: Value(identifier),
      createdAt: Value(createdAt),
      wins: Value(wins),
      losses: Value(losses),
    );
  }

  factory Member.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      identifier: serializer.fromJson<String>(json['identifier']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      wins: serializer.fromJson<int>(json['wins']),
      losses: serializer.fromJson<int>(json['losses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'identifier': serializer.toJson<String>(identifier),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'wins': serializer.toJson<int>(wins),
      'losses': serializer.toJson<int>(losses),
    };
  }

  Member copyWith({
    int? id,
    String? name,
    String? identifier,
    DateTime? createdAt,
    int? wins,
    int? losses,
  }) => Member(
    id: id ?? this.id,
    name: name ?? this.name,
    identifier: identifier ?? this.identifier,
    createdAt: createdAt ?? this.createdAt,
    wins: wins ?? this.wins,
    losses: losses ?? this.losses,
  );
  Member copyWithCompanion(MembersCompanion data) {
    return Member(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      identifier: data.identifier.present
          ? data.identifier.value
          : this.identifier,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      wins: data.wins.present ? data.wins.value : this.wins,
      losses: data.losses.present ? data.losses.value : this.losses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('identifier: $identifier, ')
          ..write('createdAt: $createdAt, ')
          ..write('wins: $wins, ')
          ..write('losses: $losses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, identifier, createdAt, wins, losses);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.id == this.id &&
          other.name == this.name &&
          other.identifier == this.identifier &&
          other.createdAt == this.createdAt &&
          other.wins == this.wins &&
          other.losses == this.losses);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> identifier;
  final Value<DateTime> createdAt;
  final Value<int> wins;
  final Value<int> losses;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.identifier = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.wins = const Value.absent(),
    this.losses = const Value.absent(),
  });
  MembersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String identifier,
    this.createdAt = const Value.absent(),
    this.wins = const Value.absent(),
    this.losses = const Value.absent(),
  }) : name = Value(name),
       identifier = Value(identifier);
  static Insertable<Member> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? identifier,
    Expression<DateTime>? createdAt,
    Expression<int>? wins,
    Expression<int>? losses,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (identifier != null) 'identifier': identifier,
      if (createdAt != null) 'created_at': createdAt,
      if (wins != null) 'wins': wins,
      if (losses != null) 'losses': losses,
    });
  }

  MembersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? identifier,
    Value<DateTime>? createdAt,
    Value<int>? wins,
    Value<int>? losses,
  }) {
    return MembersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      identifier: identifier ?? this.identifier,
      createdAt: createdAt ?? this.createdAt,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (identifier.present) {
      map['identifier'] = Variable<String>(identifier.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (wins.present) {
      map['wins'] = Variable<int>(wins.value);
    }
    if (losses.present) {
      map['losses'] = Variable<int>(losses.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('identifier: $identifier, ')
          ..write('createdAt: $createdAt, ')
          ..write('wins: $wins, ')
          ..write('losses: $losses')
          ..write(')'))
        .toString();
  }
}

class $BetsTable extends Bets with TableInfo<$BetsTable, Bet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BetType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BetType>($BetsTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<WagerCurrency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WagerCurrency>($BetsTable.$convertercurrency);
  static const VerificationMeta _stakeTextMeta = const VerificationMeta(
    'stakeText',
  );
  @override
  late final GeneratedColumn<String> stakeText = GeneratedColumn<String>(
    'stake_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stakeAmountCentsMeta = const VerificationMeta(
    'stakeAmountCents',
  );
  @override
  late final GeneratedColumn<int> stakeAmountCents = GeneratedColumn<int>(
    'stake_amount_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sideALabelMeta = const VerificationMeta(
    'sideALabel',
  );
  @override
  late final GeneratedColumn<String> sideALabel = GeneratedColumn<String>(
    'side_a_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sideBLabelMeta = const VerificationMeta(
    'sideBLabel',
  );
  @override
  late final GeneratedColumn<String> sideBLabel = GeneratedColumn<String>(
    'side_b_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BetStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('open'),
      ).withConverter<BetStatus>($BetsTable.$converterstatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    type,
    currency,
    stakeText,
    stakeAmountCents,
    sideALabel,
    sideBLabel,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('stake_text')) {
      context.handle(
        _stakeTextMeta,
        stakeText.isAcceptableOrUnknown(data['stake_text']!, _stakeTextMeta),
      );
    }
    if (data.containsKey('stake_amount_cents')) {
      context.handle(
        _stakeAmountCentsMeta,
        stakeAmountCents.isAcceptableOrUnknown(
          data['stake_amount_cents']!,
          _stakeAmountCentsMeta,
        ),
      );
    }
    if (data.containsKey('side_a_label')) {
      context.handle(
        _sideALabelMeta,
        sideALabel.isAcceptableOrUnknown(
          data['side_a_label']!,
          _sideALabelMeta,
        ),
      );
    }
    if (data.containsKey('side_b_label')) {
      context.handle(
        _sideBLabelMeta,
        sideBLabel.isAcceptableOrUnknown(
          data['side_b_label']!,
          _sideBLabelMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: $BetsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      currency: $BetsTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      stakeText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stake_text'],
      ),
      stakeAmountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stake_amount_cents'],
      ),
      sideALabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side_a_label'],
      ),
      sideBLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side_b_label'],
      ),
      status: $BetsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BetsTable createAlias(String alias) {
    return $BetsTable(attachedDatabase, alias);
  }

  static TypeConverter<BetType, String> $convertertype =
      const BetTypeConverter();
  static TypeConverter<WagerCurrency, String> $convertercurrency =
      const WagerCurrencyConverter();
  static TypeConverter<BetStatus, String> $converterstatus =
      const BetStatusConverter();
}

class Bet extends DataClass implements Insertable<Bet> {
  final int id;
  final String title;
  final BetType type;
  final WagerCurrency currency;

  /// Free-text stake for a chore/favor bet; null for a money bet.
  final String? stakeText;

  /// Whole-cent stake amount for a money bet; null for a chore/favor bet.
  /// Cents (not a floating dollar amount) so ledger totals stay exact.
  final int? stakeAmountCents;

  /// The [PropositionSide.sideA] label (e.g. "Yes"). Null for a Competition.
  final String? sideALabel;

  /// The [PropositionSide.sideB] label (e.g. "No"). Null for a Competition.
  final String? sideBLabel;
  final BetStatus status;
  final DateTime createdAt;
  const Bet({
    required this.id,
    required this.title,
    required this.type,
    required this.currency,
    this.stakeText,
    this.stakeAmountCents,
    this.sideALabel,
    this.sideBLabel,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    {
      map['type'] = Variable<String>($BetsTable.$convertertype.toSql(type));
    }
    {
      map['currency'] = Variable<String>(
        $BetsTable.$convertercurrency.toSql(currency),
      );
    }
    if (!nullToAbsent || stakeText != null) {
      map['stake_text'] = Variable<String>(stakeText);
    }
    if (!nullToAbsent || stakeAmountCents != null) {
      map['stake_amount_cents'] = Variable<int>(stakeAmountCents);
    }
    if (!nullToAbsent || sideALabel != null) {
      map['side_a_label'] = Variable<String>(sideALabel);
    }
    if (!nullToAbsent || sideBLabel != null) {
      map['side_b_label'] = Variable<String>(sideBLabel);
    }
    {
      map['status'] = Variable<String>(
        $BetsTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BetsCompanion toCompanion(bool nullToAbsent) {
    return BetsCompanion(
      id: Value(id),
      title: Value(title),
      type: Value(type),
      currency: Value(currency),
      stakeText: stakeText == null && nullToAbsent
          ? const Value.absent()
          : Value(stakeText),
      stakeAmountCents: stakeAmountCents == null && nullToAbsent
          ? const Value.absent()
          : Value(stakeAmountCents),
      sideALabel: sideALabel == null && nullToAbsent
          ? const Value.absent()
          : Value(sideALabel),
      sideBLabel: sideBLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(sideBLabel),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory Bet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bet(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<BetType>(json['type']),
      currency: serializer.fromJson<WagerCurrency>(json['currency']),
      stakeText: serializer.fromJson<String?>(json['stakeText']),
      stakeAmountCents: serializer.fromJson<int?>(json['stakeAmountCents']),
      sideALabel: serializer.fromJson<String?>(json['sideALabel']),
      sideBLabel: serializer.fromJson<String?>(json['sideBLabel']),
      status: serializer.fromJson<BetStatus>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<BetType>(type),
      'currency': serializer.toJson<WagerCurrency>(currency),
      'stakeText': serializer.toJson<String?>(stakeText),
      'stakeAmountCents': serializer.toJson<int?>(stakeAmountCents),
      'sideALabel': serializer.toJson<String?>(sideALabel),
      'sideBLabel': serializer.toJson<String?>(sideBLabel),
      'status': serializer.toJson<BetStatus>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bet copyWith({
    int? id,
    String? title,
    BetType? type,
    WagerCurrency? currency,
    Value<String?> stakeText = const Value.absent(),
    Value<int?> stakeAmountCents = const Value.absent(),
    Value<String?> sideALabel = const Value.absent(),
    Value<String?> sideBLabel = const Value.absent(),
    BetStatus? status,
    DateTime? createdAt,
  }) => Bet(
    id: id ?? this.id,
    title: title ?? this.title,
    type: type ?? this.type,
    currency: currency ?? this.currency,
    stakeText: stakeText.present ? stakeText.value : this.stakeText,
    stakeAmountCents: stakeAmountCents.present
        ? stakeAmountCents.value
        : this.stakeAmountCents,
    sideALabel: sideALabel.present ? sideALabel.value : this.sideALabel,
    sideBLabel: sideBLabel.present ? sideBLabel.value : this.sideBLabel,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  Bet copyWithCompanion(BetsCompanion data) {
    return Bet(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      currency: data.currency.present ? data.currency.value : this.currency,
      stakeText: data.stakeText.present ? data.stakeText.value : this.stakeText,
      stakeAmountCents: data.stakeAmountCents.present
          ? data.stakeAmountCents.value
          : this.stakeAmountCents,
      sideALabel: data.sideALabel.present
          ? data.sideALabel.value
          : this.sideALabel,
      sideBLabel: data.sideBLabel.present
          ? data.sideBLabel.value
          : this.sideBLabel,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bet(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('stakeText: $stakeText, ')
          ..write('stakeAmountCents: $stakeAmountCents, ')
          ..write('sideALabel: $sideALabel, ')
          ..write('sideBLabel: $sideBLabel, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    type,
    currency,
    stakeText,
    stakeAmountCents,
    sideALabel,
    sideBLabel,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bet &&
          other.id == this.id &&
          other.title == this.title &&
          other.type == this.type &&
          other.currency == this.currency &&
          other.stakeText == this.stakeText &&
          other.stakeAmountCents == this.stakeAmountCents &&
          other.sideALabel == this.sideALabel &&
          other.sideBLabel == this.sideBLabel &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class BetsCompanion extends UpdateCompanion<Bet> {
  final Value<int> id;
  final Value<String> title;
  final Value<BetType> type;
  final Value<WagerCurrency> currency;
  final Value<String?> stakeText;
  final Value<int?> stakeAmountCents;
  final Value<String?> sideALabel;
  final Value<String?> sideBLabel;
  final Value<BetStatus> status;
  final Value<DateTime> createdAt;
  const BetsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.currency = const Value.absent(),
    this.stakeText = const Value.absent(),
    this.stakeAmountCents = const Value.absent(),
    this.sideALabel = const Value.absent(),
    this.sideBLabel = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BetsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required BetType type,
    required WagerCurrency currency,
    this.stakeText = const Value.absent(),
    this.stakeAmountCents = const Value.absent(),
    this.sideALabel = const Value.absent(),
    this.sideBLabel = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       type = Value(type),
       currency = Value(currency);
  static Insertable<Bet> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? type,
    Expression<String>? currency,
    Expression<String>? stakeText,
    Expression<int>? stakeAmountCents,
    Expression<String>? sideALabel,
    Expression<String>? sideBLabel,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (currency != null) 'currency': currency,
      if (stakeText != null) 'stake_text': stakeText,
      if (stakeAmountCents != null) 'stake_amount_cents': stakeAmountCents,
      if (sideALabel != null) 'side_a_label': sideALabel,
      if (sideBLabel != null) 'side_b_label': sideBLabel,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BetsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<BetType>? type,
    Value<WagerCurrency>? currency,
    Value<String?>? stakeText,
    Value<int?>? stakeAmountCents,
    Value<String?>? sideALabel,
    Value<String?>? sideBLabel,
    Value<BetStatus>? status,
    Value<DateTime>? createdAt,
  }) {
    return BetsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      stakeText: stakeText ?? this.stakeText,
      stakeAmountCents: stakeAmountCents ?? this.stakeAmountCents,
      sideALabel: sideALabel ?? this.sideALabel,
      sideBLabel: sideBLabel ?? this.sideBLabel,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $BetsTable.$convertertype.toSql(type.value),
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $BetsTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (stakeText.present) {
      map['stake_text'] = Variable<String>(stakeText.value);
    }
    if (stakeAmountCents.present) {
      map['stake_amount_cents'] = Variable<int>(stakeAmountCents.value);
    }
    if (sideALabel.present) {
      map['side_a_label'] = Variable<String>(sideALabel.value);
    }
    if (sideBLabel.present) {
      map['side_b_label'] = Variable<String>(sideBLabel.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $BetsTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BetsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('stakeText: $stakeText, ')
          ..write('stakeAmountCents: $stakeAmountCents, ')
          ..write('sideALabel: $sideALabel, ')
          ..write('sideBLabel: $sideBLabel, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BetParticipantsTable extends BetParticipants
    with TableInfo<$BetParticipantsTable, BetParticipant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BetParticipantsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _betIdMeta = const VerificationMeta('betId');
  @override
  late final GeneratedColumn<int> betId = GeneratedColumn<int>(
    'bet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
    'side',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, betId, memberId, side];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bet_participants';
  @override
  VerificationContext validateIntegrity(
    Insertable<BetParticipant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bet_id')) {
      context.handle(
        _betIdMeta,
        betId.isAcceptableOrUnknown(data['bet_id']!, _betIdMeta),
      );
    } else if (isInserting) {
      context.missing(_betIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('side')) {
      context.handle(
        _sideMeta,
        side.isAcceptableOrUnknown(data['side']!, _sideMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BetParticipant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BetParticipant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      betId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bet_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      side: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side'],
      ),
    );
  }

  @override
  $BetParticipantsTable createAlias(String alias) {
    return $BetParticipantsTable(attachedDatabase, alias);
  }
}

class BetParticipant extends DataClass implements Insertable<BetParticipant> {
  final int id;
  final int betId;
  final int memberId;

  /// The stored enum name of a [PropositionSide], or null for a Competition
  /// participant. Kept as a plain column (rather than a [TypeConverter]) since
  /// converters over a nullable column add ceremony this simple flag doesn't
  /// need; [propositionSideFromDb] does the parsing where it's read.
  final String? side;
  const BetParticipant({
    required this.id,
    required this.betId,
    required this.memberId,
    this.side,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bet_id'] = Variable<int>(betId);
    map['member_id'] = Variable<int>(memberId);
    if (!nullToAbsent || side != null) {
      map['side'] = Variable<String>(side);
    }
    return map;
  }

  BetParticipantsCompanion toCompanion(bool nullToAbsent) {
    return BetParticipantsCompanion(
      id: Value(id),
      betId: Value(betId),
      memberId: Value(memberId),
      side: side == null && nullToAbsent ? const Value.absent() : Value(side),
    );
  }

  factory BetParticipant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BetParticipant(
      id: serializer.fromJson<int>(json['id']),
      betId: serializer.fromJson<int>(json['betId']),
      memberId: serializer.fromJson<int>(json['memberId']),
      side: serializer.fromJson<String?>(json['side']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'betId': serializer.toJson<int>(betId),
      'memberId': serializer.toJson<int>(memberId),
      'side': serializer.toJson<String?>(side),
    };
  }

  BetParticipant copyWith({
    int? id,
    int? betId,
    int? memberId,
    Value<String?> side = const Value.absent(),
  }) => BetParticipant(
    id: id ?? this.id,
    betId: betId ?? this.betId,
    memberId: memberId ?? this.memberId,
    side: side.present ? side.value : this.side,
  );
  BetParticipant copyWithCompanion(BetParticipantsCompanion data) {
    return BetParticipant(
      id: data.id.present ? data.id.value : this.id,
      betId: data.betId.present ? data.betId.value : this.betId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      side: data.side.present ? data.side.value : this.side,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BetParticipant(')
          ..write('id: $id, ')
          ..write('betId: $betId, ')
          ..write('memberId: $memberId, ')
          ..write('side: $side')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, betId, memberId, side);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BetParticipant &&
          other.id == this.id &&
          other.betId == this.betId &&
          other.memberId == this.memberId &&
          other.side == this.side);
}

class BetParticipantsCompanion extends UpdateCompanion<BetParticipant> {
  final Value<int> id;
  final Value<int> betId;
  final Value<int> memberId;
  final Value<String?> side;
  const BetParticipantsCompanion({
    this.id = const Value.absent(),
    this.betId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.side = const Value.absent(),
  });
  BetParticipantsCompanion.insert({
    this.id = const Value.absent(),
    required int betId,
    required int memberId,
    this.side = const Value.absent(),
  }) : betId = Value(betId),
       memberId = Value(memberId);
  static Insertable<BetParticipant> custom({
    Expression<int>? id,
    Expression<int>? betId,
    Expression<int>? memberId,
    Expression<String>? side,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (betId != null) 'bet_id': betId,
      if (memberId != null) 'member_id': memberId,
      if (side != null) 'side': side,
    });
  }

  BetParticipantsCompanion copyWith({
    Value<int>? id,
    Value<int>? betId,
    Value<int>? memberId,
    Value<String?>? side,
  }) {
    return BetParticipantsCompanion(
      id: id ?? this.id,
      betId: betId ?? this.betId,
      memberId: memberId ?? this.memberId,
      side: side ?? this.side,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (betId.present) {
      map['bet_id'] = Variable<int>(betId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BetParticipantsCompanion(')
          ..write('id: $id, ')
          ..write('betId: $betId, ')
          ..write('memberId: $memberId, ')
          ..write('side: $side')
          ..write(')'))
        .toString();
  }
}

class $DebtsTable extends Debts with TableInfo<$DebtsTable, Debt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _betIdMeta = const VerificationMeta('betId');
  @override
  late final GeneratedColumn<int> betId = GeneratedColumn<int>(
    'bet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromMemberIdMeta = const VerificationMeta(
    'fromMemberId',
  );
  @override
  late final GeneratedColumn<int> fromMemberId = GeneratedColumn<int>(
    'from_member_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toMemberIdMeta = const VerificationMeta(
    'toMemberId',
  );
  @override
  late final GeneratedColumn<int> toMemberId = GeneratedColumn<int>(
    'to_member_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fromSideLabelMeta = const VerificationMeta(
    'fromSideLabel',
  );
  @override
  late final GeneratedColumn<String> fromSideLabel = GeneratedColumn<String>(
    'from_side_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toSideLabelMeta = const VerificationMeta(
    'toSideLabel',
  );
  @override
  late final GeneratedColumn<String> toSideLabel = GeneratedColumn<String>(
    'to_side_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WagerCurrency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WagerCurrency>($DebtsTable.$convertercurrency);
  static const VerificationMeta _stakeTextMeta = const VerificationMeta(
    'stakeText',
  );
  @override
  late final GeneratedColumn<String> stakeText = GeneratedColumn<String>(
    'stake_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stakeAmountCentsMeta = const VerificationMeta(
    'stakeAmountCents',
  );
  @override
  late final GeneratedColumn<int> stakeAmountCents = GeneratedColumn<int>(
    'stake_amount_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    betId,
    fromMemberId,
    toMemberId,
    fromSideLabel,
    toSideLabel,
    currency,
    stakeText,
    stakeAmountCents,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Debt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bet_id')) {
      context.handle(
        _betIdMeta,
        betId.isAcceptableOrUnknown(data['bet_id']!, _betIdMeta),
      );
    } else if (isInserting) {
      context.missing(_betIdMeta);
    }
    if (data.containsKey('from_member_id')) {
      context.handle(
        _fromMemberIdMeta,
        fromMemberId.isAcceptableOrUnknown(
          data['from_member_id']!,
          _fromMemberIdMeta,
        ),
      );
    }
    if (data.containsKey('to_member_id')) {
      context.handle(
        _toMemberIdMeta,
        toMemberId.isAcceptableOrUnknown(
          data['to_member_id']!,
          _toMemberIdMeta,
        ),
      );
    }
    if (data.containsKey('from_side_label')) {
      context.handle(
        _fromSideLabelMeta,
        fromSideLabel.isAcceptableOrUnknown(
          data['from_side_label']!,
          _fromSideLabelMeta,
        ),
      );
    }
    if (data.containsKey('to_side_label')) {
      context.handle(
        _toSideLabelMeta,
        toSideLabel.isAcceptableOrUnknown(
          data['to_side_label']!,
          _toSideLabelMeta,
        ),
      );
    }
    if (data.containsKey('stake_text')) {
      context.handle(
        _stakeTextMeta,
        stakeText.isAcceptableOrUnknown(data['stake_text']!, _stakeTextMeta),
      );
    }
    if (data.containsKey('stake_amount_cents')) {
      context.handle(
        _stakeAmountCentsMeta,
        stakeAmountCents.isAcceptableOrUnknown(
          data['stake_amount_cents']!,
          _stakeAmountCentsMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Debt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Debt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      betId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bet_id'],
      )!,
      fromMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_member_id'],
      ),
      toMemberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_member_id'],
      ),
      fromSideLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_side_label'],
      ),
      toSideLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_side_label'],
      ),
      currency: $DebtsTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      stakeText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stake_text'],
      ),
      stakeAmountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stake_amount_cents'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DebtsTable createAlias(String alias) {
    return $DebtsTable(attachedDatabase, alias);
  }

  static TypeConverter<WagerCurrency, String> $convertercurrency =
      const WagerCurrencyConverter();
}

class Debt extends DataClass implements Insertable<Debt> {
  final int id;
  final int betId;
  final int? fromMemberId;
  final int? toMemberId;
  final String? fromSideLabel;
  final String? toSideLabel;
  final WagerCurrency currency;
  final String? stakeText;
  final int? stakeAmountCents;
  final DateTime createdAt;
  const Debt({
    required this.id,
    required this.betId,
    this.fromMemberId,
    this.toMemberId,
    this.fromSideLabel,
    this.toSideLabel,
    required this.currency,
    this.stakeText,
    this.stakeAmountCents,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bet_id'] = Variable<int>(betId);
    if (!nullToAbsent || fromMemberId != null) {
      map['from_member_id'] = Variable<int>(fromMemberId);
    }
    if (!nullToAbsent || toMemberId != null) {
      map['to_member_id'] = Variable<int>(toMemberId);
    }
    if (!nullToAbsent || fromSideLabel != null) {
      map['from_side_label'] = Variable<String>(fromSideLabel);
    }
    if (!nullToAbsent || toSideLabel != null) {
      map['to_side_label'] = Variable<String>(toSideLabel);
    }
    {
      map['currency'] = Variable<String>(
        $DebtsTable.$convertercurrency.toSql(currency),
      );
    }
    if (!nullToAbsent || stakeText != null) {
      map['stake_text'] = Variable<String>(stakeText);
    }
    if (!nullToAbsent || stakeAmountCents != null) {
      map['stake_amount_cents'] = Variable<int>(stakeAmountCents);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DebtsCompanion toCompanion(bool nullToAbsent) {
    return DebtsCompanion(
      id: Value(id),
      betId: Value(betId),
      fromMemberId: fromMemberId == null && nullToAbsent
          ? const Value.absent()
          : Value(fromMemberId),
      toMemberId: toMemberId == null && nullToAbsent
          ? const Value.absent()
          : Value(toMemberId),
      fromSideLabel: fromSideLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(fromSideLabel),
      toSideLabel: toSideLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(toSideLabel),
      currency: Value(currency),
      stakeText: stakeText == null && nullToAbsent
          ? const Value.absent()
          : Value(stakeText),
      stakeAmountCents: stakeAmountCents == null && nullToAbsent
          ? const Value.absent()
          : Value(stakeAmountCents),
      createdAt: Value(createdAt),
    );
  }

  factory Debt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Debt(
      id: serializer.fromJson<int>(json['id']),
      betId: serializer.fromJson<int>(json['betId']),
      fromMemberId: serializer.fromJson<int?>(json['fromMemberId']),
      toMemberId: serializer.fromJson<int?>(json['toMemberId']),
      fromSideLabel: serializer.fromJson<String?>(json['fromSideLabel']),
      toSideLabel: serializer.fromJson<String?>(json['toSideLabel']),
      currency: serializer.fromJson<WagerCurrency>(json['currency']),
      stakeText: serializer.fromJson<String?>(json['stakeText']),
      stakeAmountCents: serializer.fromJson<int?>(json['stakeAmountCents']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'betId': serializer.toJson<int>(betId),
      'fromMemberId': serializer.toJson<int?>(fromMemberId),
      'toMemberId': serializer.toJson<int?>(toMemberId),
      'fromSideLabel': serializer.toJson<String?>(fromSideLabel),
      'toSideLabel': serializer.toJson<String?>(toSideLabel),
      'currency': serializer.toJson<WagerCurrency>(currency),
      'stakeText': serializer.toJson<String?>(stakeText),
      'stakeAmountCents': serializer.toJson<int?>(stakeAmountCents),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Debt copyWith({
    int? id,
    int? betId,
    Value<int?> fromMemberId = const Value.absent(),
    Value<int?> toMemberId = const Value.absent(),
    Value<String?> fromSideLabel = const Value.absent(),
    Value<String?> toSideLabel = const Value.absent(),
    WagerCurrency? currency,
    Value<String?> stakeText = const Value.absent(),
    Value<int?> stakeAmountCents = const Value.absent(),
    DateTime? createdAt,
  }) => Debt(
    id: id ?? this.id,
    betId: betId ?? this.betId,
    fromMemberId: fromMemberId.present ? fromMemberId.value : this.fromMemberId,
    toMemberId: toMemberId.present ? toMemberId.value : this.toMemberId,
    fromSideLabel: fromSideLabel.present
        ? fromSideLabel.value
        : this.fromSideLabel,
    toSideLabel: toSideLabel.present ? toSideLabel.value : this.toSideLabel,
    currency: currency ?? this.currency,
    stakeText: stakeText.present ? stakeText.value : this.stakeText,
    stakeAmountCents: stakeAmountCents.present
        ? stakeAmountCents.value
        : this.stakeAmountCents,
    createdAt: createdAt ?? this.createdAt,
  );
  Debt copyWithCompanion(DebtsCompanion data) {
    return Debt(
      id: data.id.present ? data.id.value : this.id,
      betId: data.betId.present ? data.betId.value : this.betId,
      fromMemberId: data.fromMemberId.present
          ? data.fromMemberId.value
          : this.fromMemberId,
      toMemberId: data.toMemberId.present
          ? data.toMemberId.value
          : this.toMemberId,
      fromSideLabel: data.fromSideLabel.present
          ? data.fromSideLabel.value
          : this.fromSideLabel,
      toSideLabel: data.toSideLabel.present
          ? data.toSideLabel.value
          : this.toSideLabel,
      currency: data.currency.present ? data.currency.value : this.currency,
      stakeText: data.stakeText.present ? data.stakeText.value : this.stakeText,
      stakeAmountCents: data.stakeAmountCents.present
          ? data.stakeAmountCents.value
          : this.stakeAmountCents,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Debt(')
          ..write('id: $id, ')
          ..write('betId: $betId, ')
          ..write('fromMemberId: $fromMemberId, ')
          ..write('toMemberId: $toMemberId, ')
          ..write('fromSideLabel: $fromSideLabel, ')
          ..write('toSideLabel: $toSideLabel, ')
          ..write('currency: $currency, ')
          ..write('stakeText: $stakeText, ')
          ..write('stakeAmountCents: $stakeAmountCents, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    betId,
    fromMemberId,
    toMemberId,
    fromSideLabel,
    toSideLabel,
    currency,
    stakeText,
    stakeAmountCents,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Debt &&
          other.id == this.id &&
          other.betId == this.betId &&
          other.fromMemberId == this.fromMemberId &&
          other.toMemberId == this.toMemberId &&
          other.fromSideLabel == this.fromSideLabel &&
          other.toSideLabel == this.toSideLabel &&
          other.currency == this.currency &&
          other.stakeText == this.stakeText &&
          other.stakeAmountCents == this.stakeAmountCents &&
          other.createdAt == this.createdAt);
}

class DebtsCompanion extends UpdateCompanion<Debt> {
  final Value<int> id;
  final Value<int> betId;
  final Value<int?> fromMemberId;
  final Value<int?> toMemberId;
  final Value<String?> fromSideLabel;
  final Value<String?> toSideLabel;
  final Value<WagerCurrency> currency;
  final Value<String?> stakeText;
  final Value<int?> stakeAmountCents;
  final Value<DateTime> createdAt;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.betId = const Value.absent(),
    this.fromMemberId = const Value.absent(),
    this.toMemberId = const Value.absent(),
    this.fromSideLabel = const Value.absent(),
    this.toSideLabel = const Value.absent(),
    this.currency = const Value.absent(),
    this.stakeText = const Value.absent(),
    this.stakeAmountCents = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DebtsCompanion.insert({
    this.id = const Value.absent(),
    required int betId,
    this.fromMemberId = const Value.absent(),
    this.toMemberId = const Value.absent(),
    this.fromSideLabel = const Value.absent(),
    this.toSideLabel = const Value.absent(),
    required WagerCurrency currency,
    this.stakeText = const Value.absent(),
    this.stakeAmountCents = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : betId = Value(betId),
       currency = Value(currency);
  static Insertable<Debt> custom({
    Expression<int>? id,
    Expression<int>? betId,
    Expression<int>? fromMemberId,
    Expression<int>? toMemberId,
    Expression<String>? fromSideLabel,
    Expression<String>? toSideLabel,
    Expression<String>? currency,
    Expression<String>? stakeText,
    Expression<int>? stakeAmountCents,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (betId != null) 'bet_id': betId,
      if (fromMemberId != null) 'from_member_id': fromMemberId,
      if (toMemberId != null) 'to_member_id': toMemberId,
      if (fromSideLabel != null) 'from_side_label': fromSideLabel,
      if (toSideLabel != null) 'to_side_label': toSideLabel,
      if (currency != null) 'currency': currency,
      if (stakeText != null) 'stake_text': stakeText,
      if (stakeAmountCents != null) 'stake_amount_cents': stakeAmountCents,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DebtsCompanion copyWith({
    Value<int>? id,
    Value<int>? betId,
    Value<int?>? fromMemberId,
    Value<int?>? toMemberId,
    Value<String?>? fromSideLabel,
    Value<String?>? toSideLabel,
    Value<WagerCurrency>? currency,
    Value<String?>? stakeText,
    Value<int?>? stakeAmountCents,
    Value<DateTime>? createdAt,
  }) {
    return DebtsCompanion(
      id: id ?? this.id,
      betId: betId ?? this.betId,
      fromMemberId: fromMemberId ?? this.fromMemberId,
      toMemberId: toMemberId ?? this.toMemberId,
      fromSideLabel: fromSideLabel ?? this.fromSideLabel,
      toSideLabel: toSideLabel ?? this.toSideLabel,
      currency: currency ?? this.currency,
      stakeText: stakeText ?? this.stakeText,
      stakeAmountCents: stakeAmountCents ?? this.stakeAmountCents,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (betId.present) {
      map['bet_id'] = Variable<int>(betId.value);
    }
    if (fromMemberId.present) {
      map['from_member_id'] = Variable<int>(fromMemberId.value);
    }
    if (toMemberId.present) {
      map['to_member_id'] = Variable<int>(toMemberId.value);
    }
    if (fromSideLabel.present) {
      map['from_side_label'] = Variable<String>(fromSideLabel.value);
    }
    if (toSideLabel.present) {
      map['to_side_label'] = Variable<String>(toSideLabel.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $DebtsTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (stakeText.present) {
      map['stake_text'] = Variable<String>(stakeText.value);
    }
    if (stakeAmountCents.present) {
      map['stake_amount_cents'] = Variable<int>(stakeAmountCents.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtsCompanion(')
          ..write('id: $id, ')
          ..write('betId: $betId, ')
          ..write('fromMemberId: $fromMemberId, ')
          ..write('toMemberId: $toMemberId, ')
          ..write('fromSideLabel: $fromSideLabel, ')
          ..write('toSideLabel: $toSideLabel, ')
          ..write('currency: $currency, ')
          ..write('stakeText: $stakeText, ')
          ..write('stakeAmountCents: $stakeAmountCents, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $MembersTable members = $MembersTable(this);
  late final $BetsTable bets = $BetsTable(this);
  late final $BetParticipantsTable betParticipants = $BetParticipantsTable(
    this,
  );
  late final $DebtsTable debts = $DebtsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMeta,
    members,
    bets,
    betParticipants,
    debts,
  ];
}

typedef $$AppMetaTableCreateCompanionBuilder =
    AppMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppMetaTableUpdateCompanionBuilder =
    AppMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) =>
                  AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$MembersTableCreateCompanionBuilder =
    MembersCompanion Function({
      Value<int> id,
      required String name,
      required String identifier,
      Value<DateTime> createdAt,
      Value<int> wins,
      Value<int> losses,
    });
typedef $$MembersTableUpdateCompanionBuilder =
    MembersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> identifier,
      Value<DateTime> createdAt,
      Value<int> wins,
      Value<int> losses,
    });

class $$MembersTableFilterComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get identifier => $composableBuilder(
    column: $table.identifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wins => $composableBuilder(
    column: $table.wins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get losses => $composableBuilder(
    column: $table.losses,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MembersTableOrderingComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get identifier => $composableBuilder(
    column: $table.identifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wins => $composableBuilder(
    column: $table.wins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get losses => $composableBuilder(
    column: $table.losses,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableAnnotationComposer({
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

  GeneratedColumn<String> get identifier => $composableBuilder(
    column: $table.identifier,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get wins =>
      $composableBuilder(column: $table.wins, builder: (column) => column);

  GeneratedColumn<int> get losses =>
      $composableBuilder(column: $table.losses, builder: (column) => column);
}

class $$MembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembersTable,
          Member,
          $$MembersTableFilterComposer,
          $$MembersTableOrderingComposer,
          $$MembersTableAnnotationComposer,
          $$MembersTableCreateCompanionBuilder,
          $$MembersTableUpdateCompanionBuilder,
          (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
          Member,
          PrefetchHooks Function()
        > {
  $$MembersTableTableManager(_$AppDatabase db, $MembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> identifier = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> wins = const Value.absent(),
                Value<int> losses = const Value.absent(),
              }) => MembersCompanion(
                id: id,
                name: name,
                identifier: identifier,
                createdAt: createdAt,
                wins: wins,
                losses: losses,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String identifier,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> wins = const Value.absent(),
                Value<int> losses = const Value.absent(),
              }) => MembersCompanion.insert(
                id: id,
                name: name,
                identifier: identifier,
                createdAt: createdAt,
                wins: wins,
                losses: losses,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembersTable,
      Member,
      $$MembersTableFilterComposer,
      $$MembersTableOrderingComposer,
      $$MembersTableAnnotationComposer,
      $$MembersTableCreateCompanionBuilder,
      $$MembersTableUpdateCompanionBuilder,
      (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
      Member,
      PrefetchHooks Function()
    >;
typedef $$BetsTableCreateCompanionBuilder =
    BetsCompanion Function({
      Value<int> id,
      required String title,
      required BetType type,
      required WagerCurrency currency,
      Value<String?> stakeText,
      Value<int?> stakeAmountCents,
      Value<String?> sideALabel,
      Value<String?> sideBLabel,
      Value<BetStatus> status,
      Value<DateTime> createdAt,
    });
typedef $$BetsTableUpdateCompanionBuilder =
    BetsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<BetType> type,
      Value<WagerCurrency> currency,
      Value<String?> stakeText,
      Value<int?> stakeAmountCents,
      Value<String?> sideALabel,
      Value<String?> sideBLabel,
      Value<BetStatus> status,
      Value<DateTime> createdAt,
    });

class $$BetsTableFilterComposer extends Composer<_$AppDatabase, $BetsTable> {
  $$BetsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BetType, BetType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<WagerCurrency, WagerCurrency, String>
  get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get stakeText => $composableBuilder(
    column: $table.stakeText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stakeAmountCents => $composableBuilder(
    column: $table.stakeAmountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sideALabel => $composableBuilder(
    column: $table.sideALabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sideBLabel => $composableBuilder(
    column: $table.sideBLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BetStatus, BetStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BetsTableOrderingComposer extends Composer<_$AppDatabase, $BetsTable> {
  $$BetsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stakeText => $composableBuilder(
    column: $table.stakeText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stakeAmountCents => $composableBuilder(
    column: $table.stakeAmountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sideALabel => $composableBuilder(
    column: $table.sideALabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sideBLabel => $composableBuilder(
    column: $table.sideBLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BetsTable> {
  $$BetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BetType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<WagerCurrency, String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get stakeText =>
      $composableBuilder(column: $table.stakeText, builder: (column) => column);

  GeneratedColumn<int> get stakeAmountCents => $composableBuilder(
    column: $table.stakeAmountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sideALabel => $composableBuilder(
    column: $table.sideALabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sideBLabel => $composableBuilder(
    column: $table.sideBLabel,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BetStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BetsTable,
          Bet,
          $$BetsTableFilterComposer,
          $$BetsTableOrderingComposer,
          $$BetsTableAnnotationComposer,
          $$BetsTableCreateCompanionBuilder,
          $$BetsTableUpdateCompanionBuilder,
          (Bet, BaseReferences<_$AppDatabase, $BetsTable, Bet>),
          Bet,
          PrefetchHooks Function()
        > {
  $$BetsTableTableManager(_$AppDatabase db, $BetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<BetType> type = const Value.absent(),
                Value<WagerCurrency> currency = const Value.absent(),
                Value<String?> stakeText = const Value.absent(),
                Value<int?> stakeAmountCents = const Value.absent(),
                Value<String?> sideALabel = const Value.absent(),
                Value<String?> sideBLabel = const Value.absent(),
                Value<BetStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BetsCompanion(
                id: id,
                title: title,
                type: type,
                currency: currency,
                stakeText: stakeText,
                stakeAmountCents: stakeAmountCents,
                sideALabel: sideALabel,
                sideBLabel: sideBLabel,
                status: status,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required BetType type,
                required WagerCurrency currency,
                Value<String?> stakeText = const Value.absent(),
                Value<int?> stakeAmountCents = const Value.absent(),
                Value<String?> sideALabel = const Value.absent(),
                Value<String?> sideBLabel = const Value.absent(),
                Value<BetStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BetsCompanion.insert(
                id: id,
                title: title,
                type: type,
                currency: currency,
                stakeText: stakeText,
                stakeAmountCents: stakeAmountCents,
                sideALabel: sideALabel,
                sideBLabel: sideBLabel,
                status: status,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BetsTable,
      Bet,
      $$BetsTableFilterComposer,
      $$BetsTableOrderingComposer,
      $$BetsTableAnnotationComposer,
      $$BetsTableCreateCompanionBuilder,
      $$BetsTableUpdateCompanionBuilder,
      (Bet, BaseReferences<_$AppDatabase, $BetsTable, Bet>),
      Bet,
      PrefetchHooks Function()
    >;
typedef $$BetParticipantsTableCreateCompanionBuilder =
    BetParticipantsCompanion Function({
      Value<int> id,
      required int betId,
      required int memberId,
      Value<String?> side,
    });
typedef $$BetParticipantsTableUpdateCompanionBuilder =
    BetParticipantsCompanion Function({
      Value<int> id,
      Value<int> betId,
      Value<int> memberId,
      Value<String?> side,
    });

class $$BetParticipantsTableFilterComposer
    extends Composer<_$AppDatabase, $BetParticipantsTable> {
  $$BetParticipantsTableFilterComposer({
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

  ColumnFilters<int> get betId => $composableBuilder(
    column: $table.betId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BetParticipantsTableOrderingComposer
    extends Composer<_$AppDatabase, $BetParticipantsTable> {
  $$BetParticipantsTableOrderingComposer({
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

  ColumnOrderings<int> get betId => $composableBuilder(
    column: $table.betId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BetParticipantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BetParticipantsTable> {
  $$BetParticipantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get betId =>
      $composableBuilder(column: $table.betId, builder: (column) => column);

  GeneratedColumn<int> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);
}

class $$BetParticipantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BetParticipantsTable,
          BetParticipant,
          $$BetParticipantsTableFilterComposer,
          $$BetParticipantsTableOrderingComposer,
          $$BetParticipantsTableAnnotationComposer,
          $$BetParticipantsTableCreateCompanionBuilder,
          $$BetParticipantsTableUpdateCompanionBuilder,
          (
            BetParticipant,
            BaseReferences<
              _$AppDatabase,
              $BetParticipantsTable,
              BetParticipant
            >,
          ),
          BetParticipant,
          PrefetchHooks Function()
        > {
  $$BetParticipantsTableTableManager(
    _$AppDatabase db,
    $BetParticipantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BetParticipantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BetParticipantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BetParticipantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> betId = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<String?> side = const Value.absent(),
              }) => BetParticipantsCompanion(
                id: id,
                betId: betId,
                memberId: memberId,
                side: side,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int betId,
                required int memberId,
                Value<String?> side = const Value.absent(),
              }) => BetParticipantsCompanion.insert(
                id: id,
                betId: betId,
                memberId: memberId,
                side: side,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BetParticipantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BetParticipantsTable,
      BetParticipant,
      $$BetParticipantsTableFilterComposer,
      $$BetParticipantsTableOrderingComposer,
      $$BetParticipantsTableAnnotationComposer,
      $$BetParticipantsTableCreateCompanionBuilder,
      $$BetParticipantsTableUpdateCompanionBuilder,
      (
        BetParticipant,
        BaseReferences<_$AppDatabase, $BetParticipantsTable, BetParticipant>,
      ),
      BetParticipant,
      PrefetchHooks Function()
    >;
typedef $$DebtsTableCreateCompanionBuilder =
    DebtsCompanion Function({
      Value<int> id,
      required int betId,
      Value<int?> fromMemberId,
      Value<int?> toMemberId,
      Value<String?> fromSideLabel,
      Value<String?> toSideLabel,
      required WagerCurrency currency,
      Value<String?> stakeText,
      Value<int?> stakeAmountCents,
      Value<DateTime> createdAt,
    });
typedef $$DebtsTableUpdateCompanionBuilder =
    DebtsCompanion Function({
      Value<int> id,
      Value<int> betId,
      Value<int?> fromMemberId,
      Value<int?> toMemberId,
      Value<String?> fromSideLabel,
      Value<String?> toSideLabel,
      Value<WagerCurrency> currency,
      Value<String?> stakeText,
      Value<int?> stakeAmountCents,
      Value<DateTime> createdAt,
    });

class $$DebtsTableFilterComposer extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableFilterComposer({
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

  ColumnFilters<int> get betId => $composableBuilder(
    column: $table.betId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromMemberId => $composableBuilder(
    column: $table.fromMemberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toMemberId => $composableBuilder(
    column: $table.toMemberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromSideLabel => $composableBuilder(
    column: $table.fromSideLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toSideLabel => $composableBuilder(
    column: $table.toSideLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<WagerCurrency, WagerCurrency, String>
  get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get stakeText => $composableBuilder(
    column: $table.stakeText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stakeAmountCents => $composableBuilder(
    column: $table.stakeAmountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DebtsTableOrderingComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableOrderingComposer({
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

  ColumnOrderings<int> get betId => $composableBuilder(
    column: $table.betId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromMemberId => $composableBuilder(
    column: $table.fromMemberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toMemberId => $composableBuilder(
    column: $table.toMemberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromSideLabel => $composableBuilder(
    column: $table.fromSideLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toSideLabel => $composableBuilder(
    column: $table.toSideLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stakeText => $composableBuilder(
    column: $table.stakeText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stakeAmountCents => $composableBuilder(
    column: $table.stakeAmountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DebtsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get betId =>
      $composableBuilder(column: $table.betId, builder: (column) => column);

  GeneratedColumn<int> get fromMemberId => $composableBuilder(
    column: $table.fromMemberId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get toMemberId => $composableBuilder(
    column: $table.toMemberId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fromSideLabel => $composableBuilder(
    column: $table.fromSideLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toSideLabel => $composableBuilder(
    column: $table.toSideLabel,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<WagerCurrency, String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get stakeText =>
      $composableBuilder(column: $table.stakeText, builder: (column) => column);

  GeneratedColumn<int> get stakeAmountCents => $composableBuilder(
    column: $table.stakeAmountCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DebtsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DebtsTable,
          Debt,
          $$DebtsTableFilterComposer,
          $$DebtsTableOrderingComposer,
          $$DebtsTableAnnotationComposer,
          $$DebtsTableCreateCompanionBuilder,
          $$DebtsTableUpdateCompanionBuilder,
          (Debt, BaseReferences<_$AppDatabase, $DebtsTable, Debt>),
          Debt,
          PrefetchHooks Function()
        > {
  $$DebtsTableTableManager(_$AppDatabase db, $DebtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> betId = const Value.absent(),
                Value<int?> fromMemberId = const Value.absent(),
                Value<int?> toMemberId = const Value.absent(),
                Value<String?> fromSideLabel = const Value.absent(),
                Value<String?> toSideLabel = const Value.absent(),
                Value<WagerCurrency> currency = const Value.absent(),
                Value<String?> stakeText = const Value.absent(),
                Value<int?> stakeAmountCents = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DebtsCompanion(
                id: id,
                betId: betId,
                fromMemberId: fromMemberId,
                toMemberId: toMemberId,
                fromSideLabel: fromSideLabel,
                toSideLabel: toSideLabel,
                currency: currency,
                stakeText: stakeText,
                stakeAmountCents: stakeAmountCents,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int betId,
                Value<int?> fromMemberId = const Value.absent(),
                Value<int?> toMemberId = const Value.absent(),
                Value<String?> fromSideLabel = const Value.absent(),
                Value<String?> toSideLabel = const Value.absent(),
                required WagerCurrency currency,
                Value<String?> stakeText = const Value.absent(),
                Value<int?> stakeAmountCents = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DebtsCompanion.insert(
                id: id,
                betId: betId,
                fromMemberId: fromMemberId,
                toMemberId: toMemberId,
                fromSideLabel: fromSideLabel,
                toSideLabel: toSideLabel,
                currency: currency,
                stakeText: stakeText,
                stakeAmountCents: stakeAmountCents,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DebtsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DebtsTable,
      Debt,
      $$DebtsTableFilterComposer,
      $$DebtsTableOrderingComposer,
      $$DebtsTableAnnotationComposer,
      $$DebtsTableCreateCompanionBuilder,
      $$DebtsTableUpdateCompanionBuilder,
      (Debt, BaseReferences<_$AppDatabase, $DebtsTable, Debt>),
      Debt,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$BetsTableTableManager get bets => $$BetsTableTableManager(_db, _db.bets);
  $$BetParticipantsTableTableManager get betParticipants =>
      $$BetParticipantsTableTableManager(_db, _db.betParticipants);
  $$DebtsTableTableManager get debts =>
      $$DebtsTableTableManager(_db, _db.debts);
}
