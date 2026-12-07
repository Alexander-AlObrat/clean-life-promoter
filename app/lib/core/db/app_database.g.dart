// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _tblMeta = const VerificationMeta('tbl');
  @override
  late final GeneratedColumn<String> tbl = GeneratedColumn<String>(
      'tbl', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
      'op', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('upsert'));
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextTryAtMeta =
      const VerificationMeta('nextTryAt');
  @override
  late final GeneratedColumn<int> nextTryAt = GeneratedColumn<int>(
      'next_try_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        tbl,
        op,
        payload,
        status,
        version,
        attempts,
        nextTryAt,
        createdAt,
        lastError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tbl')) {
      context.handle(
          _tblMeta, tbl.isAcceptableOrUnknown(data['tbl']!, _tblMeta));
    } else if (isInserting) {
      context.missing(_tblMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
          _nextTryAtMeta,
          nextTryAt.isAcceptableOrUnknown(
              data['next_try_at']!, _nextTryAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      tbl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tbl'])!,
      op: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}op'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextTryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}next_try_at'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final String id;
  final String tbl;
  final String op;
  final String payload;
  final String status;
  final int version;
  final int attempts;
  final int nextTryAt;
  final int createdAt;
  final String? lastError;
  const OutboxData(
      {required this.id,
      required this.tbl,
      required this.op,
      required this.payload,
      required this.status,
      required this.version,
      required this.attempts,
      required this.nextTryAt,
      required this.createdAt,
      this.lastError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tbl'] = Variable<String>(tbl);
    map['op'] = Variable<String>(op);
    map['payload'] = Variable<String>(payload);
    map['status'] = Variable<String>(status);
    map['version'] = Variable<int>(version);
    map['attempts'] = Variable<int>(attempts);
    map['next_try_at'] = Variable<int>(nextTryAt);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      tbl: Value(tbl),
      op: Value(op),
      payload: Value(payload),
      status: Value(status),
      version: Value(version),
      attempts: Value(attempts),
      nextTryAt: Value(nextTryAt),
      createdAt: Value(createdAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory OutboxData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<String>(json['id']),
      tbl: serializer.fromJson<String>(json['tbl']),
      op: serializer.fromJson<String>(json['op']),
      payload: serializer.fromJson<String>(json['payload']),
      status: serializer.fromJson<String>(json['status']),
      version: serializer.fromJson<int>(json['version']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextTryAt: serializer.fromJson<int>(json['nextTryAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tbl': serializer.toJson<String>(tbl),
      'op': serializer.toJson<String>(op),
      'payload': serializer.toJson<String>(payload),
      'status': serializer.toJson<String>(status),
      'version': serializer.toJson<int>(version),
      'attempts': serializer.toJson<int>(attempts),
      'nextTryAt': serializer.toJson<int>(nextTryAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  OutboxData copyWith(
          {String? id,
          String? tbl,
          String? op,
          String? payload,
          String? status,
          int? version,
          int? attempts,
          int? nextTryAt,
          int? createdAt,
          Value<String?> lastError = const Value.absent()}) =>
      OutboxData(
        id: id ?? this.id,
        tbl: tbl ?? this.tbl,
        op: op ?? this.op,
        payload: payload ?? this.payload,
        status: status ?? this.status,
        version: version ?? this.version,
        attempts: attempts ?? this.attempts,
        nextTryAt: nextTryAt ?? this.nextTryAt,
        createdAt: createdAt ?? this.createdAt,
        lastError: lastError.present ? lastError.value : this.lastError,
      );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      tbl: data.tbl.present ? data.tbl.value : this.tbl,
      op: data.op.present ? data.op.value : this.op,
      payload: data.payload.present ? data.payload.value : this.payload,
      status: data.status.present ? data.status.value : this.status,
      version: data.version.present ? data.version.value : this.version,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('tbl: $tbl, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tbl, op, payload, status, version,
      attempts, nextTryAt, createdAt, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.tbl == this.tbl &&
          other.op == this.op &&
          other.payload == this.payload &&
          other.status == this.status &&
          other.version == this.version &&
          other.attempts == this.attempts &&
          other.nextTryAt == this.nextTryAt &&
          other.createdAt == this.createdAt &&
          other.lastError == this.lastError);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<String> id;
  final Value<String> tbl;
  final Value<String> op;
  final Value<String> payload;
  final Value<String> status;
  final Value<int> version;
  final Value<int> attempts;
  final Value<int> nextTryAt;
  final Value<int> createdAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.tbl = const Value.absent(),
    this.op = const Value.absent(),
    this.payload = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxCompanion.insert({
    required String id,
    required String tbl,
    this.op = const Value.absent(),
    required String payload,
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    required int createdAt,
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        tbl = Value(tbl),
        payload = Value(payload),
        createdAt = Value(createdAt);
  static Insertable<OutboxData> custom({
    Expression<String>? id,
    Expression<String>? tbl,
    Expression<String>? op,
    Expression<String>? payload,
    Expression<String>? status,
    Expression<int>? version,
    Expression<int>? attempts,
    Expression<int>? nextTryAt,
    Expression<int>? createdAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tbl != null) 'tbl': tbl,
      if (op != null) 'op': op,
      if (payload != null) 'payload': payload,
      if (status != null) 'status': status,
      if (version != null) 'version': version,
      if (attempts != null) 'attempts': attempts,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (createdAt != null) 'created_at': createdAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxCompanion copyWith(
      {Value<String>? id,
      Value<String>? tbl,
      Value<String>? op,
      Value<String>? payload,
      Value<String>? status,
      Value<int>? version,
      Value<int>? attempts,
      Value<int>? nextTryAt,
      Value<int>? createdAt,
      Value<String?>? lastError,
      Value<int>? rowid}) {
    return OutboxCompanion(
      id: id ?? this.id,
      tbl: tbl ?? this.tbl,
      op: op ?? this.op,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      version: version ?? this.version,
      attempts: attempts ?? this.attempts,
      nextTryAt: nextTryAt ?? this.nextTryAt,
      createdAt: createdAt ?? this.createdAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tbl.present) {
      map['tbl'] = Variable<String>(tbl.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<int>(nextTryAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('tbl: $tbl, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetaTable extends SyncMeta
    with TableInfo<$SyncMetaTable, SyncMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMetaData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SyncMetaTable createAlias(String alias) {
    return $SyncMetaTable(attachedDatabase, alias);
  }
}

class SyncMetaData extends DataClass implements Insertable<SyncMetaData> {
  final String key;
  final String value;
  const SyncMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncMetaCompanion toCompanion(bool nullToAbsent) {
    return SyncMetaCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory SyncMetaData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaData(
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

  SyncMetaData copyWith({String? key, String? value}) => SyncMetaData(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  SyncMetaData copyWithCompanion(SyncMetaCompanion data) {
    return SyncMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaData(')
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
      (other is SyncMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncMetaCompanion extends UpdateCompanion<SyncMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<SyncMetaData> custom({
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

  SyncMetaCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SyncMetaCompanion(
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
    return (StringBuffer('SyncMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FileQueueTable extends FileQueue
    with TableInfo<$FileQueueTable, FileQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localPathMeta =
      const VerificationMeta('localPath');
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
      'local_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<String> bucket = GeneratedColumn<String>(
      'bucket', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _remotePathMeta =
      const VerificationMeta('remotePath');
  @override
  late final GeneratedColumn<String> remotePath = GeneratedColumn<String>(
      'remote_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextTryAtMeta =
      const VerificationMeta('nextTryAt');
  @override
  late final GeneratedColumn<int> nextTryAt = GeneratedColumn<int>(
      'next_try_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, localPath, bucket, remotePath, attempts, nextTryAt, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_queue';
  @override
  VerificationContext validateIntegrity(Insertable<FileQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(_localPathMeta,
          localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta));
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('bucket')) {
      context.handle(_bucketMeta,
          bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta));
    } else if (isInserting) {
      context.missing(_bucketMeta);
    }
    if (data.containsKey('remote_path')) {
      context.handle(
          _remotePathMeta,
          remotePath.isAcceptableOrUnknown(
              data['remote_path']!, _remotePathMeta));
    } else if (isInserting) {
      context.missing(_remotePathMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
          _nextTryAtMeta,
          nextTryAt.isAcceptableOrUnknown(
              data['next_try_at']!, _nextTryAtMeta));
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
  FileQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      localPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_path'])!,
      bucket: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bucket'])!,
      remotePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_path'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextTryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}next_try_at'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $FileQueueTable createAlias(String alias) {
    return $FileQueueTable(attachedDatabase, alias);
  }
}

class FileQueueData extends DataClass implements Insertable<FileQueueData> {
  final String id;
  final String localPath;
  final String bucket;
  final String remotePath;
  final int attempts;
  final int nextTryAt;
  final int createdAt;
  const FileQueueData(
      {required this.id,
      required this.localPath,
      required this.bucket,
      required this.remotePath,
      required this.attempts,
      required this.nextTryAt,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['local_path'] = Variable<String>(localPath);
    map['bucket'] = Variable<String>(bucket);
    map['remote_path'] = Variable<String>(remotePath);
    map['attempts'] = Variable<int>(attempts);
    map['next_try_at'] = Variable<int>(nextTryAt);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  FileQueueCompanion toCompanion(bool nullToAbsent) {
    return FileQueueCompanion(
      id: Value(id),
      localPath: Value(localPath),
      bucket: Value(bucket),
      remotePath: Value(remotePath),
      attempts: Value(attempts),
      nextTryAt: Value(nextTryAt),
      createdAt: Value(createdAt),
    );
  }

  factory FileQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileQueueData(
      id: serializer.fromJson<String>(json['id']),
      localPath: serializer.fromJson<String>(json['localPath']),
      bucket: serializer.fromJson<String>(json['bucket']),
      remotePath: serializer.fromJson<String>(json['remotePath']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextTryAt: serializer.fromJson<int>(json['nextTryAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'localPath': serializer.toJson<String>(localPath),
      'bucket': serializer.toJson<String>(bucket),
      'remotePath': serializer.toJson<String>(remotePath),
      'attempts': serializer.toJson<int>(attempts),
      'nextTryAt': serializer.toJson<int>(nextTryAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  FileQueueData copyWith(
          {String? id,
          String? localPath,
          String? bucket,
          String? remotePath,
          int? attempts,
          int? nextTryAt,
          int? createdAt}) =>
      FileQueueData(
        id: id ?? this.id,
        localPath: localPath ?? this.localPath,
        bucket: bucket ?? this.bucket,
        remotePath: remotePath ?? this.remotePath,
        attempts: attempts ?? this.attempts,
        nextTryAt: nextTryAt ?? this.nextTryAt,
        createdAt: createdAt ?? this.createdAt,
      );
  FileQueueData copyWithCompanion(FileQueueCompanion data) {
    return FileQueueData(
      id: data.id.present ? data.id.value : this.id,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      remotePath:
          data.remotePath.present ? data.remotePath.value : this.remotePath,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileQueueData(')
          ..write('id: $id, ')
          ..write('localPath: $localPath, ')
          ..write('bucket: $bucket, ')
          ..write('remotePath: $remotePath, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, localPath, bucket, remotePath, attempts, nextTryAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileQueueData &&
          other.id == this.id &&
          other.localPath == this.localPath &&
          other.bucket == this.bucket &&
          other.remotePath == this.remotePath &&
          other.attempts == this.attempts &&
          other.nextTryAt == this.nextTryAt &&
          other.createdAt == this.createdAt);
}

class FileQueueCompanion extends UpdateCompanion<FileQueueData> {
  final Value<String> id;
  final Value<String> localPath;
  final Value<String> bucket;
  final Value<String> remotePath;
  final Value<int> attempts;
  final Value<int> nextTryAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const FileQueueCompanion({
    this.id = const Value.absent(),
    this.localPath = const Value.absent(),
    this.bucket = const Value.absent(),
    this.remotePath = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FileQueueCompanion.insert({
    required String id,
    required String localPath,
    required String bucket,
    required String remotePath,
    this.attempts = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        localPath = Value(localPath),
        bucket = Value(bucket),
        remotePath = Value(remotePath),
        createdAt = Value(createdAt);
  static Insertable<FileQueueData> custom({
    Expression<String>? id,
    Expression<String>? localPath,
    Expression<String>? bucket,
    Expression<String>? remotePath,
    Expression<int>? attempts,
    Expression<int>? nextTryAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localPath != null) 'local_path': localPath,
      if (bucket != null) 'bucket': bucket,
      if (remotePath != null) 'remote_path': remotePath,
      if (attempts != null) 'attempts': attempts,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FileQueueCompanion copyWith(
      {Value<String>? id,
      Value<String>? localPath,
      Value<String>? bucket,
      Value<String>? remotePath,
      Value<int>? attempts,
      Value<int>? nextTryAt,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return FileQueueCompanion(
      id: id ?? this.id,
      localPath: localPath ?? this.localPath,
      bucket: bucket ?? this.bucket,
      remotePath: remotePath ?? this.remotePath,
      attempts: attempts ?? this.attempts,
      nextTryAt: nextTryAt ?? this.nextTryAt,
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
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<String>(bucket.value);
    }
    if (remotePath.present) {
      map['remote_path'] = Variable<String>(remotePath.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<int>(nextTryAt.value);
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
    return (StringBuffer('FileQueueCompanion(')
          ..write('id: $id, ')
          ..write('localPath: $localPath, ')
          ..write('bucket: $bucket, ')
          ..write('remotePath: $remotePath, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SupermarketsTable extends Supermarkets
    with TableInfo<$SupermarketsTable, Supermarket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupermarketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chainMeta = const VerificationMeta('chain');
  @override
  late final GeneratedColumn<String> chain = GeneratedColumn<String>(
      'chain', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
      'lat', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
      'lng', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _radiusMMeta =
      const VerificationMeta('radiusM');
  @override
  late final GeneratedColumn<int> radiusM = GeneratedColumn<int>(
      'radius_m', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(150));
  static const VerificationMeta _assignedMeta =
      const VerificationMeta('assigned');
  @override
  late final GeneratedColumn<bool> assigned = GeneratedColumn<bool>(
      'assigned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("assigned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _shiftStartMeta =
      const VerificationMeta('shiftStart');
  @override
  late final GeneratedColumn<String> shiftStart = GeneratedColumn<String>(
      'shift_start', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _shiftEndMeta =
      const VerificationMeta('shiftEnd');
  @override
  late final GeneratedColumn<String> shiftEnd = GeneratedColumn<String>(
      'shift_end', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        chain,
        city,
        lat,
        lng,
        radiusM,
        assigned,
        shiftStart,
        shiftEnd
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supermarkets';
  @override
  VerificationContext validateIntegrity(Insertable<Supermarket> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('chain')) {
      context.handle(
          _chainMeta, chain.isAcceptableOrUnknown(data['chain']!, _chainMeta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('lat')) {
      context.handle(
          _latMeta, lat.isAcceptableOrUnknown(data['lat']!, _latMeta));
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
          _lngMeta, lng.isAcceptableOrUnknown(data['lng']!, _lngMeta));
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('radius_m')) {
      context.handle(_radiusMMeta,
          radiusM.isAcceptableOrUnknown(data['radius_m']!, _radiusMMeta));
    }
    if (data.containsKey('assigned')) {
      context.handle(_assignedMeta,
          assigned.isAcceptableOrUnknown(data['assigned']!, _assignedMeta));
    }
    if (data.containsKey('shift_start')) {
      context.handle(
          _shiftStartMeta,
          shiftStart.isAcceptableOrUnknown(
              data['shift_start']!, _shiftStartMeta));
    }
    if (data.containsKey('shift_end')) {
      context.handle(_shiftEndMeta,
          shiftEnd.isAcceptableOrUnknown(data['shift_end']!, _shiftEndMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Supermarket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supermarket(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      chain: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}chain']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      lat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lat'])!,
      lng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lng'])!,
      radiusM: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}radius_m'])!,
      assigned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}assigned'])!,
      shiftStart: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shift_start']),
      shiftEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shift_end']),
    );
  }

  @override
  $SupermarketsTable createAlias(String alias) {
    return $SupermarketsTable(attachedDatabase, alias);
  }
}

class Supermarket extends DataClass implements Insertable<Supermarket> {
  final String id;
  final String name;
  final String? chain;
  final String? city;
  final double lat;
  final double lng;
  final int radiusM;
  final bool assigned;
  final String? shiftStart;
  final String? shiftEnd;
  const Supermarket(
      {required this.id,
      required this.name,
      this.chain,
      this.city,
      required this.lat,
      required this.lng,
      required this.radiusM,
      required this.assigned,
      this.shiftStart,
      this.shiftEnd});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || chain != null) {
      map['chain'] = Variable<String>(chain);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['radius_m'] = Variable<int>(radiusM);
    map['assigned'] = Variable<bool>(assigned);
    if (!nullToAbsent || shiftStart != null) {
      map['shift_start'] = Variable<String>(shiftStart);
    }
    if (!nullToAbsent || shiftEnd != null) {
      map['shift_end'] = Variable<String>(shiftEnd);
    }
    return map;
  }

  SupermarketsCompanion toCompanion(bool nullToAbsent) {
    return SupermarketsCompanion(
      id: Value(id),
      name: Value(name),
      chain:
          chain == null && nullToAbsent ? const Value.absent() : Value(chain),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      lat: Value(lat),
      lng: Value(lng),
      radiusM: Value(radiusM),
      assigned: Value(assigned),
      shiftStart: shiftStart == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftStart),
      shiftEnd: shiftEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftEnd),
    );
  }

  factory Supermarket.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supermarket(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      chain: serializer.fromJson<String?>(json['chain']),
      city: serializer.fromJson<String?>(json['city']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      radiusM: serializer.fromJson<int>(json['radiusM']),
      assigned: serializer.fromJson<bool>(json['assigned']),
      shiftStart: serializer.fromJson<String?>(json['shiftStart']),
      shiftEnd: serializer.fromJson<String?>(json['shiftEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'chain': serializer.toJson<String?>(chain),
      'city': serializer.toJson<String?>(city),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'radiusM': serializer.toJson<int>(radiusM),
      'assigned': serializer.toJson<bool>(assigned),
      'shiftStart': serializer.toJson<String?>(shiftStart),
      'shiftEnd': serializer.toJson<String?>(shiftEnd),
    };
  }

  Supermarket copyWith(
          {String? id,
          String? name,
          Value<String?> chain = const Value.absent(),
          Value<String?> city = const Value.absent(),
          double? lat,
          double? lng,
          int? radiusM,
          bool? assigned,
          Value<String?> shiftStart = const Value.absent(),
          Value<String?> shiftEnd = const Value.absent()}) =>
      Supermarket(
        id: id ?? this.id,
        name: name ?? this.name,
        chain: chain.present ? chain.value : this.chain,
        city: city.present ? city.value : this.city,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        radiusM: radiusM ?? this.radiusM,
        assigned: assigned ?? this.assigned,
        shiftStart: shiftStart.present ? shiftStart.value : this.shiftStart,
        shiftEnd: shiftEnd.present ? shiftEnd.value : this.shiftEnd,
      );
  Supermarket copyWithCompanion(SupermarketsCompanion data) {
    return Supermarket(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      chain: data.chain.present ? data.chain.value : this.chain,
      city: data.city.present ? data.city.value : this.city,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      radiusM: data.radiusM.present ? data.radiusM.value : this.radiusM,
      assigned: data.assigned.present ? data.assigned.value : this.assigned,
      shiftStart:
          data.shiftStart.present ? data.shiftStart.value : this.shiftStart,
      shiftEnd: data.shiftEnd.present ? data.shiftEnd.value : this.shiftEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supermarket(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('chain: $chain, ')
          ..write('city: $city, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('radiusM: $radiusM, ')
          ..write('assigned: $assigned, ')
          ..write('shiftStart: $shiftStart, ')
          ..write('shiftEnd: $shiftEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, chain, city, lat, lng, radiusM, assigned, shiftStart, shiftEnd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supermarket &&
          other.id == this.id &&
          other.name == this.name &&
          other.chain == this.chain &&
          other.city == this.city &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.radiusM == this.radiusM &&
          other.assigned == this.assigned &&
          other.shiftStart == this.shiftStart &&
          other.shiftEnd == this.shiftEnd);
}

class SupermarketsCompanion extends UpdateCompanion<Supermarket> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> chain;
  final Value<String?> city;
  final Value<double> lat;
  final Value<double> lng;
  final Value<int> radiusM;
  final Value<bool> assigned;
  final Value<String?> shiftStart;
  final Value<String?> shiftEnd;
  final Value<int> rowid;
  const SupermarketsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.chain = const Value.absent(),
    this.city = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.radiusM = const Value.absent(),
    this.assigned = const Value.absent(),
    this.shiftStart = const Value.absent(),
    this.shiftEnd = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SupermarketsCompanion.insert({
    required String id,
    required String name,
    this.chain = const Value.absent(),
    this.city = const Value.absent(),
    required double lat,
    required double lng,
    this.radiusM = const Value.absent(),
    this.assigned = const Value.absent(),
    this.shiftStart = const Value.absent(),
    this.shiftEnd = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        lat = Value(lat),
        lng = Value(lng);
  static Insertable<Supermarket> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? chain,
    Expression<String>? city,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? radiusM,
    Expression<bool>? assigned,
    Expression<String>? shiftStart,
    Expression<String>? shiftEnd,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (chain != null) 'chain': chain,
      if (city != null) 'city': city,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (radiusM != null) 'radius_m': radiusM,
      if (assigned != null) 'assigned': assigned,
      if (shiftStart != null) 'shift_start': shiftStart,
      if (shiftEnd != null) 'shift_end': shiftEnd,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SupermarketsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? chain,
      Value<String?>? city,
      Value<double>? lat,
      Value<double>? lng,
      Value<int>? radiusM,
      Value<bool>? assigned,
      Value<String?>? shiftStart,
      Value<String?>? shiftEnd,
      Value<int>? rowid}) {
    return SupermarketsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      chain: chain ?? this.chain,
      city: city ?? this.city,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      radiusM: radiusM ?? this.radiusM,
      assigned: assigned ?? this.assigned,
      shiftStart: shiftStart ?? this.shiftStart,
      shiftEnd: shiftEnd ?? this.shiftEnd,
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
    if (chain.present) {
      map['chain'] = Variable<String>(chain.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (radiusM.present) {
      map['radius_m'] = Variable<int>(radiusM.value);
    }
    if (assigned.present) {
      map['assigned'] = Variable<bool>(assigned.value);
    }
    if (shiftStart.present) {
      map['shift_start'] = Variable<String>(shiftStart.value);
    }
    if (shiftEnd.present) {
      map['shift_end'] = Variable<String>(shiftEnd.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupermarketsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('chain: $chain, ')
          ..write('city: $city, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('radiusM: $radiusM, ')
          ..write('assigned: $assigned, ')
          ..write('shiftStart: $shiftStart, ')
          ..write('shiftEnd: $shiftEnd, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
      'sku', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
      'price', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
      'unit', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, name, sku, price, unit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(Insertable<Product> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
          _skuMeta, sku.isAcceptableOrUnknown(data['sku']!, _skuMeta));
    }
    if (data.containsKey('price')) {
      context.handle(
          _priceMeta, price.isAcceptableOrUnknown(data['price']!, _priceMeta));
    }
    if (data.containsKey('unit')) {
      context.handle(
          _unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sku: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sku']),
      price: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price'])!,
      unit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit']),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String name;
  final String? sku;
  final double price;
  final String? unit;
  const Product(
      {required this.id,
      required this.name,
      this.sku,
      required this.price,
      this.unit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    map['price'] = Variable<double>(price);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      name: Value(name),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      price: Value(price),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
    );
  }

  factory Product.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sku: serializer.fromJson<String?>(json['sku']),
      price: serializer.fromJson<double>(json['price']),
      unit: serializer.fromJson<String?>(json['unit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sku': serializer.toJson<String?>(sku),
      'price': serializer.toJson<double>(price),
      'unit': serializer.toJson<String?>(unit),
    };
  }

  Product copyWith(
          {String? id,
          String? name,
          Value<String?> sku = const Value.absent(),
          double? price,
          Value<String?> unit = const Value.absent()}) =>
      Product(
        id: id ?? this.id,
        name: name ?? this.name,
        sku: sku.present ? sku.value : this.sku,
        price: price ?? this.price,
        unit: unit.present ? unit.value : this.unit,
      );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sku: data.sku.present ? data.sku.value : this.sku,
      price: data.price.present ? data.price.value : this.price,
      unit: data.unit.present ? data.unit.value : this.unit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sku: $sku, ')
          ..write('price: $price, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sku, price, unit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.name == this.name &&
          other.sku == this.sku &&
          other.price == this.price &&
          other.unit == this.unit);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> sku;
  final Value<double> price;
  final Value<String?> unit;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sku = const Value.absent(),
    this.price = const Value.absent(),
    this.unit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String name,
    this.sku = const Value.absent(),
    this.price = const Value.absent(),
    this.unit = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? sku,
    Expression<double>? price,
    Expression<String>? unit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sku != null) 'sku': sku,
      if (price != null) 'price': price,
      if (unit != null) 'unit': unit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? sku,
      Value<double>? price,
      Value<String?>? unit,
      Value<int>? rowid}) {
    return ProductsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      unit: unit ?? this.unit,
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
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sku: $sku, ')
          ..write('price: $price, ')
          ..write('unit: $unit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceTable extends Attendance
    with TableInfo<$AttendanceTable, AttendanceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supermarketIdMeta =
      const VerificationMeta('supermarketId');
  @override
  late final GeneratedColumn<String> supermarketId = GeneratedColumn<String>(
      'supermarket_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _shiftIdxMeta =
      const VerificationMeta('shiftIdx');
  @override
  late final GeneratedColumn<int> shiftIdx = GeneratedColumn<int>(
      'shift_idx', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _inClientTimeMeta =
      const VerificationMeta('inClientTime');
  @override
  late final GeneratedColumn<String> inClientTime = GeneratedColumn<String>(
      'in_client_time', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _inLatMeta = const VerificationMeta('inLat');
  @override
  late final GeneratedColumn<double> inLat = GeneratedColumn<double>(
      'in_lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _inLngMeta = const VerificationMeta('inLng');
  @override
  late final GeneratedColumn<double> inLng = GeneratedColumn<double>(
      'in_lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _inOfflineMeta =
      const VerificationMeta('inOffline');
  @override
  late final GeneratedColumn<bool> inOffline = GeneratedColumn<bool>(
      'in_offline', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("in_offline" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _mockedMeta = const VerificationMeta('mocked');
  @override
  late final GeneratedColumn<bool> mocked = GeneratedColumn<bool>(
      'mocked', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("mocked" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _outClientTimeMeta =
      const VerificationMeta('outClientTime');
  @override
  late final GeneratedColumn<String> outClientTime = GeneratedColumn<String>(
      'out_client_time', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _outLatMeta = const VerificationMeta('outLat');
  @override
  late final GeneratedColumn<double> outLat = GeneratedColumn<double>(
      'out_lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _outLngMeta = const VerificationMeta('outLng');
  @override
  late final GeneratedColumn<double> outLng = GeneratedColumn<double>(
      'out_lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _minutesMeta =
      const VerificationMeta('minutes');
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
      'minutes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _lateMeta = const VerificationMeta('late');
  @override
  late final GeneratedColumn<bool> late = GeneratedColumn<bool>(
      'late', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("late" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _lateMinutesMeta =
      const VerificationMeta('lateMinutes');
  @override
  late final GeneratedColumn<int> lateMinutes = GeneratedColumn<int>(
      'late_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _flaggedMeta =
      const VerificationMeta('flagged');
  @override
  late final GeneratedColumn<bool> flagged = GeneratedColumn<bool>(
      'flagged', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("flagged" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _flagReasonMeta =
      const VerificationMeta('flagReason');
  @override
  late final GeneratedColumn<String> flagReason = GeneratedColumn<String>(
      'flag_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _syncErrorMeta =
      const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
      'sync_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        supermarketId,
        shiftIdx,
        inClientTime,
        inLat,
        inLng,
        inOffline,
        mocked,
        outClientTime,
        outLat,
        outLng,
        minutes,
        status,
        late,
        lateMinutes,
        flagged,
        flagReason,
        syncState,
        syncError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance';
  @override
  VerificationContext validateIntegrity(Insertable<AttendanceData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('supermarket_id')) {
      context.handle(
          _supermarketIdMeta,
          supermarketId.isAcceptableOrUnknown(
              data['supermarket_id']!, _supermarketIdMeta));
    }
    if (data.containsKey('shift_idx')) {
      context.handle(_shiftIdxMeta,
          shiftIdx.isAcceptableOrUnknown(data['shift_idx']!, _shiftIdxMeta));
    }
    if (data.containsKey('in_client_time')) {
      context.handle(
          _inClientTimeMeta,
          inClientTime.isAcceptableOrUnknown(
              data['in_client_time']!, _inClientTimeMeta));
    } else if (isInserting) {
      context.missing(_inClientTimeMeta);
    }
    if (data.containsKey('in_lat')) {
      context.handle(
          _inLatMeta, inLat.isAcceptableOrUnknown(data['in_lat']!, _inLatMeta));
    }
    if (data.containsKey('in_lng')) {
      context.handle(
          _inLngMeta, inLng.isAcceptableOrUnknown(data['in_lng']!, _inLngMeta));
    }
    if (data.containsKey('in_offline')) {
      context.handle(_inOfflineMeta,
          inOffline.isAcceptableOrUnknown(data['in_offline']!, _inOfflineMeta));
    }
    if (data.containsKey('mocked')) {
      context.handle(_mockedMeta,
          mocked.isAcceptableOrUnknown(data['mocked']!, _mockedMeta));
    }
    if (data.containsKey('out_client_time')) {
      context.handle(
          _outClientTimeMeta,
          outClientTime.isAcceptableOrUnknown(
              data['out_client_time']!, _outClientTimeMeta));
    }
    if (data.containsKey('out_lat')) {
      context.handle(_outLatMeta,
          outLat.isAcceptableOrUnknown(data['out_lat']!, _outLatMeta));
    }
    if (data.containsKey('out_lng')) {
      context.handle(_outLngMeta,
          outLng.isAcceptableOrUnknown(data['out_lng']!, _outLngMeta));
    }
    if (data.containsKey('minutes')) {
      context.handle(_minutesMeta,
          minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('late')) {
      context.handle(
          _lateMeta, late.isAcceptableOrUnknown(data['late']!, _lateMeta));
    }
    if (data.containsKey('late_minutes')) {
      context.handle(
          _lateMinutesMeta,
          lateMinutes.isAcceptableOrUnknown(
              data['late_minutes']!, _lateMinutesMeta));
    }
    if (data.containsKey('flagged')) {
      context.handle(_flaggedMeta,
          flagged.isAcceptableOrUnknown(data['flagged']!, _flaggedMeta));
    }
    if (data.containsKey('flag_reason')) {
      context.handle(
          _flagReasonMeta,
          flagReason.isAcceptableOrUnknown(
              data['flag_reason']!, _flagReasonMeta));
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta,
          syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      supermarketId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}supermarket_id']),
      shiftIdx: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}shift_idx'])!,
      inClientTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}in_client_time'])!,
      inLat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}in_lat']),
      inLng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}in_lng']),
      inOffline: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}in_offline'])!,
      mocked: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}mocked'])!,
      outClientTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}out_client_time']),
      outLat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}out_lat']),
      outLng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}out_lng']),
      minutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}minutes']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      late: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}late'])!,
      lateMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}late_minutes'])!,
      flagged: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}flagged'])!,
      flagReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}flag_reason']),
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      syncError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $AttendanceTable createAlias(String alias) {
    return $AttendanceTable(attachedDatabase, alias);
  }
}

class AttendanceData extends DataClass implements Insertable<AttendanceData> {
  final String id;
  final String? supermarketId;
  final int shiftIdx;
  final String inClientTime;
  final double? inLat;
  final double? inLng;
  final bool inOffline;
  final bool mocked;
  final String? outClientTime;
  final double? outLat;
  final double? outLng;
  final int? minutes;
  final String status;
  final bool late;
  final int lateMinutes;
  final bool flagged;
  final String? flagReason;
  final String syncState;
  final String? syncError;
  const AttendanceData(
      {required this.id,
      this.supermarketId,
      required this.shiftIdx,
      required this.inClientTime,
      this.inLat,
      this.inLng,
      required this.inOffline,
      required this.mocked,
      this.outClientTime,
      this.outLat,
      this.outLng,
      this.minutes,
      required this.status,
      required this.late,
      required this.lateMinutes,
      required this.flagged,
      this.flagReason,
      required this.syncState,
      this.syncError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || supermarketId != null) {
      map['supermarket_id'] = Variable<String>(supermarketId);
    }
    map['shift_idx'] = Variable<int>(shiftIdx);
    map['in_client_time'] = Variable<String>(inClientTime);
    if (!nullToAbsent || inLat != null) {
      map['in_lat'] = Variable<double>(inLat);
    }
    if (!nullToAbsent || inLng != null) {
      map['in_lng'] = Variable<double>(inLng);
    }
    map['in_offline'] = Variable<bool>(inOffline);
    map['mocked'] = Variable<bool>(mocked);
    if (!nullToAbsent || outClientTime != null) {
      map['out_client_time'] = Variable<String>(outClientTime);
    }
    if (!nullToAbsent || outLat != null) {
      map['out_lat'] = Variable<double>(outLat);
    }
    if (!nullToAbsent || outLng != null) {
      map['out_lng'] = Variable<double>(outLng);
    }
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<int>(minutes);
    }
    map['status'] = Variable<String>(status);
    map['late'] = Variable<bool>(late);
    map['late_minutes'] = Variable<int>(lateMinutes);
    map['flagged'] = Variable<bool>(flagged);
    if (!nullToAbsent || flagReason != null) {
      map['flag_reason'] = Variable<String>(flagReason);
    }
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  AttendanceCompanion toCompanion(bool nullToAbsent) {
    return AttendanceCompanion(
      id: Value(id),
      supermarketId: supermarketId == null && nullToAbsent
          ? const Value.absent()
          : Value(supermarketId),
      shiftIdx: Value(shiftIdx),
      inClientTime: Value(inClientTime),
      inLat:
          inLat == null && nullToAbsent ? const Value.absent() : Value(inLat),
      inLng:
          inLng == null && nullToAbsent ? const Value.absent() : Value(inLng),
      inOffline: Value(inOffline),
      mocked: Value(mocked),
      outClientTime: outClientTime == null && nullToAbsent
          ? const Value.absent()
          : Value(outClientTime),
      outLat:
          outLat == null && nullToAbsent ? const Value.absent() : Value(outLat),
      outLng:
          outLng == null && nullToAbsent ? const Value.absent() : Value(outLng),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
      status: Value(status),
      late: Value(late),
      lateMinutes: Value(lateMinutes),
      flagged: Value(flagged),
      flagReason: flagReason == null && nullToAbsent
          ? const Value.absent()
          : Value(flagReason),
      syncState: Value(syncState),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
    );
  }

  factory AttendanceData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceData(
      id: serializer.fromJson<String>(json['id']),
      supermarketId: serializer.fromJson<String?>(json['supermarketId']),
      shiftIdx: serializer.fromJson<int>(json['shiftIdx']),
      inClientTime: serializer.fromJson<String>(json['inClientTime']),
      inLat: serializer.fromJson<double?>(json['inLat']),
      inLng: serializer.fromJson<double?>(json['inLng']),
      inOffline: serializer.fromJson<bool>(json['inOffline']),
      mocked: serializer.fromJson<bool>(json['mocked']),
      outClientTime: serializer.fromJson<String?>(json['outClientTime']),
      outLat: serializer.fromJson<double?>(json['outLat']),
      outLng: serializer.fromJson<double?>(json['outLng']),
      minutes: serializer.fromJson<int?>(json['minutes']),
      status: serializer.fromJson<String>(json['status']),
      late: serializer.fromJson<bool>(json['late']),
      lateMinutes: serializer.fromJson<int>(json['lateMinutes']),
      flagged: serializer.fromJson<bool>(json['flagged']),
      flagReason: serializer.fromJson<String?>(json['flagReason']),
      syncState: serializer.fromJson<String>(json['syncState']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'supermarketId': serializer.toJson<String?>(supermarketId),
      'shiftIdx': serializer.toJson<int>(shiftIdx),
      'inClientTime': serializer.toJson<String>(inClientTime),
      'inLat': serializer.toJson<double?>(inLat),
      'inLng': serializer.toJson<double?>(inLng),
      'inOffline': serializer.toJson<bool>(inOffline),
      'mocked': serializer.toJson<bool>(mocked),
      'outClientTime': serializer.toJson<String?>(outClientTime),
      'outLat': serializer.toJson<double?>(outLat),
      'outLng': serializer.toJson<double?>(outLng),
      'minutes': serializer.toJson<int?>(minutes),
      'status': serializer.toJson<String>(status),
      'late': serializer.toJson<bool>(late),
      'lateMinutes': serializer.toJson<int>(lateMinutes),
      'flagged': serializer.toJson<bool>(flagged),
      'flagReason': serializer.toJson<String?>(flagReason),
      'syncState': serializer.toJson<String>(syncState),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  AttendanceData copyWith(
          {String? id,
          Value<String?> supermarketId = const Value.absent(),
          int? shiftIdx,
          String? inClientTime,
          Value<double?> inLat = const Value.absent(),
          Value<double?> inLng = const Value.absent(),
          bool? inOffline,
          bool? mocked,
          Value<String?> outClientTime = const Value.absent(),
          Value<double?> outLat = const Value.absent(),
          Value<double?> outLng = const Value.absent(),
          Value<int?> minutes = const Value.absent(),
          String? status,
          bool? late,
          int? lateMinutes,
          bool? flagged,
          Value<String?> flagReason = const Value.absent(),
          String? syncState,
          Value<String?> syncError = const Value.absent()}) =>
      AttendanceData(
        id: id ?? this.id,
        supermarketId:
            supermarketId.present ? supermarketId.value : this.supermarketId,
        shiftIdx: shiftIdx ?? this.shiftIdx,
        inClientTime: inClientTime ?? this.inClientTime,
        inLat: inLat.present ? inLat.value : this.inLat,
        inLng: inLng.present ? inLng.value : this.inLng,
        inOffline: inOffline ?? this.inOffline,
        mocked: mocked ?? this.mocked,
        outClientTime:
            outClientTime.present ? outClientTime.value : this.outClientTime,
        outLat: outLat.present ? outLat.value : this.outLat,
        outLng: outLng.present ? outLng.value : this.outLng,
        minutes: minutes.present ? minutes.value : this.minutes,
        status: status ?? this.status,
        late: late ?? this.late,
        lateMinutes: lateMinutes ?? this.lateMinutes,
        flagged: flagged ?? this.flagged,
        flagReason: flagReason.present ? flagReason.value : this.flagReason,
        syncState: syncState ?? this.syncState,
        syncError: syncError.present ? syncError.value : this.syncError,
      );
  AttendanceData copyWithCompanion(AttendanceCompanion data) {
    return AttendanceData(
      id: data.id.present ? data.id.value : this.id,
      supermarketId: data.supermarketId.present
          ? data.supermarketId.value
          : this.supermarketId,
      shiftIdx: data.shiftIdx.present ? data.shiftIdx.value : this.shiftIdx,
      inClientTime: data.inClientTime.present
          ? data.inClientTime.value
          : this.inClientTime,
      inLat: data.inLat.present ? data.inLat.value : this.inLat,
      inLng: data.inLng.present ? data.inLng.value : this.inLng,
      inOffline: data.inOffline.present ? data.inOffline.value : this.inOffline,
      mocked: data.mocked.present ? data.mocked.value : this.mocked,
      outClientTime: data.outClientTime.present
          ? data.outClientTime.value
          : this.outClientTime,
      outLat: data.outLat.present ? data.outLat.value : this.outLat,
      outLng: data.outLng.present ? data.outLng.value : this.outLng,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      status: data.status.present ? data.status.value : this.status,
      late: data.late.present ? data.late.value : this.late,
      lateMinutes:
          data.lateMinutes.present ? data.lateMinutes.value : this.lateMinutes,
      flagged: data.flagged.present ? data.flagged.value : this.flagged,
      flagReason:
          data.flagReason.present ? data.flagReason.value : this.flagReason,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceData(')
          ..write('id: $id, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('shiftIdx: $shiftIdx, ')
          ..write('inClientTime: $inClientTime, ')
          ..write('inLat: $inLat, ')
          ..write('inLng: $inLng, ')
          ..write('inOffline: $inOffline, ')
          ..write('mocked: $mocked, ')
          ..write('outClientTime: $outClientTime, ')
          ..write('outLat: $outLat, ')
          ..write('outLng: $outLng, ')
          ..write('minutes: $minutes, ')
          ..write('status: $status, ')
          ..write('late: $late, ')
          ..write('lateMinutes: $lateMinutes, ')
          ..write('flagged: $flagged, ')
          ..write('flagReason: $flagReason, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      supermarketId,
      shiftIdx,
      inClientTime,
      inLat,
      inLng,
      inOffline,
      mocked,
      outClientTime,
      outLat,
      outLng,
      minutes,
      status,
      late,
      lateMinutes,
      flagged,
      flagReason,
      syncState,
      syncError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceData &&
          other.id == this.id &&
          other.supermarketId == this.supermarketId &&
          other.shiftIdx == this.shiftIdx &&
          other.inClientTime == this.inClientTime &&
          other.inLat == this.inLat &&
          other.inLng == this.inLng &&
          other.inOffline == this.inOffline &&
          other.mocked == this.mocked &&
          other.outClientTime == this.outClientTime &&
          other.outLat == this.outLat &&
          other.outLng == this.outLng &&
          other.minutes == this.minutes &&
          other.status == this.status &&
          other.late == this.late &&
          other.lateMinutes == this.lateMinutes &&
          other.flagged == this.flagged &&
          other.flagReason == this.flagReason &&
          other.syncState == this.syncState &&
          other.syncError == this.syncError);
}

class AttendanceCompanion extends UpdateCompanion<AttendanceData> {
  final Value<String> id;
  final Value<String?> supermarketId;
  final Value<int> shiftIdx;
  final Value<String> inClientTime;
  final Value<double?> inLat;
  final Value<double?> inLng;
  final Value<bool> inOffline;
  final Value<bool> mocked;
  final Value<String?> outClientTime;
  final Value<double?> outLat;
  final Value<double?> outLng;
  final Value<int?> minutes;
  final Value<String> status;
  final Value<bool> late;
  final Value<int> lateMinutes;
  final Value<bool> flagged;
  final Value<String?> flagReason;
  final Value<String> syncState;
  final Value<String?> syncError;
  final Value<int> rowid;
  const AttendanceCompanion({
    this.id = const Value.absent(),
    this.supermarketId = const Value.absent(),
    this.shiftIdx = const Value.absent(),
    this.inClientTime = const Value.absent(),
    this.inLat = const Value.absent(),
    this.inLng = const Value.absent(),
    this.inOffline = const Value.absent(),
    this.mocked = const Value.absent(),
    this.outClientTime = const Value.absent(),
    this.outLat = const Value.absent(),
    this.outLng = const Value.absent(),
    this.minutes = const Value.absent(),
    this.status = const Value.absent(),
    this.late = const Value.absent(),
    this.lateMinutes = const Value.absent(),
    this.flagged = const Value.absent(),
    this.flagReason = const Value.absent(),
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceCompanion.insert({
    required String id,
    this.supermarketId = const Value.absent(),
    this.shiftIdx = const Value.absent(),
    required String inClientTime,
    this.inLat = const Value.absent(),
    this.inLng = const Value.absent(),
    this.inOffline = const Value.absent(),
    this.mocked = const Value.absent(),
    this.outClientTime = const Value.absent(),
    this.outLat = const Value.absent(),
    this.outLng = const Value.absent(),
    this.minutes = const Value.absent(),
    this.status = const Value.absent(),
    this.late = const Value.absent(),
    this.lateMinutes = const Value.absent(),
    this.flagged = const Value.absent(),
    this.flagReason = const Value.absent(),
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        inClientTime = Value(inClientTime);
  static Insertable<AttendanceData> custom({
    Expression<String>? id,
    Expression<String>? supermarketId,
    Expression<int>? shiftIdx,
    Expression<String>? inClientTime,
    Expression<double>? inLat,
    Expression<double>? inLng,
    Expression<bool>? inOffline,
    Expression<bool>? mocked,
    Expression<String>? outClientTime,
    Expression<double>? outLat,
    Expression<double>? outLng,
    Expression<int>? minutes,
    Expression<String>? status,
    Expression<bool>? late,
    Expression<int>? lateMinutes,
    Expression<bool>? flagged,
    Expression<String>? flagReason,
    Expression<String>? syncState,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supermarketId != null) 'supermarket_id': supermarketId,
      if (shiftIdx != null) 'shift_idx': shiftIdx,
      if (inClientTime != null) 'in_client_time': inClientTime,
      if (inLat != null) 'in_lat': inLat,
      if (inLng != null) 'in_lng': inLng,
      if (inOffline != null) 'in_offline': inOffline,
      if (mocked != null) 'mocked': mocked,
      if (outClientTime != null) 'out_client_time': outClientTime,
      if (outLat != null) 'out_lat': outLat,
      if (outLng != null) 'out_lng': outLng,
      if (minutes != null) 'minutes': minutes,
      if (status != null) 'status': status,
      if (late != null) 'late': late,
      if (lateMinutes != null) 'late_minutes': lateMinutes,
      if (flagged != null) 'flagged': flagged,
      if (flagReason != null) 'flag_reason': flagReason,
      if (syncState != null) 'sync_state': syncState,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceCompanion copyWith(
      {Value<String>? id,
      Value<String?>? supermarketId,
      Value<int>? shiftIdx,
      Value<String>? inClientTime,
      Value<double?>? inLat,
      Value<double?>? inLng,
      Value<bool>? inOffline,
      Value<bool>? mocked,
      Value<String?>? outClientTime,
      Value<double?>? outLat,
      Value<double?>? outLng,
      Value<int?>? minutes,
      Value<String>? status,
      Value<bool>? late,
      Value<int>? lateMinutes,
      Value<bool>? flagged,
      Value<String?>? flagReason,
      Value<String>? syncState,
      Value<String?>? syncError,
      Value<int>? rowid}) {
    return AttendanceCompanion(
      id: id ?? this.id,
      supermarketId: supermarketId ?? this.supermarketId,
      shiftIdx: shiftIdx ?? this.shiftIdx,
      inClientTime: inClientTime ?? this.inClientTime,
      inLat: inLat ?? this.inLat,
      inLng: inLng ?? this.inLng,
      inOffline: inOffline ?? this.inOffline,
      mocked: mocked ?? this.mocked,
      outClientTime: outClientTime ?? this.outClientTime,
      outLat: outLat ?? this.outLat,
      outLng: outLng ?? this.outLng,
      minutes: minutes ?? this.minutes,
      status: status ?? this.status,
      late: late ?? this.late,
      lateMinutes: lateMinutes ?? this.lateMinutes,
      flagged: flagged ?? this.flagged,
      flagReason: flagReason ?? this.flagReason,
      syncState: syncState ?? this.syncState,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (supermarketId.present) {
      map['supermarket_id'] = Variable<String>(supermarketId.value);
    }
    if (shiftIdx.present) {
      map['shift_idx'] = Variable<int>(shiftIdx.value);
    }
    if (inClientTime.present) {
      map['in_client_time'] = Variable<String>(inClientTime.value);
    }
    if (inLat.present) {
      map['in_lat'] = Variable<double>(inLat.value);
    }
    if (inLng.present) {
      map['in_lng'] = Variable<double>(inLng.value);
    }
    if (inOffline.present) {
      map['in_offline'] = Variable<bool>(inOffline.value);
    }
    if (mocked.present) {
      map['mocked'] = Variable<bool>(mocked.value);
    }
    if (outClientTime.present) {
      map['out_client_time'] = Variable<String>(outClientTime.value);
    }
    if (outLat.present) {
      map['out_lat'] = Variable<double>(outLat.value);
    }
    if (outLng.present) {
      map['out_lng'] = Variable<double>(outLng.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (late.present) {
      map['late'] = Variable<bool>(late.value);
    }
    if (lateMinutes.present) {
      map['late_minutes'] = Variable<int>(lateMinutes.value);
    }
    if (flagged.present) {
      map['flagged'] = Variable<bool>(flagged.value);
    }
    if (flagReason.present) {
      map['flag_reason'] = Variable<String>(flagReason.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceCompanion(')
          ..write('id: $id, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('shiftIdx: $shiftIdx, ')
          ..write('inClientTime: $inClientTime, ')
          ..write('inLat: $inLat, ')
          ..write('inLng: $inLng, ')
          ..write('inOffline: $inOffline, ')
          ..write('mocked: $mocked, ')
          ..write('outClientTime: $outClientTime, ')
          ..write('outLat: $outLat, ')
          ..write('outLng: $outLng, ')
          ..write('minutes: $minutes, ')
          ..write('status: $status, ')
          ..write('late: $late, ')
          ..write('lateMinutes: $lateMinutes, ')
          ..write('flagged: $flagged, ')
          ..write('flagReason: $flagReason, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SalesReportsTable extends SalesReports
    with TableInfo<$SalesReportsTable, SalesReport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supermarketIdMeta =
      const VerificationMeta('supermarketId');
  @override
  late final GeneratedColumn<String> supermarketId = GeneratedColumn<String>(
      'supermarket_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reportDateMeta =
      const VerificationMeta('reportDate');
  @override
  late final GeneratedColumn<String> reportDate = GeneratedColumn<String>(
      'report_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<double> total = GeneratedColumn<double>(
      'total', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('submitted'));
  static const VerificationMeta _reviewNoteMeta =
      const VerificationMeta('reviewNote');
  @override
  late final GeneratedColumn<String> reviewNote = GeneratedColumn<String>(
      'review_note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _itemsJsonMeta =
      const VerificationMeta('itemsJson');
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
      'items_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _photosJsonMeta =
      const VerificationMeta('photosJson');
  @override
  late final GeneratedColumn<String> photosJson = GeneratedColumn<String>(
      'photos_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _clientTimeMeta =
      const VerificationMeta('clientTime');
  @override
  late final GeneratedColumn<String> clientTime = GeneratedColumn<String>(
      'client_time', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _syncErrorMeta =
      const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
      'sync_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        supermarketId,
        reportDate,
        total,
        notes,
        status,
        reviewNote,
        itemsJson,
        photosJson,
        clientTime,
        syncState,
        syncError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales_reports';
  @override
  VerificationContext validateIntegrity(Insertable<SalesReport> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('supermarket_id')) {
      context.handle(
          _supermarketIdMeta,
          supermarketId.isAcceptableOrUnknown(
              data['supermarket_id']!, _supermarketIdMeta));
    }
    if (data.containsKey('report_date')) {
      context.handle(
          _reportDateMeta,
          reportDate.isAcceptableOrUnknown(
              data['report_date']!, _reportDateMeta));
    } else if (isInserting) {
      context.missing(_reportDateMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
          _totalMeta, total.isAcceptableOrUnknown(data['total']!, _totalMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('review_note')) {
      context.handle(
          _reviewNoteMeta,
          reviewNote.isAcceptableOrUnknown(
              data['review_note']!, _reviewNoteMeta));
    }
    if (data.containsKey('items_json')) {
      context.handle(_itemsJsonMeta,
          itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta));
    }
    if (data.containsKey('photos_json')) {
      context.handle(
          _photosJsonMeta,
          photosJson.isAcceptableOrUnknown(
              data['photos_json']!, _photosJsonMeta));
    }
    if (data.containsKey('client_time')) {
      context.handle(
          _clientTimeMeta,
          clientTime.isAcceptableOrUnknown(
              data['client_time']!, _clientTimeMeta));
    } else if (isInserting) {
      context.missing(_clientTimeMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta,
          syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SalesReport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SalesReport(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      supermarketId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}supermarket_id']),
      reportDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}report_date'])!,
      total: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      reviewNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}review_note']),
      itemsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}items_json'])!,
      photosJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}photos_json'])!,
      clientTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_time'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      syncError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $SalesReportsTable createAlias(String alias) {
    return $SalesReportsTable(attachedDatabase, alias);
  }
}

class SalesReport extends DataClass implements Insertable<SalesReport> {
  final String id;
  final String? supermarketId;
  final String reportDate;
  final double total;
  final String? notes;
  final String status;
  final String? reviewNote;
  final String itemsJson;
  final String photosJson;
  final String clientTime;
  final String syncState;
  final String? syncError;
  const SalesReport(
      {required this.id,
      this.supermarketId,
      required this.reportDate,
      required this.total,
      this.notes,
      required this.status,
      this.reviewNote,
      required this.itemsJson,
      required this.photosJson,
      required this.clientTime,
      required this.syncState,
      this.syncError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || supermarketId != null) {
      map['supermarket_id'] = Variable<String>(supermarketId);
    }
    map['report_date'] = Variable<String>(reportDate);
    map['total'] = Variable<double>(total);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || reviewNote != null) {
      map['review_note'] = Variable<String>(reviewNote);
    }
    map['items_json'] = Variable<String>(itemsJson);
    map['photos_json'] = Variable<String>(photosJson);
    map['client_time'] = Variable<String>(clientTime);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  SalesReportsCompanion toCompanion(bool nullToAbsent) {
    return SalesReportsCompanion(
      id: Value(id),
      supermarketId: supermarketId == null && nullToAbsent
          ? const Value.absent()
          : Value(supermarketId),
      reportDate: Value(reportDate),
      total: Value(total),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      status: Value(status),
      reviewNote: reviewNote == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewNote),
      itemsJson: Value(itemsJson),
      photosJson: Value(photosJson),
      clientTime: Value(clientTime),
      syncState: Value(syncState),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
    );
  }

  factory SalesReport.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SalesReport(
      id: serializer.fromJson<String>(json['id']),
      supermarketId: serializer.fromJson<String?>(json['supermarketId']),
      reportDate: serializer.fromJson<String>(json['reportDate']),
      total: serializer.fromJson<double>(json['total']),
      notes: serializer.fromJson<String?>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
      reviewNote: serializer.fromJson<String?>(json['reviewNote']),
      itemsJson: serializer.fromJson<String>(json['itemsJson']),
      photosJson: serializer.fromJson<String>(json['photosJson']),
      clientTime: serializer.fromJson<String>(json['clientTime']),
      syncState: serializer.fromJson<String>(json['syncState']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'supermarketId': serializer.toJson<String?>(supermarketId),
      'reportDate': serializer.toJson<String>(reportDate),
      'total': serializer.toJson<double>(total),
      'notes': serializer.toJson<String?>(notes),
      'status': serializer.toJson<String>(status),
      'reviewNote': serializer.toJson<String?>(reviewNote),
      'itemsJson': serializer.toJson<String>(itemsJson),
      'photosJson': serializer.toJson<String>(photosJson),
      'clientTime': serializer.toJson<String>(clientTime),
      'syncState': serializer.toJson<String>(syncState),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  SalesReport copyWith(
          {String? id,
          Value<String?> supermarketId = const Value.absent(),
          String? reportDate,
          double? total,
          Value<String?> notes = const Value.absent(),
          String? status,
          Value<String?> reviewNote = const Value.absent(),
          String? itemsJson,
          String? photosJson,
          String? clientTime,
          String? syncState,
          Value<String?> syncError = const Value.absent()}) =>
      SalesReport(
        id: id ?? this.id,
        supermarketId:
            supermarketId.present ? supermarketId.value : this.supermarketId,
        reportDate: reportDate ?? this.reportDate,
        total: total ?? this.total,
        notes: notes.present ? notes.value : this.notes,
        status: status ?? this.status,
        reviewNote: reviewNote.present ? reviewNote.value : this.reviewNote,
        itemsJson: itemsJson ?? this.itemsJson,
        photosJson: photosJson ?? this.photosJson,
        clientTime: clientTime ?? this.clientTime,
        syncState: syncState ?? this.syncState,
        syncError: syncError.present ? syncError.value : this.syncError,
      );
  SalesReport copyWithCompanion(SalesReportsCompanion data) {
    return SalesReport(
      id: data.id.present ? data.id.value : this.id,
      supermarketId: data.supermarketId.present
          ? data.supermarketId.value
          : this.supermarketId,
      reportDate:
          data.reportDate.present ? data.reportDate.value : this.reportDate,
      total: data.total.present ? data.total.value : this.total,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      reviewNote:
          data.reviewNote.present ? data.reviewNote.value : this.reviewNote,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
      photosJson:
          data.photosJson.present ? data.photosJson.value : this.photosJson,
      clientTime:
          data.clientTime.present ? data.clientTime.value : this.clientTime,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SalesReport(')
          ..write('id: $id, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('reportDate: $reportDate, ')
          ..write('total: $total, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('reviewNote: $reviewNote, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('photosJson: $photosJson, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      supermarketId,
      reportDate,
      total,
      notes,
      status,
      reviewNote,
      itemsJson,
      photosJson,
      clientTime,
      syncState,
      syncError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SalesReport &&
          other.id == this.id &&
          other.supermarketId == this.supermarketId &&
          other.reportDate == this.reportDate &&
          other.total == this.total &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.reviewNote == this.reviewNote &&
          other.itemsJson == this.itemsJson &&
          other.photosJson == this.photosJson &&
          other.clientTime == this.clientTime &&
          other.syncState == this.syncState &&
          other.syncError == this.syncError);
}

class SalesReportsCompanion extends UpdateCompanion<SalesReport> {
  final Value<String> id;
  final Value<String?> supermarketId;
  final Value<String> reportDate;
  final Value<double> total;
  final Value<String?> notes;
  final Value<String> status;
  final Value<String?> reviewNote;
  final Value<String> itemsJson;
  final Value<String> photosJson;
  final Value<String> clientTime;
  final Value<String> syncState;
  final Value<String?> syncError;
  final Value<int> rowid;
  const SalesReportsCompanion({
    this.id = const Value.absent(),
    this.supermarketId = const Value.absent(),
    this.reportDate = const Value.absent(),
    this.total = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.reviewNote = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.photosJson = const Value.absent(),
    this.clientTime = const Value.absent(),
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesReportsCompanion.insert({
    required String id,
    this.supermarketId = const Value.absent(),
    required String reportDate,
    this.total = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.reviewNote = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.photosJson = const Value.absent(),
    required String clientTime,
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        reportDate = Value(reportDate),
        clientTime = Value(clientTime);
  static Insertable<SalesReport> custom({
    Expression<String>? id,
    Expression<String>? supermarketId,
    Expression<String>? reportDate,
    Expression<double>? total,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<String>? reviewNote,
    Expression<String>? itemsJson,
    Expression<String>? photosJson,
    Expression<String>? clientTime,
    Expression<String>? syncState,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supermarketId != null) 'supermarket_id': supermarketId,
      if (reportDate != null) 'report_date': reportDate,
      if (total != null) 'total': total,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (reviewNote != null) 'review_note': reviewNote,
      if (itemsJson != null) 'items_json': itemsJson,
      if (photosJson != null) 'photos_json': photosJson,
      if (clientTime != null) 'client_time': clientTime,
      if (syncState != null) 'sync_state': syncState,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesReportsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? supermarketId,
      Value<String>? reportDate,
      Value<double>? total,
      Value<String?>? notes,
      Value<String>? status,
      Value<String?>? reviewNote,
      Value<String>? itemsJson,
      Value<String>? photosJson,
      Value<String>? clientTime,
      Value<String>? syncState,
      Value<String?>? syncError,
      Value<int>? rowid}) {
    return SalesReportsCompanion(
      id: id ?? this.id,
      supermarketId: supermarketId ?? this.supermarketId,
      reportDate: reportDate ?? this.reportDate,
      total: total ?? this.total,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      reviewNote: reviewNote ?? this.reviewNote,
      itemsJson: itemsJson ?? this.itemsJson,
      photosJson: photosJson ?? this.photosJson,
      clientTime: clientTime ?? this.clientTime,
      syncState: syncState ?? this.syncState,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (supermarketId.present) {
      map['supermarket_id'] = Variable<String>(supermarketId.value);
    }
    if (reportDate.present) {
      map['report_date'] = Variable<String>(reportDate.value);
    }
    if (total.present) {
      map['total'] = Variable<double>(total.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reviewNote.present) {
      map['review_note'] = Variable<String>(reviewNote.value);
    }
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    if (photosJson.present) {
      map['photos_json'] = Variable<String>(photosJson.value);
    }
    if (clientTime.present) {
      map['client_time'] = Variable<String>(clientTime.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesReportsCompanion(')
          ..write('id: $id, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('reportDate: $reportDate, ')
          ..write('total: $total, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('reviewNote: $reviewNote, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('photosJson: $photosJson, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductRequestsTable extends ProductRequests
    with TableInfo<$ProductRequestsTable, ProductRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _supermarketIdMeta =
      const VerificationMeta('supermarketId');
  @override
  late final GeneratedColumn<String> supermarketId = GeneratedColumn<String>(
      'supermarket_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('normal'));
  static const VerificationMeta _priorityMeta =
      const VerificationMeta('priority');
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
      'priority', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('normal'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('new'));
  static const VerificationMeta _statusNoteMeta =
      const VerificationMeta('statusNote');
  @override
  late final GeneratedColumn<String> statusNote = GeneratedColumn<String>(
      'status_note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _neededByMeta =
      const VerificationMeta('neededBy');
  @override
  late final GeneratedColumn<String> neededBy = GeneratedColumn<String>(
      'needed_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _poNumberMeta =
      const VerificationMeta('poNumber');
  @override
  late final GeneratedColumn<String> poNumber = GeneratedColumn<String>(
      'po_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contactNameMeta =
      const VerificationMeta('contactName');
  @override
  late final GeneratedColumn<String> contactName = GeneratedColumn<String>(
      'contact_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contactPhoneMeta =
      const VerificationMeta('contactPhone');
  @override
  late final GeneratedColumn<String> contactPhone = GeneratedColumn<String>(
      'contact_phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _itemsJsonMeta =
      const VerificationMeta('itemsJson');
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
      'items_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _attachmentsJsonMeta =
      const VerificationMeta('attachmentsJson');
  @override
  late final GeneratedColumn<String> attachmentsJson = GeneratedColumn<String>(
      'attachments_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _clientTimeMeta =
      const VerificationMeta('clientTime');
  @override
  late final GeneratedColumn<String> clientTime = GeneratedColumn<String>(
      'client_time', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _syncErrorMeta =
      const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
      'sync_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        supermarketId,
        type,
        priority,
        status,
        statusNote,
        neededBy,
        notes,
        poNumber,
        contactName,
        contactPhone,
        itemsJson,
        attachmentsJson,
        clientTime,
        syncState,
        syncError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_requests';
  @override
  VerificationContext validateIntegrity(Insertable<ProductRequest> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('supermarket_id')) {
      context.handle(
          _supermarketIdMeta,
          supermarketId.isAcceptableOrUnknown(
              data['supermarket_id']!, _supermarketIdMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta,
          priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('status_note')) {
      context.handle(
          _statusNoteMeta,
          statusNote.isAcceptableOrUnknown(
              data['status_note']!, _statusNoteMeta));
    }
    if (data.containsKey('needed_by')) {
      context.handle(_neededByMeta,
          neededBy.isAcceptableOrUnknown(data['needed_by']!, _neededByMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('po_number')) {
      context.handle(_poNumberMeta,
          poNumber.isAcceptableOrUnknown(data['po_number']!, _poNumberMeta));
    }
    if (data.containsKey('contact_name')) {
      context.handle(
          _contactNameMeta,
          contactName.isAcceptableOrUnknown(
              data['contact_name']!, _contactNameMeta));
    }
    if (data.containsKey('contact_phone')) {
      context.handle(
          _contactPhoneMeta,
          contactPhone.isAcceptableOrUnknown(
              data['contact_phone']!, _contactPhoneMeta));
    }
    if (data.containsKey('items_json')) {
      context.handle(_itemsJsonMeta,
          itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta));
    }
    if (data.containsKey('attachments_json')) {
      context.handle(
          _attachmentsJsonMeta,
          attachmentsJson.isAcceptableOrUnknown(
              data['attachments_json']!, _attachmentsJsonMeta));
    }
    if (data.containsKey('client_time')) {
      context.handle(
          _clientTimeMeta,
          clientTime.isAcceptableOrUnknown(
              data['client_time']!, _clientTimeMeta));
    } else if (isInserting) {
      context.missing(_clientTimeMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta,
          syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRequest(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      supermarketId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}supermarket_id']),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      priority: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}priority'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      statusNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status_note']),
      neededBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}needed_by']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      poNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}po_number']),
      contactName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_name']),
      contactPhone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_phone']),
      itemsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}items_json'])!,
      attachmentsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}attachments_json'])!,
      clientTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_time'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      syncError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $ProductRequestsTable createAlias(String alias) {
    return $ProductRequestsTable(attachedDatabase, alias);
  }
}

class ProductRequest extends DataClass implements Insertable<ProductRequest> {
  final String id;
  final String? supermarketId;
  final String type;
  final String priority;
  final String status;
  final String? statusNote;
  final String? neededBy;
  final String? notes;
  final String? poNumber;
  final String? contactName;
  final String? contactPhone;
  final String itemsJson;
  final String attachmentsJson;
  final String clientTime;
  final String syncState;
  final String? syncError;
  const ProductRequest(
      {required this.id,
      this.supermarketId,
      required this.type,
      required this.priority,
      required this.status,
      this.statusNote,
      this.neededBy,
      this.notes,
      this.poNumber,
      this.contactName,
      this.contactPhone,
      required this.itemsJson,
      required this.attachmentsJson,
      required this.clientTime,
      required this.syncState,
      this.syncError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || supermarketId != null) {
      map['supermarket_id'] = Variable<String>(supermarketId);
    }
    map['type'] = Variable<String>(type);
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || statusNote != null) {
      map['status_note'] = Variable<String>(statusNote);
    }
    if (!nullToAbsent || neededBy != null) {
      map['needed_by'] = Variable<String>(neededBy);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || poNumber != null) {
      map['po_number'] = Variable<String>(poNumber);
    }
    if (!nullToAbsent || contactName != null) {
      map['contact_name'] = Variable<String>(contactName);
    }
    if (!nullToAbsent || contactPhone != null) {
      map['contact_phone'] = Variable<String>(contactPhone);
    }
    map['items_json'] = Variable<String>(itemsJson);
    map['attachments_json'] = Variable<String>(attachmentsJson);
    map['client_time'] = Variable<String>(clientTime);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  ProductRequestsCompanion toCompanion(bool nullToAbsent) {
    return ProductRequestsCompanion(
      id: Value(id),
      supermarketId: supermarketId == null && nullToAbsent
          ? const Value.absent()
          : Value(supermarketId),
      type: Value(type),
      priority: Value(priority),
      status: Value(status),
      statusNote: statusNote == null && nullToAbsent
          ? const Value.absent()
          : Value(statusNote),
      neededBy: neededBy == null && nullToAbsent
          ? const Value.absent()
          : Value(neededBy),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      poNumber: poNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(poNumber),
      contactName: contactName == null && nullToAbsent
          ? const Value.absent()
          : Value(contactName),
      contactPhone: contactPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(contactPhone),
      itemsJson: Value(itemsJson),
      attachmentsJson: Value(attachmentsJson),
      clientTime: Value(clientTime),
      syncState: Value(syncState),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
    );
  }

  factory ProductRequest.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRequest(
      id: serializer.fromJson<String>(json['id']),
      supermarketId: serializer.fromJson<String?>(json['supermarketId']),
      type: serializer.fromJson<String>(json['type']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      statusNote: serializer.fromJson<String?>(json['statusNote']),
      neededBy: serializer.fromJson<String?>(json['neededBy']),
      notes: serializer.fromJson<String?>(json['notes']),
      poNumber: serializer.fromJson<String?>(json['poNumber']),
      contactName: serializer.fromJson<String?>(json['contactName']),
      contactPhone: serializer.fromJson<String?>(json['contactPhone']),
      itemsJson: serializer.fromJson<String>(json['itemsJson']),
      attachmentsJson: serializer.fromJson<String>(json['attachmentsJson']),
      clientTime: serializer.fromJson<String>(json['clientTime']),
      syncState: serializer.fromJson<String>(json['syncState']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'supermarketId': serializer.toJson<String?>(supermarketId),
      'type': serializer.toJson<String>(type),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'statusNote': serializer.toJson<String?>(statusNote),
      'neededBy': serializer.toJson<String?>(neededBy),
      'notes': serializer.toJson<String?>(notes),
      'poNumber': serializer.toJson<String?>(poNumber),
      'contactName': serializer.toJson<String?>(contactName),
      'contactPhone': serializer.toJson<String?>(contactPhone),
      'itemsJson': serializer.toJson<String>(itemsJson),
      'attachmentsJson': serializer.toJson<String>(attachmentsJson),
      'clientTime': serializer.toJson<String>(clientTime),
      'syncState': serializer.toJson<String>(syncState),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  ProductRequest copyWith(
          {String? id,
          Value<String?> supermarketId = const Value.absent(),
          String? type,
          String? priority,
          String? status,
          Value<String?> statusNote = const Value.absent(),
          Value<String?> neededBy = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> poNumber = const Value.absent(),
          Value<String?> contactName = const Value.absent(),
          Value<String?> contactPhone = const Value.absent(),
          String? itemsJson,
          String? attachmentsJson,
          String? clientTime,
          String? syncState,
          Value<String?> syncError = const Value.absent()}) =>
      ProductRequest(
        id: id ?? this.id,
        supermarketId:
            supermarketId.present ? supermarketId.value : this.supermarketId,
        type: type ?? this.type,
        priority: priority ?? this.priority,
        status: status ?? this.status,
        statusNote: statusNote.present ? statusNote.value : this.statusNote,
        neededBy: neededBy.present ? neededBy.value : this.neededBy,
        notes: notes.present ? notes.value : this.notes,
        poNumber: poNumber.present ? poNumber.value : this.poNumber,
        contactName: contactName.present ? contactName.value : this.contactName,
        contactPhone:
            contactPhone.present ? contactPhone.value : this.contactPhone,
        itemsJson: itemsJson ?? this.itemsJson,
        attachmentsJson: attachmentsJson ?? this.attachmentsJson,
        clientTime: clientTime ?? this.clientTime,
        syncState: syncState ?? this.syncState,
        syncError: syncError.present ? syncError.value : this.syncError,
      );
  ProductRequest copyWithCompanion(ProductRequestsCompanion data) {
    return ProductRequest(
      id: data.id.present ? data.id.value : this.id,
      supermarketId: data.supermarketId.present
          ? data.supermarketId.value
          : this.supermarketId,
      type: data.type.present ? data.type.value : this.type,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      statusNote:
          data.statusNote.present ? data.statusNote.value : this.statusNote,
      neededBy: data.neededBy.present ? data.neededBy.value : this.neededBy,
      notes: data.notes.present ? data.notes.value : this.notes,
      poNumber: data.poNumber.present ? data.poNumber.value : this.poNumber,
      contactName:
          data.contactName.present ? data.contactName.value : this.contactName,
      contactPhone: data.contactPhone.present
          ? data.contactPhone.value
          : this.contactPhone,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
      attachmentsJson: data.attachmentsJson.present
          ? data.attachmentsJson.value
          : this.attachmentsJson,
      clientTime:
          data.clientTime.present ? data.clientTime.value : this.clientTime,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRequest(')
          ..write('id: $id, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('type: $type, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('statusNote: $statusNote, ')
          ..write('neededBy: $neededBy, ')
          ..write('notes: $notes, ')
          ..write('poNumber: $poNumber, ')
          ..write('contactName: $contactName, ')
          ..write('contactPhone: $contactPhone, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      supermarketId,
      type,
      priority,
      status,
      statusNote,
      neededBy,
      notes,
      poNumber,
      contactName,
      contactPhone,
      itemsJson,
      attachmentsJson,
      clientTime,
      syncState,
      syncError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRequest &&
          other.id == this.id &&
          other.supermarketId == this.supermarketId &&
          other.type == this.type &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.statusNote == this.statusNote &&
          other.neededBy == this.neededBy &&
          other.notes == this.notes &&
          other.poNumber == this.poNumber &&
          other.contactName == this.contactName &&
          other.contactPhone == this.contactPhone &&
          other.itemsJson == this.itemsJson &&
          other.attachmentsJson == this.attachmentsJson &&
          other.clientTime == this.clientTime &&
          other.syncState == this.syncState &&
          other.syncError == this.syncError);
}

class ProductRequestsCompanion extends UpdateCompanion<ProductRequest> {
  final Value<String> id;
  final Value<String?> supermarketId;
  final Value<String> type;
  final Value<String> priority;
  final Value<String> status;
  final Value<String?> statusNote;
  final Value<String?> neededBy;
  final Value<String?> notes;
  final Value<String?> poNumber;
  final Value<String?> contactName;
  final Value<String?> contactPhone;
  final Value<String> itemsJson;
  final Value<String> attachmentsJson;
  final Value<String> clientTime;
  final Value<String> syncState;
  final Value<String?> syncError;
  final Value<int> rowid;
  const ProductRequestsCompanion({
    this.id = const Value.absent(),
    this.supermarketId = const Value.absent(),
    this.type = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.statusNote = const Value.absent(),
    this.neededBy = const Value.absent(),
    this.notes = const Value.absent(),
    this.poNumber = const Value.absent(),
    this.contactName = const Value.absent(),
    this.contactPhone = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    this.clientTime = const Value.absent(),
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductRequestsCompanion.insert({
    required String id,
    this.supermarketId = const Value.absent(),
    this.type = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.statusNote = const Value.absent(),
    this.neededBy = const Value.absent(),
    this.notes = const Value.absent(),
    this.poNumber = const Value.absent(),
    this.contactName = const Value.absent(),
    this.contactPhone = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    required String clientTime,
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        clientTime = Value(clientTime);
  static Insertable<ProductRequest> custom({
    Expression<String>? id,
    Expression<String>? supermarketId,
    Expression<String>? type,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<String>? statusNote,
    Expression<String>? neededBy,
    Expression<String>? notes,
    Expression<String>? poNumber,
    Expression<String>? contactName,
    Expression<String>? contactPhone,
    Expression<String>? itemsJson,
    Expression<String>? attachmentsJson,
    Expression<String>? clientTime,
    Expression<String>? syncState,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supermarketId != null) 'supermarket_id': supermarketId,
      if (type != null) 'type': type,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (statusNote != null) 'status_note': statusNote,
      if (neededBy != null) 'needed_by': neededBy,
      if (notes != null) 'notes': notes,
      if (poNumber != null) 'po_number': poNumber,
      if (contactName != null) 'contact_name': contactName,
      if (contactPhone != null) 'contact_phone': contactPhone,
      if (itemsJson != null) 'items_json': itemsJson,
      if (attachmentsJson != null) 'attachments_json': attachmentsJson,
      if (clientTime != null) 'client_time': clientTime,
      if (syncState != null) 'sync_state': syncState,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductRequestsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? supermarketId,
      Value<String>? type,
      Value<String>? priority,
      Value<String>? status,
      Value<String?>? statusNote,
      Value<String?>? neededBy,
      Value<String?>? notes,
      Value<String?>? poNumber,
      Value<String?>? contactName,
      Value<String?>? contactPhone,
      Value<String>? itemsJson,
      Value<String>? attachmentsJson,
      Value<String>? clientTime,
      Value<String>? syncState,
      Value<String?>? syncError,
      Value<int>? rowid}) {
    return ProductRequestsCompanion(
      id: id ?? this.id,
      supermarketId: supermarketId ?? this.supermarketId,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      statusNote: statusNote ?? this.statusNote,
      neededBy: neededBy ?? this.neededBy,
      notes: notes ?? this.notes,
      poNumber: poNumber ?? this.poNumber,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      itemsJson: itemsJson ?? this.itemsJson,
      attachmentsJson: attachmentsJson ?? this.attachmentsJson,
      clientTime: clientTime ?? this.clientTime,
      syncState: syncState ?? this.syncState,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (supermarketId.present) {
      map['supermarket_id'] = Variable<String>(supermarketId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (statusNote.present) {
      map['status_note'] = Variable<String>(statusNote.value);
    }
    if (neededBy.present) {
      map['needed_by'] = Variable<String>(neededBy.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (poNumber.present) {
      map['po_number'] = Variable<String>(poNumber.value);
    }
    if (contactName.present) {
      map['contact_name'] = Variable<String>(contactName.value);
    }
    if (contactPhone.present) {
      map['contact_phone'] = Variable<String>(contactPhone.value);
    }
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    if (attachmentsJson.present) {
      map['attachments_json'] = Variable<String>(attachmentsJson.value);
    }
    if (clientTime.present) {
      map['client_time'] = Variable<String>(clientTime.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductRequestsCompanion(')
          ..write('id: $id, ')
          ..write('supermarketId: $supermarketId, ')
          ..write('type: $type, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('statusNote: $statusNote, ')
          ..write('neededBy: $neededBy, ')
          ..write('notes: $notes, ')
          ..write('poNumber: $poNumber, ')
          ..write('contactName: $contactName, ')
          ..write('contactPhone: $contactPhone, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdvancesTable extends Advances with TableInfo<$AdvancesTable, Advance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdvancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _rejectReasonMeta =
      const VerificationMeta('rejectReason');
  @override
  late final GeneratedColumn<String> rejectReason = GeneratedColumn<String>(
      'reject_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _clientTimeMeta =
      const VerificationMeta('clientTime');
  @override
  late final GeneratedColumn<String> clientTime = GeneratedColumn<String>(
      'client_time', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _syncErrorMeta =
      const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
      'sync_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        amount,
        reason,
        status,
        rejectReason,
        clientTime,
        syncState,
        syncError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'advances';
  @override
  VerificationContext validateIntegrity(Insertable<Advance> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('reject_reason')) {
      context.handle(
          _rejectReasonMeta,
          rejectReason.isAcceptableOrUnknown(
              data['reject_reason']!, _rejectReasonMeta));
    }
    if (data.containsKey('client_time')) {
      context.handle(
          _clientTimeMeta,
          clientTime.isAcceptableOrUnknown(
              data['client_time']!, _clientTimeMeta));
    } else if (isInserting) {
      context.missing(_clientTimeMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta,
          syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Advance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Advance(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      rejectReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reject_reason']),
      clientTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_time'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      syncError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $AdvancesTable createAlias(String alias) {
    return $AdvancesTable(attachedDatabase, alias);
  }
}

class Advance extends DataClass implements Insertable<Advance> {
  final String id;
  final double amount;
  final String? reason;
  final String status;
  final String? rejectReason;
  final String clientTime;
  final String syncState;
  final String? syncError;
  const Advance(
      {required this.id,
      required this.amount,
      this.reason,
      required this.status,
      this.rejectReason,
      required this.clientTime,
      required this.syncState,
      this.syncError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || rejectReason != null) {
      map['reject_reason'] = Variable<String>(rejectReason);
    }
    map['client_time'] = Variable<String>(clientTime);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  AdvancesCompanion toCompanion(bool nullToAbsent) {
    return AdvancesCompanion(
      id: Value(id),
      amount: Value(amount),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      status: Value(status),
      rejectReason: rejectReason == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectReason),
      clientTime: Value(clientTime),
      syncState: Value(syncState),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
    );
  }

  factory Advance.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Advance(
      id: serializer.fromJson<String>(json['id']),
      amount: serializer.fromJson<double>(json['amount']),
      reason: serializer.fromJson<String?>(json['reason']),
      status: serializer.fromJson<String>(json['status']),
      rejectReason: serializer.fromJson<String?>(json['rejectReason']),
      clientTime: serializer.fromJson<String>(json['clientTime']),
      syncState: serializer.fromJson<String>(json['syncState']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amount': serializer.toJson<double>(amount),
      'reason': serializer.toJson<String?>(reason),
      'status': serializer.toJson<String>(status),
      'rejectReason': serializer.toJson<String?>(rejectReason),
      'clientTime': serializer.toJson<String>(clientTime),
      'syncState': serializer.toJson<String>(syncState),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  Advance copyWith(
          {String? id,
          double? amount,
          Value<String?> reason = const Value.absent(),
          String? status,
          Value<String?> rejectReason = const Value.absent(),
          String? clientTime,
          String? syncState,
          Value<String?> syncError = const Value.absent()}) =>
      Advance(
        id: id ?? this.id,
        amount: amount ?? this.amount,
        reason: reason.present ? reason.value : this.reason,
        status: status ?? this.status,
        rejectReason:
            rejectReason.present ? rejectReason.value : this.rejectReason,
        clientTime: clientTime ?? this.clientTime,
        syncState: syncState ?? this.syncState,
        syncError: syncError.present ? syncError.value : this.syncError,
      );
  Advance copyWithCompanion(AdvancesCompanion data) {
    return Advance(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      status: data.status.present ? data.status.value : this.status,
      rejectReason: data.rejectReason.present
          ? data.rejectReason.value
          : this.rejectReason,
      clientTime:
          data.clientTime.present ? data.clientTime.value : this.clientTime,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Advance(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('rejectReason: $rejectReason, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, amount, reason, status, rejectReason,
      clientTime, syncState, syncError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Advance &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.status == this.status &&
          other.rejectReason == this.rejectReason &&
          other.clientTime == this.clientTime &&
          other.syncState == this.syncState &&
          other.syncError == this.syncError);
}

class AdvancesCompanion extends UpdateCompanion<Advance> {
  final Value<String> id;
  final Value<double> amount;
  final Value<String?> reason;
  final Value<String> status;
  final Value<String?> rejectReason;
  final Value<String> clientTime;
  final Value<String> syncState;
  final Value<String?> syncError;
  final Value<int> rowid;
  const AdvancesCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.rejectReason = const Value.absent(),
    this.clientTime = const Value.absent(),
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdvancesCompanion.insert({
    required String id,
    required double amount,
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.rejectReason = const Value.absent(),
    required String clientTime,
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        amount = Value(amount),
        clientTime = Value(clientTime);
  static Insertable<Advance> custom({
    Expression<String>? id,
    Expression<double>? amount,
    Expression<String>? reason,
    Expression<String>? status,
    Expression<String>? rejectReason,
    Expression<String>? clientTime,
    Expression<String>? syncState,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (status != null) 'status': status,
      if (rejectReason != null) 'reject_reason': rejectReason,
      if (clientTime != null) 'client_time': clientTime,
      if (syncState != null) 'sync_state': syncState,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdvancesCompanion copyWith(
      {Value<String>? id,
      Value<double>? amount,
      Value<String?>? reason,
      Value<String>? status,
      Value<String?>? rejectReason,
      Value<String>? clientTime,
      Value<String>? syncState,
      Value<String?>? syncError,
      Value<int>? rowid}) {
    return AdvancesCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      rejectReason: rejectReason ?? this.rejectReason,
      clientTime: clientTime ?? this.clientTime,
      syncState: syncState ?? this.syncState,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rejectReason.present) {
      map['reject_reason'] = Variable<String>(rejectReason.value);
    }
    if (clientTime.present) {
      map['client_time'] = Variable<String>(clientTime.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdvancesCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('rejectReason: $rejectReason, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayoutRequestsTable extends PayoutRequests
    with TableInfo<$PayoutRequestsTable, PayoutRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayoutRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subChannelMeta =
      const VerificationMeta('subChannel');
  @override
  late final GeneratedColumn<String> subChannel = GeneratedColumn<String>(
      'sub_channel', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recipientNameMeta =
      const VerificationMeta('recipientName');
  @override
  late final GeneratedColumn<String> recipientName = GeneratedColumn<String>(
      'recipient_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountOrPhoneMeta =
      const VerificationMeta('accountOrPhone');
  @override
  late final GeneratedColumn<String> accountOrPhone = GeneratedColumn<String>(
      'account_or_phone', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _referenceNoMeta =
      const VerificationMeta('referenceNo');
  @override
  late final GeneratedColumn<String> referenceNo = GeneratedColumn<String>(
      'reference_no', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _adminNotesMeta =
      const VerificationMeta('adminNotes');
  @override
  late final GeneratedColumn<String> adminNotes = GeneratedColumn<String>(
      'admin_notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _clientTimeMeta =
      const VerificationMeta('clientTime');
  @override
  late final GeneratedColumn<String> clientTime = GeneratedColumn<String>(
      'client_time', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _syncErrorMeta =
      const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
      'sync_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        category,
        subChannel,
        recipientName,
        accountOrPhone,
        amount,
        notes,
        status,
        referenceNo,
        adminNotes,
        clientTime,
        syncState,
        syncError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payout_requests';
  @override
  VerificationContext validateIntegrity(Insertable<PayoutRequest> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('sub_channel')) {
      context.handle(
          _subChannelMeta,
          subChannel.isAcceptableOrUnknown(
              data['sub_channel']!, _subChannelMeta));
    } else if (isInserting) {
      context.missing(_subChannelMeta);
    }
    if (data.containsKey('recipient_name')) {
      context.handle(
          _recipientNameMeta,
          recipientName.isAcceptableOrUnknown(
              data['recipient_name']!, _recipientNameMeta));
    } else if (isInserting) {
      context.missing(_recipientNameMeta);
    }
    if (data.containsKey('account_or_phone')) {
      context.handle(
          _accountOrPhoneMeta,
          accountOrPhone.isAcceptableOrUnknown(
              data['account_or_phone']!, _accountOrPhoneMeta));
    } else if (isInserting) {
      context.missing(_accountOrPhoneMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('reference_no')) {
      context.handle(
          _referenceNoMeta,
          referenceNo.isAcceptableOrUnknown(
              data['reference_no']!, _referenceNoMeta));
    }
    if (data.containsKey('admin_notes')) {
      context.handle(
          _adminNotesMeta,
          adminNotes.isAcceptableOrUnknown(
              data['admin_notes']!, _adminNotesMeta));
    }
    if (data.containsKey('client_time')) {
      context.handle(
          _clientTimeMeta,
          clientTime.isAcceptableOrUnknown(
              data['client_time']!, _clientTimeMeta));
    } else if (isInserting) {
      context.missing(_clientTimeMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta,
          syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayoutRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayoutRequest(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      subChannel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sub_channel'])!,
      recipientName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recipient_name'])!,
      accountOrPhone: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}account_or_phone'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      referenceNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reference_no']),
      adminNotes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}admin_notes']),
      clientTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_time'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      syncError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $PayoutRequestsTable createAlias(String alias) {
    return $PayoutRequestsTable(attachedDatabase, alias);
  }
}

class PayoutRequest extends DataClass implements Insertable<PayoutRequest> {
  final String id;
  final String category;
  final String subChannel;
  final String recipientName;
  final String accountOrPhone;
  final double amount;
  final String? notes;
  final String status;
  final String? referenceNo;
  final String? adminNotes;
  final String clientTime;
  final String syncState;
  final String? syncError;
  const PayoutRequest(
      {required this.id,
      required this.category,
      required this.subChannel,
      required this.recipientName,
      required this.accountOrPhone,
      required this.amount,
      this.notes,
      required this.status,
      this.referenceNo,
      this.adminNotes,
      required this.clientTime,
      required this.syncState,
      this.syncError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    map['sub_channel'] = Variable<String>(subChannel);
    map['recipient_name'] = Variable<String>(recipientName);
    map['account_or_phone'] = Variable<String>(accountOrPhone);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || referenceNo != null) {
      map['reference_no'] = Variable<String>(referenceNo);
    }
    if (!nullToAbsent || adminNotes != null) {
      map['admin_notes'] = Variable<String>(adminNotes);
    }
    map['client_time'] = Variable<String>(clientTime);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  PayoutRequestsCompanion toCompanion(bool nullToAbsent) {
    return PayoutRequestsCompanion(
      id: Value(id),
      category: Value(category),
      subChannel: Value(subChannel),
      recipientName: Value(recipientName),
      accountOrPhone: Value(accountOrPhone),
      amount: Value(amount),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      status: Value(status),
      referenceNo: referenceNo == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNo),
      adminNotes: adminNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(adminNotes),
      clientTime: Value(clientTime),
      syncState: Value(syncState),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
    );
  }

  factory PayoutRequest.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayoutRequest(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      subChannel: serializer.fromJson<String>(json['subChannel']),
      recipientName: serializer.fromJson<String>(json['recipientName']),
      accountOrPhone: serializer.fromJson<String>(json['accountOrPhone']),
      amount: serializer.fromJson<double>(json['amount']),
      notes: serializer.fromJson<String?>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
      referenceNo: serializer.fromJson<String?>(json['referenceNo']),
      adminNotes: serializer.fromJson<String?>(json['adminNotes']),
      clientTime: serializer.fromJson<String>(json['clientTime']),
      syncState: serializer.fromJson<String>(json['syncState']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'subChannel': serializer.toJson<String>(subChannel),
      'recipientName': serializer.toJson<String>(recipientName),
      'accountOrPhone': serializer.toJson<String>(accountOrPhone),
      'amount': serializer.toJson<double>(amount),
      'notes': serializer.toJson<String?>(notes),
      'status': serializer.toJson<String>(status),
      'referenceNo': serializer.toJson<String?>(referenceNo),
      'adminNotes': serializer.toJson<String?>(adminNotes),
      'clientTime': serializer.toJson<String>(clientTime),
      'syncState': serializer.toJson<String>(syncState),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  PayoutRequest copyWith(
          {String? id,
          String? category,
          String? subChannel,
          String? recipientName,
          String? accountOrPhone,
          double? amount,
          Value<String?> notes = const Value.absent(),
          String? status,
          Value<String?> referenceNo = const Value.absent(),
          Value<String?> adminNotes = const Value.absent(),
          String? clientTime,
          String? syncState,
          Value<String?> syncError = const Value.absent()}) =>
      PayoutRequest(
        id: id ?? this.id,
        category: category ?? this.category,
        subChannel: subChannel ?? this.subChannel,
        recipientName: recipientName ?? this.recipientName,
        accountOrPhone: accountOrPhone ?? this.accountOrPhone,
        amount: amount ?? this.amount,
        notes: notes.present ? notes.value : this.notes,
        status: status ?? this.status,
        referenceNo: referenceNo.present ? referenceNo.value : this.referenceNo,
        adminNotes: adminNotes.present ? adminNotes.value : this.adminNotes,
        clientTime: clientTime ?? this.clientTime,
        syncState: syncState ?? this.syncState,
        syncError: syncError.present ? syncError.value : this.syncError,
      );
  PayoutRequest copyWithCompanion(PayoutRequestsCompanion data) {
    return PayoutRequest(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      subChannel:
          data.subChannel.present ? data.subChannel.value : this.subChannel,
      recipientName: data.recipientName.present
          ? data.recipientName.value
          : this.recipientName,
      accountOrPhone: data.accountOrPhone.present
          ? data.accountOrPhone.value
          : this.accountOrPhone,
      amount: data.amount.present ? data.amount.value : this.amount,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      referenceNo:
          data.referenceNo.present ? data.referenceNo.value : this.referenceNo,
      adminNotes:
          data.adminNotes.present ? data.adminNotes.value : this.adminNotes,
      clientTime:
          data.clientTime.present ? data.clientTime.value : this.clientTime,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayoutRequest(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('subChannel: $subChannel, ')
          ..write('recipientName: $recipientName, ')
          ..write('accountOrPhone: $accountOrPhone, ')
          ..write('amount: $amount, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('adminNotes: $adminNotes, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      category,
      subChannel,
      recipientName,
      accountOrPhone,
      amount,
      notes,
      status,
      referenceNo,
      adminNotes,
      clientTime,
      syncState,
      syncError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayoutRequest &&
          other.id == this.id &&
          other.category == this.category &&
          other.subChannel == this.subChannel &&
          other.recipientName == this.recipientName &&
          other.accountOrPhone == this.accountOrPhone &&
          other.amount == this.amount &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.referenceNo == this.referenceNo &&
          other.adminNotes == this.adminNotes &&
          other.clientTime == this.clientTime &&
          other.syncState == this.syncState &&
          other.syncError == this.syncError);
}

class PayoutRequestsCompanion extends UpdateCompanion<PayoutRequest> {
  final Value<String> id;
  final Value<String> category;
  final Value<String> subChannel;
  final Value<String> recipientName;
  final Value<String> accountOrPhone;
  final Value<double> amount;
  final Value<String?> notes;
  final Value<String> status;
  final Value<String?> referenceNo;
  final Value<String?> adminNotes;
  final Value<String> clientTime;
  final Value<String> syncState;
  final Value<String?> syncError;
  final Value<int> rowid;
  const PayoutRequestsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.subChannel = const Value.absent(),
    this.recipientName = const Value.absent(),
    this.accountOrPhone = const Value.absent(),
    this.amount = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.adminNotes = const Value.absent(),
    this.clientTime = const Value.absent(),
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayoutRequestsCompanion.insert({
    required String id,
    required String category,
    required String subChannel,
    required String recipientName,
    required String accountOrPhone,
    required double amount,
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.adminNotes = const Value.absent(),
    required String clientTime,
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        category = Value(category),
        subChannel = Value(subChannel),
        recipientName = Value(recipientName),
        accountOrPhone = Value(accountOrPhone),
        amount = Value(amount),
        clientTime = Value(clientTime);
  static Insertable<PayoutRequest> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<String>? subChannel,
    Expression<String>? recipientName,
    Expression<String>? accountOrPhone,
    Expression<double>? amount,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<String>? referenceNo,
    Expression<String>? adminNotes,
    Expression<String>? clientTime,
    Expression<String>? syncState,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (subChannel != null) 'sub_channel': subChannel,
      if (recipientName != null) 'recipient_name': recipientName,
      if (accountOrPhone != null) 'account_or_phone': accountOrPhone,
      if (amount != null) 'amount': amount,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (referenceNo != null) 'reference_no': referenceNo,
      if (adminNotes != null) 'admin_notes': adminNotes,
      if (clientTime != null) 'client_time': clientTime,
      if (syncState != null) 'sync_state': syncState,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayoutRequestsCompanion copyWith(
      {Value<String>? id,
      Value<String>? category,
      Value<String>? subChannel,
      Value<String>? recipientName,
      Value<String>? accountOrPhone,
      Value<double>? amount,
      Value<String?>? notes,
      Value<String>? status,
      Value<String?>? referenceNo,
      Value<String?>? adminNotes,
      Value<String>? clientTime,
      Value<String>? syncState,
      Value<String?>? syncError,
      Value<int>? rowid}) {
    return PayoutRequestsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      subChannel: subChannel ?? this.subChannel,
      recipientName: recipientName ?? this.recipientName,
      accountOrPhone: accountOrPhone ?? this.accountOrPhone,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      referenceNo: referenceNo ?? this.referenceNo,
      adminNotes: adminNotes ?? this.adminNotes,
      clientTime: clientTime ?? this.clientTime,
      syncState: syncState ?? this.syncState,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subChannel.present) {
      map['sub_channel'] = Variable<String>(subChannel.value);
    }
    if (recipientName.present) {
      map['recipient_name'] = Variable<String>(recipientName.value);
    }
    if (accountOrPhone.present) {
      map['account_or_phone'] = Variable<String>(accountOrPhone.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (referenceNo.present) {
      map['reference_no'] = Variable<String>(referenceNo.value);
    }
    if (adminNotes.present) {
      map['admin_notes'] = Variable<String>(adminNotes.value);
    }
    if (clientTime.present) {
      map['client_time'] = Variable<String>(clientTime.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayoutRequestsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('subChannel: $subChannel, ')
          ..write('recipientName: $recipientName, ')
          ..write('accountOrPhone: $accountOrPhone, ')
          ..write('amount: $amount, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('adminNotes: $adminNotes, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObjectionsTable extends Objections
    with TableInfo<$ObjectionsTable, Objection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObjectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
      'month', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payrollIdMeta =
      const VerificationMeta('payrollId');
  @override
  late final GeneratedColumn<String> payrollId = GeneratedColumn<String>(
      'payroll_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _adminReplyMeta =
      const VerificationMeta('adminReply');
  @override
  late final GeneratedColumn<String> adminReply = GeneratedColumn<String>(
      'admin_reply', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _clientTimeMeta =
      const VerificationMeta('clientTime');
  @override
  late final GeneratedColumn<String> clientTime = GeneratedColumn<String>(
      'client_time', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncStateMeta =
      const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
      'sync_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _syncErrorMeta =
      const VerificationMeta('syncError');
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
      'sync_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        category,
        month,
        title,
        amount,
        reason,
        payrollId,
        status,
        adminReply,
        clientTime,
        syncState,
        syncError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'objections';
  @override
  VerificationContext validateIntegrity(Insertable<Objection> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
          _monthMeta, month.isAcceptableOrUnknown(data['month']!, _monthMeta));
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('payroll_id')) {
      context.handle(_payrollIdMeta,
          payrollId.isAcceptableOrUnknown(data['payroll_id']!, _payrollIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('admin_reply')) {
      context.handle(
          _adminReplyMeta,
          adminReply.isAcceptableOrUnknown(
              data['admin_reply']!, _adminReplyMeta));
    }
    if (data.containsKey('client_time')) {
      context.handle(
          _clientTimeMeta,
          clientTime.isAcceptableOrUnknown(
              data['client_time']!, _clientTimeMeta));
    } else if (isInserting) {
      context.missing(_clientTimeMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(_syncStateMeta,
          syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta));
    }
    if (data.containsKey('sync_error')) {
      context.handle(_syncErrorMeta,
          syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Objection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Objection(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      month: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}month'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount']),
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      payrollId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payroll_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      adminReply: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}admin_reply']),
      clientTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_time'])!,
      syncState: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_state'])!,
      syncError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_error']),
    );
  }

  @override
  $ObjectionsTable createAlias(String alias) {
    return $ObjectionsTable(attachedDatabase, alias);
  }
}

class Objection extends DataClass implements Insertable<Objection> {
  final String id;
  final String category;
  final String month;
  final String title;
  final double? amount;
  final String reason;
  final String? payrollId;
  final String status;
  final String? adminReply;
  final String clientTime;
  final String syncState;
  final String? syncError;
  const Objection(
      {required this.id,
      required this.category,
      required this.month,
      required this.title,
      this.amount,
      required this.reason,
      this.payrollId,
      required this.status,
      this.adminReply,
      required this.clientTime,
      required this.syncState,
      this.syncError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    map['month'] = Variable<String>(month);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || payrollId != null) {
      map['payroll_id'] = Variable<String>(payrollId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || adminReply != null) {
      map['admin_reply'] = Variable<String>(adminReply);
    }
    map['client_time'] = Variable<String>(clientTime);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    return map;
  }

  ObjectionsCompanion toCompanion(bool nullToAbsent) {
    return ObjectionsCompanion(
      id: Value(id),
      category: Value(category),
      month: Value(month),
      title: Value(title),
      amount:
          amount == null && nullToAbsent ? const Value.absent() : Value(amount),
      reason: Value(reason),
      payrollId: payrollId == null && nullToAbsent
          ? const Value.absent()
          : Value(payrollId),
      status: Value(status),
      adminReply: adminReply == null && nullToAbsent
          ? const Value.absent()
          : Value(adminReply),
      clientTime: Value(clientTime),
      syncState: Value(syncState),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
    );
  }

  factory Objection.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Objection(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      month: serializer.fromJson<String>(json['month']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<double?>(json['amount']),
      reason: serializer.fromJson<String>(json['reason']),
      payrollId: serializer.fromJson<String?>(json['payrollId']),
      status: serializer.fromJson<String>(json['status']),
      adminReply: serializer.fromJson<String?>(json['adminReply']),
      clientTime: serializer.fromJson<String>(json['clientTime']),
      syncState: serializer.fromJson<String>(json['syncState']),
      syncError: serializer.fromJson<String?>(json['syncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'month': serializer.toJson<String>(month),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<double?>(amount),
      'reason': serializer.toJson<String>(reason),
      'payrollId': serializer.toJson<String?>(payrollId),
      'status': serializer.toJson<String>(status),
      'adminReply': serializer.toJson<String?>(adminReply),
      'clientTime': serializer.toJson<String>(clientTime),
      'syncState': serializer.toJson<String>(syncState),
      'syncError': serializer.toJson<String?>(syncError),
    };
  }

  Objection copyWith(
          {String? id,
          String? category,
          String? month,
          String? title,
          Value<double?> amount = const Value.absent(),
          String? reason,
          Value<String?> payrollId = const Value.absent(),
          String? status,
          Value<String?> adminReply = const Value.absent(),
          String? clientTime,
          String? syncState,
          Value<String?> syncError = const Value.absent()}) =>
      Objection(
        id: id ?? this.id,
        category: category ?? this.category,
        month: month ?? this.month,
        title: title ?? this.title,
        amount: amount.present ? amount.value : this.amount,
        reason: reason ?? this.reason,
        payrollId: payrollId.present ? payrollId.value : this.payrollId,
        status: status ?? this.status,
        adminReply: adminReply.present ? adminReply.value : this.adminReply,
        clientTime: clientTime ?? this.clientTime,
        syncState: syncState ?? this.syncState,
        syncError: syncError.present ? syncError.value : this.syncError,
      );
  Objection copyWithCompanion(ObjectionsCompanion data) {
    return Objection(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      month: data.month.present ? data.month.value : this.month,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
      payrollId: data.payrollId.present ? data.payrollId.value : this.payrollId,
      status: data.status.present ? data.status.value : this.status,
      adminReply:
          data.adminReply.present ? data.adminReply.value : this.adminReply,
      clientTime:
          data.clientTime.present ? data.clientTime.value : this.clientTime,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Objection(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('month: $month, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('payrollId: $payrollId, ')
          ..write('status: $status, ')
          ..write('adminReply: $adminReply, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, category, month, title, amount, reason,
      payrollId, status, adminReply, clientTime, syncState, syncError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Objection &&
          other.id == this.id &&
          other.category == this.category &&
          other.month == this.month &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.reason == this.reason &&
          other.payrollId == this.payrollId &&
          other.status == this.status &&
          other.adminReply == this.adminReply &&
          other.clientTime == this.clientTime &&
          other.syncState == this.syncState &&
          other.syncError == this.syncError);
}

class ObjectionsCompanion extends UpdateCompanion<Objection> {
  final Value<String> id;
  final Value<String> category;
  final Value<String> month;
  final Value<String> title;
  final Value<double?> amount;
  final Value<String> reason;
  final Value<String?> payrollId;
  final Value<String> status;
  final Value<String?> adminReply;
  final Value<String> clientTime;
  final Value<String> syncState;
  final Value<String?> syncError;
  final Value<int> rowid;
  const ObjectionsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.month = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
    this.payrollId = const Value.absent(),
    this.status = const Value.absent(),
    this.adminReply = const Value.absent(),
    this.clientTime = const Value.absent(),
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObjectionsCompanion.insert({
    required String id,
    required String category,
    required String month,
    required String title,
    this.amount = const Value.absent(),
    required String reason,
    this.payrollId = const Value.absent(),
    this.status = const Value.absent(),
    this.adminReply = const Value.absent(),
    required String clientTime,
    this.syncState = const Value.absent(),
    this.syncError = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        category = Value(category),
        month = Value(month),
        title = Value(title),
        reason = Value(reason),
        clientTime = Value(clientTime);
  static Insertable<Objection> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<String>? month,
    Expression<String>? title,
    Expression<double>? amount,
    Expression<String>? reason,
    Expression<String>? payrollId,
    Expression<String>? status,
    Expression<String>? adminReply,
    Expression<String>? clientTime,
    Expression<String>? syncState,
    Expression<String>? syncError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (month != null) 'month': month,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
      if (payrollId != null) 'payroll_id': payrollId,
      if (status != null) 'status': status,
      if (adminReply != null) 'admin_reply': adminReply,
      if (clientTime != null) 'client_time': clientTime,
      if (syncState != null) 'sync_state': syncState,
      if (syncError != null) 'sync_error': syncError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObjectionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? category,
      Value<String>? month,
      Value<String>? title,
      Value<double?>? amount,
      Value<String>? reason,
      Value<String?>? payrollId,
      Value<String>? status,
      Value<String?>? adminReply,
      Value<String>? clientTime,
      Value<String>? syncState,
      Value<String?>? syncError,
      Value<int>? rowid}) {
    return ObjectionsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      month: month ?? this.month,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      payrollId: payrollId ?? this.payrollId,
      status: status ?? this.status,
      adminReply: adminReply ?? this.adminReply,
      clientTime: clientTime ?? this.clientTime,
      syncState: syncState ?? this.syncState,
      syncError: syncError ?? this.syncError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (payrollId.present) {
      map['payroll_id'] = Variable<String>(payrollId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (adminReply.present) {
      map['admin_reply'] = Variable<String>(adminReply.value);
    }
    if (clientTime.present) {
      map['client_time'] = Variable<String>(clientTime.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObjectionsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('month: $month, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason, ')
          ..write('payrollId: $payrollId, ')
          ..write('status: $status, ')
          ..write('adminReply: $adminReply, ')
          ..write('clientTime: $clientTime, ')
          ..write('syncState: $syncState, ')
          ..write('syncError: $syncError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompanyTransfersTable extends CompanyTransfers
    with TableInfo<$CompanyTransfersTable, CompanyTransfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompanyTransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _referenceNoMeta =
      const VerificationMeta('referenceNo');
  @override
  late final GeneratedColumn<String> referenceNo = GeneratedColumn<String>(
      'reference_no', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, type, method, amount, referenceNo, status, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'company_transfers';
  @override
  VerificationContext validateIntegrity(Insertable<CompanyTransfer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reference_no')) {
      context.handle(
          _referenceNoMeta,
          referenceNo.isAcceptableOrUnknown(
              data['reference_no']!, _referenceNoMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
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
  CompanyTransfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompanyTransfer(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      referenceNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reference_no']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CompanyTransfersTable createAlias(String alias) {
    return $CompanyTransfersTable(attachedDatabase, alias);
  }
}

class CompanyTransfer extends DataClass implements Insertable<CompanyTransfer> {
  final String id;
  final String title;
  final String type;
  final String method;
  final double amount;
  final String? referenceNo;
  final String status;
  final String createdAt;
  const CompanyTransfer(
      {required this.id,
      required this.title,
      required this.type,
      required this.method,
      required this.amount,
      this.referenceNo,
      required this.status,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['method'] = Variable<String>(method);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || referenceNo != null) {
      map['reference_no'] = Variable<String>(referenceNo);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CompanyTransfersCompanion toCompanion(bool nullToAbsent) {
    return CompanyTransfersCompanion(
      id: Value(id),
      title: Value(title),
      type: Value(type),
      method: Value(method),
      amount: Value(amount),
      referenceNo: referenceNo == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNo),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory CompanyTransfer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompanyTransfer(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      method: serializer.fromJson<String>(json['method']),
      amount: serializer.fromJson<double>(json['amount']),
      referenceNo: serializer.fromJson<String?>(json['referenceNo']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'method': serializer.toJson<String>(method),
      'amount': serializer.toJson<double>(amount),
      'referenceNo': serializer.toJson<String?>(referenceNo),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CompanyTransfer copyWith(
          {String? id,
          String? title,
          String? type,
          String? method,
          double? amount,
          Value<String?> referenceNo = const Value.absent(),
          String? status,
          String? createdAt}) =>
      CompanyTransfer(
        id: id ?? this.id,
        title: title ?? this.title,
        type: type ?? this.type,
        method: method ?? this.method,
        amount: amount ?? this.amount,
        referenceNo: referenceNo.present ? referenceNo.value : this.referenceNo,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
      );
  CompanyTransfer copyWithCompanion(CompanyTransfersCompanion data) {
    return CompanyTransfer(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      method: data.method.present ? data.method.value : this.method,
      amount: data.amount.present ? data.amount.value : this.amount,
      referenceNo:
          data.referenceNo.present ? data.referenceNo.value : this.referenceNo,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompanyTransfer(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, title, type, method, amount, referenceNo, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompanyTransfer &&
          other.id == this.id &&
          other.title == this.title &&
          other.type == this.type &&
          other.method == this.method &&
          other.amount == this.amount &&
          other.referenceNo == this.referenceNo &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class CompanyTransfersCompanion extends UpdateCompanion<CompanyTransfer> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> type;
  final Value<String> method;
  final Value<double> amount;
  final Value<String?> referenceNo;
  final Value<String> status;
  final Value<String> createdAt;
  final Value<int> rowid;
  const CompanyTransfersCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.method = const Value.absent(),
    this.amount = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompanyTransfersCompanion.insert({
    required String id,
    required String title,
    required String type,
    required String method,
    required double amount,
    this.referenceNo = const Value.absent(),
    required String status,
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        type = Value(type),
        method = Value(method),
        amount = Value(amount),
        status = Value(status),
        createdAt = Value(createdAt);
  static Insertable<CompanyTransfer> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? type,
    Expression<String>? method,
    Expression<double>? amount,
    Expression<String>? referenceNo,
    Expression<String>? status,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (method != null) 'method': method,
      if (amount != null) 'amount': amount,
      if (referenceNo != null) 'reference_no': referenceNo,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompanyTransfersCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? type,
      Value<String>? method,
      Value<double>? amount,
      Value<String?>? referenceNo,
      Value<String>? status,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return CompanyTransfersCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      method: method ?? this.method,
      amount: amount ?? this.amount,
      referenceNo: referenceNo ?? this.referenceNo,
      status: status ?? this.status,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (referenceNo.present) {
      map['reference_no'] = Variable<String>(referenceNo.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompanyTransfersCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('method: $method, ')
          ..write('amount: $amount, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayrollsTable extends Payrolls with TableInfo<$PayrollsTable, Payroll> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayrollsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
      'month', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _basicMeta = const VerificationMeta('basic');
  @override
  late final GeneratedColumn<double> basic = GeneratedColumn<double>(
      'basic', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _commissionMeta =
      const VerificationMeta('commission');
  @override
  late final GeneratedColumn<double> commission = GeneratedColumn<double>(
      'commission', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _allowancesMeta =
      const VerificationMeta('allowances');
  @override
  late final GeneratedColumn<double> allowances = GeneratedColumn<double>(
      'allowances', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _deductionsMeta =
      const VerificationMeta('deductions');
  @override
  late final GeneratedColumn<double> deductions = GeneratedColumn<double>(
      'deductions', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _advancesDeductedMeta =
      const VerificationMeta('advancesDeducted');
  @override
  late final GeneratedColumn<double> advancesDeducted = GeneratedColumn<double>(
      'advances_deducted', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _netMeta = const VerificationMeta('net');
  @override
  late final GeneratedColumn<double> net = GeneratedColumn<double>(
      'net', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _detailJsonMeta =
      const VerificationMeta('detailJson');
  @override
  late final GeneratedColumn<String> detailJson = GeneratedColumn<String>(
      'detail_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        month,
        basic,
        commission,
        allowances,
        deductions,
        advancesDeducted,
        net,
        status,
        detailJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payrolls';
  @override
  VerificationContext validateIntegrity(Insertable<Payroll> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
          _monthMeta, month.isAcceptableOrUnknown(data['month']!, _monthMeta));
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('basic')) {
      context.handle(
          _basicMeta, basic.isAcceptableOrUnknown(data['basic']!, _basicMeta));
    }
    if (data.containsKey('commission')) {
      context.handle(
          _commissionMeta,
          commission.isAcceptableOrUnknown(
              data['commission']!, _commissionMeta));
    }
    if (data.containsKey('allowances')) {
      context.handle(
          _allowancesMeta,
          allowances.isAcceptableOrUnknown(
              data['allowances']!, _allowancesMeta));
    }
    if (data.containsKey('deductions')) {
      context.handle(
          _deductionsMeta,
          deductions.isAcceptableOrUnknown(
              data['deductions']!, _deductionsMeta));
    }
    if (data.containsKey('advances_deducted')) {
      context.handle(
          _advancesDeductedMeta,
          advancesDeducted.isAcceptableOrUnknown(
              data['advances_deducted']!, _advancesDeductedMeta));
    }
    if (data.containsKey('net')) {
      context.handle(
          _netMeta, net.isAcceptableOrUnknown(data['net']!, _netMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('detail_json')) {
      context.handle(
          _detailJsonMeta,
          detailJson.isAcceptableOrUnknown(
              data['detail_json']!, _detailJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Payroll map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Payroll(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      month: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}month'])!,
      basic: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}basic']),
      commission: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}commission']),
      allowances: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}allowances']),
      deductions: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}deductions']),
      advancesDeducted: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}advances_deducted']),
      net: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}net']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      detailJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}detail_json']),
    );
  }

  @override
  $PayrollsTable createAlias(String alias) {
    return $PayrollsTable(attachedDatabase, alias);
  }
}

class Payroll extends DataClass implements Insertable<Payroll> {
  final String id;
  final String month;
  final double? basic;
  final double? commission;
  final double? allowances;
  final double? deductions;
  final double? advancesDeducted;
  final double? net;
  final String status;
  final String? detailJson;
  const Payroll(
      {required this.id,
      required this.month,
      this.basic,
      this.commission,
      this.allowances,
      this.deductions,
      this.advancesDeducted,
      this.net,
      required this.status,
      this.detailJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['month'] = Variable<String>(month);
    if (!nullToAbsent || basic != null) {
      map['basic'] = Variable<double>(basic);
    }
    if (!nullToAbsent || commission != null) {
      map['commission'] = Variable<double>(commission);
    }
    if (!nullToAbsent || allowances != null) {
      map['allowances'] = Variable<double>(allowances);
    }
    if (!nullToAbsent || deductions != null) {
      map['deductions'] = Variable<double>(deductions);
    }
    if (!nullToAbsent || advancesDeducted != null) {
      map['advances_deducted'] = Variable<double>(advancesDeducted);
    }
    if (!nullToAbsent || net != null) {
      map['net'] = Variable<double>(net);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || detailJson != null) {
      map['detail_json'] = Variable<String>(detailJson);
    }
    return map;
  }

  PayrollsCompanion toCompanion(bool nullToAbsent) {
    return PayrollsCompanion(
      id: Value(id),
      month: Value(month),
      basic:
          basic == null && nullToAbsent ? const Value.absent() : Value(basic),
      commission: commission == null && nullToAbsent
          ? const Value.absent()
          : Value(commission),
      allowances: allowances == null && nullToAbsent
          ? const Value.absent()
          : Value(allowances),
      deductions: deductions == null && nullToAbsent
          ? const Value.absent()
          : Value(deductions),
      advancesDeducted: advancesDeducted == null && nullToAbsent
          ? const Value.absent()
          : Value(advancesDeducted),
      net: net == null && nullToAbsent ? const Value.absent() : Value(net),
      status: Value(status),
      detailJson: detailJson == null && nullToAbsent
          ? const Value.absent()
          : Value(detailJson),
    );
  }

  factory Payroll.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Payroll(
      id: serializer.fromJson<String>(json['id']),
      month: serializer.fromJson<String>(json['month']),
      basic: serializer.fromJson<double?>(json['basic']),
      commission: serializer.fromJson<double?>(json['commission']),
      allowances: serializer.fromJson<double?>(json['allowances']),
      deductions: serializer.fromJson<double?>(json['deductions']),
      advancesDeducted: serializer.fromJson<double?>(json['advancesDeducted']),
      net: serializer.fromJson<double?>(json['net']),
      status: serializer.fromJson<String>(json['status']),
      detailJson: serializer.fromJson<String?>(json['detailJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'month': serializer.toJson<String>(month),
      'basic': serializer.toJson<double?>(basic),
      'commission': serializer.toJson<double?>(commission),
      'allowances': serializer.toJson<double?>(allowances),
      'deductions': serializer.toJson<double?>(deductions),
      'advancesDeducted': serializer.toJson<double?>(advancesDeducted),
      'net': serializer.toJson<double?>(net),
      'status': serializer.toJson<String>(status),
      'detailJson': serializer.toJson<String?>(detailJson),
    };
  }

  Payroll copyWith(
          {String? id,
          String? month,
          Value<double?> basic = const Value.absent(),
          Value<double?> commission = const Value.absent(),
          Value<double?> allowances = const Value.absent(),
          Value<double?> deductions = const Value.absent(),
          Value<double?> advancesDeducted = const Value.absent(),
          Value<double?> net = const Value.absent(),
          String? status,
          Value<String?> detailJson = const Value.absent()}) =>
      Payroll(
        id: id ?? this.id,
        month: month ?? this.month,
        basic: basic.present ? basic.value : this.basic,
        commission: commission.present ? commission.value : this.commission,
        allowances: allowances.present ? allowances.value : this.allowances,
        deductions: deductions.present ? deductions.value : this.deductions,
        advancesDeducted: advancesDeducted.present
            ? advancesDeducted.value
            : this.advancesDeducted,
        net: net.present ? net.value : this.net,
        status: status ?? this.status,
        detailJson: detailJson.present ? detailJson.value : this.detailJson,
      );
  Payroll copyWithCompanion(PayrollsCompanion data) {
    return Payroll(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      basic: data.basic.present ? data.basic.value : this.basic,
      commission:
          data.commission.present ? data.commission.value : this.commission,
      allowances:
          data.allowances.present ? data.allowances.value : this.allowances,
      deductions:
          data.deductions.present ? data.deductions.value : this.deductions,
      advancesDeducted: data.advancesDeducted.present
          ? data.advancesDeducted.value
          : this.advancesDeducted,
      net: data.net.present ? data.net.value : this.net,
      status: data.status.present ? data.status.value : this.status,
      detailJson:
          data.detailJson.present ? data.detailJson.value : this.detailJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Payroll(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('basic: $basic, ')
          ..write('commission: $commission, ')
          ..write('allowances: $allowances, ')
          ..write('deductions: $deductions, ')
          ..write('advancesDeducted: $advancesDeducted, ')
          ..write('net: $net, ')
          ..write('status: $status, ')
          ..write('detailJson: $detailJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, month, basic, commission, allowances,
      deductions, advancesDeducted, net, status, detailJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Payroll &&
          other.id == this.id &&
          other.month == this.month &&
          other.basic == this.basic &&
          other.commission == this.commission &&
          other.allowances == this.allowances &&
          other.deductions == this.deductions &&
          other.advancesDeducted == this.advancesDeducted &&
          other.net == this.net &&
          other.status == this.status &&
          other.detailJson == this.detailJson);
}

class PayrollsCompanion extends UpdateCompanion<Payroll> {
  final Value<String> id;
  final Value<String> month;
  final Value<double?> basic;
  final Value<double?> commission;
  final Value<double?> allowances;
  final Value<double?> deductions;
  final Value<double?> advancesDeducted;
  final Value<double?> net;
  final Value<String> status;
  final Value<String?> detailJson;
  final Value<int> rowid;
  const PayrollsCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.basic = const Value.absent(),
    this.commission = const Value.absent(),
    this.allowances = const Value.absent(),
    this.deductions = const Value.absent(),
    this.advancesDeducted = const Value.absent(),
    this.net = const Value.absent(),
    this.status = const Value.absent(),
    this.detailJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayrollsCompanion.insert({
    required String id,
    required String month,
    this.basic = const Value.absent(),
    this.commission = const Value.absent(),
    this.allowances = const Value.absent(),
    this.deductions = const Value.absent(),
    this.advancesDeducted = const Value.absent(),
    this.net = const Value.absent(),
    required String status,
    this.detailJson = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        month = Value(month),
        status = Value(status);
  static Insertable<Payroll> custom({
    Expression<String>? id,
    Expression<String>? month,
    Expression<double>? basic,
    Expression<double>? commission,
    Expression<double>? allowances,
    Expression<double>? deductions,
    Expression<double>? advancesDeducted,
    Expression<double>? net,
    Expression<String>? status,
    Expression<String>? detailJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (basic != null) 'basic': basic,
      if (commission != null) 'commission': commission,
      if (allowances != null) 'allowances': allowances,
      if (deductions != null) 'deductions': deductions,
      if (advancesDeducted != null) 'advances_deducted': advancesDeducted,
      if (net != null) 'net': net,
      if (status != null) 'status': status,
      if (detailJson != null) 'detail_json': detailJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayrollsCompanion copyWith(
      {Value<String>? id,
      Value<String>? month,
      Value<double?>? basic,
      Value<double?>? commission,
      Value<double?>? allowances,
      Value<double?>? deductions,
      Value<double?>? advancesDeducted,
      Value<double?>? net,
      Value<String>? status,
      Value<String?>? detailJson,
      Value<int>? rowid}) {
    return PayrollsCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      basic: basic ?? this.basic,
      commission: commission ?? this.commission,
      allowances: allowances ?? this.allowances,
      deductions: deductions ?? this.deductions,
      advancesDeducted: advancesDeducted ?? this.advancesDeducted,
      net: net ?? this.net,
      status: status ?? this.status,
      detailJson: detailJson ?? this.detailJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (basic.present) {
      map['basic'] = Variable<double>(basic.value);
    }
    if (commission.present) {
      map['commission'] = Variable<double>(commission.value);
    }
    if (allowances.present) {
      map['allowances'] = Variable<double>(allowances.value);
    }
    if (deductions.present) {
      map['deductions'] = Variable<double>(deductions.value);
    }
    if (advancesDeducted.present) {
      map['advances_deducted'] = Variable<double>(advancesDeducted.value);
    }
    if (net.present) {
      map['net'] = Variable<double>(net.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (detailJson.present) {
      map['detail_json'] = Variable<String>(detailJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayrollsCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('basic: $basic, ')
          ..write('commission: $commission, ')
          ..write('allowances: $allowances, ')
          ..write('deductions: $deductions, ')
          ..write('advancesDeducted: $advancesDeducted, ')
          ..write('net: $net, ')
          ..write('status: $status, ')
          ..write('detailJson: $detailJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTable extends Notifications
    with TableInfo<$NotificationsTable, Notification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
      'ref', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _readMeta = const VerificationMeta('read');
  @override
  late final GeneratedColumn<bool> read = GeneratedColumn<bool>(
      'read', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("read" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, title, body, ref, read, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(Insertable<Notification> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('ref')) {
      context.handle(
          _refMeta, ref.isAcceptableOrUnknown(data['ref']!, _refMeta));
    }
    if (data.containsKey('read')) {
      context.handle(
          _readMeta, read.isAcceptableOrUnknown(data['read']!, _readMeta));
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
  Notification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Notification(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title']),
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body']),
      ref: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ref']),
      read: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}read'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $NotificationsTable createAlias(String alias) {
    return $NotificationsTable(attachedDatabase, alias);
  }
}

class Notification extends DataClass implements Insertable<Notification> {
  final String id;
  final String? title;
  final String? body;
  final String? ref;
  final bool read;
  final String createdAt;
  const Notification(
      {required this.id,
      this.title,
      this.body,
      this.ref,
      required this.read,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    map['read'] = Variable<bool>(read);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  NotificationsCompanion toCompanion(bool nullToAbsent) {
    return NotificationsCompanion(
      id: Value(id),
      title:
          title == null && nullToAbsent ? const Value.absent() : Value(title),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      read: Value(read),
      createdAt: Value(createdAt),
    );
  }

  factory Notification.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Notification(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String?>(json['title']),
      body: serializer.fromJson<String?>(json['body']),
      ref: serializer.fromJson<String?>(json['ref']),
      read: serializer.fromJson<bool>(json['read']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String?>(title),
      'body': serializer.toJson<String?>(body),
      'ref': serializer.toJson<String?>(ref),
      'read': serializer.toJson<bool>(read),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  Notification copyWith(
          {String? id,
          Value<String?> title = const Value.absent(),
          Value<String?> body = const Value.absent(),
          Value<String?> ref = const Value.absent(),
          bool? read,
          String? createdAt}) =>
      Notification(
        id: id ?? this.id,
        title: title.present ? title.value : this.title,
        body: body.present ? body.value : this.body,
        ref: ref.present ? ref.value : this.ref,
        read: read ?? this.read,
        createdAt: createdAt ?? this.createdAt,
      );
  Notification copyWithCompanion(NotificationsCompanion data) {
    return Notification(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      ref: data.ref.present ? data.ref.value : this.ref,
      read: data.read.present ? data.read.value : this.read,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Notification(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('ref: $ref, ')
          ..write('read: $read, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, body, ref, read, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Notification &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.ref == this.ref &&
          other.read == this.read &&
          other.createdAt == this.createdAt);
}

class NotificationsCompanion extends UpdateCompanion<Notification> {
  final Value<String> id;
  final Value<String?> title;
  final Value<String?> body;
  final Value<String?> ref;
  final Value<bool> read;
  final Value<String> createdAt;
  final Value<int> rowid;
  const NotificationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.ref = const Value.absent(),
    this.read = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsCompanion.insert({
    required String id,
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.ref = const Value.absent(),
    this.read = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        createdAt = Value(createdAt);
  static Insertable<Notification> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? ref,
    Expression<bool>? read,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (ref != null) 'ref': ref,
      if (read != null) 'read': read,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? title,
      Value<String?>? body,
      Value<String?>? ref,
      Value<bool>? read,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return NotificationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      ref: ref ?? this.ref,
      read: read ?? this.read,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (read.present) {
      map['read'] = Variable<bool>(read.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('ref: $ref, ')
          ..write('read: $read, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncMetaTable syncMeta = $SyncMetaTable(this);
  late final $FileQueueTable fileQueue = $FileQueueTable(this);
  late final $SupermarketsTable supermarkets = $SupermarketsTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $AttendanceTable attendance = $AttendanceTable(this);
  late final $SalesReportsTable salesReports = $SalesReportsTable(this);
  late final $ProductRequestsTable productRequests =
      $ProductRequestsTable(this);
  late final $AdvancesTable advances = $AdvancesTable(this);
  late final $PayoutRequestsTable payoutRequests = $PayoutRequestsTable(this);
  late final $ObjectionsTable objections = $ObjectionsTable(this);
  late final $CompanyTransfersTable companyTransfers =
      $CompanyTransfersTable(this);
  late final $PayrollsTable payrolls = $PayrollsTable(this);
  late final $NotificationsTable notifications = $NotificationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        outbox,
        syncMeta,
        fileQueue,
        supermarkets,
        products,
        attendance,
        salesReports,
        productRequests,
        advances,
        payoutRequests,
        objections,
        companyTransfers,
        payrolls,
        notifications
      ];
}

typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  required String id,
  required String tbl,
  Value<String> op,
  required String payload,
  Value<String> status,
  Value<int> version,
  Value<int> attempts,
  Value<int> nextTryAt,
  required int createdAt,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<String> id,
  Value<String> tbl,
  Value<String> op,
  Value<String> payload,
  Value<String> status,
  Value<int> version,
  Value<int> attempts,
  Value<int> nextTryAt,
  Value<int> createdAt,
  Value<String?> lastError,
  Value<int> rowid,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tbl => $composableBuilder(
      column: $table.tbl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get op => $composableBuilder(
      column: $table.op, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextTryAt => $composableBuilder(
      column: $table.nextTryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tbl => $composableBuilder(
      column: $table.tbl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get op => $composableBuilder(
      column: $table.op, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextTryAt => $composableBuilder(
      column: $table.nextTryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tbl =>
      $composableBuilder(column: $table.tbl, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$OutboxTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutboxTable,
    OutboxData,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxData, BaseReferences<_$AppDatabase, $OutboxTable, OutboxData>),
    OutboxData,
    PrefetchHooks Function()> {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> tbl = const Value.absent(),
            Value<String> op = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<int> nextTryAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutboxCompanion(
            id: id,
            tbl: tbl,
            op: op,
            payload: payload,
            status: status,
            version: version,
            attempts: attempts,
            nextTryAt: nextTryAt,
            createdAt: createdAt,
            lastError: lastError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String tbl,
            Value<String> op = const Value.absent(),
            required String payload,
            Value<String> status = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<int> nextTryAt = const Value.absent(),
            required int createdAt,
            Value<String?> lastError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutboxCompanion.insert(
            id: id,
            tbl: tbl,
            op: op,
            payload: payload,
            status: status,
            version: version,
            attempts: attempts,
            nextTryAt: nextTryAt,
            createdAt: createdAt,
            lastError: lastError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutboxTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutboxTable,
    OutboxData,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxData, BaseReferences<_$AppDatabase, $OutboxTable, OutboxData>),
    OutboxData,
    PrefetchHooks Function()>;
typedef $$SyncMetaTableCreateCompanionBuilder = SyncMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncMetaTableUpdateCompanionBuilder = SyncMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncMetaTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SyncMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableAnnotationComposer({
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

class $$SyncMetaTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMetaTable,
    SyncMetaData,
    $$SyncMetaTableFilterComposer,
    $$SyncMetaTableOrderingComposer,
    $$SyncMetaTableAnnotationComposer,
    $$SyncMetaTableCreateCompanionBuilder,
    $$SyncMetaTableUpdateCompanionBuilder,
    (SyncMetaData, BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaData>),
    SyncMetaData,
    PrefetchHooks Function()> {
  $$SyncMetaTableTableManager(_$AppDatabase db, $SyncMetaTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetaCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetaCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetaTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMetaTable,
    SyncMetaData,
    $$SyncMetaTableFilterComposer,
    $$SyncMetaTableOrderingComposer,
    $$SyncMetaTableAnnotationComposer,
    $$SyncMetaTableCreateCompanionBuilder,
    $$SyncMetaTableUpdateCompanionBuilder,
    (SyncMetaData, BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaData>),
    SyncMetaData,
    PrefetchHooks Function()>;
typedef $$FileQueueTableCreateCompanionBuilder = FileQueueCompanion Function({
  required String id,
  required String localPath,
  required String bucket,
  required String remotePath,
  Value<int> attempts,
  Value<int> nextTryAt,
  required int createdAt,
  Value<int> rowid,
});
typedef $$FileQueueTableUpdateCompanionBuilder = FileQueueCompanion Function({
  Value<String> id,
  Value<String> localPath,
  Value<String> bucket,
  Value<String> remotePath,
  Value<int> attempts,
  Value<int> nextTryAt,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$FileQueueTableFilterComposer
    extends Composer<_$AppDatabase, $FileQueueTable> {
  $$FileQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bucket => $composableBuilder(
      column: $table.bucket, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remotePath => $composableBuilder(
      column: $table.remotePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextTryAt => $composableBuilder(
      column: $table.nextTryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$FileQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $FileQueueTable> {
  $$FileQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPath => $composableBuilder(
      column: $table.localPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bucket => $composableBuilder(
      column: $table.bucket, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remotePath => $composableBuilder(
      column: $table.remotePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextTryAt => $composableBuilder(
      column: $table.nextTryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$FileQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $FileQueueTable> {
  $$FileQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<String> get remotePath => $composableBuilder(
      column: $table.remotePath, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FileQueueTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FileQueueTable,
    FileQueueData,
    $$FileQueueTableFilterComposer,
    $$FileQueueTableOrderingComposer,
    $$FileQueueTableAnnotationComposer,
    $$FileQueueTableCreateCompanionBuilder,
    $$FileQueueTableUpdateCompanionBuilder,
    (
      FileQueueData,
      BaseReferences<_$AppDatabase, $FileQueueTable, FileQueueData>
    ),
    FileQueueData,
    PrefetchHooks Function()> {
  $$FileQueueTableTableManager(_$AppDatabase db, $FileQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FileQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FileQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FileQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> localPath = const Value.absent(),
            Value<String> bucket = const Value.absent(),
            Value<String> remotePath = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<int> nextTryAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FileQueueCompanion(
            id: id,
            localPath: localPath,
            bucket: bucket,
            remotePath: remotePath,
            attempts: attempts,
            nextTryAt: nextTryAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String localPath,
            required String bucket,
            required String remotePath,
            Value<int> attempts = const Value.absent(),
            Value<int> nextTryAt = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              FileQueueCompanion.insert(
            id: id,
            localPath: localPath,
            bucket: bucket,
            remotePath: remotePath,
            attempts: attempts,
            nextTryAt: nextTryAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FileQueueTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FileQueueTable,
    FileQueueData,
    $$FileQueueTableFilterComposer,
    $$FileQueueTableOrderingComposer,
    $$FileQueueTableAnnotationComposer,
    $$FileQueueTableCreateCompanionBuilder,
    $$FileQueueTableUpdateCompanionBuilder,
    (
      FileQueueData,
      BaseReferences<_$AppDatabase, $FileQueueTable, FileQueueData>
    ),
    FileQueueData,
    PrefetchHooks Function()>;
typedef $$SupermarketsTableCreateCompanionBuilder = SupermarketsCompanion
    Function({
  required String id,
  required String name,
  Value<String?> chain,
  Value<String?> city,
  required double lat,
  required double lng,
  Value<int> radiusM,
  Value<bool> assigned,
  Value<String?> shiftStart,
  Value<String?> shiftEnd,
  Value<int> rowid,
});
typedef $$SupermarketsTableUpdateCompanionBuilder = SupermarketsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String?> chain,
  Value<String?> city,
  Value<double> lat,
  Value<double> lng,
  Value<int> radiusM,
  Value<bool> assigned,
  Value<String?> shiftStart,
  Value<String?> shiftEnd,
  Value<int> rowid,
});

class $$SupermarketsTableFilterComposer
    extends Composer<_$AppDatabase, $SupermarketsTable> {
  $$SupermarketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chain => $composableBuilder(
      column: $table.chain, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get radiusM => $composableBuilder(
      column: $table.radiusM, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get assigned => $composableBuilder(
      column: $table.assigned, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get shiftStart => $composableBuilder(
      column: $table.shiftStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get shiftEnd => $composableBuilder(
      column: $table.shiftEnd, builder: (column) => ColumnFilters(column));
}

class $$SupermarketsTableOrderingComposer
    extends Composer<_$AppDatabase, $SupermarketsTable> {
  $$SupermarketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chain => $composableBuilder(
      column: $table.chain, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lat => $composableBuilder(
      column: $table.lat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lng => $composableBuilder(
      column: $table.lng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get radiusM => $composableBuilder(
      column: $table.radiusM, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get assigned => $composableBuilder(
      column: $table.assigned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get shiftStart => $composableBuilder(
      column: $table.shiftStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get shiftEnd => $composableBuilder(
      column: $table.shiftEnd, builder: (column) => ColumnOrderings(column));
}

class $$SupermarketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupermarketsTable> {
  $$SupermarketsTableAnnotationComposer({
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

  GeneratedColumn<String> get chain =>
      $composableBuilder(column: $table.chain, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get radiusM =>
      $composableBuilder(column: $table.radiusM, builder: (column) => column);

  GeneratedColumn<bool> get assigned =>
      $composableBuilder(column: $table.assigned, builder: (column) => column);

  GeneratedColumn<String> get shiftStart => $composableBuilder(
      column: $table.shiftStart, builder: (column) => column);

  GeneratedColumn<String> get shiftEnd =>
      $composableBuilder(column: $table.shiftEnd, builder: (column) => column);
}

class $$SupermarketsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SupermarketsTable,
    Supermarket,
    $$SupermarketsTableFilterComposer,
    $$SupermarketsTableOrderingComposer,
    $$SupermarketsTableAnnotationComposer,
    $$SupermarketsTableCreateCompanionBuilder,
    $$SupermarketsTableUpdateCompanionBuilder,
    (
      Supermarket,
      BaseReferences<_$AppDatabase, $SupermarketsTable, Supermarket>
    ),
    Supermarket,
    PrefetchHooks Function()> {
  $$SupermarketsTableTableManager(_$AppDatabase db, $SupermarketsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupermarketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupermarketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupermarketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> chain = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<double> lat = const Value.absent(),
            Value<double> lng = const Value.absent(),
            Value<int> radiusM = const Value.absent(),
            Value<bool> assigned = const Value.absent(),
            Value<String?> shiftStart = const Value.absent(),
            Value<String?> shiftEnd = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SupermarketsCompanion(
            id: id,
            name: name,
            chain: chain,
            city: city,
            lat: lat,
            lng: lng,
            radiusM: radiusM,
            assigned: assigned,
            shiftStart: shiftStart,
            shiftEnd: shiftEnd,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> chain = const Value.absent(),
            Value<String?> city = const Value.absent(),
            required double lat,
            required double lng,
            Value<int> radiusM = const Value.absent(),
            Value<bool> assigned = const Value.absent(),
            Value<String?> shiftStart = const Value.absent(),
            Value<String?> shiftEnd = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SupermarketsCompanion.insert(
            id: id,
            name: name,
            chain: chain,
            city: city,
            lat: lat,
            lng: lng,
            radiusM: radiusM,
            assigned: assigned,
            shiftStart: shiftStart,
            shiftEnd: shiftEnd,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SupermarketsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SupermarketsTable,
    Supermarket,
    $$SupermarketsTableFilterComposer,
    $$SupermarketsTableOrderingComposer,
    $$SupermarketsTableAnnotationComposer,
    $$SupermarketsTableCreateCompanionBuilder,
    $$SupermarketsTableUpdateCompanionBuilder,
    (
      Supermarket,
      BaseReferences<_$AppDatabase, $SupermarketsTable, Supermarket>
    ),
    Supermarket,
    PrefetchHooks Function()>;
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  required String id,
  required String name,
  Value<String?> sku,
  Value<double> price,
  Value<String?> unit,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> sku,
  Value<double> price,
  Value<String?> unit,
  Value<int> rowid,
});

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnFilters(column));
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sku => $composableBuilder(
      column: $table.sku, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get price => $composableBuilder(
      column: $table.price, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnOrderings(column));
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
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

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);
}

class $$ProductsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProductsTable,
    Product,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
    Product,
    PrefetchHooks Function()> {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> sku = const Value.absent(),
            Value<double> price = const Value.absent(),
            Value<String?> unit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductsCompanion(
            id: id,
            name: name,
            sku: sku,
            price: price,
            unit: unit,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> sku = const Value.absent(),
            Value<double> price = const Value.absent(),
            Value<String?> unit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductsCompanion.insert(
            id: id,
            name: name,
            sku: sku,
            price: price,
            unit: unit,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProductsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProductsTable,
    Product,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
    Product,
    PrefetchHooks Function()>;
typedef $$AttendanceTableCreateCompanionBuilder = AttendanceCompanion Function({
  required String id,
  Value<String?> supermarketId,
  Value<int> shiftIdx,
  required String inClientTime,
  Value<double?> inLat,
  Value<double?> inLng,
  Value<bool> inOffline,
  Value<bool> mocked,
  Value<String?> outClientTime,
  Value<double?> outLat,
  Value<double?> outLng,
  Value<int?> minutes,
  Value<String> status,
  Value<bool> late,
  Value<int> lateMinutes,
  Value<bool> flagged,
  Value<String?> flagReason,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$AttendanceTableUpdateCompanionBuilder = AttendanceCompanion Function({
  Value<String> id,
  Value<String?> supermarketId,
  Value<int> shiftIdx,
  Value<String> inClientTime,
  Value<double?> inLat,
  Value<double?> inLng,
  Value<bool> inOffline,
  Value<bool> mocked,
  Value<String?> outClientTime,
  Value<double?> outLat,
  Value<double?> outLng,
  Value<int?> minutes,
  Value<String> status,
  Value<bool> late,
  Value<int> lateMinutes,
  Value<bool> flagged,
  Value<String?> flagReason,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$AttendanceTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceTable> {
  $$AttendanceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get shiftIdx => $composableBuilder(
      column: $table.shiftIdx, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inClientTime => $composableBuilder(
      column: $table.inClientTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get inLat => $composableBuilder(
      column: $table.inLat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get inLng => $composableBuilder(
      column: $table.inLng, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get inOffline => $composableBuilder(
      column: $table.inOffline, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get mocked => $composableBuilder(
      column: $table.mocked, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outClientTime => $composableBuilder(
      column: $table.outClientTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get outLat => $composableBuilder(
      column: $table.outLat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get outLng => $composableBuilder(
      column: $table.outLng, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minutes => $composableBuilder(
      column: $table.minutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get late => $composableBuilder(
      column: $table.late, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lateMinutes => $composableBuilder(
      column: $table.lateMinutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get flagged => $composableBuilder(
      column: $table.flagged, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get flagReason => $composableBuilder(
      column: $table.flagReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$AttendanceTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceTable> {
  $$AttendanceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get shiftIdx => $composableBuilder(
      column: $table.shiftIdx, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inClientTime => $composableBuilder(
      column: $table.inClientTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get inLat => $composableBuilder(
      column: $table.inLat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get inLng => $composableBuilder(
      column: $table.inLng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get inOffline => $composableBuilder(
      column: $table.inOffline, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get mocked => $composableBuilder(
      column: $table.mocked, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outClientTime => $composableBuilder(
      column: $table.outClientTime,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get outLat => $composableBuilder(
      column: $table.outLat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get outLng => $composableBuilder(
      column: $table.outLng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minutes => $composableBuilder(
      column: $table.minutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get late => $composableBuilder(
      column: $table.late, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lateMinutes => $composableBuilder(
      column: $table.lateMinutes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get flagged => $composableBuilder(
      column: $table.flagged, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get flagReason => $composableBuilder(
      column: $table.flagReason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$AttendanceTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceTable> {
  $$AttendanceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId, builder: (column) => column);

  GeneratedColumn<int> get shiftIdx =>
      $composableBuilder(column: $table.shiftIdx, builder: (column) => column);

  GeneratedColumn<String> get inClientTime => $composableBuilder(
      column: $table.inClientTime, builder: (column) => column);

  GeneratedColumn<double> get inLat =>
      $composableBuilder(column: $table.inLat, builder: (column) => column);

  GeneratedColumn<double> get inLng =>
      $composableBuilder(column: $table.inLng, builder: (column) => column);

  GeneratedColumn<bool> get inOffline =>
      $composableBuilder(column: $table.inOffline, builder: (column) => column);

  GeneratedColumn<bool> get mocked =>
      $composableBuilder(column: $table.mocked, builder: (column) => column);

  GeneratedColumn<String> get outClientTime => $composableBuilder(
      column: $table.outClientTime, builder: (column) => column);

  GeneratedColumn<double> get outLat =>
      $composableBuilder(column: $table.outLat, builder: (column) => column);

  GeneratedColumn<double> get outLng =>
      $composableBuilder(column: $table.outLng, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get late =>
      $composableBuilder(column: $table.late, builder: (column) => column);

  GeneratedColumn<int> get lateMinutes => $composableBuilder(
      column: $table.lateMinutes, builder: (column) => column);

  GeneratedColumn<bool> get flagged =>
      $composableBuilder(column: $table.flagged, builder: (column) => column);

  GeneratedColumn<String> get flagReason => $composableBuilder(
      column: $table.flagReason, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$AttendanceTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttendanceTable,
    AttendanceData,
    $$AttendanceTableFilterComposer,
    $$AttendanceTableOrderingComposer,
    $$AttendanceTableAnnotationComposer,
    $$AttendanceTableCreateCompanionBuilder,
    $$AttendanceTableUpdateCompanionBuilder,
    (
      AttendanceData,
      BaseReferences<_$AppDatabase, $AttendanceTable, AttendanceData>
    ),
    AttendanceData,
    PrefetchHooks Function()> {
  $$AttendanceTableTableManager(_$AppDatabase db, $AttendanceTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> supermarketId = const Value.absent(),
            Value<int> shiftIdx = const Value.absent(),
            Value<String> inClientTime = const Value.absent(),
            Value<double?> inLat = const Value.absent(),
            Value<double?> inLng = const Value.absent(),
            Value<bool> inOffline = const Value.absent(),
            Value<bool> mocked = const Value.absent(),
            Value<String?> outClientTime = const Value.absent(),
            Value<double?> outLat = const Value.absent(),
            Value<double?> outLng = const Value.absent(),
            Value<int?> minutes = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<bool> late = const Value.absent(),
            Value<int> lateMinutes = const Value.absent(),
            Value<bool> flagged = const Value.absent(),
            Value<String?> flagReason = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceCompanion(
            id: id,
            supermarketId: supermarketId,
            shiftIdx: shiftIdx,
            inClientTime: inClientTime,
            inLat: inLat,
            inLng: inLng,
            inOffline: inOffline,
            mocked: mocked,
            outClientTime: outClientTime,
            outLat: outLat,
            outLng: outLng,
            minutes: minutes,
            status: status,
            late: late,
            lateMinutes: lateMinutes,
            flagged: flagged,
            flagReason: flagReason,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> supermarketId = const Value.absent(),
            Value<int> shiftIdx = const Value.absent(),
            required String inClientTime,
            Value<double?> inLat = const Value.absent(),
            Value<double?> inLng = const Value.absent(),
            Value<bool> inOffline = const Value.absent(),
            Value<bool> mocked = const Value.absent(),
            Value<String?> outClientTime = const Value.absent(),
            Value<double?> outLat = const Value.absent(),
            Value<double?> outLng = const Value.absent(),
            Value<int?> minutes = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<bool> late = const Value.absent(),
            Value<int> lateMinutes = const Value.absent(),
            Value<bool> flagged = const Value.absent(),
            Value<String?> flagReason = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceCompanion.insert(
            id: id,
            supermarketId: supermarketId,
            shiftIdx: shiftIdx,
            inClientTime: inClientTime,
            inLat: inLat,
            inLng: inLng,
            inOffline: inOffline,
            mocked: mocked,
            outClientTime: outClientTime,
            outLat: outLat,
            outLng: outLng,
            minutes: minutes,
            status: status,
            late: late,
            lateMinutes: lateMinutes,
            flagged: flagged,
            flagReason: flagReason,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AttendanceTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttendanceTable,
    AttendanceData,
    $$AttendanceTableFilterComposer,
    $$AttendanceTableOrderingComposer,
    $$AttendanceTableAnnotationComposer,
    $$AttendanceTableCreateCompanionBuilder,
    $$AttendanceTableUpdateCompanionBuilder,
    (
      AttendanceData,
      BaseReferences<_$AppDatabase, $AttendanceTable, AttendanceData>
    ),
    AttendanceData,
    PrefetchHooks Function()>;
typedef $$SalesReportsTableCreateCompanionBuilder = SalesReportsCompanion
    Function({
  required String id,
  Value<String?> supermarketId,
  required String reportDate,
  Value<double> total,
  Value<String?> notes,
  Value<String> status,
  Value<String?> reviewNote,
  Value<String> itemsJson,
  Value<String> photosJson,
  required String clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$SalesReportsTableUpdateCompanionBuilder = SalesReportsCompanion
    Function({
  Value<String> id,
  Value<String?> supermarketId,
  Value<String> reportDate,
  Value<double> total,
  Value<String?> notes,
  Value<String> status,
  Value<String?> reviewNote,
  Value<String> itemsJson,
  Value<String> photosJson,
  Value<String> clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$SalesReportsTableFilterComposer
    extends Composer<_$AppDatabase, $SalesReportsTable> {
  $$SalesReportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reportDate => $composableBuilder(
      column: $table.reportDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reviewNote => $composableBuilder(
      column: $table.reviewNote, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photosJson => $composableBuilder(
      column: $table.photosJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$SalesReportsTableOrderingComposer
    extends Composer<_$AppDatabase, $SalesReportsTable> {
  $$SalesReportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reportDate => $composableBuilder(
      column: $table.reportDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reviewNote => $composableBuilder(
      column: $table.reviewNote, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photosJson => $composableBuilder(
      column: $table.photosJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$SalesReportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalesReportsTable> {
  $$SalesReportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId, builder: (column) => column);

  GeneratedColumn<String> get reportDate => $composableBuilder(
      column: $table.reportDate, builder: (column) => column);

  GeneratedColumn<double> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reviewNote => $composableBuilder(
      column: $table.reviewNote, builder: (column) => column);

  GeneratedColumn<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => column);

  GeneratedColumn<String> get photosJson => $composableBuilder(
      column: $table.photosJson, builder: (column) => column);

  GeneratedColumn<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$SalesReportsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SalesReportsTable,
    SalesReport,
    $$SalesReportsTableFilterComposer,
    $$SalesReportsTableOrderingComposer,
    $$SalesReportsTableAnnotationComposer,
    $$SalesReportsTableCreateCompanionBuilder,
    $$SalesReportsTableUpdateCompanionBuilder,
    (
      SalesReport,
      BaseReferences<_$AppDatabase, $SalesReportsTable, SalesReport>
    ),
    SalesReport,
    PrefetchHooks Function()> {
  $$SalesReportsTableTableManager(_$AppDatabase db, $SalesReportsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesReportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesReportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesReportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> supermarketId = const Value.absent(),
            Value<String> reportDate = const Value.absent(),
            Value<double> total = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> reviewNote = const Value.absent(),
            Value<String> itemsJson = const Value.absent(),
            Value<String> photosJson = const Value.absent(),
            Value<String> clientTime = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SalesReportsCompanion(
            id: id,
            supermarketId: supermarketId,
            reportDate: reportDate,
            total: total,
            notes: notes,
            status: status,
            reviewNote: reviewNote,
            itemsJson: itemsJson,
            photosJson: photosJson,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> supermarketId = const Value.absent(),
            required String reportDate,
            Value<double> total = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> reviewNote = const Value.absent(),
            Value<String> itemsJson = const Value.absent(),
            Value<String> photosJson = const Value.absent(),
            required String clientTime,
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SalesReportsCompanion.insert(
            id: id,
            supermarketId: supermarketId,
            reportDate: reportDate,
            total: total,
            notes: notes,
            status: status,
            reviewNote: reviewNote,
            itemsJson: itemsJson,
            photosJson: photosJson,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SalesReportsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SalesReportsTable,
    SalesReport,
    $$SalesReportsTableFilterComposer,
    $$SalesReportsTableOrderingComposer,
    $$SalesReportsTableAnnotationComposer,
    $$SalesReportsTableCreateCompanionBuilder,
    $$SalesReportsTableUpdateCompanionBuilder,
    (
      SalesReport,
      BaseReferences<_$AppDatabase, $SalesReportsTable, SalesReport>
    ),
    SalesReport,
    PrefetchHooks Function()>;
typedef $$ProductRequestsTableCreateCompanionBuilder = ProductRequestsCompanion
    Function({
  required String id,
  Value<String?> supermarketId,
  Value<String> type,
  Value<String> priority,
  Value<String> status,
  Value<String?> statusNote,
  Value<String?> neededBy,
  Value<String?> notes,
  Value<String?> poNumber,
  Value<String?> contactName,
  Value<String?> contactPhone,
  Value<String> itemsJson,
  Value<String> attachmentsJson,
  required String clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$ProductRequestsTableUpdateCompanionBuilder = ProductRequestsCompanion
    Function({
  Value<String> id,
  Value<String?> supermarketId,
  Value<String> type,
  Value<String> priority,
  Value<String> status,
  Value<String?> statusNote,
  Value<String?> neededBy,
  Value<String?> notes,
  Value<String?> poNumber,
  Value<String?> contactName,
  Value<String?> contactPhone,
  Value<String> itemsJson,
  Value<String> attachmentsJson,
  Value<String> clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$ProductRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductRequestsTable> {
  $$ProductRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statusNote => $composableBuilder(
      column: $table.statusNote, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get neededBy => $composableBuilder(
      column: $table.neededBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poNumber => $composableBuilder(
      column: $table.poNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactName => $composableBuilder(
      column: $table.contactName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactPhone => $composableBuilder(
      column: $table.contactPhone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get attachmentsJson => $composableBuilder(
      column: $table.attachmentsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$ProductRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductRequestsTable> {
  $$ProductRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get priority => $composableBuilder(
      column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statusNote => $composableBuilder(
      column: $table.statusNote, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get neededBy => $composableBuilder(
      column: $table.neededBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poNumber => $composableBuilder(
      column: $table.poNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactName => $composableBuilder(
      column: $table.contactName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactPhone => $composableBuilder(
      column: $table.contactPhone,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get attachmentsJson => $composableBuilder(
      column: $table.attachmentsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$ProductRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductRequestsTable> {
  $$ProductRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get supermarketId => $composableBuilder(
      column: $table.supermarketId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get statusNote => $composableBuilder(
      column: $table.statusNote, builder: (column) => column);

  GeneratedColumn<String> get neededBy =>
      $composableBuilder(column: $table.neededBy, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get poNumber =>
      $composableBuilder(column: $table.poNumber, builder: (column) => column);

  GeneratedColumn<String> get contactName => $composableBuilder(
      column: $table.contactName, builder: (column) => column);

  GeneratedColumn<String> get contactPhone => $composableBuilder(
      column: $table.contactPhone, builder: (column) => column);

  GeneratedColumn<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => column);

  GeneratedColumn<String> get attachmentsJson => $composableBuilder(
      column: $table.attachmentsJson, builder: (column) => column);

  GeneratedColumn<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$ProductRequestsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProductRequestsTable,
    ProductRequest,
    $$ProductRequestsTableFilterComposer,
    $$ProductRequestsTableOrderingComposer,
    $$ProductRequestsTableAnnotationComposer,
    $$ProductRequestsTableCreateCompanionBuilder,
    $$ProductRequestsTableUpdateCompanionBuilder,
    (
      ProductRequest,
      BaseReferences<_$AppDatabase, $ProductRequestsTable, ProductRequest>
    ),
    ProductRequest,
    PrefetchHooks Function()> {
  $$ProductRequestsTableTableManager(
      _$AppDatabase db, $ProductRequestsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> supermarketId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> priority = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> statusNote = const Value.absent(),
            Value<String?> neededBy = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> poNumber = const Value.absent(),
            Value<String?> contactName = const Value.absent(),
            Value<String?> contactPhone = const Value.absent(),
            Value<String> itemsJson = const Value.absent(),
            Value<String> attachmentsJson = const Value.absent(),
            Value<String> clientTime = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductRequestsCompanion(
            id: id,
            supermarketId: supermarketId,
            type: type,
            priority: priority,
            status: status,
            statusNote: statusNote,
            neededBy: neededBy,
            notes: notes,
            poNumber: poNumber,
            contactName: contactName,
            contactPhone: contactPhone,
            itemsJson: itemsJson,
            attachmentsJson: attachmentsJson,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> supermarketId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> priority = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> statusNote = const Value.absent(),
            Value<String?> neededBy = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> poNumber = const Value.absent(),
            Value<String?> contactName = const Value.absent(),
            Value<String?> contactPhone = const Value.absent(),
            Value<String> itemsJson = const Value.absent(),
            Value<String> attachmentsJson = const Value.absent(),
            required String clientTime,
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductRequestsCompanion.insert(
            id: id,
            supermarketId: supermarketId,
            type: type,
            priority: priority,
            status: status,
            statusNote: statusNote,
            neededBy: neededBy,
            notes: notes,
            poNumber: poNumber,
            contactName: contactName,
            contactPhone: contactPhone,
            itemsJson: itemsJson,
            attachmentsJson: attachmentsJson,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProductRequestsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProductRequestsTable,
    ProductRequest,
    $$ProductRequestsTableFilterComposer,
    $$ProductRequestsTableOrderingComposer,
    $$ProductRequestsTableAnnotationComposer,
    $$ProductRequestsTableCreateCompanionBuilder,
    $$ProductRequestsTableUpdateCompanionBuilder,
    (
      ProductRequest,
      BaseReferences<_$AppDatabase, $ProductRequestsTable, ProductRequest>
    ),
    ProductRequest,
    PrefetchHooks Function()>;
typedef $$AdvancesTableCreateCompanionBuilder = AdvancesCompanion Function({
  required String id,
  required double amount,
  Value<String?> reason,
  Value<String> status,
  Value<String?> rejectReason,
  required String clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$AdvancesTableUpdateCompanionBuilder = AdvancesCompanion Function({
  Value<String> id,
  Value<double> amount,
  Value<String?> reason,
  Value<String> status,
  Value<String?> rejectReason,
  Value<String> clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$AdvancesTableFilterComposer
    extends Composer<_$AppDatabase, $AdvancesTable> {
  $$AdvancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rejectReason => $composableBuilder(
      column: $table.rejectReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$AdvancesTableOrderingComposer
    extends Composer<_$AppDatabase, $AdvancesTable> {
  $$AdvancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rejectReason => $composableBuilder(
      column: $table.rejectReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$AdvancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdvancesTable> {
  $$AdvancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get rejectReason => $composableBuilder(
      column: $table.rejectReason, builder: (column) => column);

  GeneratedColumn<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$AdvancesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AdvancesTable,
    Advance,
    $$AdvancesTableFilterComposer,
    $$AdvancesTableOrderingComposer,
    $$AdvancesTableAnnotationComposer,
    $$AdvancesTableCreateCompanionBuilder,
    $$AdvancesTableUpdateCompanionBuilder,
    (Advance, BaseReferences<_$AppDatabase, $AdvancesTable, Advance>),
    Advance,
    PrefetchHooks Function()> {
  $$AdvancesTableTableManager(_$AppDatabase db, $AdvancesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdvancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdvancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdvancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> rejectReason = const Value.absent(),
            Value<String> clientTime = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AdvancesCompanion(
            id: id,
            amount: amount,
            reason: reason,
            status: status,
            rejectReason: rejectReason,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required double amount,
            Value<String?> reason = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> rejectReason = const Value.absent(),
            required String clientTime,
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AdvancesCompanion.insert(
            id: id,
            amount: amount,
            reason: reason,
            status: status,
            rejectReason: rejectReason,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AdvancesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AdvancesTable,
    Advance,
    $$AdvancesTableFilterComposer,
    $$AdvancesTableOrderingComposer,
    $$AdvancesTableAnnotationComposer,
    $$AdvancesTableCreateCompanionBuilder,
    $$AdvancesTableUpdateCompanionBuilder,
    (Advance, BaseReferences<_$AppDatabase, $AdvancesTable, Advance>),
    Advance,
    PrefetchHooks Function()>;
typedef $$PayoutRequestsTableCreateCompanionBuilder = PayoutRequestsCompanion
    Function({
  required String id,
  required String category,
  required String subChannel,
  required String recipientName,
  required String accountOrPhone,
  required double amount,
  Value<String?> notes,
  Value<String> status,
  Value<String?> referenceNo,
  Value<String?> adminNotes,
  required String clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$PayoutRequestsTableUpdateCompanionBuilder = PayoutRequestsCompanion
    Function({
  Value<String> id,
  Value<String> category,
  Value<String> subChannel,
  Value<String> recipientName,
  Value<String> accountOrPhone,
  Value<double> amount,
  Value<String?> notes,
  Value<String> status,
  Value<String?> referenceNo,
  Value<String?> adminNotes,
  Value<String> clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$PayoutRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $PayoutRequestsTable> {
  $$PayoutRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subChannel => $composableBuilder(
      column: $table.subChannel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recipientName => $composableBuilder(
      column: $table.recipientName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountOrPhone => $composableBuilder(
      column: $table.accountOrPhone,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get adminNotes => $composableBuilder(
      column: $table.adminNotes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$PayoutRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $PayoutRequestsTable> {
  $$PayoutRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subChannel => $composableBuilder(
      column: $table.subChannel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recipientName => $composableBuilder(
      column: $table.recipientName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountOrPhone => $composableBuilder(
      column: $table.accountOrPhone,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get adminNotes => $composableBuilder(
      column: $table.adminNotes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$PayoutRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PayoutRequestsTable> {
  $$PayoutRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subChannel => $composableBuilder(
      column: $table.subChannel, builder: (column) => column);

  GeneratedColumn<String> get recipientName => $composableBuilder(
      column: $table.recipientName, builder: (column) => column);

  GeneratedColumn<String> get accountOrPhone => $composableBuilder(
      column: $table.accountOrPhone, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => column);

  GeneratedColumn<String> get adminNotes => $composableBuilder(
      column: $table.adminNotes, builder: (column) => column);

  GeneratedColumn<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$PayoutRequestsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PayoutRequestsTable,
    PayoutRequest,
    $$PayoutRequestsTableFilterComposer,
    $$PayoutRequestsTableOrderingComposer,
    $$PayoutRequestsTableAnnotationComposer,
    $$PayoutRequestsTableCreateCompanionBuilder,
    $$PayoutRequestsTableUpdateCompanionBuilder,
    (
      PayoutRequest,
      BaseReferences<_$AppDatabase, $PayoutRequestsTable, PayoutRequest>
    ),
    PayoutRequest,
    PrefetchHooks Function()> {
  $$PayoutRequestsTableTableManager(
      _$AppDatabase db, $PayoutRequestsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayoutRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayoutRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayoutRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> subChannel = const Value.absent(),
            Value<String> recipientName = const Value.absent(),
            Value<String> accountOrPhone = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<String?> adminNotes = const Value.absent(),
            Value<String> clientTime = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PayoutRequestsCompanion(
            id: id,
            category: category,
            subChannel: subChannel,
            recipientName: recipientName,
            accountOrPhone: accountOrPhone,
            amount: amount,
            notes: notes,
            status: status,
            referenceNo: referenceNo,
            adminNotes: adminNotes,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String category,
            required String subChannel,
            required String recipientName,
            required String accountOrPhone,
            required double amount,
            Value<String?> notes = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<String?> adminNotes = const Value.absent(),
            required String clientTime,
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PayoutRequestsCompanion.insert(
            id: id,
            category: category,
            subChannel: subChannel,
            recipientName: recipientName,
            accountOrPhone: accountOrPhone,
            amount: amount,
            notes: notes,
            status: status,
            referenceNo: referenceNo,
            adminNotes: adminNotes,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PayoutRequestsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PayoutRequestsTable,
    PayoutRequest,
    $$PayoutRequestsTableFilterComposer,
    $$PayoutRequestsTableOrderingComposer,
    $$PayoutRequestsTableAnnotationComposer,
    $$PayoutRequestsTableCreateCompanionBuilder,
    $$PayoutRequestsTableUpdateCompanionBuilder,
    (
      PayoutRequest,
      BaseReferences<_$AppDatabase, $PayoutRequestsTable, PayoutRequest>
    ),
    PayoutRequest,
    PrefetchHooks Function()>;
typedef $$ObjectionsTableCreateCompanionBuilder = ObjectionsCompanion Function({
  required String id,
  required String category,
  required String month,
  required String title,
  Value<double?> amount,
  required String reason,
  Value<String?> payrollId,
  Value<String> status,
  Value<String?> adminReply,
  required String clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});
typedef $$ObjectionsTableUpdateCompanionBuilder = ObjectionsCompanion Function({
  Value<String> id,
  Value<String> category,
  Value<String> month,
  Value<String> title,
  Value<double?> amount,
  Value<String> reason,
  Value<String?> payrollId,
  Value<String> status,
  Value<String?> adminReply,
  Value<String> clientTime,
  Value<String> syncState,
  Value<String?> syncError,
  Value<int> rowid,
});

class $$ObjectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ObjectionsTable> {
  $$ObjectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payrollId => $composableBuilder(
      column: $table.payrollId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get adminReply => $composableBuilder(
      column: $table.adminReply, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnFilters(column));
}

class $$ObjectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ObjectionsTable> {
  $$ObjectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payrollId => $composableBuilder(
      column: $table.payrollId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get adminReply => $composableBuilder(
      column: $table.adminReply, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState => $composableBuilder(
      column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncError => $composableBuilder(
      column: $table.syncError, builder: (column) => ColumnOrderings(column));
}

class $$ObjectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObjectionsTable> {
  $$ObjectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get payrollId =>
      $composableBuilder(column: $table.payrollId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get adminReply => $composableBuilder(
      column: $table.adminReply, builder: (column) => column);

  GeneratedColumn<String> get clientTime => $composableBuilder(
      column: $table.clientTime, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);
}

class $$ObjectionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ObjectionsTable,
    Objection,
    $$ObjectionsTableFilterComposer,
    $$ObjectionsTableOrderingComposer,
    $$ObjectionsTableAnnotationComposer,
    $$ObjectionsTableCreateCompanionBuilder,
    $$ObjectionsTableUpdateCompanionBuilder,
    (Objection, BaseReferences<_$AppDatabase, $ObjectionsTable, Objection>),
    Objection,
    PrefetchHooks Function()> {
  $$ObjectionsTableTableManager(_$AppDatabase db, $ObjectionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObjectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObjectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObjectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> month = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<double?> amount = const Value.absent(),
            Value<String> reason = const Value.absent(),
            Value<String?> payrollId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> adminReply = const Value.absent(),
            Value<String> clientTime = const Value.absent(),
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ObjectionsCompanion(
            id: id,
            category: category,
            month: month,
            title: title,
            amount: amount,
            reason: reason,
            payrollId: payrollId,
            status: status,
            adminReply: adminReply,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String category,
            required String month,
            required String title,
            Value<double?> amount = const Value.absent(),
            required String reason,
            Value<String?> payrollId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> adminReply = const Value.absent(),
            required String clientTime,
            Value<String> syncState = const Value.absent(),
            Value<String?> syncError = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ObjectionsCompanion.insert(
            id: id,
            category: category,
            month: month,
            title: title,
            amount: amount,
            reason: reason,
            payrollId: payrollId,
            status: status,
            adminReply: adminReply,
            clientTime: clientTime,
            syncState: syncState,
            syncError: syncError,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ObjectionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ObjectionsTable,
    Objection,
    $$ObjectionsTableFilterComposer,
    $$ObjectionsTableOrderingComposer,
    $$ObjectionsTableAnnotationComposer,
    $$ObjectionsTableCreateCompanionBuilder,
    $$ObjectionsTableUpdateCompanionBuilder,
    (Objection, BaseReferences<_$AppDatabase, $ObjectionsTable, Objection>),
    Objection,
    PrefetchHooks Function()>;
typedef $$CompanyTransfersTableCreateCompanionBuilder
    = CompanyTransfersCompanion Function({
  required String id,
  required String title,
  required String type,
  required String method,
  required double amount,
  Value<String?> referenceNo,
  required String status,
  required String createdAt,
  Value<int> rowid,
});
typedef $$CompanyTransfersTableUpdateCompanionBuilder
    = CompanyTransfersCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> type,
  Value<String> method,
  Value<double> amount,
  Value<String?> referenceNo,
  Value<String> status,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$CompanyTransfersTableFilterComposer
    extends Composer<_$AppDatabase, $CompanyTransfersTable> {
  $$CompanyTransfersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CompanyTransfersTableOrderingComposer
    extends Composer<_$AppDatabase, $CompanyTransfersTable> {
  $$CompanyTransfersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CompanyTransfersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompanyTransfersTable> {
  $$CompanyTransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CompanyTransfersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CompanyTransfersTable,
    CompanyTransfer,
    $$CompanyTransfersTableFilterComposer,
    $$CompanyTransfersTableOrderingComposer,
    $$CompanyTransfersTableAnnotationComposer,
    $$CompanyTransfersTableCreateCompanionBuilder,
    $$CompanyTransfersTableUpdateCompanionBuilder,
    (
      CompanyTransfer,
      BaseReferences<_$AppDatabase, $CompanyTransfersTable, CompanyTransfer>
    ),
    CompanyTransfer,
    PrefetchHooks Function()> {
  $$CompanyTransfersTableTableManager(
      _$AppDatabase db, $CompanyTransfersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompanyTransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompanyTransfersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompanyTransfersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> method = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CompanyTransfersCompanion(
            id: id,
            title: title,
            type: type,
            method: method,
            amount: amount,
            referenceNo: referenceNo,
            status: status,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String type,
            required String method,
            required double amount,
            Value<String?> referenceNo = const Value.absent(),
            required String status,
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CompanyTransfersCompanion.insert(
            id: id,
            title: title,
            type: type,
            method: method,
            amount: amount,
            referenceNo: referenceNo,
            status: status,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CompanyTransfersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CompanyTransfersTable,
    CompanyTransfer,
    $$CompanyTransfersTableFilterComposer,
    $$CompanyTransfersTableOrderingComposer,
    $$CompanyTransfersTableAnnotationComposer,
    $$CompanyTransfersTableCreateCompanionBuilder,
    $$CompanyTransfersTableUpdateCompanionBuilder,
    (
      CompanyTransfer,
      BaseReferences<_$AppDatabase, $CompanyTransfersTable, CompanyTransfer>
    ),
    CompanyTransfer,
    PrefetchHooks Function()>;
typedef $$PayrollsTableCreateCompanionBuilder = PayrollsCompanion Function({
  required String id,
  required String month,
  Value<double?> basic,
  Value<double?> commission,
  Value<double?> allowances,
  Value<double?> deductions,
  Value<double?> advancesDeducted,
  Value<double?> net,
  required String status,
  Value<String?> detailJson,
  Value<int> rowid,
});
typedef $$PayrollsTableUpdateCompanionBuilder = PayrollsCompanion Function({
  Value<String> id,
  Value<String> month,
  Value<double?> basic,
  Value<double?> commission,
  Value<double?> allowances,
  Value<double?> deductions,
  Value<double?> advancesDeducted,
  Value<double?> net,
  Value<String> status,
  Value<String?> detailJson,
  Value<int> rowid,
});

class $$PayrollsTableFilterComposer
    extends Composer<_$AppDatabase, $PayrollsTable> {
  $$PayrollsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get basic => $composableBuilder(
      column: $table.basic, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get commission => $composableBuilder(
      column: $table.commission, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get allowances => $composableBuilder(
      column: $table.allowances, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get deductions => $composableBuilder(
      column: $table.deductions, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get advancesDeducted => $composableBuilder(
      column: $table.advancesDeducted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get net => $composableBuilder(
      column: $table.net, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detailJson => $composableBuilder(
      column: $table.detailJson, builder: (column) => ColumnFilters(column));
}

class $$PayrollsTableOrderingComposer
    extends Composer<_$AppDatabase, $PayrollsTable> {
  $$PayrollsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get basic => $composableBuilder(
      column: $table.basic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get commission => $composableBuilder(
      column: $table.commission, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get allowances => $composableBuilder(
      column: $table.allowances, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get deductions => $composableBuilder(
      column: $table.deductions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get advancesDeducted => $composableBuilder(
      column: $table.advancesDeducted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get net => $composableBuilder(
      column: $table.net, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detailJson => $composableBuilder(
      column: $table.detailJson, builder: (column) => ColumnOrderings(column));
}

class $$PayrollsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PayrollsTable> {
  $$PayrollsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<double> get basic =>
      $composableBuilder(column: $table.basic, builder: (column) => column);

  GeneratedColumn<double> get commission => $composableBuilder(
      column: $table.commission, builder: (column) => column);

  GeneratedColumn<double> get allowances => $composableBuilder(
      column: $table.allowances, builder: (column) => column);

  GeneratedColumn<double> get deductions => $composableBuilder(
      column: $table.deductions, builder: (column) => column);

  GeneratedColumn<double> get advancesDeducted => $composableBuilder(
      column: $table.advancesDeducted, builder: (column) => column);

  GeneratedColumn<double> get net =>
      $composableBuilder(column: $table.net, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get detailJson => $composableBuilder(
      column: $table.detailJson, builder: (column) => column);
}

class $$PayrollsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PayrollsTable,
    Payroll,
    $$PayrollsTableFilterComposer,
    $$PayrollsTableOrderingComposer,
    $$PayrollsTableAnnotationComposer,
    $$PayrollsTableCreateCompanionBuilder,
    $$PayrollsTableUpdateCompanionBuilder,
    (Payroll, BaseReferences<_$AppDatabase, $PayrollsTable, Payroll>),
    Payroll,
    PrefetchHooks Function()> {
  $$PayrollsTableTableManager(_$AppDatabase db, $PayrollsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayrollsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayrollsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayrollsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> month = const Value.absent(),
            Value<double?> basic = const Value.absent(),
            Value<double?> commission = const Value.absent(),
            Value<double?> allowances = const Value.absent(),
            Value<double?> deductions = const Value.absent(),
            Value<double?> advancesDeducted = const Value.absent(),
            Value<double?> net = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> detailJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PayrollsCompanion(
            id: id,
            month: month,
            basic: basic,
            commission: commission,
            allowances: allowances,
            deductions: deductions,
            advancesDeducted: advancesDeducted,
            net: net,
            status: status,
            detailJson: detailJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String month,
            Value<double?> basic = const Value.absent(),
            Value<double?> commission = const Value.absent(),
            Value<double?> allowances = const Value.absent(),
            Value<double?> deductions = const Value.absent(),
            Value<double?> advancesDeducted = const Value.absent(),
            Value<double?> net = const Value.absent(),
            required String status,
            Value<String?> detailJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PayrollsCompanion.insert(
            id: id,
            month: month,
            basic: basic,
            commission: commission,
            allowances: allowances,
            deductions: deductions,
            advancesDeducted: advancesDeducted,
            net: net,
            status: status,
            detailJson: detailJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PayrollsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PayrollsTable,
    Payroll,
    $$PayrollsTableFilterComposer,
    $$PayrollsTableOrderingComposer,
    $$PayrollsTableAnnotationComposer,
    $$PayrollsTableCreateCompanionBuilder,
    $$PayrollsTableUpdateCompanionBuilder,
    (Payroll, BaseReferences<_$AppDatabase, $PayrollsTable, Payroll>),
    Payroll,
    PrefetchHooks Function()>;
typedef $$NotificationsTableCreateCompanionBuilder = NotificationsCompanion
    Function({
  required String id,
  Value<String?> title,
  Value<String?> body,
  Value<String?> ref,
  Value<bool> read,
  required String createdAt,
  Value<int> rowid,
});
typedef $$NotificationsTableUpdateCompanionBuilder = NotificationsCompanion
    Function({
  Value<String> id,
  Value<String?> title,
  Value<String?> body,
  Value<String?> ref,
  Value<bool> read,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$NotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ref => $composableBuilder(
      column: $table.ref, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get read => $composableBuilder(
      column: $table.read, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$NotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ref => $composableBuilder(
      column: $table.ref, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get read => $composableBuilder(
      column: $table.read, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$NotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<bool> get read =>
      $composableBuilder(column: $table.read, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$NotificationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NotificationsTable,
    Notification,
    $$NotificationsTableFilterComposer,
    $$NotificationsTableOrderingComposer,
    $$NotificationsTableAnnotationComposer,
    $$NotificationsTableCreateCompanionBuilder,
    $$NotificationsTableUpdateCompanionBuilder,
    (
      Notification,
      BaseReferences<_$AppDatabase, $NotificationsTable, Notification>
    ),
    Notification,
    PrefetchHooks Function()> {
  $$NotificationsTableTableManager(_$AppDatabase db, $NotificationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> title = const Value.absent(),
            Value<String?> body = const Value.absent(),
            Value<String?> ref = const Value.absent(),
            Value<bool> read = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsCompanion(
            id: id,
            title: title,
            body: body,
            ref: ref,
            read: read,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> title = const Value.absent(),
            Value<String?> body = const Value.absent(),
            Value<String?> ref = const Value.absent(),
            Value<bool> read = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsCompanion.insert(
            id: id,
            title: title,
            body: body,
            ref: ref,
            read: read,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NotificationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NotificationsTable,
    Notification,
    $$NotificationsTableFilterComposer,
    $$NotificationsTableOrderingComposer,
    $$NotificationsTableAnnotationComposer,
    $$NotificationsTableCreateCompanionBuilder,
    $$NotificationsTableUpdateCompanionBuilder,
    (
      Notification,
      BaseReferences<_$AppDatabase, $NotificationsTable, Notification>
    ),
    Notification,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncMetaTableTableManager get syncMeta =>
      $$SyncMetaTableTableManager(_db, _db.syncMeta);
  $$FileQueueTableTableManager get fileQueue =>
      $$FileQueueTableTableManager(_db, _db.fileQueue);
  $$SupermarketsTableTableManager get supermarkets =>
      $$SupermarketsTableTableManager(_db, _db.supermarkets);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$AttendanceTableTableManager get attendance =>
      $$AttendanceTableTableManager(_db, _db.attendance);
  $$SalesReportsTableTableManager get salesReports =>
      $$SalesReportsTableTableManager(_db, _db.salesReports);
  $$ProductRequestsTableTableManager get productRequests =>
      $$ProductRequestsTableTableManager(_db, _db.productRequests);
  $$AdvancesTableTableManager get advances =>
      $$AdvancesTableTableManager(_db, _db.advances);
  $$PayoutRequestsTableTableManager get payoutRequests =>
      $$PayoutRequestsTableTableManager(_db, _db.payoutRequests);
  $$ObjectionsTableTableManager get objections =>
      $$ObjectionsTableTableManager(_db, _db.objections);
  $$CompanyTransfersTableTableManager get companyTransfers =>
      $$CompanyTransfersTableTableManager(_db, _db.companyTransfers);
  $$PayrollsTableTableManager get payrolls =>
      $$PayrollsTableTableManager(_db, _db.payrolls);
  $$NotificationsTableTableManager get notifications =>
      $$NotificationsTableTableManager(_db, _db.notifications);
}
