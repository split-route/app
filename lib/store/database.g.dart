// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, Subscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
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
    $customConstraints:
        'NOT NULL COLLATE NOCASE UNIQUE CHECK (length(name) BETWEEN 1 AND 64)',
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usedBytesMeta = const VerificationMeta(
    'usedBytes',
  );
  @override
  late final GeneratedColumn<int> usedBytes = GeneratedColumn<int>(
    'used_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalBytesMeta = const VerificationMeta(
    'totalBytes',
  );
  @override
  late final GeneratedColumn<int> totalBytes = GeneratedColumn<int>(
    'total_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userAgentMeta = const VerificationMeta(
    'userAgent',
  );
  @override
  late final GeneratedColumn<String> userAgent = GeneratedColumn<String>(
    'user_agent',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _maxServersMeta = const VerificationMeta(
    'maxServers',
  );
  @override
  late final GeneratedColumn<int> maxServers = GeneratedColumn<int>(
    'max_servers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _includeFilterMeta = const VerificationMeta(
    'includeFilter',
  );
  @override
  late final GeneratedColumn<String> includeFilter = GeneratedColumn<String>(
    'include_filter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _excludeFilterMeta = const VerificationMeta(
    'excludeFilter',
  );
  @override
  late final GeneratedColumn<String> excludeFilter = GeneratedColumn<String>(
    'exclude_filter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _udpRelayMeta = const VerificationMeta(
    'udpRelay',
  );
  @override
  late final GeneratedColumn<String> udpRelay = GeneratedColumn<String>(
    'udp_relay',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _allowInsecureMeta = const VerificationMeta(
    'allowInsecure',
  );
  @override
  late final GeneratedColumn<String> allowInsecure = GeneratedColumn<String>(
    'allow_insecure',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tcpFastOpenMeta = const VerificationMeta(
    'tcpFastOpen',
  );
  @override
  late final GeneratedColumn<String> tcpFastOpen = GeneratedColumn<String>(
    'tcp_fast_open',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _webPageUrlMeta = const VerificationMeta(
    'webPageUrl',
  );
  @override
  late final GeneratedColumn<String> webPageUrl = GeneratedColumn<String>(
    'web_page_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _supportUrlMeta = const VerificationMeta(
    'supportUrl',
  );
  @override
  late final GeneratedColumn<String> supportUrl = GeneratedColumn<String>(
    'support_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    lastError,
    updatedAt,
    usedBytes,
    totalBytes,
    expiresAt,
    userAgent,
    maxServers,
    includeFilter,
    excludeFilter,
    udpRelay,
    allowInsecure,
    tcpFastOpen,
    webPageUrl,
    supportUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subscription> instance, {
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
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('used_bytes')) {
      context.handle(
        _usedBytesMeta,
        usedBytes.isAcceptableOrUnknown(data['used_bytes']!, _usedBytesMeta),
      );
    }
    if (data.containsKey('total_bytes')) {
      context.handle(
        _totalBytesMeta,
        totalBytes.isAcceptableOrUnknown(data['total_bytes']!, _totalBytesMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('user_agent')) {
      context.handle(
        _userAgentMeta,
        userAgent.isAcceptableOrUnknown(data['user_agent']!, _userAgentMeta),
      );
    }
    if (data.containsKey('max_servers')) {
      context.handle(
        _maxServersMeta,
        maxServers.isAcceptableOrUnknown(data['max_servers']!, _maxServersMeta),
      );
    }
    if (data.containsKey('include_filter')) {
      context.handle(
        _includeFilterMeta,
        includeFilter.isAcceptableOrUnknown(
          data['include_filter']!,
          _includeFilterMeta,
        ),
      );
    }
    if (data.containsKey('exclude_filter')) {
      context.handle(
        _excludeFilterMeta,
        excludeFilter.isAcceptableOrUnknown(
          data['exclude_filter']!,
          _excludeFilterMeta,
        ),
      );
    }
    if (data.containsKey('udp_relay')) {
      context.handle(
        _udpRelayMeta,
        udpRelay.isAcceptableOrUnknown(data['udp_relay']!, _udpRelayMeta),
      );
    }
    if (data.containsKey('allow_insecure')) {
      context.handle(
        _allowInsecureMeta,
        allowInsecure.isAcceptableOrUnknown(
          data['allow_insecure']!,
          _allowInsecureMeta,
        ),
      );
    }
    if (data.containsKey('tcp_fast_open')) {
      context.handle(
        _tcpFastOpenMeta,
        tcpFastOpen.isAcceptableOrUnknown(
          data['tcp_fast_open']!,
          _tcpFastOpenMeta,
        ),
      );
    }
    if (data.containsKey('web_page_url')) {
      context.handle(
        _webPageUrlMeta,
        webPageUrl.isAcceptableOrUnknown(
          data['web_page_url']!,
          _webPageUrlMeta,
        ),
      );
    }
    if (data.containsKey('support_url')) {
      context.handle(
        _supportUrlMeta,
        supportUrl.isAcceptableOrUnknown(data['support_url']!, _supportUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subscription(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      usedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_bytes'],
      ),
      totalBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_bytes'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      userAgent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_agent'],
      )!,
      maxServers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_servers'],
      )!,
      includeFilter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}include_filter'],
      )!,
      excludeFilter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exclude_filter'],
      )!,
      udpRelay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}udp_relay'],
      )!,
      allowInsecure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allow_insecure'],
      )!,
      tcpFastOpen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tcp_fast_open'],
      )!,
      webPageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}web_page_url'],
      )!,
      supportUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}support_url'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }
}

class Subscription extends DataClass implements Insertable<Subscription> {
  final String id;

  /// Unique ignoring case, like the service's own check: a snapshot with two servers of one name is refused whole.
  final String name;
  final String lastError;
  final DateTime? updatedAt;
  final int? usedBytes;
  final int? totalBytes;
  final DateTime? expiresAt;
  final String userAgent;
  final int maxServers;
  final String includeFilter;
  final String excludeFilter;

  /// Forced on every server at each update, where its protocol has the setting: '' leaves the provider's, 'on' or 'off' sets it.
  final String udpRelay;
  final String allowInsecure;
  final String tcpFastOpen;

  /// The provider's page and support links from the response headers (http or https only); '' when it sent none.
  final String webPageUrl;
  final String supportUrl;
  const Subscription({
    required this.id,
    required this.name,
    required this.lastError,
    this.updatedAt,
    this.usedBytes,
    this.totalBytes,
    this.expiresAt,
    required this.userAgent,
    required this.maxServers,
    required this.includeFilter,
    required this.excludeFilter,
    required this.udpRelay,
    required this.allowInsecure,
    required this.tcpFastOpen,
    required this.webPageUrl,
    required this.supportUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['last_error'] = Variable<String>(lastError);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || usedBytes != null) {
      map['used_bytes'] = Variable<int>(usedBytes);
    }
    if (!nullToAbsent || totalBytes != null) {
      map['total_bytes'] = Variable<int>(totalBytes);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['user_agent'] = Variable<String>(userAgent);
    map['max_servers'] = Variable<int>(maxServers);
    map['include_filter'] = Variable<String>(includeFilter);
    map['exclude_filter'] = Variable<String>(excludeFilter);
    map['udp_relay'] = Variable<String>(udpRelay);
    map['allow_insecure'] = Variable<String>(allowInsecure);
    map['tcp_fast_open'] = Variable<String>(tcpFastOpen);
    map['web_page_url'] = Variable<String>(webPageUrl);
    map['support_url'] = Variable<String>(supportUrl);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      name: Value(name),
      lastError: Value(lastError),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      usedBytes: usedBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(usedBytes),
      totalBytes: totalBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(totalBytes),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      userAgent: Value(userAgent),
      maxServers: Value(maxServers),
      includeFilter: Value(includeFilter),
      excludeFilter: Value(excludeFilter),
      udpRelay: Value(udpRelay),
      allowInsecure: Value(allowInsecure),
      tcpFastOpen: Value(tcpFastOpen),
      webPageUrl: Value(webPageUrl),
      supportUrl: Value(supportUrl),
    );
  }

  factory Subscription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subscription(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      lastError: serializer.fromJson<String>(json['lastError']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      usedBytes: serializer.fromJson<int?>(json['usedBytes']),
      totalBytes: serializer.fromJson<int?>(json['totalBytes']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      userAgent: serializer.fromJson<String>(json['userAgent']),
      maxServers: serializer.fromJson<int>(json['maxServers']),
      includeFilter: serializer.fromJson<String>(json['includeFilter']),
      excludeFilter: serializer.fromJson<String>(json['excludeFilter']),
      udpRelay: serializer.fromJson<String>(json['udpRelay']),
      allowInsecure: serializer.fromJson<String>(json['allowInsecure']),
      tcpFastOpen: serializer.fromJson<String>(json['tcpFastOpen']),
      webPageUrl: serializer.fromJson<String>(json['webPageUrl']),
      supportUrl: serializer.fromJson<String>(json['supportUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'lastError': serializer.toJson<String>(lastError),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'usedBytes': serializer.toJson<int?>(usedBytes),
      'totalBytes': serializer.toJson<int?>(totalBytes),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'userAgent': serializer.toJson<String>(userAgent),
      'maxServers': serializer.toJson<int>(maxServers),
      'includeFilter': serializer.toJson<String>(includeFilter),
      'excludeFilter': serializer.toJson<String>(excludeFilter),
      'udpRelay': serializer.toJson<String>(udpRelay),
      'allowInsecure': serializer.toJson<String>(allowInsecure),
      'tcpFastOpen': serializer.toJson<String>(tcpFastOpen),
      'webPageUrl': serializer.toJson<String>(webPageUrl),
      'supportUrl': serializer.toJson<String>(supportUrl),
    };
  }

  Subscription copyWith({
    String? id,
    String? name,
    String? lastError,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> usedBytes = const Value.absent(),
    Value<int?> totalBytes = const Value.absent(),
    Value<DateTime?> expiresAt = const Value.absent(),
    String? userAgent,
    int? maxServers,
    String? includeFilter,
    String? excludeFilter,
    String? udpRelay,
    String? allowInsecure,
    String? tcpFastOpen,
    String? webPageUrl,
    String? supportUrl,
  }) => Subscription(
    id: id ?? this.id,
    name: name ?? this.name,
    lastError: lastError ?? this.lastError,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    usedBytes: usedBytes.present ? usedBytes.value : this.usedBytes,
    totalBytes: totalBytes.present ? totalBytes.value : this.totalBytes,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    userAgent: userAgent ?? this.userAgent,
    maxServers: maxServers ?? this.maxServers,
    includeFilter: includeFilter ?? this.includeFilter,
    excludeFilter: excludeFilter ?? this.excludeFilter,
    udpRelay: udpRelay ?? this.udpRelay,
    allowInsecure: allowInsecure ?? this.allowInsecure,
    tcpFastOpen: tcpFastOpen ?? this.tcpFastOpen,
    webPageUrl: webPageUrl ?? this.webPageUrl,
    supportUrl: supportUrl ?? this.supportUrl,
  );
  Subscription copyWithCompanion(SubscriptionsCompanion data) {
    return Subscription(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      usedBytes: data.usedBytes.present ? data.usedBytes.value : this.usedBytes,
      totalBytes: data.totalBytes.present
          ? data.totalBytes.value
          : this.totalBytes,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      userAgent: data.userAgent.present ? data.userAgent.value : this.userAgent,
      maxServers: data.maxServers.present
          ? data.maxServers.value
          : this.maxServers,
      includeFilter: data.includeFilter.present
          ? data.includeFilter.value
          : this.includeFilter,
      excludeFilter: data.excludeFilter.present
          ? data.excludeFilter.value
          : this.excludeFilter,
      udpRelay: data.udpRelay.present ? data.udpRelay.value : this.udpRelay,
      allowInsecure: data.allowInsecure.present
          ? data.allowInsecure.value
          : this.allowInsecure,
      tcpFastOpen: data.tcpFastOpen.present
          ? data.tcpFastOpen.value
          : this.tcpFastOpen,
      webPageUrl: data.webPageUrl.present
          ? data.webPageUrl.value
          : this.webPageUrl,
      supportUrl: data.supportUrl.present
          ? data.supportUrl.value
          : this.supportUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subscription(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('usedBytes: $usedBytes, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('userAgent: $userAgent, ')
          ..write('maxServers: $maxServers, ')
          ..write('includeFilter: $includeFilter, ')
          ..write('excludeFilter: $excludeFilter, ')
          ..write('udpRelay: $udpRelay, ')
          ..write('allowInsecure: $allowInsecure, ')
          ..write('tcpFastOpen: $tcpFastOpen, ')
          ..write('webPageUrl: $webPageUrl, ')
          ..write('supportUrl: $supportUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    lastError,
    updatedAt,
    usedBytes,
    totalBytes,
    expiresAt,
    userAgent,
    maxServers,
    includeFilter,
    excludeFilter,
    udpRelay,
    allowInsecure,
    tcpFastOpen,
    webPageUrl,
    supportUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subscription &&
          other.id == this.id &&
          other.name == this.name &&
          other.lastError == this.lastError &&
          other.updatedAt == this.updatedAt &&
          other.usedBytes == this.usedBytes &&
          other.totalBytes == this.totalBytes &&
          other.expiresAt == this.expiresAt &&
          other.userAgent == this.userAgent &&
          other.maxServers == this.maxServers &&
          other.includeFilter == this.includeFilter &&
          other.excludeFilter == this.excludeFilter &&
          other.udpRelay == this.udpRelay &&
          other.allowInsecure == this.allowInsecure &&
          other.tcpFastOpen == this.tcpFastOpen &&
          other.webPageUrl == this.webPageUrl &&
          other.supportUrl == this.supportUrl);
}

class SubscriptionsCompanion extends UpdateCompanion<Subscription> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> lastError;
  final Value<DateTime?> updatedAt;
  final Value<int?> usedBytes;
  final Value<int?> totalBytes;
  final Value<DateTime?> expiresAt;
  final Value<String> userAgent;
  final Value<int> maxServers;
  final Value<String> includeFilter;
  final Value<String> excludeFilter;
  final Value<String> udpRelay;
  final Value<String> allowInsecure;
  final Value<String> tcpFastOpen;
  final Value<String> webPageUrl;
  final Value<String> supportUrl;
  final Value<int> rowid;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.usedBytes = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.maxServers = const Value.absent(),
    this.includeFilter = const Value.absent(),
    this.excludeFilter = const Value.absent(),
    this.udpRelay = const Value.absent(),
    this.allowInsecure = const Value.absent(),
    this.tcpFastOpen = const Value.absent(),
    this.webPageUrl = const Value.absent(),
    this.supportUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    required String id,
    required String name,
    this.lastError = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.usedBytes = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.userAgent = const Value.absent(),
    this.maxServers = const Value.absent(),
    this.includeFilter = const Value.absent(),
    this.excludeFilter = const Value.absent(),
    this.udpRelay = const Value.absent(),
    this.allowInsecure = const Value.absent(),
    this.tcpFastOpen = const Value.absent(),
    this.webPageUrl = const Value.absent(),
    this.supportUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Subscription> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? lastError,
    Expression<DateTime>? updatedAt,
    Expression<int>? usedBytes,
    Expression<int>? totalBytes,
    Expression<DateTime>? expiresAt,
    Expression<String>? userAgent,
    Expression<int>? maxServers,
    Expression<String>? includeFilter,
    Expression<String>? excludeFilter,
    Expression<String>? udpRelay,
    Expression<String>? allowInsecure,
    Expression<String>? tcpFastOpen,
    Expression<String>? webPageUrl,
    Expression<String>? supportUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (lastError != null) 'last_error': lastError,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (usedBytes != null) 'used_bytes': usedBytes,
      if (totalBytes != null) 'total_bytes': totalBytes,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (userAgent != null) 'user_agent': userAgent,
      if (maxServers != null) 'max_servers': maxServers,
      if (includeFilter != null) 'include_filter': includeFilter,
      if (excludeFilter != null) 'exclude_filter': excludeFilter,
      if (udpRelay != null) 'udp_relay': udpRelay,
      if (allowInsecure != null) 'allow_insecure': allowInsecure,
      if (tcpFastOpen != null) 'tcp_fast_open': tcpFastOpen,
      if (webPageUrl != null) 'web_page_url': webPageUrl,
      if (supportUrl != null) 'support_url': supportUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? lastError,
    Value<DateTime?>? updatedAt,
    Value<int?>? usedBytes,
    Value<int?>? totalBytes,
    Value<DateTime?>? expiresAt,
    Value<String>? userAgent,
    Value<int>? maxServers,
    Value<String>? includeFilter,
    Value<String>? excludeFilter,
    Value<String>? udpRelay,
    Value<String>? allowInsecure,
    Value<String>? tcpFastOpen,
    Value<String>? webPageUrl,
    Value<String>? supportUrl,
    Value<int>? rowid,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      lastError: lastError ?? this.lastError,
      updatedAt: updatedAt ?? this.updatedAt,
      usedBytes: usedBytes ?? this.usedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      expiresAt: expiresAt ?? this.expiresAt,
      userAgent: userAgent ?? this.userAgent,
      maxServers: maxServers ?? this.maxServers,
      includeFilter: includeFilter ?? this.includeFilter,
      excludeFilter: excludeFilter ?? this.excludeFilter,
      udpRelay: udpRelay ?? this.udpRelay,
      allowInsecure: allowInsecure ?? this.allowInsecure,
      tcpFastOpen: tcpFastOpen ?? this.tcpFastOpen,
      webPageUrl: webPageUrl ?? this.webPageUrl,
      supportUrl: supportUrl ?? this.supportUrl,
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
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (usedBytes.present) {
      map['used_bytes'] = Variable<int>(usedBytes.value);
    }
    if (totalBytes.present) {
      map['total_bytes'] = Variable<int>(totalBytes.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (userAgent.present) {
      map['user_agent'] = Variable<String>(userAgent.value);
    }
    if (maxServers.present) {
      map['max_servers'] = Variable<int>(maxServers.value);
    }
    if (includeFilter.present) {
      map['include_filter'] = Variable<String>(includeFilter.value);
    }
    if (excludeFilter.present) {
      map['exclude_filter'] = Variable<String>(excludeFilter.value);
    }
    if (udpRelay.present) {
      map['udp_relay'] = Variable<String>(udpRelay.value);
    }
    if (allowInsecure.present) {
      map['allow_insecure'] = Variable<String>(allowInsecure.value);
    }
    if (tcpFastOpen.present) {
      map['tcp_fast_open'] = Variable<String>(tcpFastOpen.value);
    }
    if (webPageUrl.present) {
      map['web_page_url'] = Variable<String>(webPageUrl.value);
    }
    if (supportUrl.present) {
      map['support_url'] = Variable<String>(supportUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lastError: $lastError, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('usedBytes: $usedBytes, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('userAgent: $userAgent, ')
          ..write('maxServers: $maxServers, ')
          ..write('includeFilter: $includeFilter, ')
          ..write('excludeFilter: $excludeFilter, ')
          ..write('udpRelay: $udpRelay, ')
          ..write('allowInsecure: $allowInsecure, ')
          ..write('tcpFastOpen: $tcpFastOpen, ')
          ..write('webPageUrl: $webPageUrl, ')
          ..write('supportUrl: $supportUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServersTable extends Servers with TableInfo<$ServersTable, Server> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) BETWEEN 1 AND 32 AND id GLOB \'[a-z0-9]*\' AND id NOT GLOB \'*[^a-z0-9_-]*\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL COLLATE NOCASE UNIQUE CHECK (length(name) BETWEEN 1 AND 64)',
  );
  static const VerificationMeta _protocolMeta = const VerificationMeta(
    'protocol',
  );
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
    'protocol',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsMeta = const VerificationMeta(
    'options',
  );
  @override
  late final GeneratedColumn<String> options = GeneratedColumn<String>(
    'options',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _needsAuthMeta = const VerificationMeta(
    'needsAuth',
  );
  @override
  late final GeneratedColumn<bool> needsAuth = GeneratedColumn<bool>(
    'needs_auth',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_auth" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _keyEncryptedMeta = const VerificationMeta(
    'keyEncrypted',
  );
  @override
  late final GeneratedColumn<bool> keyEncrypted = GeneratedColumn<bool>(
    'key_encrypted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("key_encrypted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta(
    'subscriptionId',
  );
  @override
  late final GeneratedColumn<String> subscriptionId = GeneratedColumn<String>(
    'subscription_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subscriptions (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _viaServerIdMeta = const VerificationMeta(
    'viaServerId',
  );
  @override
  late final GeneratedColumn<String> viaServerId = GeneratedColumn<String>(
    'via_server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteOverrideMeta = const VerificationMeta(
    'remoteOverride',
  );
  @override
  late final GeneratedColumn<String> remoteOverride = GeneratedColumn<String>(
    'remote_override',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceHashMeta = const VerificationMeta(
    'sourceHash',
  );
  @override
  late final GeneratedColumn<String> sourceHash = GeneratedColumn<String>(
    'source_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _warningMeta = const VerificationMeta(
    'warning',
  );
  @override
  late final GeneratedColumn<String> warning = GeneratedColumn<String>(
    'warning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    protocol,
    options,
    needsAuth,
    keyEncrypted,
    subscriptionId,
    viaServerId,
    remoteOverride,
    country,
    sourceHash,
    warning,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Server> instance, {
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
    if (data.containsKey('protocol')) {
      context.handle(
        _protocolMeta,
        protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta),
      );
    } else if (isInserting) {
      context.missing(_protocolMeta);
    }
    if (data.containsKey('options')) {
      context.handle(
        _optionsMeta,
        options.isAcceptableOrUnknown(data['options']!, _optionsMeta),
      );
    } else if (isInserting) {
      context.missing(_optionsMeta);
    }
    if (data.containsKey('needs_auth')) {
      context.handle(
        _needsAuthMeta,
        needsAuth.isAcceptableOrUnknown(data['needs_auth']!, _needsAuthMeta),
      );
    }
    if (data.containsKey('key_encrypted')) {
      context.handle(
        _keyEncryptedMeta,
        keyEncrypted.isAcceptableOrUnknown(
          data['key_encrypted']!,
          _keyEncryptedMeta,
        ),
      );
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(
          data['subscription_id']!,
          _subscriptionIdMeta,
        ),
      );
    }
    if (data.containsKey('via_server_id')) {
      context.handle(
        _viaServerIdMeta,
        viaServerId.isAcceptableOrUnknown(
          data['via_server_id']!,
          _viaServerIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_override')) {
      context.handle(
        _remoteOverrideMeta,
        remoteOverride.isAcceptableOrUnknown(
          data['remote_override']!,
          _remoteOverrideMeta,
        ),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('source_hash')) {
      context.handle(
        _sourceHashMeta,
        sourceHash.isAcceptableOrUnknown(data['source_hash']!, _sourceHashMeta),
      );
    }
    if (data.containsKey('warning')) {
      context.handle(
        _warningMeta,
        warning.isAcceptableOrUnknown(data['warning']!, _warningMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Server map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Server(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      protocol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol'],
      )!,
      options: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options'],
      )!,
      needsAuth: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_auth'],
      )!,
      keyEncrypted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}key_encrypted'],
      )!,
      subscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_id'],
      ),
      viaServerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}via_server_id'],
      ),
      remoteOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_override'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      sourceHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_hash'],
      )!,
      warning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warning'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ServersTable createAlias(String alias) {
    return $ServersTable(attachedDatabase, alias);
  }
}

class Server extends DataClass implements Insertable<Server> {
  /// `t<counter>` from [Meta] (WARP's is `warp`): the service turns it into a tag and a file name, and never expects one to come back.
  final String id;

  /// Unique ignoring case: the core refuses a snapshot with two servers of one name, and a subscription often has duplicates.
  final String name;
  final String protocol;
  final String options;
  final bool needsAuth;
  final bool keyEncrypted;
  final String? subscriptionId;

  /// The server this one connects through (a chain). Not a foreign key: removing a server checks it itself, and a subscription's
  /// refresh must not be refused for it.
  final String? viaServerId;

  /// OpenVPN: replaces the profile's remote lines.
  final String remoteOverride;

  /// The two-letter country of its address, `XC` for a CDN, '' for unknown.
  final String country;

  /// A subscription's server: the keyed hash of the options as the provider last sent them (`Secrets.hashOptions`), so a refresh
  /// tells a changed server from an unchanged one without keeping the credentials here. '' for a server of the person's own.
  final String sourceHash;
  final String warning;
  final int position;
  const Server({
    required this.id,
    required this.name,
    required this.protocol,
    required this.options,
    required this.needsAuth,
    required this.keyEncrypted,
    this.subscriptionId,
    this.viaServerId,
    required this.remoteOverride,
    required this.country,
    required this.sourceHash,
    required this.warning,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['protocol'] = Variable<String>(protocol);
    map['options'] = Variable<String>(options);
    map['needs_auth'] = Variable<bool>(needsAuth);
    map['key_encrypted'] = Variable<bool>(keyEncrypted);
    if (!nullToAbsent || subscriptionId != null) {
      map['subscription_id'] = Variable<String>(subscriptionId);
    }
    if (!nullToAbsent || viaServerId != null) {
      map['via_server_id'] = Variable<String>(viaServerId);
    }
    map['remote_override'] = Variable<String>(remoteOverride);
    map['country'] = Variable<String>(country);
    map['source_hash'] = Variable<String>(sourceHash);
    map['warning'] = Variable<String>(warning);
    map['position'] = Variable<int>(position);
    return map;
  }

  ServersCompanion toCompanion(bool nullToAbsent) {
    return ServersCompanion(
      id: Value(id),
      name: Value(name),
      protocol: Value(protocol),
      options: Value(options),
      needsAuth: Value(needsAuth),
      keyEncrypted: Value(keyEncrypted),
      subscriptionId: subscriptionId == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionId),
      viaServerId: viaServerId == null && nullToAbsent
          ? const Value.absent()
          : Value(viaServerId),
      remoteOverride: Value(remoteOverride),
      country: Value(country),
      sourceHash: Value(sourceHash),
      warning: Value(warning),
      position: Value(position),
    );
  }

  factory Server.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Server(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      protocol: serializer.fromJson<String>(json['protocol']),
      options: serializer.fromJson<String>(json['options']),
      needsAuth: serializer.fromJson<bool>(json['needsAuth']),
      keyEncrypted: serializer.fromJson<bool>(json['keyEncrypted']),
      subscriptionId: serializer.fromJson<String?>(json['subscriptionId']),
      viaServerId: serializer.fromJson<String?>(json['viaServerId']),
      remoteOverride: serializer.fromJson<String>(json['remoteOverride']),
      country: serializer.fromJson<String>(json['country']),
      sourceHash: serializer.fromJson<String>(json['sourceHash']),
      warning: serializer.fromJson<String>(json['warning']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'protocol': serializer.toJson<String>(protocol),
      'options': serializer.toJson<String>(options),
      'needsAuth': serializer.toJson<bool>(needsAuth),
      'keyEncrypted': serializer.toJson<bool>(keyEncrypted),
      'subscriptionId': serializer.toJson<String?>(subscriptionId),
      'viaServerId': serializer.toJson<String?>(viaServerId),
      'remoteOverride': serializer.toJson<String>(remoteOverride),
      'country': serializer.toJson<String>(country),
      'sourceHash': serializer.toJson<String>(sourceHash),
      'warning': serializer.toJson<String>(warning),
      'position': serializer.toJson<int>(position),
    };
  }

  Server copyWith({
    String? id,
    String? name,
    String? protocol,
    String? options,
    bool? needsAuth,
    bool? keyEncrypted,
    Value<String?> subscriptionId = const Value.absent(),
    Value<String?> viaServerId = const Value.absent(),
    String? remoteOverride,
    String? country,
    String? sourceHash,
    String? warning,
    int? position,
  }) => Server(
    id: id ?? this.id,
    name: name ?? this.name,
    protocol: protocol ?? this.protocol,
    options: options ?? this.options,
    needsAuth: needsAuth ?? this.needsAuth,
    keyEncrypted: keyEncrypted ?? this.keyEncrypted,
    subscriptionId: subscriptionId.present
        ? subscriptionId.value
        : this.subscriptionId,
    viaServerId: viaServerId.present ? viaServerId.value : this.viaServerId,
    remoteOverride: remoteOverride ?? this.remoteOverride,
    country: country ?? this.country,
    sourceHash: sourceHash ?? this.sourceHash,
    warning: warning ?? this.warning,
    position: position ?? this.position,
  );
  Server copyWithCompanion(ServersCompanion data) {
    return Server(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      options: data.options.present ? data.options.value : this.options,
      needsAuth: data.needsAuth.present ? data.needsAuth.value : this.needsAuth,
      keyEncrypted: data.keyEncrypted.present
          ? data.keyEncrypted.value
          : this.keyEncrypted,
      subscriptionId: data.subscriptionId.present
          ? data.subscriptionId.value
          : this.subscriptionId,
      viaServerId: data.viaServerId.present
          ? data.viaServerId.value
          : this.viaServerId,
      remoteOverride: data.remoteOverride.present
          ? data.remoteOverride.value
          : this.remoteOverride,
      country: data.country.present ? data.country.value : this.country,
      sourceHash: data.sourceHash.present
          ? data.sourceHash.value
          : this.sourceHash,
      warning: data.warning.present ? data.warning.value : this.warning,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Server(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('protocol: $protocol, ')
          ..write('options: $options, ')
          ..write('needsAuth: $needsAuth, ')
          ..write('keyEncrypted: $keyEncrypted, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('viaServerId: $viaServerId, ')
          ..write('remoteOverride: $remoteOverride, ')
          ..write('country: $country, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('warning: $warning, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    protocol,
    options,
    needsAuth,
    keyEncrypted,
    subscriptionId,
    viaServerId,
    remoteOverride,
    country,
    sourceHash,
    warning,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Server &&
          other.id == this.id &&
          other.name == this.name &&
          other.protocol == this.protocol &&
          other.options == this.options &&
          other.needsAuth == this.needsAuth &&
          other.keyEncrypted == this.keyEncrypted &&
          other.subscriptionId == this.subscriptionId &&
          other.viaServerId == this.viaServerId &&
          other.remoteOverride == this.remoteOverride &&
          other.country == this.country &&
          other.sourceHash == this.sourceHash &&
          other.warning == this.warning &&
          other.position == this.position);
}

class ServersCompanion extends UpdateCompanion<Server> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> protocol;
  final Value<String> options;
  final Value<bool> needsAuth;
  final Value<bool> keyEncrypted;
  final Value<String?> subscriptionId;
  final Value<String?> viaServerId;
  final Value<String> remoteOverride;
  final Value<String> country;
  final Value<String> sourceHash;
  final Value<String> warning;
  final Value<int> position;
  final Value<int> rowid;
  const ServersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.protocol = const Value.absent(),
    this.options = const Value.absent(),
    this.needsAuth = const Value.absent(),
    this.keyEncrypted = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.viaServerId = const Value.absent(),
    this.remoteOverride = const Value.absent(),
    this.country = const Value.absent(),
    this.sourceHash = const Value.absent(),
    this.warning = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServersCompanion.insert({
    required String id,
    required String name,
    required String protocol,
    required String options,
    this.needsAuth = const Value.absent(),
    this.keyEncrypted = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.viaServerId = const Value.absent(),
    this.remoteOverride = const Value.absent(),
    this.country = const Value.absent(),
    this.sourceHash = const Value.absent(),
    this.warning = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       protocol = Value(protocol),
       options = Value(options),
       position = Value(position);
  static Insertable<Server> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? protocol,
    Expression<String>? options,
    Expression<bool>? needsAuth,
    Expression<bool>? keyEncrypted,
    Expression<String>? subscriptionId,
    Expression<String>? viaServerId,
    Expression<String>? remoteOverride,
    Expression<String>? country,
    Expression<String>? sourceHash,
    Expression<String>? warning,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (protocol != null) 'protocol': protocol,
      if (options != null) 'options': options,
      if (needsAuth != null) 'needs_auth': needsAuth,
      if (keyEncrypted != null) 'key_encrypted': keyEncrypted,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (viaServerId != null) 'via_server_id': viaServerId,
      if (remoteOverride != null) 'remote_override': remoteOverride,
      if (country != null) 'country': country,
      if (sourceHash != null) 'source_hash': sourceHash,
      if (warning != null) 'warning': warning,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? protocol,
    Value<String>? options,
    Value<bool>? needsAuth,
    Value<bool>? keyEncrypted,
    Value<String?>? subscriptionId,
    Value<String?>? viaServerId,
    Value<String>? remoteOverride,
    Value<String>? country,
    Value<String>? sourceHash,
    Value<String>? warning,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ServersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      protocol: protocol ?? this.protocol,
      options: options ?? this.options,
      needsAuth: needsAuth ?? this.needsAuth,
      keyEncrypted: keyEncrypted ?? this.keyEncrypted,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      viaServerId: viaServerId ?? this.viaServerId,
      remoteOverride: remoteOverride ?? this.remoteOverride,
      country: country ?? this.country,
      sourceHash: sourceHash ?? this.sourceHash,
      warning: warning ?? this.warning,
      position: position ?? this.position,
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
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (options.present) {
      map['options'] = Variable<String>(options.value);
    }
    if (needsAuth.present) {
      map['needs_auth'] = Variable<bool>(needsAuth.value);
    }
    if (keyEncrypted.present) {
      map['key_encrypted'] = Variable<bool>(keyEncrypted.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<String>(subscriptionId.value);
    }
    if (viaServerId.present) {
      map['via_server_id'] = Variable<String>(viaServerId.value);
    }
    if (remoteOverride.present) {
      map['remote_override'] = Variable<String>(remoteOverride.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (sourceHash.present) {
      map['source_hash'] = Variable<String>(sourceHash.value);
    }
    if (warning.present) {
      map['warning'] = Variable<String>(warning.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('protocol: $protocol, ')
          ..write('options: $options, ')
          ..write('needsAuth: $needsAuth, ')
          ..write('keyEncrypted: $keyEncrypted, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('viaServerId: $viaServerId, ')
          ..write('remoteOverride: $remoteOverride, ')
          ..write('country: $country, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('warning: $warning, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  );
  static const VerificationMeta _finalActionMeta = const VerificationMeta(
    'finalAction',
  );
  @override
  late final GeneratedColumn<String> finalAction = GeneratedColumn<String>(
    'final_action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tunnel'),
  );
  static const VerificationMeta _finalServerIdMeta = const VerificationMeta(
    'finalServerId',
  );
  @override
  late final GeneratedColumn<String> finalServerId = GeneratedColumn<String>(
    'final_server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    position,
    finalAction,
    finalServerId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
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
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('final_action')) {
      context.handle(
        _finalActionMeta,
        finalAction.isAcceptableOrUnknown(
          data['final_action']!,
          _finalActionMeta,
        ),
      );
    }
    if (data.containsKey('final_server_id')) {
      context.handle(
        _finalServerIdMeta,
        finalServerId.isAcceptableOrUnknown(
          data['final_server_id']!,
          _finalServerIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      finalAction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_action'],
      )!,
      finalServerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_server_id'],
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final String id;
  final String name;
  final int position;

  /// Where traffic no rule matches goes: direct | block | tunnel (the active server, or [finalServerId]).
  final String finalAction;
  final String? finalServerId;
  const Profile({
    required this.id,
    required this.name,
    required this.position,
    required this.finalAction,
    this.finalServerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['final_action'] = Variable<String>(finalAction);
    if (!nullToAbsent || finalServerId != null) {
      map['final_server_id'] = Variable<String>(finalServerId);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
      finalAction: Value(finalAction),
      finalServerId: finalServerId == null && nullToAbsent
          ? const Value.absent()
          : Value(finalServerId),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      finalAction: serializer.fromJson<String>(json['finalAction']),
      finalServerId: serializer.fromJson<String?>(json['finalServerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'finalAction': serializer.toJson<String>(finalAction),
      'finalServerId': serializer.toJson<String?>(finalServerId),
    };
  }

  Profile copyWith({
    String? id,
    String? name,
    int? position,
    String? finalAction,
    Value<String?> finalServerId = const Value.absent(),
  }) => Profile(
    id: id ?? this.id,
    name: name ?? this.name,
    position: position ?? this.position,
    finalAction: finalAction ?? this.finalAction,
    finalServerId: finalServerId.present
        ? finalServerId.value
        : this.finalServerId,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      finalAction: data.finalAction.present
          ? data.finalAction.value
          : this.finalAction,
      finalServerId: data.finalServerId.present
          ? data.finalServerId.value
          : this.finalServerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('finalAction: $finalAction, ')
          ..write('finalServerId: $finalServerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, position, finalAction, finalServerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position &&
          other.finalAction == this.finalAction &&
          other.finalServerId == this.finalServerId);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> position;
  final Value<String> finalAction;
  final Value<String?> finalServerId;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.finalAction = const Value.absent(),
    this.finalServerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String name,
    required int position,
    this.finalAction = const Value.absent(),
    this.finalServerId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       position = Value(position);
  static Insertable<Profile> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<String>? finalAction,
    Expression<String>? finalServerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (finalAction != null) 'final_action': finalAction,
      if (finalServerId != null) 'final_server_id': finalServerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? position,
    Value<String>? finalAction,
    Value<String?>? finalServerId,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      finalAction: finalAction ?? this.finalAction,
      finalServerId: finalServerId ?? this.finalServerId,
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
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (finalAction.present) {
      map['final_action'] = Variable<String>(finalAction.value);
    }
    if (finalServerId.present) {
      map['final_server_id'] = Variable<String>(finalServerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('finalAction: $finalAction, ')
          ..write('finalServerId: $finalServerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RulesTable extends Rules with TableInfo<$RulesTable, Rule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _builtinMeta = const VerificationMeta(
    'builtin',
  );
  @override
  late final GeneratedColumn<String> builtin = GeneratedColumn<String>(
    'builtin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _specMeta = const VerificationMeta('spec');
  @override
  late final GeneratedColumn<String> spec = GeneratedColumn<String>(
    'spec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refreshHoursMeta = const VerificationMeta(
    'refreshHours',
  );
  @override
  late final GeneratedColumn<int> refreshHours = GeneratedColumn<int>(
    'refresh_hours',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
    'checked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _entryCountMeta = const VerificationMeta(
    'entryCount',
  );
  @override
  late final GeneratedColumn<int> entryCount = GeneratedColumn<int>(
    'entry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    name,
    source,
    action,
    enabled,
    builtin,
    serverId,
    spec,
    url,
    refreshHours,
    fetchedAt,
    checkedAt,
    lastError,
    entryCount,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('builtin')) {
      context.handle(
        _builtinMeta,
        builtin.isAcceptableOrUnknown(data['builtin']!, _builtinMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('spec')) {
      context.handle(
        _specMeta,
        spec.isAcceptableOrUnknown(data['spec']!, _specMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('refresh_hours')) {
      context.handle(
        _refreshHoursMeta,
        refreshHours.isAcceptableOrUnknown(
          data['refresh_hours']!,
          _refreshHoursMeta,
        ),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('entry_count')) {
      context.handle(
        _entryCountMeta,
        entryCount.isAcceptableOrUnknown(data['entry_count']!, _entryCountMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {profileId, name},
  ];
  @override
  Rule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      builtin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}builtin'],
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      spec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spec'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      refreshHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refresh_hours'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      )!,
      entryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_count'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $RulesTable createAlias(String alias) {
    return $RulesTable(attachedDatabase, alias);
  }
}

class Rule extends DataClass implements Insertable<Rule> {
  final String id;
  final String profileId;
  final String name;

  /// release | custom | import | ruleset | file | builtin
  final String source;

  /// direct | block | tunnel
  final String action;

  /// Off: kept, and never sent to the service.
  final bool enabled;

  /// source == builtin: which one (`BuiltinRule`), one of each per profile.
  final String? builtin;

  /// action == tunnel only: null is the active server.
  final String? serverId;

  /// source == custom: the rule's `RuleSpec` JSON.
  final String? spec;

  /// What is downloaded: an import's address; a release list's name; a built-in's release lists, space-separated; a custom rule's
  /// rule-set addresses, one per line.
  final String? url;
  final int refreshHours;
  final DateTime? fetchedAt;
  final DateTime? checkedAt;
  final String lastError;

  /// The lines of its list file, as last counted.
  final int entryCount;
  final int position;
  const Rule({
    required this.id,
    required this.profileId,
    required this.name,
    required this.source,
    required this.action,
    required this.enabled,
    this.builtin,
    this.serverId,
    this.spec,
    this.url,
    required this.refreshHours,
    this.fetchedAt,
    this.checkedAt,
    required this.lastError,
    required this.entryCount,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['name'] = Variable<String>(name);
    map['source'] = Variable<String>(source);
    map['action'] = Variable<String>(action);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || builtin != null) {
      map['builtin'] = Variable<String>(builtin);
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    if (!nullToAbsent || spec != null) {
      map['spec'] = Variable<String>(spec);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    map['refresh_hours'] = Variable<int>(refreshHours);
    if (!nullToAbsent || fetchedAt != null) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt);
    }
    if (!nullToAbsent || checkedAt != null) {
      map['checked_at'] = Variable<DateTime>(checkedAt);
    }
    map['last_error'] = Variable<String>(lastError);
    map['entry_count'] = Variable<int>(entryCount);
    map['position'] = Variable<int>(position);
    return map;
  }

  RulesCompanion toCompanion(bool nullToAbsent) {
    return RulesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      source: Value(source),
      action: Value(action),
      enabled: Value(enabled),
      builtin: builtin == null && nullToAbsent
          ? const Value.absent()
          : Value(builtin),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      spec: spec == null && nullToAbsent ? const Value.absent() : Value(spec),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      refreshHours: Value(refreshHours),
      fetchedAt: fetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(fetchedAt),
      checkedAt: checkedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkedAt),
      lastError: Value(lastError),
      entryCount: Value(entryCount),
      position: Value(position),
    );
  }

  factory Rule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rule(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      source: serializer.fromJson<String>(json['source']),
      action: serializer.fromJson<String>(json['action']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      builtin: serializer.fromJson<String?>(json['builtin']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      spec: serializer.fromJson<String?>(json['spec']),
      url: serializer.fromJson<String?>(json['url']),
      refreshHours: serializer.fromJson<int>(json['refreshHours']),
      fetchedAt: serializer.fromJson<DateTime?>(json['fetchedAt']),
      checkedAt: serializer.fromJson<DateTime?>(json['checkedAt']),
      lastError: serializer.fromJson<String>(json['lastError']),
      entryCount: serializer.fromJson<int>(json['entryCount']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<String>(source),
      'action': serializer.toJson<String>(action),
      'enabled': serializer.toJson<bool>(enabled),
      'builtin': serializer.toJson<String?>(builtin),
      'serverId': serializer.toJson<String?>(serverId),
      'spec': serializer.toJson<String?>(spec),
      'url': serializer.toJson<String?>(url),
      'refreshHours': serializer.toJson<int>(refreshHours),
      'fetchedAt': serializer.toJson<DateTime?>(fetchedAt),
      'checkedAt': serializer.toJson<DateTime?>(checkedAt),
      'lastError': serializer.toJson<String>(lastError),
      'entryCount': serializer.toJson<int>(entryCount),
      'position': serializer.toJson<int>(position),
    };
  }

  Rule copyWith({
    String? id,
    String? profileId,
    String? name,
    String? source,
    String? action,
    bool? enabled,
    Value<String?> builtin = const Value.absent(),
    Value<String?> serverId = const Value.absent(),
    Value<String?> spec = const Value.absent(),
    Value<String?> url = const Value.absent(),
    int? refreshHours,
    Value<DateTime?> fetchedAt = const Value.absent(),
    Value<DateTime?> checkedAt = const Value.absent(),
    String? lastError,
    int? entryCount,
    int? position,
  }) => Rule(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name ?? this.name,
    source: source ?? this.source,
    action: action ?? this.action,
    enabled: enabled ?? this.enabled,
    builtin: builtin.present ? builtin.value : this.builtin,
    serverId: serverId.present ? serverId.value : this.serverId,
    spec: spec.present ? spec.value : this.spec,
    url: url.present ? url.value : this.url,
    refreshHours: refreshHours ?? this.refreshHours,
    fetchedAt: fetchedAt.present ? fetchedAt.value : this.fetchedAt,
    checkedAt: checkedAt.present ? checkedAt.value : this.checkedAt,
    lastError: lastError ?? this.lastError,
    entryCount: entryCount ?? this.entryCount,
    position: position ?? this.position,
  );
  Rule copyWithCompanion(RulesCompanion data) {
    return Rule(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
      action: data.action.present ? data.action.value : this.action,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      builtin: data.builtin.present ? data.builtin.value : this.builtin,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      spec: data.spec.present ? data.spec.value : this.spec,
      url: data.url.present ? data.url.value : this.url,
      refreshHours: data.refreshHours.present
          ? data.refreshHours.value
          : this.refreshHours,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      entryCount: data.entryCount.present
          ? data.entryCount.value
          : this.entryCount,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rule(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('action: $action, ')
          ..write('enabled: $enabled, ')
          ..write('builtin: $builtin, ')
          ..write('serverId: $serverId, ')
          ..write('spec: $spec, ')
          ..write('url: $url, ')
          ..write('refreshHours: $refreshHours, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('lastError: $lastError, ')
          ..write('entryCount: $entryCount, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    name,
    source,
    action,
    enabled,
    builtin,
    serverId,
    spec,
    url,
    refreshHours,
    fetchedAt,
    checkedAt,
    lastError,
    entryCount,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rule &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.source == this.source &&
          other.action == this.action &&
          other.enabled == this.enabled &&
          other.builtin == this.builtin &&
          other.serverId == this.serverId &&
          other.spec == this.spec &&
          other.url == this.url &&
          other.refreshHours == this.refreshHours &&
          other.fetchedAt == this.fetchedAt &&
          other.checkedAt == this.checkedAt &&
          other.lastError == this.lastError &&
          other.entryCount == this.entryCount &&
          other.position == this.position);
}

class RulesCompanion extends UpdateCompanion<Rule> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> name;
  final Value<String> source;
  final Value<String> action;
  final Value<bool> enabled;
  final Value<String?> builtin;
  final Value<String?> serverId;
  final Value<String?> spec;
  final Value<String?> url;
  final Value<int> refreshHours;
  final Value<DateTime?> fetchedAt;
  final Value<DateTime?> checkedAt;
  final Value<String> lastError;
  final Value<int> entryCount;
  final Value<int> position;
  final Value<int> rowid;
  const RulesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
    this.action = const Value.absent(),
    this.enabled = const Value.absent(),
    this.builtin = const Value.absent(),
    this.serverId = const Value.absent(),
    this.spec = const Value.absent(),
    this.url = const Value.absent(),
    this.refreshHours = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.entryCount = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RulesCompanion.insert({
    required String id,
    required String profileId,
    required String name,
    required String source,
    required String action,
    this.enabled = const Value.absent(),
    this.builtin = const Value.absent(),
    this.serverId = const Value.absent(),
    this.spec = const Value.absent(),
    this.url = const Value.absent(),
    this.refreshHours = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.entryCount = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       name = Value(name),
       source = Value(source),
       action = Value(action),
       position = Value(position);
  static Insertable<Rule> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? name,
    Expression<String>? source,
    Expression<String>? action,
    Expression<bool>? enabled,
    Expression<String>? builtin,
    Expression<String>? serverId,
    Expression<String>? spec,
    Expression<String>? url,
    Expression<int>? refreshHours,
    Expression<DateTime>? fetchedAt,
    Expression<DateTime>? checkedAt,
    Expression<String>? lastError,
    Expression<int>? entryCount,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
      if (action != null) 'action': action,
      if (enabled != null) 'enabled': enabled,
      if (builtin != null) 'builtin': builtin,
      if (serverId != null) 'server_id': serverId,
      if (spec != null) 'spec': spec,
      if (url != null) 'url': url,
      if (refreshHours != null) 'refresh_hours': refreshHours,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (lastError != null) 'last_error': lastError,
      if (entryCount != null) 'entry_count': entryCount,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RulesCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? name,
    Value<String>? source,
    Value<String>? action,
    Value<bool>? enabled,
    Value<String?>? builtin,
    Value<String?>? serverId,
    Value<String?>? spec,
    Value<String?>? url,
    Value<int>? refreshHours,
    Value<DateTime?>? fetchedAt,
    Value<DateTime?>? checkedAt,
    Value<String>? lastError,
    Value<int>? entryCount,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return RulesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      source: source ?? this.source,
      action: action ?? this.action,
      enabled: enabled ?? this.enabled,
      builtin: builtin ?? this.builtin,
      serverId: serverId ?? this.serverId,
      spec: spec ?? this.spec,
      url: url ?? this.url,
      refreshHours: refreshHours ?? this.refreshHours,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      checkedAt: checkedAt ?? this.checkedAt,
      lastError: lastError ?? this.lastError,
      entryCount: entryCount ?? this.entryCount,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (builtin.present) {
      map['builtin'] = Variable<String>(builtin.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (spec.present) {
      map['spec'] = Variable<String>(spec.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (refreshHours.present) {
      map['refresh_hours'] = Variable<int>(refreshHours.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (entryCount.present) {
      map['entry_count'] = Variable<int>(entryCount.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RulesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('action: $action, ')
          ..write('enabled: $enabled, ')
          ..write('builtin: $builtin, ')
          ..write('serverId: $serverId, ')
          ..write('spec: $spec, ')
          ..write('url: $url, ')
          ..write('refreshHours: $refreshHours, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('lastError: $lastError, ')
          ..write('entryCount: $entryCount, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrafficBucketsTable extends TrafficBuckets
    with TableInfo<$TrafficBucketsTable, TrafficBucket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrafficBucketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<int> bucket = GeneratedColumn<int>(
    'bucket',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _directDownMeta = const VerificationMeta(
    'directDown',
  );
  @override
  late final GeneratedColumn<int> directDown = GeneratedColumn<int>(
    'direct_down',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directUpMeta = const VerificationMeta(
    'directUp',
  );
  @override
  late final GeneratedColumn<int> directUp = GeneratedColumn<int>(
    'direct_up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proxyDownMeta = const VerificationMeta(
    'proxyDown',
  );
  @override
  late final GeneratedColumn<int> proxyDown = GeneratedColumn<int>(
    'proxy_down',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proxyUpMeta = const VerificationMeta(
    'proxyUp',
  );
  @override
  late final GeneratedColumn<int> proxyUp = GeneratedColumn<int>(
    'proxy_up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peakDownMeta = const VerificationMeta(
    'peakDown',
  );
  @override
  late final GeneratedColumn<int> peakDown = GeneratedColumn<int>(
    'peak_down',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peakUpMeta = const VerificationMeta('peakUp');
  @override
  late final GeneratedColumn<int> peakUp = GeneratedColumn<int>(
    'peak_up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bucket,
    directDown,
    directUp,
    proxyDown,
    proxyUp,
    peakDown,
    peakUp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'traffic_buckets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrafficBucket> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bucket')) {
      context.handle(
        _bucketMeta,
        bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta),
      );
    }
    if (data.containsKey('direct_down')) {
      context.handle(
        _directDownMeta,
        directDown.isAcceptableOrUnknown(data['direct_down']!, _directDownMeta),
      );
    } else if (isInserting) {
      context.missing(_directDownMeta);
    }
    if (data.containsKey('direct_up')) {
      context.handle(
        _directUpMeta,
        directUp.isAcceptableOrUnknown(data['direct_up']!, _directUpMeta),
      );
    } else if (isInserting) {
      context.missing(_directUpMeta);
    }
    if (data.containsKey('proxy_down')) {
      context.handle(
        _proxyDownMeta,
        proxyDown.isAcceptableOrUnknown(data['proxy_down']!, _proxyDownMeta),
      );
    } else if (isInserting) {
      context.missing(_proxyDownMeta);
    }
    if (data.containsKey('proxy_up')) {
      context.handle(
        _proxyUpMeta,
        proxyUp.isAcceptableOrUnknown(data['proxy_up']!, _proxyUpMeta),
      );
    } else if (isInserting) {
      context.missing(_proxyUpMeta);
    }
    if (data.containsKey('peak_down')) {
      context.handle(
        _peakDownMeta,
        peakDown.isAcceptableOrUnknown(data['peak_down']!, _peakDownMeta),
      );
    } else if (isInserting) {
      context.missing(_peakDownMeta);
    }
    if (data.containsKey('peak_up')) {
      context.handle(
        _peakUpMeta,
        peakUp.isAcceptableOrUnknown(data['peak_up']!, _peakUpMeta),
      );
    } else if (isInserting) {
      context.missing(_peakUpMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bucket};
  @override
  TrafficBucket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrafficBucket(
      bucket: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bucket'],
      )!,
      directDown: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}direct_down'],
      )!,
      directUp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}direct_up'],
      )!,
      proxyDown: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}proxy_down'],
      )!,
      proxyUp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}proxy_up'],
      )!,
      peakDown: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}peak_down'],
      )!,
      peakUp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}peak_up'],
      )!,
    );
  }

  @override
  $TrafficBucketsTable createAlias(String alias) {
    return $TrafficBucketsTable(attachedDatabase, alias);
  }
}

class TrafficBucket extends DataClass implements Insertable<TrafficBucket> {
  final int bucket;
  final int directDown;
  final int directUp;
  final int proxyDown;
  final int proxyUp;
  final int peakDown;
  final int peakUp;
  const TrafficBucket({
    required this.bucket,
    required this.directDown,
    required this.directUp,
    required this.proxyDown,
    required this.proxyUp,
    required this.peakDown,
    required this.peakUp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bucket'] = Variable<int>(bucket);
    map['direct_down'] = Variable<int>(directDown);
    map['direct_up'] = Variable<int>(directUp);
    map['proxy_down'] = Variable<int>(proxyDown);
    map['proxy_up'] = Variable<int>(proxyUp);
    map['peak_down'] = Variable<int>(peakDown);
    map['peak_up'] = Variable<int>(peakUp);
    return map;
  }

  TrafficBucketsCompanion toCompanion(bool nullToAbsent) {
    return TrafficBucketsCompanion(
      bucket: Value(bucket),
      directDown: Value(directDown),
      directUp: Value(directUp),
      proxyDown: Value(proxyDown),
      proxyUp: Value(proxyUp),
      peakDown: Value(peakDown),
      peakUp: Value(peakUp),
    );
  }

  factory TrafficBucket.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrafficBucket(
      bucket: serializer.fromJson<int>(json['bucket']),
      directDown: serializer.fromJson<int>(json['directDown']),
      directUp: serializer.fromJson<int>(json['directUp']),
      proxyDown: serializer.fromJson<int>(json['proxyDown']),
      proxyUp: serializer.fromJson<int>(json['proxyUp']),
      peakDown: serializer.fromJson<int>(json['peakDown']),
      peakUp: serializer.fromJson<int>(json['peakUp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bucket': serializer.toJson<int>(bucket),
      'directDown': serializer.toJson<int>(directDown),
      'directUp': serializer.toJson<int>(directUp),
      'proxyDown': serializer.toJson<int>(proxyDown),
      'proxyUp': serializer.toJson<int>(proxyUp),
      'peakDown': serializer.toJson<int>(peakDown),
      'peakUp': serializer.toJson<int>(peakUp),
    };
  }

  TrafficBucket copyWith({
    int? bucket,
    int? directDown,
    int? directUp,
    int? proxyDown,
    int? proxyUp,
    int? peakDown,
    int? peakUp,
  }) => TrafficBucket(
    bucket: bucket ?? this.bucket,
    directDown: directDown ?? this.directDown,
    directUp: directUp ?? this.directUp,
    proxyDown: proxyDown ?? this.proxyDown,
    proxyUp: proxyUp ?? this.proxyUp,
    peakDown: peakDown ?? this.peakDown,
    peakUp: peakUp ?? this.peakUp,
  );
  TrafficBucket copyWithCompanion(TrafficBucketsCompanion data) {
    return TrafficBucket(
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      directDown: data.directDown.present
          ? data.directDown.value
          : this.directDown,
      directUp: data.directUp.present ? data.directUp.value : this.directUp,
      proxyDown: data.proxyDown.present ? data.proxyDown.value : this.proxyDown,
      proxyUp: data.proxyUp.present ? data.proxyUp.value : this.proxyUp,
      peakDown: data.peakDown.present ? data.peakDown.value : this.peakDown,
      peakUp: data.peakUp.present ? data.peakUp.value : this.peakUp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrafficBucket(')
          ..write('bucket: $bucket, ')
          ..write('directDown: $directDown, ')
          ..write('directUp: $directUp, ')
          ..write('proxyDown: $proxyDown, ')
          ..write('proxyUp: $proxyUp, ')
          ..write('peakDown: $peakDown, ')
          ..write('peakUp: $peakUp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bucket,
    directDown,
    directUp,
    proxyDown,
    proxyUp,
    peakDown,
    peakUp,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrafficBucket &&
          other.bucket == this.bucket &&
          other.directDown == this.directDown &&
          other.directUp == this.directUp &&
          other.proxyDown == this.proxyDown &&
          other.proxyUp == this.proxyUp &&
          other.peakDown == this.peakDown &&
          other.peakUp == this.peakUp);
}

class TrafficBucketsCompanion extends UpdateCompanion<TrafficBucket> {
  final Value<int> bucket;
  final Value<int> directDown;
  final Value<int> directUp;
  final Value<int> proxyDown;
  final Value<int> proxyUp;
  final Value<int> peakDown;
  final Value<int> peakUp;
  const TrafficBucketsCompanion({
    this.bucket = const Value.absent(),
    this.directDown = const Value.absent(),
    this.directUp = const Value.absent(),
    this.proxyDown = const Value.absent(),
    this.proxyUp = const Value.absent(),
    this.peakDown = const Value.absent(),
    this.peakUp = const Value.absent(),
  });
  TrafficBucketsCompanion.insert({
    this.bucket = const Value.absent(),
    required int directDown,
    required int directUp,
    required int proxyDown,
    required int proxyUp,
    required int peakDown,
    required int peakUp,
  }) : directDown = Value(directDown),
       directUp = Value(directUp),
       proxyDown = Value(proxyDown),
       proxyUp = Value(proxyUp),
       peakDown = Value(peakDown),
       peakUp = Value(peakUp);
  static Insertable<TrafficBucket> custom({
    Expression<int>? bucket,
    Expression<int>? directDown,
    Expression<int>? directUp,
    Expression<int>? proxyDown,
    Expression<int>? proxyUp,
    Expression<int>? peakDown,
    Expression<int>? peakUp,
  }) {
    return RawValuesInsertable({
      if (bucket != null) 'bucket': bucket,
      if (directDown != null) 'direct_down': directDown,
      if (directUp != null) 'direct_up': directUp,
      if (proxyDown != null) 'proxy_down': proxyDown,
      if (proxyUp != null) 'proxy_up': proxyUp,
      if (peakDown != null) 'peak_down': peakDown,
      if (peakUp != null) 'peak_up': peakUp,
    });
  }

  TrafficBucketsCompanion copyWith({
    Value<int>? bucket,
    Value<int>? directDown,
    Value<int>? directUp,
    Value<int>? proxyDown,
    Value<int>? proxyUp,
    Value<int>? peakDown,
    Value<int>? peakUp,
  }) {
    return TrafficBucketsCompanion(
      bucket: bucket ?? this.bucket,
      directDown: directDown ?? this.directDown,
      directUp: directUp ?? this.directUp,
      proxyDown: proxyDown ?? this.proxyDown,
      proxyUp: proxyUp ?? this.proxyUp,
      peakDown: peakDown ?? this.peakDown,
      peakUp: peakUp ?? this.peakUp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bucket.present) {
      map['bucket'] = Variable<int>(bucket.value);
    }
    if (directDown.present) {
      map['direct_down'] = Variable<int>(directDown.value);
    }
    if (directUp.present) {
      map['direct_up'] = Variable<int>(directUp.value);
    }
    if (proxyDown.present) {
      map['proxy_down'] = Variable<int>(proxyDown.value);
    }
    if (proxyUp.present) {
      map['proxy_up'] = Variable<int>(proxyUp.value);
    }
    if (peakDown.present) {
      map['peak_down'] = Variable<int>(peakDown.value);
    }
    if (peakUp.present) {
      map['peak_up'] = Variable<int>(peakUp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrafficBucketsCompanion(')
          ..write('bucket: $bucket, ')
          ..write('directDown: $directDown, ')
          ..write('directUp: $directUp, ')
          ..write('proxyDown: $proxyDown, ')
          ..write('proxyUp: $proxyUp, ')
          ..write('peakDown: $peakDown, ')
          ..write('peakUp: $peakUp')
          ..write(')'))
        .toString();
  }
}

class $MetaTable extends Meta with TableInfo<$MetaTable, MetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaData> instance, {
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
  MetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $MetaTable createAlias(String alias) {
    return $MetaTable(attachedDatabase, alias);
  }
}

class MetaData extends DataClass implements Insertable<MetaData> {
  final String key;
  final int value;
  const MetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<int>(value);
    return map;
  }

  MetaCompanion toCompanion(bool nullToAbsent) {
    return MetaCompanion(key: Value(key), value: Value(value));
  }

  factory MetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<int>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<int>(value),
    };
  }

  MetaData copyWith({String? key, int? value}) =>
      MetaData(key: key ?? this.key, value: value ?? this.value);
  MetaData copyWithCompanion(MetaCompanion data) {
    return MetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaData(')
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
      (other is MetaData && other.key == this.key && other.value == this.value);
}

class MetaCompanion extends UpdateCompanion<MetaData> {
  final Value<String> key;
  final Value<int> value;
  final Value<int> rowid;
  const MetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaCompanion.insert({
    required String key,
    required int value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<MetaData> custom({
    Expression<String>? key,
    Expression<int>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetaCompanion copyWith({
    Value<String>? key,
    Value<int>? value,
    Value<int>? rowid,
  }) {
    return MetaCompanion(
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
      map['value'] = Variable<int>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AutoModesTable extends AutoModes
    with TableInfo<$AutoModesTable, AutoMode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AutoModesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(id) BETWEEN 1 AND 32 AND id GLOB \'[a-z0-9]*\' AND id NOT GLOB \'*[^a-z0-9_-]*\')',
  );
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta(
    'subscriptionId',
  );
  @override
  late final GeneratedColumn<String> subscriptionId = GeneratedColumn<String>(
    'subscription_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subscriptions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _builtinMeta = const VerificationMeta(
    'builtin',
  );
  @override
  late final GeneratedColumn<bool> builtin = GeneratedColumn<bool>(
    'builtin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("builtin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _chosenMeta = const VerificationMeta('chosen');
  @override
  late final GeneratedColumn<bool> chosen = GeneratedColumn<bool>(
    'chosen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("chosen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _strategyMeta = const VerificationMeta(
    'strategy',
  );
  @override
  late final GeneratedColumn<String> strategy = GeneratedColumn<String>(
    'strategy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (strategy IN (\'fastest\',\'stable\',\'first_alive\',\'gaming\',\'speed\',\'round_robin\',\'sticky\'))',
  );
  static const VerificationMeta _activeCountMeta = const VerificationMeta(
    'activeCount',
  );
  @override
  late final GeneratedColumn<int> activeCount = GeneratedColumn<int>(
    'active_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 5 CHECK (active_count BETWEEN 1 AND 16)',
    defaultValue: const CustomExpression('5'),
  );
  static const VerificationMeta _toleranceMsMeta = const VerificationMeta(
    'toleranceMs',
  );
  @override
  late final GeneratedColumn<int> toleranceMs = GeneratedColumn<int>(
    'tolerance_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 30 CHECK (tolerance_ms BETWEEN 0 AND 5000)',
    defaultValue: const CustomExpression('30'),
  );
  static const VerificationMeta _tolerancePctMeta = const VerificationMeta(
    'tolerancePct',
  );
  @override
  late final GeneratedColumn<int> tolerancePct = GeneratedColumn<int>(
    'tolerance_pct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 20 CHECK (tolerance_pct BETWEEN 0 AND 100)',
    defaultValue: const CustomExpression('20'),
  );
  static const VerificationMeta _minStaySMeta = const VerificationMeta(
    'minStayS',
  );
  @override
  late final GeneratedColumn<int> minStayS = GeneratedColumn<int>(
    'min_stay_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 60 CHECK (min_stay_s BETWEEN 0 AND 3600)',
    defaultValue: const CustomExpression('60'),
  );
  static const VerificationMeta _intervalSMeta = const VerificationMeta(
    'intervalS',
  );
  @override
  late final GeneratedColumn<int> intervalS = GeneratedColumn<int>(
    'interval_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (interval_s = 0 OR interval_s BETWEEN 30 AND 86400)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _jitterWeightMeta = const VerificationMeta(
    'jitterWeight',
  );
  @override
  late final GeneratedColumn<int> jitterWeight = GeneratedColumn<int>(
    'jitter_weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 2 CHECK (jitter_weight BETWEEN 0 AND 5)',
    defaultValue: const CustomExpression('2'),
  );
  static const VerificationMeta _maxSwitchesMeta = const VerificationMeta(
    'maxSwitches',
  );
  @override
  late final GeneratedColumn<int> maxSwitches = GeneratedColumn<int>(
    'max_switches',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 6 CHECK (max_switches BETWEEN 0 AND 30)',
    defaultValue: const CustomExpression('6'),
  );
  static const VerificationMeta _stickyTtlSMeta = const VerificationMeta(
    'stickyTtlS',
  );
  @override
  late final GeneratedColumn<int> stickyTtlS = GeneratedColumn<int>(
    'sticky_ttl_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT 0 CHECK (sticky_ttl_s BETWEEN 0 AND 86400)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _hasSubsetMeta = const VerificationMeta(
    'hasSubset',
  );
  @override
  late final GeneratedColumn<bool> hasSubset = GeneratedColumn<bool>(
    'has_subset',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_subset" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subscriptionId,
    name,
    builtin,
    chosen,
    strategy,
    activeCount,
    toleranceMs,
    tolerancePct,
    minStayS,
    intervalS,
    jitterWeight,
    maxSwitches,
    stickyTtlS,
    hasSubset,
    country,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'auto_modes';
  @override
  VerificationContext validateIntegrity(
    Insertable<AutoMode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(
          data['subscription_id']!,
          _subscriptionIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('builtin')) {
      context.handle(
        _builtinMeta,
        builtin.isAcceptableOrUnknown(data['builtin']!, _builtinMeta),
      );
    }
    if (data.containsKey('chosen')) {
      context.handle(
        _chosenMeta,
        chosen.isAcceptableOrUnknown(data['chosen']!, _chosenMeta),
      );
    }
    if (data.containsKey('strategy')) {
      context.handle(
        _strategyMeta,
        strategy.isAcceptableOrUnknown(data['strategy']!, _strategyMeta),
      );
    } else if (isInserting) {
      context.missing(_strategyMeta);
    }
    if (data.containsKey('active_count')) {
      context.handle(
        _activeCountMeta,
        activeCount.isAcceptableOrUnknown(
          data['active_count']!,
          _activeCountMeta,
        ),
      );
    }
    if (data.containsKey('tolerance_ms')) {
      context.handle(
        _toleranceMsMeta,
        toleranceMs.isAcceptableOrUnknown(
          data['tolerance_ms']!,
          _toleranceMsMeta,
        ),
      );
    }
    if (data.containsKey('tolerance_pct')) {
      context.handle(
        _tolerancePctMeta,
        tolerancePct.isAcceptableOrUnknown(
          data['tolerance_pct']!,
          _tolerancePctMeta,
        ),
      );
    }
    if (data.containsKey('min_stay_s')) {
      context.handle(
        _minStaySMeta,
        minStayS.isAcceptableOrUnknown(data['min_stay_s']!, _minStaySMeta),
      );
    }
    if (data.containsKey('interval_s')) {
      context.handle(
        _intervalSMeta,
        intervalS.isAcceptableOrUnknown(data['interval_s']!, _intervalSMeta),
      );
    }
    if (data.containsKey('jitter_weight')) {
      context.handle(
        _jitterWeightMeta,
        jitterWeight.isAcceptableOrUnknown(
          data['jitter_weight']!,
          _jitterWeightMeta,
        ),
      );
    }
    if (data.containsKey('max_switches')) {
      context.handle(
        _maxSwitchesMeta,
        maxSwitches.isAcceptableOrUnknown(
          data['max_switches']!,
          _maxSwitchesMeta,
        ),
      );
    }
    if (data.containsKey('sticky_ttl_s')) {
      context.handle(
        _stickyTtlSMeta,
        stickyTtlS.isAcceptableOrUnknown(
          data['sticky_ttl_s']!,
          _stickyTtlSMeta,
        ),
      );
    }
    if (data.containsKey('has_subset')) {
      context.handle(
        _hasSubsetMeta,
        hasSubset.isAcceptableOrUnknown(data['has_subset']!, _hasSubsetMeta),
      );
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AutoMode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AutoMode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      builtin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}builtin'],
      )!,
      chosen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}chosen'],
      )!,
      strategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strategy'],
      )!,
      activeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_count'],
      )!,
      toleranceMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tolerance_ms'],
      )!,
      tolerancePct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tolerance_pct'],
      )!,
      minStayS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_stay_s'],
      )!,
      intervalS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_s'],
      )!,
      jitterWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jitter_weight'],
      )!,
      maxSwitches: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_switches'],
      )!,
      stickyTtlS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sticky_ttl_s'],
      )!,
      hasSubset: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_subset'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $AutoModesTable createAlias(String alias) {
    return $AutoModesTable(attachedDatabase, alias);
  }
}

class AutoMode extends DataClass implements Insertable<AutoMode> {
  final String id;

  /// The group: a subscription, or null for the servers with none.
  final String? subscriptionId;
  final String name;
  final bool builtin;
  final bool chosen;

  /// fastest | stable | first_alive | gaming | speed, or per connection: round_robin | sticky (the core's `AutoSpec.strategy`).
  final String strategy;

  /// The core's `AutoSpec` numbers; 0 where the core has a default (interval: the strategy's own).
  final int activeCount;
  final int toleranceMs;
  final int tolerancePct;
  final int minStayS;
  final int intervalS;
  final int jitterWeight;
  final int maxSwitches;

  /// sticky: seconds a site keeps its server without being used again; 0 is the core's ten minutes.
  final int stickyTtlS;

  /// True: only the servers in [AutoModeServers] are members. Kept apart from those rows, which a subscription's refresh can delete:
  /// a subset that lost every server must not read as "the whole group".
  final bool hasSubset;

  /// A two-letter code: only the group's servers that have this [Servers.country] now are members. '' is any.
  final String country;
  final int position;
  const AutoMode({
    required this.id,
    this.subscriptionId,
    required this.name,
    required this.builtin,
    required this.chosen,
    required this.strategy,
    required this.activeCount,
    required this.toleranceMs,
    required this.tolerancePct,
    required this.minStayS,
    required this.intervalS,
    required this.jitterWeight,
    required this.maxSwitches,
    required this.stickyTtlS,
    required this.hasSubset,
    required this.country,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || subscriptionId != null) {
      map['subscription_id'] = Variable<String>(subscriptionId);
    }
    map['name'] = Variable<String>(name);
    map['builtin'] = Variable<bool>(builtin);
    map['chosen'] = Variable<bool>(chosen);
    map['strategy'] = Variable<String>(strategy);
    map['active_count'] = Variable<int>(activeCount);
    map['tolerance_ms'] = Variable<int>(toleranceMs);
    map['tolerance_pct'] = Variable<int>(tolerancePct);
    map['min_stay_s'] = Variable<int>(minStayS);
    map['interval_s'] = Variable<int>(intervalS);
    map['jitter_weight'] = Variable<int>(jitterWeight);
    map['max_switches'] = Variable<int>(maxSwitches);
    map['sticky_ttl_s'] = Variable<int>(stickyTtlS);
    map['has_subset'] = Variable<bool>(hasSubset);
    map['country'] = Variable<String>(country);
    map['position'] = Variable<int>(position);
    return map;
  }

  AutoModesCompanion toCompanion(bool nullToAbsent) {
    return AutoModesCompanion(
      id: Value(id),
      subscriptionId: subscriptionId == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionId),
      name: Value(name),
      builtin: Value(builtin),
      chosen: Value(chosen),
      strategy: Value(strategy),
      activeCount: Value(activeCount),
      toleranceMs: Value(toleranceMs),
      tolerancePct: Value(tolerancePct),
      minStayS: Value(minStayS),
      intervalS: Value(intervalS),
      jitterWeight: Value(jitterWeight),
      maxSwitches: Value(maxSwitches),
      stickyTtlS: Value(stickyTtlS),
      hasSubset: Value(hasSubset),
      country: Value(country),
      position: Value(position),
    );
  }

  factory AutoMode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AutoMode(
      id: serializer.fromJson<String>(json['id']),
      subscriptionId: serializer.fromJson<String?>(json['subscriptionId']),
      name: serializer.fromJson<String>(json['name']),
      builtin: serializer.fromJson<bool>(json['builtin']),
      chosen: serializer.fromJson<bool>(json['chosen']),
      strategy: serializer.fromJson<String>(json['strategy']),
      activeCount: serializer.fromJson<int>(json['activeCount']),
      toleranceMs: serializer.fromJson<int>(json['toleranceMs']),
      tolerancePct: serializer.fromJson<int>(json['tolerancePct']),
      minStayS: serializer.fromJson<int>(json['minStayS']),
      intervalS: serializer.fromJson<int>(json['intervalS']),
      jitterWeight: serializer.fromJson<int>(json['jitterWeight']),
      maxSwitches: serializer.fromJson<int>(json['maxSwitches']),
      stickyTtlS: serializer.fromJson<int>(json['stickyTtlS']),
      hasSubset: serializer.fromJson<bool>(json['hasSubset']),
      country: serializer.fromJson<String>(json['country']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subscriptionId': serializer.toJson<String?>(subscriptionId),
      'name': serializer.toJson<String>(name),
      'builtin': serializer.toJson<bool>(builtin),
      'chosen': serializer.toJson<bool>(chosen),
      'strategy': serializer.toJson<String>(strategy),
      'activeCount': serializer.toJson<int>(activeCount),
      'toleranceMs': serializer.toJson<int>(toleranceMs),
      'tolerancePct': serializer.toJson<int>(tolerancePct),
      'minStayS': serializer.toJson<int>(minStayS),
      'intervalS': serializer.toJson<int>(intervalS),
      'jitterWeight': serializer.toJson<int>(jitterWeight),
      'maxSwitches': serializer.toJson<int>(maxSwitches),
      'stickyTtlS': serializer.toJson<int>(stickyTtlS),
      'hasSubset': serializer.toJson<bool>(hasSubset),
      'country': serializer.toJson<String>(country),
      'position': serializer.toJson<int>(position),
    };
  }

  AutoMode copyWith({
    String? id,
    Value<String?> subscriptionId = const Value.absent(),
    String? name,
    bool? builtin,
    bool? chosen,
    String? strategy,
    int? activeCount,
    int? toleranceMs,
    int? tolerancePct,
    int? minStayS,
    int? intervalS,
    int? jitterWeight,
    int? maxSwitches,
    int? stickyTtlS,
    bool? hasSubset,
    String? country,
    int? position,
  }) => AutoMode(
    id: id ?? this.id,
    subscriptionId: subscriptionId.present
        ? subscriptionId.value
        : this.subscriptionId,
    name: name ?? this.name,
    builtin: builtin ?? this.builtin,
    chosen: chosen ?? this.chosen,
    strategy: strategy ?? this.strategy,
    activeCount: activeCount ?? this.activeCount,
    toleranceMs: toleranceMs ?? this.toleranceMs,
    tolerancePct: tolerancePct ?? this.tolerancePct,
    minStayS: minStayS ?? this.minStayS,
    intervalS: intervalS ?? this.intervalS,
    jitterWeight: jitterWeight ?? this.jitterWeight,
    maxSwitches: maxSwitches ?? this.maxSwitches,
    stickyTtlS: stickyTtlS ?? this.stickyTtlS,
    hasSubset: hasSubset ?? this.hasSubset,
    country: country ?? this.country,
    position: position ?? this.position,
  );
  AutoMode copyWithCompanion(AutoModesCompanion data) {
    return AutoMode(
      id: data.id.present ? data.id.value : this.id,
      subscriptionId: data.subscriptionId.present
          ? data.subscriptionId.value
          : this.subscriptionId,
      name: data.name.present ? data.name.value : this.name,
      builtin: data.builtin.present ? data.builtin.value : this.builtin,
      chosen: data.chosen.present ? data.chosen.value : this.chosen,
      strategy: data.strategy.present ? data.strategy.value : this.strategy,
      activeCount: data.activeCount.present
          ? data.activeCount.value
          : this.activeCount,
      toleranceMs: data.toleranceMs.present
          ? data.toleranceMs.value
          : this.toleranceMs,
      tolerancePct: data.tolerancePct.present
          ? data.tolerancePct.value
          : this.tolerancePct,
      minStayS: data.minStayS.present ? data.minStayS.value : this.minStayS,
      intervalS: data.intervalS.present ? data.intervalS.value : this.intervalS,
      jitterWeight: data.jitterWeight.present
          ? data.jitterWeight.value
          : this.jitterWeight,
      maxSwitches: data.maxSwitches.present
          ? data.maxSwitches.value
          : this.maxSwitches,
      stickyTtlS: data.stickyTtlS.present
          ? data.stickyTtlS.value
          : this.stickyTtlS,
      hasSubset: data.hasSubset.present ? data.hasSubset.value : this.hasSubset,
      country: data.country.present ? data.country.value : this.country,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AutoMode(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('name: $name, ')
          ..write('builtin: $builtin, ')
          ..write('chosen: $chosen, ')
          ..write('strategy: $strategy, ')
          ..write('activeCount: $activeCount, ')
          ..write('toleranceMs: $toleranceMs, ')
          ..write('tolerancePct: $tolerancePct, ')
          ..write('minStayS: $minStayS, ')
          ..write('intervalS: $intervalS, ')
          ..write('jitterWeight: $jitterWeight, ')
          ..write('maxSwitches: $maxSwitches, ')
          ..write('stickyTtlS: $stickyTtlS, ')
          ..write('hasSubset: $hasSubset, ')
          ..write('country: $country, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subscriptionId,
    name,
    builtin,
    chosen,
    strategy,
    activeCount,
    toleranceMs,
    tolerancePct,
    minStayS,
    intervalS,
    jitterWeight,
    maxSwitches,
    stickyTtlS,
    hasSubset,
    country,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AutoMode &&
          other.id == this.id &&
          other.subscriptionId == this.subscriptionId &&
          other.name == this.name &&
          other.builtin == this.builtin &&
          other.chosen == this.chosen &&
          other.strategy == this.strategy &&
          other.activeCount == this.activeCount &&
          other.toleranceMs == this.toleranceMs &&
          other.tolerancePct == this.tolerancePct &&
          other.minStayS == this.minStayS &&
          other.intervalS == this.intervalS &&
          other.jitterWeight == this.jitterWeight &&
          other.maxSwitches == this.maxSwitches &&
          other.stickyTtlS == this.stickyTtlS &&
          other.hasSubset == this.hasSubset &&
          other.country == this.country &&
          other.position == this.position);
}

class AutoModesCompanion extends UpdateCompanion<AutoMode> {
  final Value<String> id;
  final Value<String?> subscriptionId;
  final Value<String> name;
  final Value<bool> builtin;
  final Value<bool> chosen;
  final Value<String> strategy;
  final Value<int> activeCount;
  final Value<int> toleranceMs;
  final Value<int> tolerancePct;
  final Value<int> minStayS;
  final Value<int> intervalS;
  final Value<int> jitterWeight;
  final Value<int> maxSwitches;
  final Value<int> stickyTtlS;
  final Value<bool> hasSubset;
  final Value<String> country;
  final Value<int> position;
  final Value<int> rowid;
  const AutoModesCompanion({
    this.id = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.name = const Value.absent(),
    this.builtin = const Value.absent(),
    this.chosen = const Value.absent(),
    this.strategy = const Value.absent(),
    this.activeCount = const Value.absent(),
    this.toleranceMs = const Value.absent(),
    this.tolerancePct = const Value.absent(),
    this.minStayS = const Value.absent(),
    this.intervalS = const Value.absent(),
    this.jitterWeight = const Value.absent(),
    this.maxSwitches = const Value.absent(),
    this.stickyTtlS = const Value.absent(),
    this.hasSubset = const Value.absent(),
    this.country = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AutoModesCompanion.insert({
    required String id,
    this.subscriptionId = const Value.absent(),
    required String name,
    this.builtin = const Value.absent(),
    this.chosen = const Value.absent(),
    required String strategy,
    this.activeCount = const Value.absent(),
    this.toleranceMs = const Value.absent(),
    this.tolerancePct = const Value.absent(),
    this.minStayS = const Value.absent(),
    this.intervalS = const Value.absent(),
    this.jitterWeight = const Value.absent(),
    this.maxSwitches = const Value.absent(),
    this.stickyTtlS = const Value.absent(),
    this.hasSubset = const Value.absent(),
    this.country = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       strategy = Value(strategy),
       position = Value(position);
  static Insertable<AutoMode> custom({
    Expression<String>? id,
    Expression<String>? subscriptionId,
    Expression<String>? name,
    Expression<bool>? builtin,
    Expression<bool>? chosen,
    Expression<String>? strategy,
    Expression<int>? activeCount,
    Expression<int>? toleranceMs,
    Expression<int>? tolerancePct,
    Expression<int>? minStayS,
    Expression<int>? intervalS,
    Expression<int>? jitterWeight,
    Expression<int>? maxSwitches,
    Expression<int>? stickyTtlS,
    Expression<bool>? hasSubset,
    Expression<String>? country,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (name != null) 'name': name,
      if (builtin != null) 'builtin': builtin,
      if (chosen != null) 'chosen': chosen,
      if (strategy != null) 'strategy': strategy,
      if (activeCount != null) 'active_count': activeCount,
      if (toleranceMs != null) 'tolerance_ms': toleranceMs,
      if (tolerancePct != null) 'tolerance_pct': tolerancePct,
      if (minStayS != null) 'min_stay_s': minStayS,
      if (intervalS != null) 'interval_s': intervalS,
      if (jitterWeight != null) 'jitter_weight': jitterWeight,
      if (maxSwitches != null) 'max_switches': maxSwitches,
      if (stickyTtlS != null) 'sticky_ttl_s': stickyTtlS,
      if (hasSubset != null) 'has_subset': hasSubset,
      if (country != null) 'country': country,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AutoModesCompanion copyWith({
    Value<String>? id,
    Value<String?>? subscriptionId,
    Value<String>? name,
    Value<bool>? builtin,
    Value<bool>? chosen,
    Value<String>? strategy,
    Value<int>? activeCount,
    Value<int>? toleranceMs,
    Value<int>? tolerancePct,
    Value<int>? minStayS,
    Value<int>? intervalS,
    Value<int>? jitterWeight,
    Value<int>? maxSwitches,
    Value<int>? stickyTtlS,
    Value<bool>? hasSubset,
    Value<String>? country,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return AutoModesCompanion(
      id: id ?? this.id,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      name: name ?? this.name,
      builtin: builtin ?? this.builtin,
      chosen: chosen ?? this.chosen,
      strategy: strategy ?? this.strategy,
      activeCount: activeCount ?? this.activeCount,
      toleranceMs: toleranceMs ?? this.toleranceMs,
      tolerancePct: tolerancePct ?? this.tolerancePct,
      minStayS: minStayS ?? this.minStayS,
      intervalS: intervalS ?? this.intervalS,
      jitterWeight: jitterWeight ?? this.jitterWeight,
      maxSwitches: maxSwitches ?? this.maxSwitches,
      stickyTtlS: stickyTtlS ?? this.stickyTtlS,
      hasSubset: hasSubset ?? this.hasSubset,
      country: country ?? this.country,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<String>(subscriptionId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (builtin.present) {
      map['builtin'] = Variable<bool>(builtin.value);
    }
    if (chosen.present) {
      map['chosen'] = Variable<bool>(chosen.value);
    }
    if (strategy.present) {
      map['strategy'] = Variable<String>(strategy.value);
    }
    if (activeCount.present) {
      map['active_count'] = Variable<int>(activeCount.value);
    }
    if (toleranceMs.present) {
      map['tolerance_ms'] = Variable<int>(toleranceMs.value);
    }
    if (tolerancePct.present) {
      map['tolerance_pct'] = Variable<int>(tolerancePct.value);
    }
    if (minStayS.present) {
      map['min_stay_s'] = Variable<int>(minStayS.value);
    }
    if (intervalS.present) {
      map['interval_s'] = Variable<int>(intervalS.value);
    }
    if (jitterWeight.present) {
      map['jitter_weight'] = Variable<int>(jitterWeight.value);
    }
    if (maxSwitches.present) {
      map['max_switches'] = Variable<int>(maxSwitches.value);
    }
    if (stickyTtlS.present) {
      map['sticky_ttl_s'] = Variable<int>(stickyTtlS.value);
    }
    if (hasSubset.present) {
      map['has_subset'] = Variable<bool>(hasSubset.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AutoModesCompanion(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('name: $name, ')
          ..write('builtin: $builtin, ')
          ..write('chosen: $chosen, ')
          ..write('strategy: $strategy, ')
          ..write('activeCount: $activeCount, ')
          ..write('toleranceMs: $toleranceMs, ')
          ..write('tolerancePct: $tolerancePct, ')
          ..write('minStayS: $minStayS, ')
          ..write('intervalS: $intervalS, ')
          ..write('jitterWeight: $jitterWeight, ')
          ..write('maxSwitches: $maxSwitches, ')
          ..write('stickyTtlS: $stickyTtlS, ')
          ..write('hasSubset: $hasSubset, ')
          ..write('country: $country, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AutoModeServersTable extends AutoModeServers
    with TableInfo<$AutoModeServersTable, AutoModeServer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AutoModeServersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _modeIdMeta = const VerificationMeta('modeId');
  @override
  late final GeneratedColumn<String> modeId = GeneratedColumn<String>(
    'mode_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES auto_modes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES servers (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [modeId, serverId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'auto_mode_servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<AutoModeServer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mode_id')) {
      context.handle(
        _modeIdMeta,
        modeId.isAcceptableOrUnknown(data['mode_id']!, _modeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modeIdMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {modeId, serverId};
  @override
  AutoModeServer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AutoModeServer(
      modeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode_id'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
    );
  }

  @override
  $AutoModeServersTable createAlias(String alias) {
    return $AutoModeServersTable(attachedDatabase, alias);
  }
}

class AutoModeServer extends DataClass implements Insertable<AutoModeServer> {
  final String modeId;
  final String serverId;
  const AutoModeServer({required this.modeId, required this.serverId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mode_id'] = Variable<String>(modeId);
    map['server_id'] = Variable<String>(serverId);
    return map;
  }

  AutoModeServersCompanion toCompanion(bool nullToAbsent) {
    return AutoModeServersCompanion(
      modeId: Value(modeId),
      serverId: Value(serverId),
    );
  }

  factory AutoModeServer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AutoModeServer(
      modeId: serializer.fromJson<String>(json['modeId']),
      serverId: serializer.fromJson<String>(json['serverId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'modeId': serializer.toJson<String>(modeId),
      'serverId': serializer.toJson<String>(serverId),
    };
  }

  AutoModeServer copyWith({String? modeId, String? serverId}) => AutoModeServer(
    modeId: modeId ?? this.modeId,
    serverId: serverId ?? this.serverId,
  );
  AutoModeServer copyWithCompanion(AutoModeServersCompanion data) {
    return AutoModeServer(
      modeId: data.modeId.present ? data.modeId.value : this.modeId,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AutoModeServer(')
          ..write('modeId: $modeId, ')
          ..write('serverId: $serverId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(modeId, serverId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AutoModeServer &&
          other.modeId == this.modeId &&
          other.serverId == this.serverId);
}

class AutoModeServersCompanion extends UpdateCompanion<AutoModeServer> {
  final Value<String> modeId;
  final Value<String> serverId;
  final Value<int> rowid;
  const AutoModeServersCompanion({
    this.modeId = const Value.absent(),
    this.serverId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AutoModeServersCompanion.insert({
    required String modeId,
    required String serverId,
    this.rowid = const Value.absent(),
  }) : modeId = Value(modeId),
       serverId = Value(serverId);
  static Insertable<AutoModeServer> custom({
    Expression<String>? modeId,
    Expression<String>? serverId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (modeId != null) 'mode_id': modeId,
      if (serverId != null) 'server_id': serverId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AutoModeServersCompanion copyWith({
    Value<String>? modeId,
    Value<String>? serverId,
    Value<int>? rowid,
  }) {
    return AutoModeServersCompanion(
      modeId: modeId ?? this.modeId,
      serverId: serverId ?? this.serverId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (modeId.present) {
      map['mode_id'] = Variable<String>(modeId.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AutoModeServersCompanion(')
          ..write('modeId: $modeId, ')
          ..write('serverId: $serverId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TestRunsTable extends TestRuns with TableInfo<$TestRunsTable, TestRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TestRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, at, result];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'test_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TestRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, at};
  @override
  TestRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TestRun(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
    );
  }

  @override
  $TestRunsTable createAlias(String alias) {
    return $TestRunsTable(attachedDatabase, alias);
  }
}

class TestRun extends DataClass implements Insertable<TestRun> {
  /// speed_test | leak_test
  final String kind;

  /// When it finished, in milliseconds.
  final int at;
  final String result;
  const TestRun({required this.kind, required this.at, required this.result});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['at'] = Variable<int>(at);
    map['result'] = Variable<String>(result);
    return map;
  }

  TestRunsCompanion toCompanion(bool nullToAbsent) {
    return TestRunsCompanion(
      kind: Value(kind),
      at: Value(at),
      result: Value(result),
    );
  }

  factory TestRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TestRun(
      kind: serializer.fromJson<String>(json['kind']),
      at: serializer.fromJson<int>(json['at']),
      result: serializer.fromJson<String>(json['result']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'at': serializer.toJson<int>(at),
      'result': serializer.toJson<String>(result),
    };
  }

  TestRun copyWith({String? kind, int? at, String? result}) => TestRun(
    kind: kind ?? this.kind,
    at: at ?? this.at,
    result: result ?? this.result,
  );
  TestRun copyWithCompanion(TestRunsCompanion data) {
    return TestRun(
      kind: data.kind.present ? data.kind.value : this.kind,
      at: data.at.present ? data.at.value : this.at,
      result: data.result.present ? data.result.value : this.result,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TestRun(')
          ..write('kind: $kind, ')
          ..write('at: $at, ')
          ..write('result: $result')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, at, result);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TestRun &&
          other.kind == this.kind &&
          other.at == this.at &&
          other.result == this.result);
}

class TestRunsCompanion extends UpdateCompanion<TestRun> {
  final Value<String> kind;
  final Value<int> at;
  final Value<String> result;
  final Value<int> rowid;
  const TestRunsCompanion({
    this.kind = const Value.absent(),
    this.at = const Value.absent(),
    this.result = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TestRunsCompanion.insert({
    required String kind,
    required int at,
    required String result,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       at = Value(at),
       result = Value(result);
  static Insertable<TestRun> custom({
    Expression<String>? kind,
    Expression<int>? at,
    Expression<String>? result,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (at != null) 'at': at,
      if (result != null) 'result': result,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TestRunsCompanion copyWith({
    Value<String>? kind,
    Value<int>? at,
    Value<String>? result,
    Value<int>? rowid,
  }) {
    return TestRunsCompanion(
      kind: kind ?? this.kind,
      at: at ?? this.at,
      result: result ?? this.result,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TestRunsCompanion(')
          ..write('kind: $kind, ')
          ..write('at: $at, ')
          ..write('result: $result, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsageRowsTable extends UsageRows
    with TableInfo<$UsageRowsTable, UsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appMeta = const VerificationMeta('app');
  @override
  late final GeneratedColumn<String> app = GeneratedColumn<String>(
    'app',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteMeta = const VerificationMeta('site');
  @override
  late final GeneratedColumn<String> site = GeneratedColumn<String>(
    'site',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverMeta = const VerificationMeta('server');
  @override
  late final GeneratedColumn<String> server = GeneratedColumn<String>(
    'server',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upMeta = const VerificationMeta('up');
  @override
  late final GeneratedColumn<int> up = GeneratedColumn<int>(
    'up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downMeta = const VerificationMeta('down');
  @override
  late final GeneratedColumn<int> down = GeneratedColumn<int>(
    'down',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [slot, app, site, server, up, down];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('app')) {
      context.handle(
        _appMeta,
        app.isAcceptableOrUnknown(data['app']!, _appMeta),
      );
    } else if (isInserting) {
      context.missing(_appMeta);
    }
    if (data.containsKey('site')) {
      context.handle(
        _siteMeta,
        site.isAcceptableOrUnknown(data['site']!, _siteMeta),
      );
    } else if (isInserting) {
      context.missing(_siteMeta);
    }
    if (data.containsKey('server')) {
      context.handle(
        _serverMeta,
        server.isAcceptableOrUnknown(data['server']!, _serverMeta),
      );
    } else if (isInserting) {
      context.missing(_serverMeta);
    }
    if (data.containsKey('up')) {
      context.handle(_upMeta, up.isAcceptableOrUnknown(data['up']!, _upMeta));
    } else if (isInserting) {
      context.missing(_upMeta);
    }
    if (data.containsKey('down')) {
      context.handle(
        _downMeta,
        down.isAcceptableOrUnknown(data['down']!, _downMeta),
      );
    } else if (isInserting) {
      context.missing(_downMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {slot, app, site, server};
  @override
  UsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageRow(
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      app: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app'],
      )!,
      site: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site'],
      )!,
      server: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server'],
      )!,
      up: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}up'],
      )!,
      down: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}down'],
      )!,
    );
  }

  @override
  $UsageRowsTable createAlias(String alias) {
    return $UsageRowsTable(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
}

class UsageRow extends DataClass implements Insertable<UsageRow> {
  /// Seconds since 1970 divided by 1800.
  final int slot;

  /// The bundle's path on macOS, the package on Android; empty when unknown.
  final String app;

  /// The main domain; empty when only the address was known, `*` for sites the service folded together.
  final String site;

  /// A server's id, or `:direct` or `:auto` (no server's id has a colon).
  final String server;
  final int up;
  final int down;
  const UsageRow({
    required this.slot,
    required this.app,
    required this.site,
    required this.server,
    required this.up,
    required this.down,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['slot'] = Variable<int>(slot);
    map['app'] = Variable<String>(app);
    map['site'] = Variable<String>(site);
    map['server'] = Variable<String>(server);
    map['up'] = Variable<int>(up);
    map['down'] = Variable<int>(down);
    return map;
  }

  UsageRowsCompanion toCompanion(bool nullToAbsent) {
    return UsageRowsCompanion(
      slot: Value(slot),
      app: Value(app),
      site: Value(site),
      server: Value(server),
      up: Value(up),
      down: Value(down),
    );
  }

  factory UsageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageRow(
      slot: serializer.fromJson<int>(json['slot']),
      app: serializer.fromJson<String>(json['app']),
      site: serializer.fromJson<String>(json['site']),
      server: serializer.fromJson<String>(json['server']),
      up: serializer.fromJson<int>(json['up']),
      down: serializer.fromJson<int>(json['down']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'slot': serializer.toJson<int>(slot),
      'app': serializer.toJson<String>(app),
      'site': serializer.toJson<String>(site),
      'server': serializer.toJson<String>(server),
      'up': serializer.toJson<int>(up),
      'down': serializer.toJson<int>(down),
    };
  }

  UsageRow copyWith({
    int? slot,
    String? app,
    String? site,
    String? server,
    int? up,
    int? down,
  }) => UsageRow(
    slot: slot ?? this.slot,
    app: app ?? this.app,
    site: site ?? this.site,
    server: server ?? this.server,
    up: up ?? this.up,
    down: down ?? this.down,
  );
  UsageRow copyWithCompanion(UsageRowsCompanion data) {
    return UsageRow(
      slot: data.slot.present ? data.slot.value : this.slot,
      app: data.app.present ? data.app.value : this.app,
      site: data.site.present ? data.site.value : this.site,
      server: data.server.present ? data.server.value : this.server,
      up: data.up.present ? data.up.value : this.up,
      down: data.down.present ? data.down.value : this.down,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageRow(')
          ..write('slot: $slot, ')
          ..write('app: $app, ')
          ..write('site: $site, ')
          ..write('server: $server, ')
          ..write('up: $up, ')
          ..write('down: $down')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(slot, app, site, server, up, down);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageRow &&
          other.slot == this.slot &&
          other.app == this.app &&
          other.site == this.site &&
          other.server == this.server &&
          other.up == this.up &&
          other.down == this.down);
}

class UsageRowsCompanion extends UpdateCompanion<UsageRow> {
  final Value<int> slot;
  final Value<String> app;
  final Value<String> site;
  final Value<String> server;
  final Value<int> up;
  final Value<int> down;
  const UsageRowsCompanion({
    this.slot = const Value.absent(),
    this.app = const Value.absent(),
    this.site = const Value.absent(),
    this.server = const Value.absent(),
    this.up = const Value.absent(),
    this.down = const Value.absent(),
  });
  UsageRowsCompanion.insert({
    required int slot,
    required String app,
    required String site,
    required String server,
    required int up,
    required int down,
  }) : slot = Value(slot),
       app = Value(app),
       site = Value(site),
       server = Value(server),
       up = Value(up),
       down = Value(down);
  static Insertable<UsageRow> custom({
    Expression<int>? slot,
    Expression<String>? app,
    Expression<String>? site,
    Expression<String>? server,
    Expression<int>? up,
    Expression<int>? down,
  }) {
    return RawValuesInsertable({
      if (slot != null) 'slot': slot,
      if (app != null) 'app': app,
      if (site != null) 'site': site,
      if (server != null) 'server': server,
      if (up != null) 'up': up,
      if (down != null) 'down': down,
    });
  }

  UsageRowsCompanion copyWith({
    Value<int>? slot,
    Value<String>? app,
    Value<String>? site,
    Value<String>? server,
    Value<int>? up,
    Value<int>? down,
  }) {
    return UsageRowsCompanion(
      slot: slot ?? this.slot,
      app: app ?? this.app,
      site: site ?? this.site,
      server: server ?? this.server,
      up: up ?? this.up,
      down: down ?? this.down,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (app.present) {
      map['app'] = Variable<String>(app.value);
    }
    if (site.present) {
      map['site'] = Variable<String>(site.value);
    }
    if (server.present) {
      map['server'] = Variable<String>(server.value);
    }
    if (up.present) {
      map['up'] = Variable<int>(up.value);
    }
    if (down.present) {
      map['down'] = Variable<int>(down.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageRowsCompanion(')
          ..write('slot: $slot, ')
          ..write('app: $app, ')
          ..write('site: $site, ')
          ..write('server: $server, ')
          ..write('up: $up, ')
          ..write('down: $down')
          ..write(')'))
        .toString();
  }
}

class $ThreatRowsTable extends ThreatRows
    with TableInfo<$ThreatRowsTable, ThreatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThreatRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appMeta = const VerificationMeta('app');
  @override
  late final GeneratedColumn<String> app = GeneratedColumn<String>(
    'app',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteMeta = const VerificationMeta('site');
  @override
  late final GeneratedColumn<String> site = GeneratedColumn<String>(
    'site',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _networkMeta = const VerificationMeta(
    'network',
  );
  @override
  late final GeneratedColumn<String> network = GeneratedColumn<String>(
    'network',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _protocolMeta = const VerificationMeta(
    'protocol',
  );
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
    'protocol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstMeta = const VerificationMeta('first');
  @override
  late final GeneratedColumn<int> first = GeneratedColumn<int>(
    'first',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastMeta = const VerificationMeta('last');
  @override
  late final GeneratedColumn<int> last = GeneratedColumn<int>(
    'last',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toldMeta = const VerificationMeta('told');
  @override
  late final GeneratedColumn<int> told = GeneratedColumn<int>(
    'told',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    app,
    site,
    port,
    network,
    protocol,
    address,
    attempts,
    first,
    last,
    told,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'threat_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThreatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('app')) {
      context.handle(
        _appMeta,
        app.isAcceptableOrUnknown(data['app']!, _appMeta),
      );
    } else if (isInserting) {
      context.missing(_appMeta);
    }
    if (data.containsKey('site')) {
      context.handle(
        _siteMeta,
        site.isAcceptableOrUnknown(data['site']!, _siteMeta),
      );
    } else if (isInserting) {
      context.missing(_siteMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    } else if (isInserting) {
      context.missing(_portMeta);
    }
    if (data.containsKey('network')) {
      context.handle(
        _networkMeta,
        network.isAcceptableOrUnknown(data['network']!, _networkMeta),
      );
    }
    if (data.containsKey('protocol')) {
      context.handle(
        _protocolMeta,
        protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptsMeta);
    }
    if (data.containsKey('first')) {
      context.handle(
        _firstMeta,
        first.isAcceptableOrUnknown(data['first']!, _firstMeta),
      );
    } else if (isInserting) {
      context.missing(_firstMeta);
    }
    if (data.containsKey('last')) {
      context.handle(
        _lastMeta,
        last.isAcceptableOrUnknown(data['last']!, _lastMeta),
      );
    } else if (isInserting) {
      context.missing(_lastMeta);
    }
    if (data.containsKey('told')) {
      context.handle(
        _toldMeta,
        told.isAcceptableOrUnknown(data['told']!, _toldMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ThreatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThreatRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      app: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app'],
      )!,
      site: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site'],
      )!,
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      )!,
      network: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}network'],
      )!,
      protocol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      first: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first'],
      )!,
      last: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last'],
      )!,
      told: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}told'],
      )!,
    );
  }

  @override
  $ThreatRowsTable createAlias(String alias) {
    return $ThreatRowsTable(attachedDatabase, alias);
  }
}

class ThreatRow extends DataClass implements Insertable<ThreatRow> {
  /// The service's, new for every run of its engine.
  final String id;

  /// The program's path, the package on Android; empty when unknown.
  final String app;

  /// The name asked for, or the address when only that is known.
  final String site;
  final int port;

  /// tcp, udp or icmp (a ping), and what the traffic was read as (tls, http, quic, ...), empty when it was not.
  final String network;
  final String protocol;

  /// Empty when only the name is known.
  final String address;
  final int attempts;

  /// In milliseconds since 1970, as is [last].
  final int first;
  final int last;

  /// When the person was told of it; 0: not.
  final int told;
  const ThreatRow({
    required this.id,
    required this.app,
    required this.site,
    required this.port,
    required this.network,
    required this.protocol,
    required this.address,
    required this.attempts,
    required this.first,
    required this.last,
    required this.told,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['app'] = Variable<String>(app);
    map['site'] = Variable<String>(site);
    map['port'] = Variable<int>(port);
    map['network'] = Variable<String>(network);
    map['protocol'] = Variable<String>(protocol);
    map['address'] = Variable<String>(address);
    map['attempts'] = Variable<int>(attempts);
    map['first'] = Variable<int>(first);
    map['last'] = Variable<int>(last);
    map['told'] = Variable<int>(told);
    return map;
  }

  ThreatRowsCompanion toCompanion(bool nullToAbsent) {
    return ThreatRowsCompanion(
      id: Value(id),
      app: Value(app),
      site: Value(site),
      port: Value(port),
      network: Value(network),
      protocol: Value(protocol),
      address: Value(address),
      attempts: Value(attempts),
      first: Value(first),
      last: Value(last),
      told: Value(told),
    );
  }

  factory ThreatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThreatRow(
      id: serializer.fromJson<String>(json['id']),
      app: serializer.fromJson<String>(json['app']),
      site: serializer.fromJson<String>(json['site']),
      port: serializer.fromJson<int>(json['port']),
      network: serializer.fromJson<String>(json['network']),
      protocol: serializer.fromJson<String>(json['protocol']),
      address: serializer.fromJson<String>(json['address']),
      attempts: serializer.fromJson<int>(json['attempts']),
      first: serializer.fromJson<int>(json['first']),
      last: serializer.fromJson<int>(json['last']),
      told: serializer.fromJson<int>(json['told']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'app': serializer.toJson<String>(app),
      'site': serializer.toJson<String>(site),
      'port': serializer.toJson<int>(port),
      'network': serializer.toJson<String>(network),
      'protocol': serializer.toJson<String>(protocol),
      'address': serializer.toJson<String>(address),
      'attempts': serializer.toJson<int>(attempts),
      'first': serializer.toJson<int>(first),
      'last': serializer.toJson<int>(last),
      'told': serializer.toJson<int>(told),
    };
  }

  ThreatRow copyWith({
    String? id,
    String? app,
    String? site,
    int? port,
    String? network,
    String? protocol,
    String? address,
    int? attempts,
    int? first,
    int? last,
    int? told,
  }) => ThreatRow(
    id: id ?? this.id,
    app: app ?? this.app,
    site: site ?? this.site,
    port: port ?? this.port,
    network: network ?? this.network,
    protocol: protocol ?? this.protocol,
    address: address ?? this.address,
    attempts: attempts ?? this.attempts,
    first: first ?? this.first,
    last: last ?? this.last,
    told: told ?? this.told,
  );
  ThreatRow copyWithCompanion(ThreatRowsCompanion data) {
    return ThreatRow(
      id: data.id.present ? data.id.value : this.id,
      app: data.app.present ? data.app.value : this.app,
      site: data.site.present ? data.site.value : this.site,
      port: data.port.present ? data.port.value : this.port,
      network: data.network.present ? data.network.value : this.network,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      address: data.address.present ? data.address.value : this.address,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      first: data.first.present ? data.first.value : this.first,
      last: data.last.present ? data.last.value : this.last,
      told: data.told.present ? data.told.value : this.told,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThreatRow(')
          ..write('id: $id, ')
          ..write('app: $app, ')
          ..write('site: $site, ')
          ..write('port: $port, ')
          ..write('network: $network, ')
          ..write('protocol: $protocol, ')
          ..write('address: $address, ')
          ..write('attempts: $attempts, ')
          ..write('first: $first, ')
          ..write('last: $last, ')
          ..write('told: $told')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    app,
    site,
    port,
    network,
    protocol,
    address,
    attempts,
    first,
    last,
    told,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThreatRow &&
          other.id == this.id &&
          other.app == this.app &&
          other.site == this.site &&
          other.port == this.port &&
          other.network == this.network &&
          other.protocol == this.protocol &&
          other.address == this.address &&
          other.attempts == this.attempts &&
          other.first == this.first &&
          other.last == this.last &&
          other.told == this.told);
}

class ThreatRowsCompanion extends UpdateCompanion<ThreatRow> {
  final Value<String> id;
  final Value<String> app;
  final Value<String> site;
  final Value<int> port;
  final Value<String> network;
  final Value<String> protocol;
  final Value<String> address;
  final Value<int> attempts;
  final Value<int> first;
  final Value<int> last;
  final Value<int> told;
  final Value<int> rowid;
  const ThreatRowsCompanion({
    this.id = const Value.absent(),
    this.app = const Value.absent(),
    this.site = const Value.absent(),
    this.port = const Value.absent(),
    this.network = const Value.absent(),
    this.protocol = const Value.absent(),
    this.address = const Value.absent(),
    this.attempts = const Value.absent(),
    this.first = const Value.absent(),
    this.last = const Value.absent(),
    this.told = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ThreatRowsCompanion.insert({
    required String id,
    required String app,
    required String site,
    required int port,
    this.network = const Value.absent(),
    this.protocol = const Value.absent(),
    this.address = const Value.absent(),
    required int attempts,
    required int first,
    required int last,
    this.told = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       app = Value(app),
       site = Value(site),
       port = Value(port),
       attempts = Value(attempts),
       first = Value(first),
       last = Value(last);
  static Insertable<ThreatRow> custom({
    Expression<String>? id,
    Expression<String>? app,
    Expression<String>? site,
    Expression<int>? port,
    Expression<String>? network,
    Expression<String>? protocol,
    Expression<String>? address,
    Expression<int>? attempts,
    Expression<int>? first,
    Expression<int>? last,
    Expression<int>? told,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (app != null) 'app': app,
      if (site != null) 'site': site,
      if (port != null) 'port': port,
      if (network != null) 'network': network,
      if (protocol != null) 'protocol': protocol,
      if (address != null) 'address': address,
      if (attempts != null) 'attempts': attempts,
      if (first != null) 'first': first,
      if (last != null) 'last': last,
      if (told != null) 'told': told,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ThreatRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? app,
    Value<String>? site,
    Value<int>? port,
    Value<String>? network,
    Value<String>? protocol,
    Value<String>? address,
    Value<int>? attempts,
    Value<int>? first,
    Value<int>? last,
    Value<int>? told,
    Value<int>? rowid,
  }) {
    return ThreatRowsCompanion(
      id: id ?? this.id,
      app: app ?? this.app,
      site: site ?? this.site,
      port: port ?? this.port,
      network: network ?? this.network,
      protocol: protocol ?? this.protocol,
      address: address ?? this.address,
      attempts: attempts ?? this.attempts,
      first: first ?? this.first,
      last: last ?? this.last,
      told: told ?? this.told,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (app.present) {
      map['app'] = Variable<String>(app.value);
    }
    if (site.present) {
      map['site'] = Variable<String>(site.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (network.present) {
      map['network'] = Variable<String>(network.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (first.present) {
      map['first'] = Variable<int>(first.value);
    }
    if (last.present) {
      map['last'] = Variable<int>(last.value);
    }
    if (told.present) {
      map['told'] = Variable<int>(told.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThreatRowsCompanion(')
          ..write('id: $id, ')
          ..write('app: $app, ')
          ..write('site: $site, ')
          ..write('port: $port, ')
          ..write('network: $network, ')
          ..write('protocol: $protocol, ')
          ..write('address: $address, ')
          ..write('attempts: $attempts, ')
          ..write('first: $first, ')
          ..write('last: $last, ')
          ..write('told: $told, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $ServersTable servers = $ServersTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $RulesTable rules = $RulesTable(this);
  late final $TrafficBucketsTable trafficBuckets = $TrafficBucketsTable(this);
  late final $MetaTable meta = $MetaTable(this);
  late final $AutoModesTable autoModes = $AutoModesTable(this);
  late final $AutoModeServersTable autoModeServers = $AutoModeServersTable(
    this,
  );
  late final $TestRunsTable testRuns = $TestRunsTable(this);
  late final $UsageRowsTable usageRows = $UsageRowsTable(this);
  late final $ThreatRowsTable threatRows = $ThreatRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    subscriptions,
    servers,
    profiles,
    rules,
    trafficBuckets,
    meta,
    autoModes,
    autoModeServers,
    testRuns,
    usageRows,
    threatRows,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('profiles', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subscriptions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('auto_modes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'auto_modes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('auto_mode_servers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'servers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('auto_mode_servers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      required String id,
      required String name,
      Value<String> lastError,
      Value<DateTime?> updatedAt,
      Value<int?> usedBytes,
      Value<int?> totalBytes,
      Value<DateTime?> expiresAt,
      Value<String> userAgent,
      Value<int> maxServers,
      Value<String> includeFilter,
      Value<String> excludeFilter,
      Value<String> udpRelay,
      Value<String> allowInsecure,
      Value<String> tcpFastOpen,
      Value<String> webPageUrl,
      Value<String> supportUrl,
      Value<int> rowid,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> lastError,
      Value<DateTime?> updatedAt,
      Value<int?> usedBytes,
      Value<int?> totalBytes,
      Value<DateTime?> expiresAt,
      Value<String> userAgent,
      Value<int> maxServers,
      Value<String> includeFilter,
      Value<String> excludeFilter,
      Value<String> udpRelay,
      Value<String> allowInsecure,
      Value<String> tcpFastOpen,
      Value<String> webPageUrl,
      Value<String> supportUrl,
      Value<int> rowid,
    });

final class $$SubscriptionsTableReferences
    extends BaseReferences<_$AppDatabase, $SubscriptionsTable, Subscription> {
  $$SubscriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ServersTable, List<Server>> _serversRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.servers,
    aliasName: 'subscriptions__id__servers__subscription_id',
  );

  $$ServersTableProcessedTableManager get serversRefs {
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.subscriptionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_serversRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AutoModesTable, List<AutoMode>>
  _autoModesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.autoModes,
    aliasName: 'subscriptions__id__auto_modes__subscription_id',
  );

  $$AutoModesTableProcessedTableManager get autoModesRefs {
    final manager = $$AutoModesTableTableManager(
      $_db,
      $_db.autoModes,
    ).filter((f) => f.subscriptionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_autoModesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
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

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedBytes => $composableBuilder(
    column: $table.usedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxServers => $composableBuilder(
    column: $table.maxServers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get includeFilter => $composableBuilder(
    column: $table.includeFilter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excludeFilter => $composableBuilder(
    column: $table.excludeFilter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get udpRelay => $composableBuilder(
    column: $table.udpRelay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allowInsecure => $composableBuilder(
    column: $table.allowInsecure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tcpFastOpen => $composableBuilder(
    column: $table.tcpFastOpen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get webPageUrl => $composableBuilder(
    column: $table.webPageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supportUrl => $composableBuilder(
    column: $table.supportUrl,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> serversRefs(
    Expression<bool> Function($$ServersTableFilterComposer f) f,
  ) {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> autoModesRefs(
    Expression<bool> Function($$AutoModesTableFilterComposer f) f,
  ) {
    final $$AutoModesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.autoModes,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModesTableFilterComposer(
            $db: $db,
            $table: $db.autoModes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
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

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedBytes => $composableBuilder(
    column: $table.usedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userAgent => $composableBuilder(
    column: $table.userAgent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxServers => $composableBuilder(
    column: $table.maxServers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get includeFilter => $composableBuilder(
    column: $table.includeFilter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excludeFilter => $composableBuilder(
    column: $table.excludeFilter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get udpRelay => $composableBuilder(
    column: $table.udpRelay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allowInsecure => $composableBuilder(
    column: $table.allowInsecure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tcpFastOpen => $composableBuilder(
    column: $table.tcpFastOpen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get webPageUrl => $composableBuilder(
    column: $table.webPageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supportUrl => $composableBuilder(
    column: $table.supportUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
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

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get usedBytes =>
      $composableBuilder(column: $table.usedBytes, builder: (column) => column);

  GeneratedColumn<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get userAgent =>
      $composableBuilder(column: $table.userAgent, builder: (column) => column);

  GeneratedColumn<int> get maxServers => $composableBuilder(
    column: $table.maxServers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get includeFilter => $composableBuilder(
    column: $table.includeFilter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get excludeFilter => $composableBuilder(
    column: $table.excludeFilter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get udpRelay =>
      $composableBuilder(column: $table.udpRelay, builder: (column) => column);

  GeneratedColumn<String> get allowInsecure => $composableBuilder(
    column: $table.allowInsecure,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tcpFastOpen => $composableBuilder(
    column: $table.tcpFastOpen,
    builder: (column) => column,
  );

  GeneratedColumn<String> get webPageUrl => $composableBuilder(
    column: $table.webPageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supportUrl => $composableBuilder(
    column: $table.supportUrl,
    builder: (column) => column,
  );

  Expression<T> serversRefs<T extends Object>(
    Expression<T> Function($$ServersTableAnnotationComposer a) f,
  ) {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> autoModesRefs<T extends Object>(
    Expression<T> Function($$AutoModesTableAnnotationComposer a) f,
  ) {
    final $$AutoModesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.autoModes,
      getReferencedColumn: (t) => t.subscriptionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModesTableAnnotationComposer(
            $db: $db,
            $table: $db.autoModes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          Subscription,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (Subscription, $$SubscriptionsTableReferences),
          Subscription,
          PrefetchHooks Function({bool serversRefs, bool autoModesRefs})
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> lastError = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int?> usedBytes = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String> userAgent = const Value.absent(),
                Value<int> maxServers = const Value.absent(),
                Value<String> includeFilter = const Value.absent(),
                Value<String> excludeFilter = const Value.absent(),
                Value<String> udpRelay = const Value.absent(),
                Value<String> allowInsecure = const Value.absent(),
                Value<String> tcpFastOpen = const Value.absent(),
                Value<String> webPageUrl = const Value.absent(),
                Value<String> supportUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                name: name,
                lastError: lastError,
                updatedAt: updatedAt,
                usedBytes: usedBytes,
                totalBytes: totalBytes,
                expiresAt: expiresAt,
                userAgent: userAgent,
                maxServers: maxServers,
                includeFilter: includeFilter,
                excludeFilter: excludeFilter,
                udpRelay: udpRelay,
                allowInsecure: allowInsecure,
                tcpFastOpen: tcpFastOpen,
                webPageUrl: webPageUrl,
                supportUrl: supportUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> lastError = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int?> usedBytes = const Value.absent(),
                Value<int?> totalBytes = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<String> userAgent = const Value.absent(),
                Value<int> maxServers = const Value.absent(),
                Value<String> includeFilter = const Value.absent(),
                Value<String> excludeFilter = const Value.absent(),
                Value<String> udpRelay = const Value.absent(),
                Value<String> allowInsecure = const Value.absent(),
                Value<String> tcpFastOpen = const Value.absent(),
                Value<String> webPageUrl = const Value.absent(),
                Value<String> supportUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                id: id,
                name: name,
                lastError: lastError,
                updatedAt: updatedAt,
                usedBytes: usedBytes,
                totalBytes: totalBytes,
                expiresAt: expiresAt,
                userAgent: userAgent,
                maxServers: maxServers,
                includeFilter: includeFilter,
                excludeFilter: excludeFilter,
                udpRelay: udpRelay,
                allowInsecure: allowInsecure,
                tcpFastOpen: tcpFastOpen,
                webPageUrl: webPageUrl,
                supportUrl: supportUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionsTable, Subscription>(table),
                  $$SubscriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({serversRefs = false, autoModesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (serversRefs) db.servers,
                    if (autoModesRefs) db.autoModes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (serversRefs)
                        await $_getPrefetchedDataByColumns<
                          Subscription,
                          $SubscriptionsTable,
                          Server,
                          $ServersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SubscriptionsTableReferences
                              ._serversRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubscriptionsTableReferences(
                                db,
                                table,
                                p0,
                              ).serversRefs,
                          currentColumn: 'id',
                          referencedColumn: 'subscription_id',
                          typedResults: items,
                        ),
                      if (autoModesRefs)
                        await $_getPrefetchedDataByColumns<
                          Subscription,
                          $SubscriptionsTable,
                          AutoMode,
                          $AutoModesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SubscriptionsTableReferences
                              ._autoModesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SubscriptionsTableReferences(
                                db,
                                table,
                                p0,
                              ).autoModesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'subscription_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      Subscription,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (Subscription, $$SubscriptionsTableReferences),
      Subscription,
      PrefetchHooks Function({bool serversRefs, bool autoModesRefs})
    >;
typedef $$ServersTableCreateCompanionBuilder = ServersCompanion Function({
  required String id,
  required String name,
  required String protocol,
  required String options,
  Value<bool> needsAuth,
  Value<bool> keyEncrypted,
  Value<String?> subscriptionId,
  Value<String?> viaServerId,
  Value<String> remoteOverride,
  Value<String> country,
  Value<String> sourceHash,
  Value<String> warning,
  required int position,
  Value<int> rowid,
});
typedef $$ServersTableUpdateCompanionBuilder = ServersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> protocol,
  Value<String> options,
  Value<bool> needsAuth,
  Value<bool> keyEncrypted,
  Value<String?> subscriptionId,
  Value<String?> viaServerId,
  Value<String> remoteOverride,
  Value<String> country,
  Value<String> sourceHash,
  Value<String> warning,
  Value<int> position,
  Value<int> rowid,
});

final class $$ServersTableReferences
    extends BaseReferences<_$AppDatabase, $ServersTable, Server> {
  $$ServersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SubscriptionsTable _subscriptionIdTable(_$AppDatabase db) => db
      .subscriptions
      .createAlias('servers__subscription_id__subscriptions__id');

  $$SubscriptionsTableProcessedTableManager? get subscriptionId {
    final $_column = $_itemColumn<String>('subscription_id');
    if ($_column == null) return null;
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subscriptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProfilesTable, List<Profile>> _profilesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.profiles,
    aliasName: 'servers__id__profiles__final_server_id',
  );

  $$ProfilesTableProcessedTableManager get profilesRefs {
    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.finalServerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_profilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RulesTable, List<Rule>> _rulesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rules,
    aliasName: 'servers__id__rules__server_id',
  );

  $$RulesTableProcessedTableManager get rulesRefs {
    final manager = $$RulesTableTableManager(
      $_db,
      $_db.rules,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AutoModeServersTable, List<AutoModeServer>>
  _autoModeServersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.autoModeServers,
    aliasName: 'servers__id__auto_mode_servers__server_id',
  );

  $$AutoModeServersTableProcessedTableManager get autoModeServersRefs {
    final manager = $$AutoModeServersTableTableManager(
      $_db,
      $_db.autoModeServers,
    ).filter((f) => f.serverId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _autoModeServersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ServersTableFilterComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableFilterComposer({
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

  ColumnFilters<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get options => $composableBuilder(
    column: $table.options,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsAuth => $composableBuilder(
    column: $table.needsAuth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keyEncrypted => $composableBuilder(
    column: $table.keyEncrypted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get viaServerId => $composableBuilder(
    column: $table.viaServerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteOverride => $composableBuilder(
    column: $table.remoteOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warning => $composableBuilder(
    column: $table.warning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$SubscriptionsTableFilterComposer get subscriptionId {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> profilesRefs(
    Expression<bool> Function($$ProfilesTableFilterComposer f) f,
  ) {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.finalServerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> rulesRefs(
    Expression<bool> Function($$RulesTableFilterComposer f) f,
  ) {
    final $$RulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableFilterComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> autoModeServersRefs(
    Expression<bool> Function($$AutoModeServersTableFilterComposer f) f,
  ) {
    final $$AutoModeServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.autoModeServers,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModeServersTableFilterComposer(
            $db: $db,
            $table: $db.autoModeServers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServersTableOrderingComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableOrderingComposer({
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

  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get options => $composableBuilder(
    column: $table.options,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsAuth => $composableBuilder(
    column: $table.needsAuth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keyEncrypted => $composableBuilder(
    column: $table.keyEncrypted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get viaServerId => $composableBuilder(
    column: $table.viaServerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteOverride => $composableBuilder(
    column: $table.remoteOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warning => $composableBuilder(
    column: $table.warning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubscriptionsTableOrderingComposer get subscriptionId {
    final $$SubscriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServersTable> {
  $$ServersTableAnnotationComposer({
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

  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<String> get options =>
      $composableBuilder(column: $table.options, builder: (column) => column);

  GeneratedColumn<bool> get needsAuth =>
      $composableBuilder(column: $table.needsAuth, builder: (column) => column);

  GeneratedColumn<bool> get keyEncrypted => $composableBuilder(
    column: $table.keyEncrypted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get viaServerId => $composableBuilder(
    column: $table.viaServerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteOverride => $composableBuilder(
    column: $table.remoteOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get sourceHash => $composableBuilder(
    column: $table.sourceHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get warning =>
      $composableBuilder(column: $table.warning, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$SubscriptionsTableAnnotationComposer get subscriptionId {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> profilesRefs<T extends Object>(
    Expression<T> Function($$ProfilesTableAnnotationComposer a) f,
  ) {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.finalServerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> rulesRefs<T extends Object>(
    Expression<T> Function($$RulesTableAnnotationComposer a) f,
  ) {
    final $$RulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableAnnotationComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> autoModeServersRefs<T extends Object>(
    Expression<T> Function($$AutoModeServersTableAnnotationComposer a) f,
  ) {
    final $$AutoModeServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.autoModeServers,
      getReferencedColumn: (t) => t.serverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModeServersTableAnnotationComposer(
            $db: $db,
            $table: $db.autoModeServers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServersTable,
          Server,
          $$ServersTableFilterComposer,
          $$ServersTableOrderingComposer,
          $$ServersTableAnnotationComposer,
          $$ServersTableCreateCompanionBuilder,
          $$ServersTableUpdateCompanionBuilder,
          (Server, $$ServersTableReferences),
          Server,
          PrefetchHooks Function({
            bool subscriptionId,
            bool profilesRefs,
            bool rulesRefs,
            bool autoModeServersRefs,
          })
        > {
  $$ServersTableTableManager(_$AppDatabase db, $ServersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<String> options = const Value.absent(),
                Value<bool> needsAuth = const Value.absent(),
                Value<bool> keyEncrypted = const Value.absent(),
                Value<String?> subscriptionId = const Value.absent(),
                Value<String?> viaServerId = const Value.absent(),
                Value<String> remoteOverride = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> sourceHash = const Value.absent(),
                Value<String> warning = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServersCompanion(
                id: id,
                name: name,
                protocol: protocol,
                options: options,
                needsAuth: needsAuth,
                keyEncrypted: keyEncrypted,
                subscriptionId: subscriptionId,
                viaServerId: viaServerId,
                remoteOverride: remoteOverride,
                country: country,
                sourceHash: sourceHash,
                warning: warning,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String protocol,
                required String options,
                Value<bool> needsAuth = const Value.absent(),
                Value<bool> keyEncrypted = const Value.absent(),
                Value<String?> subscriptionId = const Value.absent(),
                Value<String?> viaServerId = const Value.absent(),
                Value<String> remoteOverride = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> sourceHash = const Value.absent(),
                Value<String> warning = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => ServersCompanion.insert(
                id: id,
                name: name,
                protocol: protocol,
                options: options,
                needsAuth: needsAuth,
                keyEncrypted: keyEncrypted,
                subscriptionId: subscriptionId,
                viaServerId: viaServerId,
                remoteOverride: remoteOverride,
                country: country,
                sourceHash: sourceHash,
                warning: warning,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServersTable, Server>(table),
                  $$ServersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                subscriptionId = false,
                profilesRefs = false,
                rulesRefs = false,
                autoModeServersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (profilesRefs) db.profiles,
                    if (rulesRefs) db.rules,
                    if (autoModeServersRefs) db.autoModeServers,
                  ],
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
                        if (subscriptionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.subscriptionId,
                            referencedTable: $$ServersTableReferences
                                ._subscriptionIdTable(db),
                            referencedColumn: $$ServersTableReferences
                                ._subscriptionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (profilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Server,
                          $ServersTable,
                          Profile,
                          $ProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServersTableReferences
                              ._profilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).profilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'final_server_id',
                          typedResults: items,
                        ),
                      if (rulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Server,
                          $ServersTable,
                          Rule,
                          $RulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServersTableReferences
                              ._rulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServersTableReferences(db, table, p0).rulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'server_id',
                          typedResults: items,
                        ),
                      if (autoModeServersRefs)
                        await $_getPrefetchedDataByColumns<
                          Server,
                          $ServersTable,
                          AutoModeServer,
                          $AutoModeServersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ServersTableReferences
                              ._autoModeServersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ServersTableReferences(
                                db,
                                table,
                                p0,
                              ).autoModeServersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'server_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServersTable,
      Server,
      $$ServersTableFilterComposer,
      $$ServersTableOrderingComposer,
      $$ServersTableAnnotationComposer,
      $$ServersTableCreateCompanionBuilder,
      $$ServersTableUpdateCompanionBuilder,
      (Server, $$ServersTableReferences),
      Server,
      PrefetchHooks Function({
        bool subscriptionId,
        bool profilesRefs,
        bool rulesRefs,
        bool autoModeServersRefs,
      })
    >;
typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  required String name,
  required int position,
  Value<String> finalAction,
  Value<String?> finalServerId,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> position,
  Value<String> finalAction,
  Value<String?> finalServerId,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, Profile> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ServersTable _finalServerIdTable(_$AppDatabase db) =>
      db.servers.createAlias('profiles__final_server_id__servers__id');

  $$ServersTableProcessedTableManager? get finalServerId {
    final $_column = $_itemColumn<String>('final_server_id');
    if ($_column == null) return null;
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_finalServerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RulesTable, List<Rule>> _rulesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rules,
    aliasName: 'profiles__id__rules__profile_id',
  );

  $$RulesTableProcessedTableManager get rulesRefs {
    final manager = $$RulesTableTableManager(
      $_db,
      $_db.rules,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalAction => $composableBuilder(
    column: $table.finalAction,
    builder: (column) => ColumnFilters(column),
  );

  $$ServersTableFilterComposer get finalServerId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.finalServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> rulesRefs(
    Expression<bool> Function($$RulesTableFilterComposer f) f,
  ) {
    final $$RulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableFilterComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalAction => $composableBuilder(
    column: $table.finalAction,
    builder: (column) => ColumnOrderings(column),
  );

  $$ServersTableOrderingComposer get finalServerId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.finalServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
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

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get finalAction => $composableBuilder(
    column: $table.finalAction,
    builder: (column) => column,
  );

  $$ServersTableAnnotationComposer get finalServerId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.finalServerId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> rulesRefs<T extends Object>(
    Expression<T> Function($$RulesTableAnnotationComposer a) f,
  ) {
    final $$RulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableAnnotationComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, $$ProfilesTableReferences),
          Profile,
          PrefetchHooks Function({bool finalServerId, bool rulesRefs})
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> finalAction = const Value.absent(),
                Value<String?> finalServerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                name: name,
                position: position,
                finalAction: finalAction,
                finalServerId: finalServerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int position,
                Value<String> finalAction = const Value.absent(),
                Value<String?> finalServerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                name: name,
                position: position,
                finalAction: finalAction,
                finalServerId: finalServerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({finalServerId = false, rulesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (rulesRefs) db.rules],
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
                    if (finalServerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.finalServerId,
                        referencedTable: $$ProfilesTableReferences
                            ._finalServerIdTable(db),
                        referencedColumn: $$ProfilesTableReferences
                            ._finalServerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (rulesRefs)
                    await $_getPrefetchedDataByColumns<
                      Profile,
                      $ProfilesTable,
                      Rule,
                      $RulesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProfilesTableReferences
                          ._rulesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProfilesTableReferences(db, table, p0).rulesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'profile_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, $$ProfilesTableReferences),
      Profile,
      PrefetchHooks Function({bool finalServerId, bool rulesRefs})
    >;
typedef $$RulesTableCreateCompanionBuilder = RulesCompanion Function({
  required String id,
  required String profileId,
  required String name,
  required String source,
  required String action,
  Value<bool> enabled,
  Value<String?> builtin,
  Value<String?> serverId,
  Value<String?> spec,
  Value<String?> url,
  Value<int> refreshHours,
  Value<DateTime?> fetchedAt,
  Value<DateTime?> checkedAt,
  Value<String> lastError,
  Value<int> entryCount,
  required int position,
  Value<int> rowid,
});
typedef $$RulesTableUpdateCompanionBuilder = RulesCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> name,
  Value<String> source,
  Value<String> action,
  Value<bool> enabled,
  Value<String?> builtin,
  Value<String?> serverId,
  Value<String?> spec,
  Value<String?> url,
  Value<int> refreshHours,
  Value<DateTime?> fetchedAt,
  Value<DateTime?> checkedAt,
  Value<String> lastError,
  Value<int> entryCount,
  Value<int> position,
  Value<int> rowid,
});

final class $$RulesTableReferences
    extends BaseReferences<_$AppDatabase, $RulesTable, Rule> {
  $$RulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('rules__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ServersTable _serverIdTable(_$AppDatabase db) =>
      db.servers.createAlias('rules__server_id__servers__id');

  $$ServersTableProcessedTableManager? get serverId {
    final $_column = $_itemColumn<String>('server_id');
    if ($_column == null) return null;
    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RulesTableFilterComposer extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableFilterComposer({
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

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get builtin => $composableBuilder(
    column: $table.builtin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spec => $composableBuilder(
    column: $table.spec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refreshHours => $composableBuilder(
    column: $table.refreshHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entryCount => $composableBuilder(
    column: $table.entryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableFilterComposer get serverId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RulesTableOrderingComposer
    extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableOrderingComposer({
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

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get builtin => $composableBuilder(
    column: $table.builtin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spec => $composableBuilder(
    column: $table.spec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refreshHours => $composableBuilder(
    column: $table.refreshHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entryCount => $composableBuilder(
    column: $table.entryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableOrderingComposer get serverId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableAnnotationComposer({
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

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get builtin =>
      $composableBuilder(column: $table.builtin, builder: (column) => column);

  GeneratedColumn<String> get spec =>
      $composableBuilder(column: $table.spec, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get refreshHours => $composableBuilder(
    column: $table.refreshHours,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get entryCount => $composableBuilder(
    column: $table.entryCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableAnnotationComposer get serverId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RulesTable,
          Rule,
          $$RulesTableFilterComposer,
          $$RulesTableOrderingComposer,
          $$RulesTableAnnotationComposer,
          $$RulesTableCreateCompanionBuilder,
          $$RulesTableUpdateCompanionBuilder,
          (Rule, $$RulesTableReferences),
          Rule,
          PrefetchHooks Function({bool profileId, bool serverId})
        > {
  $$RulesTableTableManager(_$AppDatabase db, $RulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> builtin = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String?> spec = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<int> refreshHours = const Value.absent(),
                Value<DateTime?> fetchedAt = const Value.absent(),
                Value<DateTime?> checkedAt = const Value.absent(),
                Value<String> lastError = const Value.absent(),
                Value<int> entryCount = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RulesCompanion(
                id: id,
                profileId: profileId,
                name: name,
                source: source,
                action: action,
                enabled: enabled,
                builtin: builtin,
                serverId: serverId,
                spec: spec,
                url: url,
                refreshHours: refreshHours,
                fetchedAt: fetchedAt,
                checkedAt: checkedAt,
                lastError: lastError,
                entryCount: entryCount,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String name,
                required String source,
                required String action,
                Value<bool> enabled = const Value.absent(),
                Value<String?> builtin = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String?> spec = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<int> refreshHours = const Value.absent(),
                Value<DateTime?> fetchedAt = const Value.absent(),
                Value<DateTime?> checkedAt = const Value.absent(),
                Value<String> lastError = const Value.absent(),
                Value<int> entryCount = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => RulesCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                source: source,
                action: action,
                enabled: enabled,
                builtin: builtin,
                serverId: serverId,
                spec: spec,
                url: url,
                refreshHours: refreshHours,
                fetchedAt: fetchedAt,
                checkedAt: checkedAt,
                lastError: lastError,
                entryCount: entryCount,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RulesTable, Rule>(table),
                  $$RulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false, serverId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$RulesTableReferences._profileIdTable(
                          db,
                        ),
                        referencedColumn: $$RulesTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (serverId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.serverId,
                        referencedTable: $$RulesTableReferences._serverIdTable(
                          db,
                        ),
                        referencedColumn: $$RulesTableReferences
                            ._serverIdTable(db)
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
        ),
      );
}

typedef $$RulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RulesTable,
      Rule,
      $$RulesTableFilterComposer,
      $$RulesTableOrderingComposer,
      $$RulesTableAnnotationComposer,
      $$RulesTableCreateCompanionBuilder,
      $$RulesTableUpdateCompanionBuilder,
      (Rule, $$RulesTableReferences),
      Rule,
      PrefetchHooks Function({bool profileId, bool serverId})
    >;
typedef $$TrafficBucketsTableCreateCompanionBuilder =
    TrafficBucketsCompanion Function({
      Value<int> bucket,
      required int directDown,
      required int directUp,
      required int proxyDown,
      required int proxyUp,
      required int peakDown,
      required int peakUp,
    });
typedef $$TrafficBucketsTableUpdateCompanionBuilder =
    TrafficBucketsCompanion Function({
      Value<int> bucket,
      Value<int> directDown,
      Value<int> directUp,
      Value<int> proxyDown,
      Value<int> proxyUp,
      Value<int> peakDown,
      Value<int> peakUp,
    });

class $$TrafficBucketsTableFilterComposer
    extends Composer<_$AppDatabase, $TrafficBucketsTable> {
  $$TrafficBucketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get directDown => $composableBuilder(
    column: $table.directDown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get directUp => $composableBuilder(
    column: $table.directUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proxyDown => $composableBuilder(
    column: $table.proxyDown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proxyUp => $composableBuilder(
    column: $table.proxyUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get peakDown => $composableBuilder(
    column: $table.peakDown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get peakUp => $composableBuilder(
    column: $table.peakUp,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrafficBucketsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrafficBucketsTable> {
  $$TrafficBucketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get directDown => $composableBuilder(
    column: $table.directDown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get directUp => $composableBuilder(
    column: $table.directUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proxyDown => $composableBuilder(
    column: $table.proxyDown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proxyUp => $composableBuilder(
    column: $table.proxyUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get peakDown => $composableBuilder(
    column: $table.peakDown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get peakUp => $composableBuilder(
    column: $table.peakUp,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrafficBucketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrafficBucketsTable> {
  $$TrafficBucketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<int> get directDown => $composableBuilder(
    column: $table.directDown,
    builder: (column) => column,
  );

  GeneratedColumn<int> get directUp =>
      $composableBuilder(column: $table.directUp, builder: (column) => column);

  GeneratedColumn<int> get proxyDown =>
      $composableBuilder(column: $table.proxyDown, builder: (column) => column);

  GeneratedColumn<int> get proxyUp =>
      $composableBuilder(column: $table.proxyUp, builder: (column) => column);

  GeneratedColumn<int> get peakDown =>
      $composableBuilder(column: $table.peakDown, builder: (column) => column);

  GeneratedColumn<int> get peakUp =>
      $composableBuilder(column: $table.peakUp, builder: (column) => column);
}

class $$TrafficBucketsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrafficBucketsTable,
          TrafficBucket,
          $$TrafficBucketsTableFilterComposer,
          $$TrafficBucketsTableOrderingComposer,
          $$TrafficBucketsTableAnnotationComposer,
          $$TrafficBucketsTableCreateCompanionBuilder,
          $$TrafficBucketsTableUpdateCompanionBuilder,
          (
            TrafficBucket,
            BaseReferences<_$AppDatabase, $TrafficBucketsTable, TrafficBucket>,
          ),
          TrafficBucket,
          PrefetchHooks Function()
        > {
  $$TrafficBucketsTableTableManager(
    _$AppDatabase db,
    $TrafficBucketsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrafficBucketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrafficBucketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrafficBucketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bucket = const Value.absent(),
                Value<int> directDown = const Value.absent(),
                Value<int> directUp = const Value.absent(),
                Value<int> proxyDown = const Value.absent(),
                Value<int> proxyUp = const Value.absent(),
                Value<int> peakDown = const Value.absent(),
                Value<int> peakUp = const Value.absent(),
              }) => TrafficBucketsCompanion(
                bucket: bucket,
                directDown: directDown,
                directUp: directUp,
                proxyDown: proxyDown,
                proxyUp: proxyUp,
                peakDown: peakDown,
                peakUp: peakUp,
              ),
          createCompanionCallback:
              ({
                Value<int> bucket = const Value.absent(),
                required int directDown,
                required int directUp,
                required int proxyDown,
                required int proxyUp,
                required int peakDown,
                required int peakUp,
              }) => TrafficBucketsCompanion.insert(
                bucket: bucket,
                directDown: directDown,
                directUp: directUp,
                proxyDown: proxyDown,
                proxyUp: proxyUp,
                peakDown: peakDown,
                peakUp: peakUp,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrafficBucketsTable, TrafficBucket>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrafficBucketsTable,
                    TrafficBucket
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrafficBucketsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrafficBucketsTable,
      TrafficBucket,
      $$TrafficBucketsTableFilterComposer,
      $$TrafficBucketsTableOrderingComposer,
      $$TrafficBucketsTableAnnotationComposer,
      $$TrafficBucketsTableCreateCompanionBuilder,
      $$TrafficBucketsTableUpdateCompanionBuilder,
      (
        TrafficBucket,
        BaseReferences<_$AppDatabase, $TrafficBucketsTable, TrafficBucket>,
      ),
      TrafficBucket,
      PrefetchHooks Function()
    >;
typedef $$MetaTableCreateCompanionBuilder = MetaCompanion Function({
  required String key,
  required int value,
  Value<int> rowid,
});
typedef $$MetaTableUpdateCompanionBuilder = MetaCompanion Function({
  Value<String> key,
  Value<int> value,
  Value<int> rowid,
});

class $$MetaTableFilterComposer extends Composer<_$AppDatabase, $MetaTable> {
  $$MetaTableFilterComposer({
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

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetaTableOrderingComposer extends Composer<_$AppDatabase, $MetaTable> {
  $$MetaTableOrderingComposer({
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

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetaTable> {
  $$MetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$MetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetaTable,
          MetaData,
          $$MetaTableFilterComposer,
          $$MetaTableOrderingComposer,
          $$MetaTableAnnotationComposer,
          $$MetaTableCreateCompanionBuilder,
          $$MetaTableUpdateCompanionBuilder,
          (MetaData, BaseReferences<_$AppDatabase, $MetaTable, MetaData>),
          MetaData,
          PrefetchHooks Function()
        > {
  $$MetaTableTableManager(_$AppDatabase db, $MetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<int> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required int value,
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaTable, MetaData>(table),
                  BaseReferences<_$AppDatabase, $MetaTable, MetaData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetaTable,
      MetaData,
      $$MetaTableFilterComposer,
      $$MetaTableOrderingComposer,
      $$MetaTableAnnotationComposer,
      $$MetaTableCreateCompanionBuilder,
      $$MetaTableUpdateCompanionBuilder,
      (MetaData, BaseReferences<_$AppDatabase, $MetaTable, MetaData>),
      MetaData,
      PrefetchHooks Function()
    >;
typedef $$AutoModesTableCreateCompanionBuilder = AutoModesCompanion Function({
  required String id,
  Value<String?> subscriptionId,
  required String name,
  Value<bool> builtin,
  Value<bool> chosen,
  required String strategy,
  Value<int> activeCount,
  Value<int> toleranceMs,
  Value<int> tolerancePct,
  Value<int> minStayS,
  Value<int> intervalS,
  Value<int> jitterWeight,
  Value<int> maxSwitches,
  Value<int> stickyTtlS,
  Value<bool> hasSubset,
  Value<String> country,
  required int position,
  Value<int> rowid,
});
typedef $$AutoModesTableUpdateCompanionBuilder = AutoModesCompanion Function({
  Value<String> id,
  Value<String?> subscriptionId,
  Value<String> name,
  Value<bool> builtin,
  Value<bool> chosen,
  Value<String> strategy,
  Value<int> activeCount,
  Value<int> toleranceMs,
  Value<int> tolerancePct,
  Value<int> minStayS,
  Value<int> intervalS,
  Value<int> jitterWeight,
  Value<int> maxSwitches,
  Value<int> stickyTtlS,
  Value<bool> hasSubset,
  Value<String> country,
  Value<int> position,
  Value<int> rowid,
});

final class $$AutoModesTableReferences
    extends BaseReferences<_$AppDatabase, $AutoModesTable, AutoMode> {
  $$AutoModesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SubscriptionsTable _subscriptionIdTable(_$AppDatabase db) => db
      .subscriptions
      .createAlias('auto_modes__subscription_id__subscriptions__id');

  $$SubscriptionsTableProcessedTableManager? get subscriptionId {
    final $_column = $_itemColumn<String>('subscription_id');
    if ($_column == null) return null;
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subscriptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AutoModeServersTable, List<AutoModeServer>>
  _autoModeServersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.autoModeServers,
    aliasName: 'auto_modes__id__auto_mode_servers__mode_id',
  );

  $$AutoModeServersTableProcessedTableManager get autoModeServersRefs {
    final manager = $$AutoModeServersTableTableManager(
      $_db,
      $_db.autoModeServers,
    ).filter((f) => f.modeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _autoModeServersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AutoModesTableFilterComposer
    extends Composer<_$AppDatabase, $AutoModesTable> {
  $$AutoModesTableFilterComposer({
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

  ColumnFilters<bool> get builtin => $composableBuilder(
    column: $table.builtin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get chosen => $composableBuilder(
    column: $table.chosen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeCount => $composableBuilder(
    column: $table.activeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toleranceMs => $composableBuilder(
    column: $table.toleranceMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tolerancePct => $composableBuilder(
    column: $table.tolerancePct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minStayS => $composableBuilder(
    column: $table.minStayS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalS => $composableBuilder(
    column: $table.intervalS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jitterWeight => $composableBuilder(
    column: $table.jitterWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxSwitches => $composableBuilder(
    column: $table.maxSwitches,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stickyTtlS => $composableBuilder(
    column: $table.stickyTtlS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasSubset => $composableBuilder(
    column: $table.hasSubset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$SubscriptionsTableFilterComposer get subscriptionId {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> autoModeServersRefs(
    Expression<bool> Function($$AutoModeServersTableFilterComposer f) f,
  ) {
    final $$AutoModeServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.autoModeServers,
      getReferencedColumn: (t) => t.modeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModeServersTableFilterComposer(
            $db: $db,
            $table: $db.autoModeServers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AutoModesTableOrderingComposer
    extends Composer<_$AppDatabase, $AutoModesTable> {
  $$AutoModesTableOrderingComposer({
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

  ColumnOrderings<bool> get builtin => $composableBuilder(
    column: $table.builtin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get chosen => $composableBuilder(
    column: $table.chosen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strategy => $composableBuilder(
    column: $table.strategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeCount => $composableBuilder(
    column: $table.activeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toleranceMs => $composableBuilder(
    column: $table.toleranceMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tolerancePct => $composableBuilder(
    column: $table.tolerancePct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minStayS => $composableBuilder(
    column: $table.minStayS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalS => $composableBuilder(
    column: $table.intervalS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jitterWeight => $composableBuilder(
    column: $table.jitterWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxSwitches => $composableBuilder(
    column: $table.maxSwitches,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stickyTtlS => $composableBuilder(
    column: $table.stickyTtlS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasSubset => $composableBuilder(
    column: $table.hasSubset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubscriptionsTableOrderingComposer get subscriptionId {
    final $$SubscriptionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableOrderingComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AutoModesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AutoModesTable> {
  $$AutoModesTableAnnotationComposer({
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

  GeneratedColumn<bool> get builtin =>
      $composableBuilder(column: $table.builtin, builder: (column) => column);

  GeneratedColumn<bool> get chosen =>
      $composableBuilder(column: $table.chosen, builder: (column) => column);

  GeneratedColumn<String> get strategy =>
      $composableBuilder(column: $table.strategy, builder: (column) => column);

  GeneratedColumn<int> get activeCount => $composableBuilder(
    column: $table.activeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get toleranceMs => $composableBuilder(
    column: $table.toleranceMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tolerancePct => $composableBuilder(
    column: $table.tolerancePct,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minStayS =>
      $composableBuilder(column: $table.minStayS, builder: (column) => column);

  GeneratedColumn<int> get intervalS =>
      $composableBuilder(column: $table.intervalS, builder: (column) => column);

  GeneratedColumn<int> get jitterWeight => $composableBuilder(
    column: $table.jitterWeight,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxSwitches => $composableBuilder(
    column: $table.maxSwitches,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stickyTtlS => $composableBuilder(
    column: $table.stickyTtlS,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasSubset =>
      $composableBuilder(column: $table.hasSubset, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$SubscriptionsTableAnnotationComposer get subscriptionId {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subscriptionId,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> autoModeServersRefs<T extends Object>(
    Expression<T> Function($$AutoModeServersTableAnnotationComposer a) f,
  ) {
    final $$AutoModeServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.autoModeServers,
      getReferencedColumn: (t) => t.modeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModeServersTableAnnotationComposer(
            $db: $db,
            $table: $db.autoModeServers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AutoModesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AutoModesTable,
          AutoMode,
          $$AutoModesTableFilterComposer,
          $$AutoModesTableOrderingComposer,
          $$AutoModesTableAnnotationComposer,
          $$AutoModesTableCreateCompanionBuilder,
          $$AutoModesTableUpdateCompanionBuilder,
          (AutoMode, $$AutoModesTableReferences),
          AutoMode,
          PrefetchHooks Function({
            bool subscriptionId,
            bool autoModeServersRefs,
          })
        > {
  $$AutoModesTableTableManager(_$AppDatabase db, $AutoModesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AutoModesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AutoModesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AutoModesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> subscriptionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> builtin = const Value.absent(),
                Value<bool> chosen = const Value.absent(),
                Value<String> strategy = const Value.absent(),
                Value<int> activeCount = const Value.absent(),
                Value<int> toleranceMs = const Value.absent(),
                Value<int> tolerancePct = const Value.absent(),
                Value<int> minStayS = const Value.absent(),
                Value<int> intervalS = const Value.absent(),
                Value<int> jitterWeight = const Value.absent(),
                Value<int> maxSwitches = const Value.absent(),
                Value<int> stickyTtlS = const Value.absent(),
                Value<bool> hasSubset = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutoModesCompanion(
                id: id,
                subscriptionId: subscriptionId,
                name: name,
                builtin: builtin,
                chosen: chosen,
                strategy: strategy,
                activeCount: activeCount,
                toleranceMs: toleranceMs,
                tolerancePct: tolerancePct,
                minStayS: minStayS,
                intervalS: intervalS,
                jitterWeight: jitterWeight,
                maxSwitches: maxSwitches,
                stickyTtlS: stickyTtlS,
                hasSubset: hasSubset,
                country: country,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> subscriptionId = const Value.absent(),
                required String name,
                Value<bool> builtin = const Value.absent(),
                Value<bool> chosen = const Value.absent(),
                required String strategy,
                Value<int> activeCount = const Value.absent(),
                Value<int> toleranceMs = const Value.absent(),
                Value<int> tolerancePct = const Value.absent(),
                Value<int> minStayS = const Value.absent(),
                Value<int> intervalS = const Value.absent(),
                Value<int> jitterWeight = const Value.absent(),
                Value<int> maxSwitches = const Value.absent(),
                Value<int> stickyTtlS = const Value.absent(),
                Value<bool> hasSubset = const Value.absent(),
                Value<String> country = const Value.absent(),
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => AutoModesCompanion.insert(
                id: id,
                subscriptionId: subscriptionId,
                name: name,
                builtin: builtin,
                chosen: chosen,
                strategy: strategy,
                activeCount: activeCount,
                toleranceMs: toleranceMs,
                tolerancePct: tolerancePct,
                minStayS: minStayS,
                intervalS: intervalS,
                jitterWeight: jitterWeight,
                maxSwitches: maxSwitches,
                stickyTtlS: stickyTtlS,
                hasSubset: hasSubset,
                country: country,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AutoModesTable, AutoMode>(table),
                  $$AutoModesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({subscriptionId = false, autoModeServersRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (autoModeServersRefs) db.autoModeServers,
                  ],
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
                        if (subscriptionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.subscriptionId,
                            referencedTable: $$AutoModesTableReferences
                                ._subscriptionIdTable(db),
                            referencedColumn: $$AutoModesTableReferences
                                ._subscriptionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (autoModeServersRefs)
                        await $_getPrefetchedDataByColumns<
                          AutoMode,
                          $AutoModesTable,
                          AutoModeServer,
                          $AutoModeServersTable
                        >(
                          currentTable: table,
                          referencedTable: $$AutoModesTableReferences
                              ._autoModeServersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AutoModesTableReferences(
                                db,
                                table,
                                p0,
                              ).autoModeServersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'mode_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AutoModesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AutoModesTable,
      AutoMode,
      $$AutoModesTableFilterComposer,
      $$AutoModesTableOrderingComposer,
      $$AutoModesTableAnnotationComposer,
      $$AutoModesTableCreateCompanionBuilder,
      $$AutoModesTableUpdateCompanionBuilder,
      (AutoMode, $$AutoModesTableReferences),
      AutoMode,
      PrefetchHooks Function({bool subscriptionId, bool autoModeServersRefs})
    >;
typedef $$AutoModeServersTableCreateCompanionBuilder =
    AutoModeServersCompanion Function({
      required String modeId,
      required String serverId,
      Value<int> rowid,
    });
typedef $$AutoModeServersTableUpdateCompanionBuilder =
    AutoModeServersCompanion Function({
      Value<String> modeId,
      Value<String> serverId,
      Value<int> rowid,
    });

final class $$AutoModeServersTableReferences
    extends
        BaseReferences<_$AppDatabase, $AutoModeServersTable, AutoModeServer> {
  $$AutoModeServersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AutoModesTable _modeIdTable(_$AppDatabase db) =>
      db.autoModes.createAlias('auto_mode_servers__mode_id__auto_modes__id');

  $$AutoModesTableProcessedTableManager get modeId {
    final $_column = $_itemColumn<String>('mode_id')!;

    final manager = $$AutoModesTableTableManager(
      $_db,
      $_db.autoModes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_modeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ServersTable _serverIdTable(_$AppDatabase db) =>
      db.servers.createAlias('auto_mode_servers__server_id__servers__id');

  $$ServersTableProcessedTableManager get serverId {
    final $_column = $_itemColumn<String>('server_id')!;

    final manager = $$ServersTableTableManager(
      $_db,
      $_db.servers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AutoModeServersTableFilterComposer
    extends Composer<_$AppDatabase, $AutoModeServersTable> {
  $$AutoModeServersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AutoModesTableFilterComposer get modeId {
    final $$AutoModesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modeId,
      referencedTable: $db.autoModes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModesTableFilterComposer(
            $db: $db,
            $table: $db.autoModes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableFilterComposer get serverId {
    final $$ServersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableFilterComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AutoModeServersTableOrderingComposer
    extends Composer<_$AppDatabase, $AutoModeServersTable> {
  $$AutoModeServersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AutoModesTableOrderingComposer get modeId {
    final $$AutoModesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modeId,
      referencedTable: $db.autoModes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModesTableOrderingComposer(
            $db: $db,
            $table: $db.autoModes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableOrderingComposer get serverId {
    final $$ServersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableOrderingComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AutoModeServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AutoModeServersTable> {
  $$AutoModeServersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AutoModesTableAnnotationComposer get modeId {
    final $$AutoModesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modeId,
      referencedTable: $db.autoModes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AutoModesTableAnnotationComposer(
            $db: $db,
            $table: $db.autoModes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServersTableAnnotationComposer get serverId {
    final $$ServersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serverId,
      referencedTable: $db.servers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServersTableAnnotationComposer(
            $db: $db,
            $table: $db.servers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AutoModeServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AutoModeServersTable,
          AutoModeServer,
          $$AutoModeServersTableFilterComposer,
          $$AutoModeServersTableOrderingComposer,
          $$AutoModeServersTableAnnotationComposer,
          $$AutoModeServersTableCreateCompanionBuilder,
          $$AutoModeServersTableUpdateCompanionBuilder,
          (AutoModeServer, $$AutoModeServersTableReferences),
          AutoModeServer,
          PrefetchHooks Function({bool modeId, bool serverId})
        > {
  $$AutoModeServersTableTableManager(
    _$AppDatabase db,
    $AutoModeServersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AutoModeServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AutoModeServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AutoModeServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> modeId = const Value.absent(),
                Value<String> serverId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutoModeServersCompanion(
                modeId: modeId,
                serverId: serverId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String modeId,
                required String serverId,
                Value<int> rowid = const Value.absent(),
              }) => AutoModeServersCompanion.insert(
                modeId: modeId,
                serverId: serverId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AutoModeServersTable, AutoModeServer>(table),
                  $$AutoModeServersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({modeId = false, serverId = false}) {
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
                    if (modeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.modeId,
                        referencedTable: $$AutoModeServersTableReferences
                            ._modeIdTable(db),
                        referencedColumn: $$AutoModeServersTableReferences
                            ._modeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (serverId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.serverId,
                        referencedTable: $$AutoModeServersTableReferences
                            ._serverIdTable(db),
                        referencedColumn: $$AutoModeServersTableReferences
                            ._serverIdTable(db)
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
        ),
      );
}

typedef $$AutoModeServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AutoModeServersTable,
      AutoModeServer,
      $$AutoModeServersTableFilterComposer,
      $$AutoModeServersTableOrderingComposer,
      $$AutoModeServersTableAnnotationComposer,
      $$AutoModeServersTableCreateCompanionBuilder,
      $$AutoModeServersTableUpdateCompanionBuilder,
      (AutoModeServer, $$AutoModeServersTableReferences),
      AutoModeServer,
      PrefetchHooks Function({bool modeId, bool serverId})
    >;
typedef $$TestRunsTableCreateCompanionBuilder = TestRunsCompanion Function({
  required String kind,
  required int at,
  required String result,
  Value<int> rowid,
});
typedef $$TestRunsTableUpdateCompanionBuilder = TestRunsCompanion Function({
  Value<String> kind,
  Value<int> at,
  Value<String> result,
  Value<int> rowid,
});

class $$TestRunsTableFilterComposer
    extends Composer<_$AppDatabase, $TestRunsTable> {
  $$TestRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TestRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $TestRunsTable> {
  $$TestRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TestRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TestRunsTable> {
  $$TestRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);
}

class $$TestRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TestRunsTable,
          TestRun,
          $$TestRunsTableFilterComposer,
          $$TestRunsTableOrderingComposer,
          $$TestRunsTableAnnotationComposer,
          $$TestRunsTableCreateCompanionBuilder,
          $$TestRunsTableUpdateCompanionBuilder,
          (TestRun, BaseReferences<_$AppDatabase, $TestRunsTable, TestRun>),
          TestRun,
          PrefetchHooks Function()
        > {
  $$TestRunsTableTableManager(_$AppDatabase db, $TestRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TestRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TestRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TestRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TestRunsCompanion(
                kind: kind,
                at: at,
                result: result,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required int at,
                required String result,
                Value<int> rowid = const Value.absent(),
              }) => TestRunsCompanion.insert(
                kind: kind,
                at: at,
                result: result,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TestRunsTable, TestRun>(table),
                  BaseReferences<_$AppDatabase, $TestRunsTable, TestRun>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TestRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TestRunsTable,
      TestRun,
      $$TestRunsTableFilterComposer,
      $$TestRunsTableOrderingComposer,
      $$TestRunsTableAnnotationComposer,
      $$TestRunsTableCreateCompanionBuilder,
      $$TestRunsTableUpdateCompanionBuilder,
      (TestRun, BaseReferences<_$AppDatabase, $TestRunsTable, TestRun>),
      TestRun,
      PrefetchHooks Function()
    >;
typedef $$UsageRowsTableCreateCompanionBuilder = UsageRowsCompanion Function({
  required int slot,
  required String app,
  required String site,
  required String server,
  required int up,
  required int down,
});
typedef $$UsageRowsTableUpdateCompanionBuilder = UsageRowsCompanion Function({
  Value<int> slot,
  Value<String> app,
  Value<String> site,
  Value<String> server,
  Value<int> up,
  Value<int> down,
});

class $$UsageRowsTableFilterComposer
    extends Composer<_$AppDatabase, $UsageRowsTable> {
  $$UsageRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get site => $composableBuilder(
    column: $table.site,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get up => $composableBuilder(
    column: $table.up,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get down => $composableBuilder(
    column: $table.down,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $UsageRowsTable> {
  $$UsageRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get site => $composableBuilder(
    column: $table.site,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get server => $composableBuilder(
    column: $table.server,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get up => $composableBuilder(
    column: $table.up,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get down => $composableBuilder(
    column: $table.down,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsageRowsTable> {
  $$UsageRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get app =>
      $composableBuilder(column: $table.app, builder: (column) => column);

  GeneratedColumn<String> get site =>
      $composableBuilder(column: $table.site, builder: (column) => column);

  GeneratedColumn<String> get server =>
      $composableBuilder(column: $table.server, builder: (column) => column);

  GeneratedColumn<int> get up =>
      $composableBuilder(column: $table.up, builder: (column) => column);

  GeneratedColumn<int> get down =>
      $composableBuilder(column: $table.down, builder: (column) => column);
}

class $$UsageRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsageRowsTable,
          UsageRow,
          $$UsageRowsTableFilterComposer,
          $$UsageRowsTableOrderingComposer,
          $$UsageRowsTableAnnotationComposer,
          $$UsageRowsTableCreateCompanionBuilder,
          $$UsageRowsTableUpdateCompanionBuilder,
          (UsageRow, BaseReferences<_$AppDatabase, $UsageRowsTable, UsageRow>),
          UsageRow,
          PrefetchHooks Function()
        > {
  $$UsageRowsTableTableManager(_$AppDatabase db, $UsageRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> slot = const Value.absent(),
                Value<String> app = const Value.absent(),
                Value<String> site = const Value.absent(),
                Value<String> server = const Value.absent(),
                Value<int> up = const Value.absent(),
                Value<int> down = const Value.absent(),
              }) => UsageRowsCompanion(
                slot: slot,
                app: app,
                site: site,
                server: server,
                up: up,
                down: down,
              ),
          createCompanionCallback:
              ({
                required int slot,
                required String app,
                required String site,
                required String server,
                required int up,
                required int down,
              }) => UsageRowsCompanion.insert(
                slot: slot,
                app: app,
                site: site,
                server: server,
                up: up,
                down: down,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageRowsTable, UsageRow>(table),
                  BaseReferences<_$AppDatabase, $UsageRowsTable, UsageRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsageRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsageRowsTable,
      UsageRow,
      $$UsageRowsTableFilterComposer,
      $$UsageRowsTableOrderingComposer,
      $$UsageRowsTableAnnotationComposer,
      $$UsageRowsTableCreateCompanionBuilder,
      $$UsageRowsTableUpdateCompanionBuilder,
      (UsageRow, BaseReferences<_$AppDatabase, $UsageRowsTable, UsageRow>),
      UsageRow,
      PrefetchHooks Function()
    >;
typedef $$ThreatRowsTableCreateCompanionBuilder = ThreatRowsCompanion Function({
  required String id,
  required String app,
  required String site,
  required int port,
  Value<String> network,
  Value<String> protocol,
  Value<String> address,
  required int attempts,
  required int first,
  required int last,
  Value<int> told,
  Value<int> rowid,
});
typedef $$ThreatRowsTableUpdateCompanionBuilder = ThreatRowsCompanion Function({
  Value<String> id,
  Value<String> app,
  Value<String> site,
  Value<int> port,
  Value<String> network,
  Value<String> protocol,
  Value<String> address,
  Value<int> attempts,
  Value<int> first,
  Value<int> last,
  Value<int> told,
  Value<int> rowid,
});

class $$ThreatRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ThreatRowsTable> {
  $$ThreatRowsTableFilterComposer({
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

  ColumnFilters<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get site => $composableBuilder(
    column: $table.site,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get first => $composableBuilder(
    column: $table.first,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get last => $composableBuilder(
    column: $table.last,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get told => $composableBuilder(
    column: $table.told,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ThreatRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ThreatRowsTable> {
  $$ThreatRowsTableOrderingComposer({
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

  ColumnOrderings<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get site => $composableBuilder(
    column: $table.site,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get network => $composableBuilder(
    column: $table.network,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocol => $composableBuilder(
    column: $table.protocol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get first => $composableBuilder(
    column: $table.first,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get last => $composableBuilder(
    column: $table.last,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get told => $composableBuilder(
    column: $table.told,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ThreatRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThreatRowsTable> {
  $$ThreatRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get app =>
      $composableBuilder(column: $table.app, builder: (column) => column);

  GeneratedColumn<String> get site =>
      $composableBuilder(column: $table.site, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get network =>
      $composableBuilder(column: $table.network, builder: (column) => column);

  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get first =>
      $composableBuilder(column: $table.first, builder: (column) => column);

  GeneratedColumn<int> get last =>
      $composableBuilder(column: $table.last, builder: (column) => column);

  GeneratedColumn<int> get told =>
      $composableBuilder(column: $table.told, builder: (column) => column);
}

class $$ThreatRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThreatRowsTable,
          ThreatRow,
          $$ThreatRowsTableFilterComposer,
          $$ThreatRowsTableOrderingComposer,
          $$ThreatRowsTableAnnotationComposer,
          $$ThreatRowsTableCreateCompanionBuilder,
          $$ThreatRowsTableUpdateCompanionBuilder,
          (
            ThreatRow,
            BaseReferences<_$AppDatabase, $ThreatRowsTable, ThreatRow>,
          ),
          ThreatRow,
          PrefetchHooks Function()
        > {
  $$ThreatRowsTableTableManager(_$AppDatabase db, $ThreatRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThreatRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThreatRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThreatRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> app = const Value.absent(),
                Value<String> site = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<String> network = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> first = const Value.absent(),
                Value<int> last = const Value.absent(),
                Value<int> told = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThreatRowsCompanion(
                id: id,
                app: app,
                site: site,
                port: port,
                network: network,
                protocol: protocol,
                address: address,
                attempts: attempts,
                first: first,
                last: last,
                told: told,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String app,
                required String site,
                required int port,
                Value<String> network = const Value.absent(),
                Value<String> protocol = const Value.absent(),
                Value<String> address = const Value.absent(),
                required int attempts,
                required int first,
                required int last,
                Value<int> told = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThreatRowsCompanion.insert(
                id: id,
                app: app,
                site: site,
                port: port,
                network: network,
                protocol: protocol,
                address: address,
                attempts: attempts,
                first: first,
                last: last,
                told: told,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ThreatRowsTable, ThreatRow>(table),
                  BaseReferences<_$AppDatabase, $ThreatRowsTable, ThreatRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ThreatRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThreatRowsTable,
      ThreatRow,
      $$ThreatRowsTableFilterComposer,
      $$ThreatRowsTableOrderingComposer,
      $$ThreatRowsTableAnnotationComposer,
      $$ThreatRowsTableCreateCompanionBuilder,
      $$ThreatRowsTableUpdateCompanionBuilder,
      (ThreatRow, BaseReferences<_$AppDatabase, $ThreatRowsTable, ThreatRow>),
      ThreatRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$ServersTableTableManager get servers =>
      $$ServersTableTableManager(_db, _db.servers);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$RulesTableTableManager get rules =>
      $$RulesTableTableManager(_db, _db.rules);
  $$TrafficBucketsTableTableManager get trafficBuckets =>
      $$TrafficBucketsTableTableManager(_db, _db.trafficBuckets);
  $$MetaTableTableManager get meta => $$MetaTableTableManager(_db, _db.meta);
  $$AutoModesTableTableManager get autoModes =>
      $$AutoModesTableTableManager(_db, _db.autoModes);
  $$AutoModeServersTableTableManager get autoModeServers =>
      $$AutoModeServersTableTableManager(_db, _db.autoModeServers);
  $$TestRunsTableTableManager get testRuns =>
      $$TestRunsTableTableManager(_db, _db.testRuns);
  $$UsageRowsTableTableManager get usageRows =>
      $$UsageRowsTableTableManager(_db, _db.usageRows);
  $$ThreatRowsTableTableManager get threatRows =>
      $$ThreatRowsTableTableManager(_db, _db.threatRows);
}
