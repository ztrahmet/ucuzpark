// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CarParksTable extends CarParks
    with TableInfo<$CarParksTable, CarParkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CarParksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CarParkType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CarParkType>($CarParksTable.$convertertype);
  static const VerificationMeta _capacityMeta = const VerificationMeta(
    'capacity',
  );
  @override
  late final GeneratedColumn<int> capacity = GeneratedColumn<int>(
    'capacity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workHoursMeta = const VerificationMeta(
    'workHours',
  );
  @override
  late final GeneratedColumn<String> workHours = GeneratedColumn<String>(
    'work_hours',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listedAtMeta = const VerificationMeta(
    'listedAt',
  );
  @override
  late final GeneratedColumn<DateTime> listedAt = GeneratedColumn<DateTime>(
    'listed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tariffMeta = const VerificationMeta('tariff');
  @override
  late final GeneratedColumn<String> tariff = GeneratedColumn<String>(
    'tariff',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freeMinutesMeta = const VerificationMeta(
    'freeMinutes',
  );
  @override
  late final GeneratedColumn<int> freeMinutes = GeneratedColumn<int>(
    'free_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isMeasuredMeta = const VerificationMeta(
    'isMeasured',
  );
  @override
  late final GeneratedColumn<bool> isMeasured = GeneratedColumn<bool>(
    'is_measured',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_measured" IN (0, 1))',
    ),
  );
  static const VerificationMeta _monthlyLiraMeta = const VerificationMeta(
    'monthlyLira',
  );
  @override
  late final GeneratedColumn<int> monthlyLira = GeneratedColumn<int>(
    'monthly_lira',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<GeoPoint>?, String> outline =
      GeneratedColumn<String>(
        'outline',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<GeoPoint>?>($CarParksTable.$converteroutlinen);
  static const VerificationMeta _detailLoadedAtMeta = const VerificationMeta(
    'detailLoadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detailLoadedAt =
      GeneratedColumn<DateTime>(
        'detail_loaded_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _freeSpacesMeta = const VerificationMeta(
    'freeSpaces',
  );
  @override
  late final GeneratedColumn<int> freeSpaces = GeneratedColumn<int>(
    'free_spaces',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freeSpacesMeasuredAtMeta =
      const VerificationMeta('freeSpacesMeasuredAt');
  @override
  late final GeneratedColumn<DateTime> freeSpacesMeasuredAt =
      GeneratedColumn<DateTime>(
        'free_spaces_measured_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    latitude,
    longitude,
    type,
    capacity,
    workHours,
    listedAt,
    address,
    tariff,
    freeMinutes,
    isMeasured,
    monthlyLira,
    outline,
    detailLoadedAt,
    freeSpaces,
    freeSpacesMeasuredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'car_parks';
  @override
  VerificationContext validateIntegrity(
    Insertable<CarParkRow> instance, {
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
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('capacity')) {
      context.handle(
        _capacityMeta,
        capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta),
      );
    } else if (isInserting) {
      context.missing(_capacityMeta);
    }
    if (data.containsKey('work_hours')) {
      context.handle(
        _workHoursMeta,
        workHours.isAcceptableOrUnknown(data['work_hours']!, _workHoursMeta),
      );
    } else if (isInserting) {
      context.missing(_workHoursMeta);
    }
    if (data.containsKey('listed_at')) {
      context.handle(
        _listedAtMeta,
        listedAt.isAcceptableOrUnknown(data['listed_at']!, _listedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_listedAtMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('tariff')) {
      context.handle(
        _tariffMeta,
        tariff.isAcceptableOrUnknown(data['tariff']!, _tariffMeta),
      );
    }
    if (data.containsKey('free_minutes')) {
      context.handle(
        _freeMinutesMeta,
        freeMinutes.isAcceptableOrUnknown(
          data['free_minutes']!,
          _freeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('is_measured')) {
      context.handle(
        _isMeasuredMeta,
        isMeasured.isAcceptableOrUnknown(data['is_measured']!, _isMeasuredMeta),
      );
    }
    if (data.containsKey('monthly_lira')) {
      context.handle(
        _monthlyLiraMeta,
        monthlyLira.isAcceptableOrUnknown(
          data['monthly_lira']!,
          _monthlyLiraMeta,
        ),
      );
    }
    if (data.containsKey('detail_loaded_at')) {
      context.handle(
        _detailLoadedAtMeta,
        detailLoadedAt.isAcceptableOrUnknown(
          data['detail_loaded_at']!,
          _detailLoadedAtMeta,
        ),
      );
    }
    if (data.containsKey('free_spaces')) {
      context.handle(
        _freeSpacesMeta,
        freeSpaces.isAcceptableOrUnknown(data['free_spaces']!, _freeSpacesMeta),
      );
    }
    if (data.containsKey('free_spaces_measured_at')) {
      context.handle(
        _freeSpacesMeasuredAtMeta,
        freeSpacesMeasuredAt.isAcceptableOrUnknown(
          data['free_spaces_measured_at']!,
          _freeSpacesMeasuredAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CarParkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CarParkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      type: $CarParksTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity'],
      )!,
      workHours: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_hours'],
      )!,
      listedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}listed_at'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      tariff: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tariff'],
      ),
      freeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_minutes'],
      ),
      isMeasured: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_measured'],
      ),
      monthlyLira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_lira'],
      ),
      outline: $CarParksTable.$converteroutlinen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outline'],
        ),
      ),
      detailLoadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detail_loaded_at'],
      ),
      freeSpaces: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_spaces'],
      ),
      freeSpacesMeasuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}free_spaces_measured_at'],
      ),
    );
  }

  @override
  $CarParksTable createAlias(String alias) {
    return $CarParksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CarParkType, String, String> $convertertype =
      const EnumNameConverter<CarParkType>(CarParkType.values);
  static TypeConverter<List<GeoPoint>, String> $converteroutline =
      const _OutlineConverter();
  static TypeConverter<List<GeoPoint>?, String?> $converteroutlinen =
      NullAwareTypeConverter.wrap($converteroutline);
}

class CarParkRow extends DataClass implements Insertable<CarParkRow> {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final CarParkType type;
  final int capacity;
  final String workHours;
  final DateTime listedAt;

  /// The columns of the detail are null until it has been loaded.
  final String? address;
  final String? tariff;
  final int? freeMinutes;
  final bool? isMeasured;
  final int? monthlyLira;
  final List<GeoPoint>? outline;
  final DateTime? detailLoadedAt;

  /// Both are null if the free spaces are unknown.
  final int? freeSpaces;
  final DateTime? freeSpacesMeasuredAt;
  const CarParkRow({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.capacity,
    required this.workHours,
    required this.listedAt,
    this.address,
    this.tariff,
    this.freeMinutes,
    this.isMeasured,
    this.monthlyLira,
    this.outline,
    this.detailLoadedAt,
    this.freeSpaces,
    this.freeSpacesMeasuredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    {
      map['type'] = Variable<String>($CarParksTable.$convertertype.toSql(type));
    }
    map['capacity'] = Variable<int>(capacity);
    map['work_hours'] = Variable<String>(workHours);
    map['listed_at'] = Variable<DateTime>(listedAt);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || tariff != null) {
      map['tariff'] = Variable<String>(tariff);
    }
    if (!nullToAbsent || freeMinutes != null) {
      map['free_minutes'] = Variable<int>(freeMinutes);
    }
    if (!nullToAbsent || isMeasured != null) {
      map['is_measured'] = Variable<bool>(isMeasured);
    }
    if (!nullToAbsent || monthlyLira != null) {
      map['monthly_lira'] = Variable<int>(monthlyLira);
    }
    if (!nullToAbsent || outline != null) {
      map['outline'] = Variable<String>(
        $CarParksTable.$converteroutlinen.toSql(outline),
      );
    }
    if (!nullToAbsent || detailLoadedAt != null) {
      map['detail_loaded_at'] = Variable<DateTime>(detailLoadedAt);
    }
    if (!nullToAbsent || freeSpaces != null) {
      map['free_spaces'] = Variable<int>(freeSpaces);
    }
    if (!nullToAbsent || freeSpacesMeasuredAt != null) {
      map['free_spaces_measured_at'] = Variable<DateTime>(freeSpacesMeasuredAt);
    }
    return map;
  }

  CarParksCompanion toCompanion(bool nullToAbsent) {
    return CarParksCompanion(
      id: Value(id),
      name: Value(name),
      latitude: Value(latitude),
      longitude: Value(longitude),
      type: Value(type),
      capacity: Value(capacity),
      workHours: Value(workHours),
      listedAt: Value(listedAt),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      tariff: tariff == null && nullToAbsent
          ? const Value.absent()
          : Value(tariff),
      freeMinutes: freeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(freeMinutes),
      isMeasured: isMeasured == null && nullToAbsent
          ? const Value.absent()
          : Value(isMeasured),
      monthlyLira: monthlyLira == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyLira),
      outline: outline == null && nullToAbsent
          ? const Value.absent()
          : Value(outline),
      detailLoadedAt: detailLoadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(detailLoadedAt),
      freeSpaces: freeSpaces == null && nullToAbsent
          ? const Value.absent()
          : Value(freeSpaces),
      freeSpacesMeasuredAt: freeSpacesMeasuredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(freeSpacesMeasuredAt),
    );
  }

  factory CarParkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CarParkRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      type: $CarParksTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      capacity: serializer.fromJson<int>(json['capacity']),
      workHours: serializer.fromJson<String>(json['workHours']),
      listedAt: serializer.fromJson<DateTime>(json['listedAt']),
      address: serializer.fromJson<String?>(json['address']),
      tariff: serializer.fromJson<String?>(json['tariff']),
      freeMinutes: serializer.fromJson<int?>(json['freeMinutes']),
      isMeasured: serializer.fromJson<bool?>(json['isMeasured']),
      monthlyLira: serializer.fromJson<int?>(json['monthlyLira']),
      outline: serializer.fromJson<List<GeoPoint>?>(json['outline']),
      detailLoadedAt: serializer.fromJson<DateTime?>(json['detailLoadedAt']),
      freeSpaces: serializer.fromJson<int?>(json['freeSpaces']),
      freeSpacesMeasuredAt: serializer.fromJson<DateTime?>(
        json['freeSpacesMeasuredAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'type': serializer.toJson<String>(
        $CarParksTable.$convertertype.toJson(type),
      ),
      'capacity': serializer.toJson<int>(capacity),
      'workHours': serializer.toJson<String>(workHours),
      'listedAt': serializer.toJson<DateTime>(listedAt),
      'address': serializer.toJson<String?>(address),
      'tariff': serializer.toJson<String?>(tariff),
      'freeMinutes': serializer.toJson<int?>(freeMinutes),
      'isMeasured': serializer.toJson<bool?>(isMeasured),
      'monthlyLira': serializer.toJson<int?>(monthlyLira),
      'outline': serializer.toJson<List<GeoPoint>?>(outline),
      'detailLoadedAt': serializer.toJson<DateTime?>(detailLoadedAt),
      'freeSpaces': serializer.toJson<int?>(freeSpaces),
      'freeSpacesMeasuredAt': serializer.toJson<DateTime?>(
        freeSpacesMeasuredAt,
      ),
    };
  }

  CarParkRow copyWith({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    CarParkType? type,
    int? capacity,
    String? workHours,
    DateTime? listedAt,
    Value<String?> address = const Value.absent(),
    Value<String?> tariff = const Value.absent(),
    Value<int?> freeMinutes = const Value.absent(),
    Value<bool?> isMeasured = const Value.absent(),
    Value<int?> monthlyLira = const Value.absent(),
    Value<List<GeoPoint>?> outline = const Value.absent(),
    Value<DateTime?> detailLoadedAt = const Value.absent(),
    Value<int?> freeSpaces = const Value.absent(),
    Value<DateTime?> freeSpacesMeasuredAt = const Value.absent(),
  }) => CarParkRow(
    id: id ?? this.id,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    type: type ?? this.type,
    capacity: capacity ?? this.capacity,
    workHours: workHours ?? this.workHours,
    listedAt: listedAt ?? this.listedAt,
    address: address.present ? address.value : this.address,
    tariff: tariff.present ? tariff.value : this.tariff,
    freeMinutes: freeMinutes.present ? freeMinutes.value : this.freeMinutes,
    isMeasured: isMeasured.present ? isMeasured.value : this.isMeasured,
    monthlyLira: monthlyLira.present ? monthlyLira.value : this.monthlyLira,
    outline: outline.present ? outline.value : this.outline,
    detailLoadedAt: detailLoadedAt.present
        ? detailLoadedAt.value
        : this.detailLoadedAt,
    freeSpaces: freeSpaces.present ? freeSpaces.value : this.freeSpaces,
    freeSpacesMeasuredAt: freeSpacesMeasuredAt.present
        ? freeSpacesMeasuredAt.value
        : this.freeSpacesMeasuredAt,
  );
  CarParkRow copyWithCompanion(CarParksCompanion data) {
    return CarParkRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      type: data.type.present ? data.type.value : this.type,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      workHours: data.workHours.present ? data.workHours.value : this.workHours,
      listedAt: data.listedAt.present ? data.listedAt.value : this.listedAt,
      address: data.address.present ? data.address.value : this.address,
      tariff: data.tariff.present ? data.tariff.value : this.tariff,
      freeMinutes: data.freeMinutes.present
          ? data.freeMinutes.value
          : this.freeMinutes,
      isMeasured: data.isMeasured.present
          ? data.isMeasured.value
          : this.isMeasured,
      monthlyLira: data.monthlyLira.present
          ? data.monthlyLira.value
          : this.monthlyLira,
      outline: data.outline.present ? data.outline.value : this.outline,
      detailLoadedAt: data.detailLoadedAt.present
          ? data.detailLoadedAt.value
          : this.detailLoadedAt,
      freeSpaces: data.freeSpaces.present
          ? data.freeSpaces.value
          : this.freeSpaces,
      freeSpacesMeasuredAt: data.freeSpacesMeasuredAt.present
          ? data.freeSpacesMeasuredAt.value
          : this.freeSpacesMeasuredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CarParkRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('type: $type, ')
          ..write('capacity: $capacity, ')
          ..write('workHours: $workHours, ')
          ..write('listedAt: $listedAt, ')
          ..write('address: $address, ')
          ..write('tariff: $tariff, ')
          ..write('freeMinutes: $freeMinutes, ')
          ..write('isMeasured: $isMeasured, ')
          ..write('monthlyLira: $monthlyLira, ')
          ..write('outline: $outline, ')
          ..write('detailLoadedAt: $detailLoadedAt, ')
          ..write('freeSpaces: $freeSpaces, ')
          ..write('freeSpacesMeasuredAt: $freeSpacesMeasuredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    latitude,
    longitude,
    type,
    capacity,
    workHours,
    listedAt,
    address,
    tariff,
    freeMinutes,
    isMeasured,
    monthlyLira,
    outline,
    detailLoadedAt,
    freeSpaces,
    freeSpacesMeasuredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CarParkRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.type == this.type &&
          other.capacity == this.capacity &&
          other.workHours == this.workHours &&
          other.listedAt == this.listedAt &&
          other.address == this.address &&
          other.tariff == this.tariff &&
          other.freeMinutes == this.freeMinutes &&
          other.isMeasured == this.isMeasured &&
          other.monthlyLira == this.monthlyLira &&
          other.outline == this.outline &&
          other.detailLoadedAt == this.detailLoadedAt &&
          other.freeSpaces == this.freeSpaces &&
          other.freeSpacesMeasuredAt == this.freeSpacesMeasuredAt);
}

class CarParksCompanion extends UpdateCompanion<CarParkRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<CarParkType> type;
  final Value<int> capacity;
  final Value<String> workHours;
  final Value<DateTime> listedAt;
  final Value<String?> address;
  final Value<String?> tariff;
  final Value<int?> freeMinutes;
  final Value<bool?> isMeasured;
  final Value<int?> monthlyLira;
  final Value<List<GeoPoint>?> outline;
  final Value<DateTime?> detailLoadedAt;
  final Value<int?> freeSpaces;
  final Value<DateTime?> freeSpacesMeasuredAt;
  const CarParksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.type = const Value.absent(),
    this.capacity = const Value.absent(),
    this.workHours = const Value.absent(),
    this.listedAt = const Value.absent(),
    this.address = const Value.absent(),
    this.tariff = const Value.absent(),
    this.freeMinutes = const Value.absent(),
    this.isMeasured = const Value.absent(),
    this.monthlyLira = const Value.absent(),
    this.outline = const Value.absent(),
    this.detailLoadedAt = const Value.absent(),
    this.freeSpaces = const Value.absent(),
    this.freeSpacesMeasuredAt = const Value.absent(),
  });
  CarParksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double latitude,
    required double longitude,
    required CarParkType type,
    required int capacity,
    required String workHours,
    required DateTime listedAt,
    this.address = const Value.absent(),
    this.tariff = const Value.absent(),
    this.freeMinutes = const Value.absent(),
    this.isMeasured = const Value.absent(),
    this.monthlyLira = const Value.absent(),
    this.outline = const Value.absent(),
    this.detailLoadedAt = const Value.absent(),
    this.freeSpaces = const Value.absent(),
    this.freeSpacesMeasuredAt = const Value.absent(),
  }) : name = Value(name),
       latitude = Value(latitude),
       longitude = Value(longitude),
       type = Value(type),
       capacity = Value(capacity),
       workHours = Value(workHours),
       listedAt = Value(listedAt);
  static Insertable<CarParkRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? type,
    Expression<int>? capacity,
    Expression<String>? workHours,
    Expression<DateTime>? listedAt,
    Expression<String>? address,
    Expression<String>? tariff,
    Expression<int>? freeMinutes,
    Expression<bool>? isMeasured,
    Expression<int>? monthlyLira,
    Expression<String>? outline,
    Expression<DateTime>? detailLoadedAt,
    Expression<int>? freeSpaces,
    Expression<DateTime>? freeSpacesMeasuredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (type != null) 'type': type,
      if (capacity != null) 'capacity': capacity,
      if (workHours != null) 'work_hours': workHours,
      if (listedAt != null) 'listed_at': listedAt,
      if (address != null) 'address': address,
      if (tariff != null) 'tariff': tariff,
      if (freeMinutes != null) 'free_minutes': freeMinutes,
      if (isMeasured != null) 'is_measured': isMeasured,
      if (monthlyLira != null) 'monthly_lira': monthlyLira,
      if (outline != null) 'outline': outline,
      if (detailLoadedAt != null) 'detail_loaded_at': detailLoadedAt,
      if (freeSpaces != null) 'free_spaces': freeSpaces,
      if (freeSpacesMeasuredAt != null)
        'free_spaces_measured_at': freeSpacesMeasuredAt,
    });
  }

  CarParksCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<CarParkType>? type,
    Value<int>? capacity,
    Value<String>? workHours,
    Value<DateTime>? listedAt,
    Value<String?>? address,
    Value<String?>? tariff,
    Value<int?>? freeMinutes,
    Value<bool?>? isMeasured,
    Value<int?>? monthlyLira,
    Value<List<GeoPoint>?>? outline,
    Value<DateTime?>? detailLoadedAt,
    Value<int?>? freeSpaces,
    Value<DateTime?>? freeSpacesMeasuredAt,
  }) {
    return CarParksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      type: type ?? this.type,
      capacity: capacity ?? this.capacity,
      workHours: workHours ?? this.workHours,
      listedAt: listedAt ?? this.listedAt,
      address: address ?? this.address,
      tariff: tariff ?? this.tariff,
      freeMinutes: freeMinutes ?? this.freeMinutes,
      isMeasured: isMeasured ?? this.isMeasured,
      monthlyLira: monthlyLira ?? this.monthlyLira,
      outline: outline ?? this.outline,
      detailLoadedAt: detailLoadedAt ?? this.detailLoadedAt,
      freeSpaces: freeSpaces ?? this.freeSpaces,
      freeSpacesMeasuredAt: freeSpacesMeasuredAt ?? this.freeSpacesMeasuredAt,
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
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $CarParksTable.$convertertype.toSql(type.value),
      );
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (workHours.present) {
      map['work_hours'] = Variable<String>(workHours.value);
    }
    if (listedAt.present) {
      map['listed_at'] = Variable<DateTime>(listedAt.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (tariff.present) {
      map['tariff'] = Variable<String>(tariff.value);
    }
    if (freeMinutes.present) {
      map['free_minutes'] = Variable<int>(freeMinutes.value);
    }
    if (isMeasured.present) {
      map['is_measured'] = Variable<bool>(isMeasured.value);
    }
    if (monthlyLira.present) {
      map['monthly_lira'] = Variable<int>(monthlyLira.value);
    }
    if (outline.present) {
      map['outline'] = Variable<String>(
        $CarParksTable.$converteroutlinen.toSql(outline.value),
      );
    }
    if (detailLoadedAt.present) {
      map['detail_loaded_at'] = Variable<DateTime>(detailLoadedAt.value);
    }
    if (freeSpaces.present) {
      map['free_spaces'] = Variable<int>(freeSpaces.value);
    }
    if (freeSpacesMeasuredAt.present) {
      map['free_spaces_measured_at'] = Variable<DateTime>(
        freeSpacesMeasuredAt.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CarParksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('type: $type, ')
          ..write('capacity: $capacity, ')
          ..write('workHours: $workHours, ')
          ..write('listedAt: $listedAt, ')
          ..write('address: $address, ')
          ..write('tariff: $tariff, ')
          ..write('freeMinutes: $freeMinutes, ')
          ..write('isMeasured: $isMeasured, ')
          ..write('monthlyLira: $monthlyLira, ')
          ..write('outline: $outline, ')
          ..write('detailLoadedAt: $detailLoadedAt, ')
          ..write('freeSpaces: $freeSpaces, ')
          ..write('freeSpacesMeasuredAt: $freeSpacesMeasuredAt')
          ..write(')'))
        .toString();
  }
}

class $RecentDestinationsTable extends RecentDestinations
    with TableInfo<$RecentDestinationsTable, RecentDestinationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentDestinationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<String> area = GeneratedColumn<String>(
    'area',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<DateTime> usedAt = GeneratedColumn<DateTime>(
    'used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    name,
    area,
    latitude,
    longitude,
    usedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_destinations';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentDestinationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('area')) {
      context.handle(
        _areaMeta,
        area.isAcceptableOrUnknown(data['area']!, _areaMeta),
      );
    } else if (isInserting) {
      context.missing(_areaMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_usedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name, latitude, longitude};
  @override
  RecentDestinationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentDestinationRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      area: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}used_at'],
      )!,
    );
  }

  @override
  $RecentDestinationsTable createAlias(String alias) {
    return $RecentDestinationsTable(attachedDatabase, alias);
  }
}

class RecentDestinationRow extends DataClass
    implements Insertable<RecentDestinationRow> {
  final String name;
  final String area;
  final double latitude;
  final double longitude;
  final DateTime usedAt;
  const RecentDestinationRow({
    required this.name,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.usedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['area'] = Variable<String>(area);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['used_at'] = Variable<DateTime>(usedAt);
    return map;
  }

  RecentDestinationsCompanion toCompanion(bool nullToAbsent) {
    return RecentDestinationsCompanion(
      name: Value(name),
      area: Value(area),
      latitude: Value(latitude),
      longitude: Value(longitude),
      usedAt: Value(usedAt),
    );
  }

  factory RecentDestinationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentDestinationRow(
      name: serializer.fromJson<String>(json['name']),
      area: serializer.fromJson<String>(json['area']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      usedAt: serializer.fromJson<DateTime>(json['usedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'area': serializer.toJson<String>(area),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'usedAt': serializer.toJson<DateTime>(usedAt),
    };
  }

  RecentDestinationRow copyWith({
    String? name,
    String? area,
    double? latitude,
    double? longitude,
    DateTime? usedAt,
  }) => RecentDestinationRow(
    name: name ?? this.name,
    area: area ?? this.area,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    usedAt: usedAt ?? this.usedAt,
  );
  RecentDestinationRow copyWithCompanion(RecentDestinationsCompanion data) {
    return RecentDestinationRow(
      name: data.name.present ? data.name.value : this.name,
      area: data.area.present ? data.area.value : this.area,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentDestinationRow(')
          ..write('name: $name, ')
          ..write('area: $area, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, area, latitude, longitude, usedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentDestinationRow &&
          other.name == this.name &&
          other.area == this.area &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.usedAt == this.usedAt);
}

class RecentDestinationsCompanion
    extends UpdateCompanion<RecentDestinationRow> {
  final Value<String> name;
  final Value<String> area;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<DateTime> usedAt;
  final Value<int> rowid;
  const RecentDestinationsCompanion({
    this.name = const Value.absent(),
    this.area = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentDestinationsCompanion.insert({
    required String name,
    required String area,
    required double latitude,
    required double longitude,
    required DateTime usedAt,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       area = Value(area),
       latitude = Value(latitude),
       longitude = Value(longitude),
       usedAt = Value(usedAt);
  static Insertable<RecentDestinationRow> custom({
    Expression<String>? name,
    Expression<String>? area,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<DateTime>? usedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (area != null) 'area': area,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (usedAt != null) 'used_at': usedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentDestinationsCompanion copyWith({
    Value<String>? name,
    Value<String>? area,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<DateTime>? usedAt,
    Value<int>? rowid,
  }) {
    return RecentDestinationsCompanion(
      name: name ?? this.name,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      usedAt: usedAt ?? this.usedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(area.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<DateTime>(usedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentDestinationsCompanion(')
          ..write('name: $name, ')
          ..write('area: $area, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('usedAt: $usedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTableTable extends SettingsTable
    with TableInfo<$SettingsTableTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _usualStayInMinutesMeta =
      const VerificationMeta('usualStayInMinutes');
  @override
  late final GeneratedColumn<int> usualStayInMinutes = GeneratedColumn<int>(
    'usual_stay_in_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usesParkAndRideMeta = const VerificationMeta(
    'usesParkAndRide',
  );
  @override
  late final GeneratedColumn<bool> usesParkAndRide = GeneratedColumn<bool>(
    'uses_park_and_ride',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uses_park_and_ride" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ThemeChoice, String> theme =
      GeneratedColumn<String>(
        'theme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ThemeChoice>($SettingsTableTable.$convertertheme);
  @override
  late final GeneratedColumnWithTypeConverter<MapThemeChoice, String> mapTheme =
      GeneratedColumn<String>(
        'map_theme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('app'),
      ).withConverter<MapThemeChoice>($SettingsTableTable.$convertermapTheme);
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usualStayInMinutes,
    usesParkAndRide,
    theme,
    mapTheme,
    language,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usual_stay_in_minutes')) {
      context.handle(
        _usualStayInMinutesMeta,
        usualStayInMinutes.isAcceptableOrUnknown(
          data['usual_stay_in_minutes']!,
          _usualStayInMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_usualStayInMinutesMeta);
    }
    if (data.containsKey('uses_park_and_ride')) {
      context.handle(
        _usesParkAndRideMeta,
        usesParkAndRide.isAcceptableOrUnknown(
          data['uses_park_and_ride']!,
          _usesParkAndRideMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_usesParkAndRideMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usualStayInMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usual_stay_in_minutes'],
      )!,
      usesParkAndRide: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uses_park_and_ride'],
      )!,
      theme: $SettingsTableTable.$convertertheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}theme'],
        )!,
      ),
      mapTheme: $SettingsTableTable.$convertermapTheme.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}map_theme'],
        )!,
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
    );
  }

  @override
  $SettingsTableTable createAlias(String alias) {
    return $SettingsTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ThemeChoice, String, String> $convertertheme =
      const EnumNameConverter<ThemeChoice>(ThemeChoice.values);
  static JsonTypeConverter2<MapThemeChoice, String, String> $convertermapTheme =
      const EnumNameConverter<MapThemeChoice>(MapThemeChoice.values);
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final int usualStayInMinutes;
  final bool usesParkAndRide;
  final ThemeChoice theme;
  final MapThemeChoice mapTheme;
  final String? language;
  const SettingsRow({
    required this.id,
    required this.usualStayInMinutes,
    required this.usesParkAndRide,
    required this.theme,
    required this.mapTheme,
    this.language,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usual_stay_in_minutes'] = Variable<int>(usualStayInMinutes);
    map['uses_park_and_ride'] = Variable<bool>(usesParkAndRide);
    {
      map['theme'] = Variable<String>(
        $SettingsTableTable.$convertertheme.toSql(theme),
      );
    }
    {
      map['map_theme'] = Variable<String>(
        $SettingsTableTable.$convertermapTheme.toSql(mapTheme),
      );
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    return map;
  }

  SettingsTableCompanion toCompanion(bool nullToAbsent) {
    return SettingsTableCompanion(
      id: Value(id),
      usualStayInMinutes: Value(usualStayInMinutes),
      usesParkAndRide: Value(usesParkAndRide),
      theme: Value(theme),
      mapTheme: Value(mapTheme),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      usualStayInMinutes: serializer.fromJson<int>(json['usualStayInMinutes']),
      usesParkAndRide: serializer.fromJson<bool>(json['usesParkAndRide']),
      theme: $SettingsTableTable.$convertertheme.fromJson(
        serializer.fromJson<String>(json['theme']),
      ),
      mapTheme: $SettingsTableTable.$convertermapTheme.fromJson(
        serializer.fromJson<String>(json['mapTheme']),
      ),
      language: serializer.fromJson<String?>(json['language']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usualStayInMinutes': serializer.toJson<int>(usualStayInMinutes),
      'usesParkAndRide': serializer.toJson<bool>(usesParkAndRide),
      'theme': serializer.toJson<String>(
        $SettingsTableTable.$convertertheme.toJson(theme),
      ),
      'mapTheme': serializer.toJson<String>(
        $SettingsTableTable.$convertermapTheme.toJson(mapTheme),
      ),
      'language': serializer.toJson<String?>(language),
    };
  }

  SettingsRow copyWith({
    int? id,
    int? usualStayInMinutes,
    bool? usesParkAndRide,
    ThemeChoice? theme,
    MapThemeChoice? mapTheme,
    Value<String?> language = const Value.absent(),
  }) => SettingsRow(
    id: id ?? this.id,
    usualStayInMinutes: usualStayInMinutes ?? this.usualStayInMinutes,
    usesParkAndRide: usesParkAndRide ?? this.usesParkAndRide,
    theme: theme ?? this.theme,
    mapTheme: mapTheme ?? this.mapTheme,
    language: language.present ? language.value : this.language,
  );
  SettingsRow copyWithCompanion(SettingsTableCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      usualStayInMinutes: data.usualStayInMinutes.present
          ? data.usualStayInMinutes.value
          : this.usualStayInMinutes,
      usesParkAndRide: data.usesParkAndRide.present
          ? data.usesParkAndRide.value
          : this.usesParkAndRide,
      theme: data.theme.present ? data.theme.value : this.theme,
      mapTheme: data.mapTheme.present ? data.mapTheme.value : this.mapTheme,
      language: data.language.present ? data.language.value : this.language,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('usualStayInMinutes: $usualStayInMinutes, ')
          ..write('usesParkAndRide: $usesParkAndRide, ')
          ..write('theme: $theme, ')
          ..write('mapTheme: $mapTheme, ')
          ..write('language: $language')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    usualStayInMinutes,
    usesParkAndRide,
    theme,
    mapTheme,
    language,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.usualStayInMinutes == this.usualStayInMinutes &&
          other.usesParkAndRide == this.usesParkAndRide &&
          other.theme == this.theme &&
          other.mapTheme == this.mapTheme &&
          other.language == this.language);
}

class SettingsTableCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<int> usualStayInMinutes;
  final Value<bool> usesParkAndRide;
  final Value<ThemeChoice> theme;
  final Value<MapThemeChoice> mapTheme;
  final Value<String?> language;
  const SettingsTableCompanion({
    this.id = const Value.absent(),
    this.usualStayInMinutes = const Value.absent(),
    this.usesParkAndRide = const Value.absent(),
    this.theme = const Value.absent(),
    this.mapTheme = const Value.absent(),
    this.language = const Value.absent(),
  });
  SettingsTableCompanion.insert({
    this.id = const Value.absent(),
    required int usualStayInMinutes,
    required bool usesParkAndRide,
    required ThemeChoice theme,
    this.mapTheme = const Value.absent(),
    this.language = const Value.absent(),
  }) : usualStayInMinutes = Value(usualStayInMinutes),
       usesParkAndRide = Value(usesParkAndRide),
       theme = Value(theme);
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<int>? usualStayInMinutes,
    Expression<bool>? usesParkAndRide,
    Expression<String>? theme,
    Expression<String>? mapTheme,
    Expression<String>? language,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usualStayInMinutes != null)
        'usual_stay_in_minutes': usualStayInMinutes,
      if (usesParkAndRide != null) 'uses_park_and_ride': usesParkAndRide,
      if (theme != null) 'theme': theme,
      if (mapTheme != null) 'map_theme': mapTheme,
      if (language != null) 'language': language,
    });
  }

  SettingsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? usualStayInMinutes,
    Value<bool>? usesParkAndRide,
    Value<ThemeChoice>? theme,
    Value<MapThemeChoice>? mapTheme,
    Value<String?>? language,
  }) {
    return SettingsTableCompanion(
      id: id ?? this.id,
      usualStayInMinutes: usualStayInMinutes ?? this.usualStayInMinutes,
      usesParkAndRide: usesParkAndRide ?? this.usesParkAndRide,
      theme: theme ?? this.theme,
      mapTheme: mapTheme ?? this.mapTheme,
      language: language ?? this.language,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usualStayInMinutes.present) {
      map['usual_stay_in_minutes'] = Variable<int>(usualStayInMinutes.value);
    }
    if (usesParkAndRide.present) {
      map['uses_park_and_ride'] = Variable<bool>(usesParkAndRide.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(
        $SettingsTableTable.$convertertheme.toSql(theme.value),
      );
    }
    if (mapTheme.present) {
      map['map_theme'] = Variable<String>(
        $SettingsTableTable.$convertermapTheme.toSql(mapTheme.value),
      );
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('usualStayInMinutes: $usualStayInMinutes, ')
          ..write('usesParkAndRide: $usesParkAndRide, ')
          ..write('theme: $theme, ')
          ..write('mapTheme: $mapTheme, ')
          ..write('language: $language')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CarParksTable carParks = $CarParksTable(this);
  late final $RecentDestinationsTable recentDestinations =
      $RecentDestinationsTable(this);
  late final $SettingsTableTable settingsTable = $SettingsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    carParks,
    recentDestinations,
    settingsTable,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$CarParksTableCreateCompanionBuilder = CarParksCompanion Function({
  Value<int> id,
  required String name,
  required double latitude,
  required double longitude,
  required CarParkType type,
  required int capacity,
  required String workHours,
  required DateTime listedAt,
  Value<String?> address,
  Value<String?> tariff,
  Value<int?> freeMinutes,
  Value<bool?> isMeasured,
  Value<int?> monthlyLira,
  Value<List<GeoPoint>?> outline,
  Value<DateTime?> detailLoadedAt,
  Value<int?> freeSpaces,
  Value<DateTime?> freeSpacesMeasuredAt,
});
typedef $$CarParksTableUpdateCompanionBuilder = CarParksCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<double> latitude,
  Value<double> longitude,
  Value<CarParkType> type,
  Value<int> capacity,
  Value<String> workHours,
  Value<DateTime> listedAt,
  Value<String?> address,
  Value<String?> tariff,
  Value<int?> freeMinutes,
  Value<bool?> isMeasured,
  Value<int?> monthlyLira,
  Value<List<GeoPoint>?> outline,
  Value<DateTime?> detailLoadedAt,
  Value<int?> freeSpaces,
  Value<DateTime?> freeSpacesMeasuredAt,
});

class $$CarParksTableFilterComposer
    extends Composer<_$AppDatabase, $CarParksTable> {
  $$CarParksTableFilterComposer({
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

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CarParkType, CarParkType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workHours => $composableBuilder(
    column: $table.workHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get listedAt => $composableBuilder(
    column: $table.listedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tariff => $composableBuilder(
    column: $table.tariff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeMinutes => $composableBuilder(
    column: $table.freeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMeasured => $composableBuilder(
    column: $table.isMeasured,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyLira => $composableBuilder(
    column: $table.monthlyLira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<GeoPoint>?, List<GeoPoint>, String>
  get outline => $composableBuilder(
    column: $table.outline,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get detailLoadedAt => $composableBuilder(
    column: $table.detailLoadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeSpaces => $composableBuilder(
    column: $table.freeSpaces,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get freeSpacesMeasuredAt => $composableBuilder(
    column: $table.freeSpacesMeasuredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CarParksTableOrderingComposer
    extends Composer<_$AppDatabase, $CarParksTable> {
  $$CarParksTableOrderingComposer({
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

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workHours => $composableBuilder(
    column: $table.workHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get listedAt => $composableBuilder(
    column: $table.listedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tariff => $composableBuilder(
    column: $table.tariff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeMinutes => $composableBuilder(
    column: $table.freeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMeasured => $composableBuilder(
    column: $table.isMeasured,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyLira => $composableBuilder(
    column: $table.monthlyLira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outline => $composableBuilder(
    column: $table.outline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detailLoadedAt => $composableBuilder(
    column: $table.detailLoadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeSpaces => $composableBuilder(
    column: $table.freeSpaces,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get freeSpacesMeasuredAt => $composableBuilder(
    column: $table.freeSpacesMeasuredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CarParksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CarParksTable> {
  $$CarParksTableAnnotationComposer({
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

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CarParkType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<String> get workHours =>
      $composableBuilder(column: $table.workHours, builder: (column) => column);

  GeneratedColumn<DateTime> get listedAt =>
      $composableBuilder(column: $table.listedAt, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get tariff =>
      $composableBuilder(column: $table.tariff, builder: (column) => column);

  GeneratedColumn<int> get freeMinutes => $composableBuilder(
    column: $table.freeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMeasured => $composableBuilder(
    column: $table.isMeasured,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyLira => $composableBuilder(
    column: $table.monthlyLira,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<GeoPoint>?, String> get outline =>
      $composableBuilder(column: $table.outline, builder: (column) => column);

  GeneratedColumn<DateTime> get detailLoadedAt => $composableBuilder(
    column: $table.detailLoadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get freeSpaces => $composableBuilder(
    column: $table.freeSpaces,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get freeSpacesMeasuredAt => $composableBuilder(
    column: $table.freeSpacesMeasuredAt,
    builder: (column) => column,
  );
}

class $$CarParksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CarParksTable,
          CarParkRow,
          $$CarParksTableFilterComposer,
          $$CarParksTableOrderingComposer,
          $$CarParksTableAnnotationComposer,
          $$CarParksTableCreateCompanionBuilder,
          $$CarParksTableUpdateCompanionBuilder,
          (
            CarParkRow,
            BaseReferences<_$AppDatabase, $CarParksTable, CarParkRow>,
          ),
          CarParkRow,
          PrefetchHooks Function()
        > {
  $$CarParksTableTableManager(_$AppDatabase db, $CarParksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CarParksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CarParksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CarParksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<CarParkType> type = const Value.absent(),
                Value<int> capacity = const Value.absent(),
                Value<String> workHours = const Value.absent(),
                Value<DateTime> listedAt = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> tariff = const Value.absent(),
                Value<int?> freeMinutes = const Value.absent(),
                Value<bool?> isMeasured = const Value.absent(),
                Value<int?> monthlyLira = const Value.absent(),
                Value<List<GeoPoint>?> outline = const Value.absent(),
                Value<DateTime?> detailLoadedAt = const Value.absent(),
                Value<int?> freeSpaces = const Value.absent(),
                Value<DateTime?> freeSpacesMeasuredAt = const Value.absent(),
              }) => CarParksCompanion(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                type: type,
                capacity: capacity,
                workHours: workHours,
                listedAt: listedAt,
                address: address,
                tariff: tariff,
                freeMinutes: freeMinutes,
                isMeasured: isMeasured,
                monthlyLira: monthlyLira,
                outline: outline,
                detailLoadedAt: detailLoadedAt,
                freeSpaces: freeSpaces,
                freeSpacesMeasuredAt: freeSpacesMeasuredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double latitude,
                required double longitude,
                required CarParkType type,
                required int capacity,
                required String workHours,
                required DateTime listedAt,
                Value<String?> address = const Value.absent(),
                Value<String?> tariff = const Value.absent(),
                Value<int?> freeMinutes = const Value.absent(),
                Value<bool?> isMeasured = const Value.absent(),
                Value<int?> monthlyLira = const Value.absent(),
                Value<List<GeoPoint>?> outline = const Value.absent(),
                Value<DateTime?> detailLoadedAt = const Value.absent(),
                Value<int?> freeSpaces = const Value.absent(),
                Value<DateTime?> freeSpacesMeasuredAt = const Value.absent(),
              }) => CarParksCompanion.insert(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                type: type,
                capacity: capacity,
                workHours: workHours,
                listedAt: listedAt,
                address: address,
                tariff: tariff,
                freeMinutes: freeMinutes,
                isMeasured: isMeasured,
                monthlyLira: monthlyLira,
                outline: outline,
                detailLoadedAt: detailLoadedAt,
                freeSpaces: freeSpaces,
                freeSpacesMeasuredAt: freeSpacesMeasuredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CarParksTable, CarParkRow>(table),
                  BaseReferences<_$AppDatabase, $CarParksTable, CarParkRow>(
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

typedef $$CarParksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CarParksTable,
      CarParkRow,
      $$CarParksTableFilterComposer,
      $$CarParksTableOrderingComposer,
      $$CarParksTableAnnotationComposer,
      $$CarParksTableCreateCompanionBuilder,
      $$CarParksTableUpdateCompanionBuilder,
      (CarParkRow, BaseReferences<_$AppDatabase, $CarParksTable, CarParkRow>),
      CarParkRow,
      PrefetchHooks Function()
    >;
typedef $$RecentDestinationsTableCreateCompanionBuilder =
    RecentDestinationsCompanion Function({
      required String name,
      required String area,
      required double latitude,
      required double longitude,
      required DateTime usedAt,
      Value<int> rowid,
    });
typedef $$RecentDestinationsTableUpdateCompanionBuilder =
    RecentDestinationsCompanion Function({
      Value<String> name,
      Value<String> area,
      Value<double> latitude,
      Value<double> longitude,
      Value<DateTime> usedAt,
      Value<int> rowid,
    });

class $$RecentDestinationsTableFilterComposer
    extends Composer<_$AppDatabase, $RecentDestinationsTable> {
  $$RecentDestinationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentDestinationsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentDestinationsTable> {
  $$RecentDestinationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentDestinationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentDestinationsTable> {
  $$RecentDestinationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);
}

class $$RecentDestinationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentDestinationsTable,
          RecentDestinationRow,
          $$RecentDestinationsTableFilterComposer,
          $$RecentDestinationsTableOrderingComposer,
          $$RecentDestinationsTableAnnotationComposer,
          $$RecentDestinationsTableCreateCompanionBuilder,
          $$RecentDestinationsTableUpdateCompanionBuilder,
          (
            RecentDestinationRow,
            BaseReferences<
              _$AppDatabase,
              $RecentDestinationsTable,
              RecentDestinationRow
            >,
          ),
          RecentDestinationRow,
          PrefetchHooks Function()
        > {
  $$RecentDestinationsTableTableManager(
    _$AppDatabase db,
    $RecentDestinationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentDestinationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentDestinationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentDestinationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> area = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<DateTime> usedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentDestinationsCompanion(
                name: name,
                area: area,
                latitude: latitude,
                longitude: longitude,
                usedAt: usedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                required String area,
                required double latitude,
                required double longitude,
                required DateTime usedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentDestinationsCompanion.insert(
                name: name,
                area: area,
                latitude: latitude,
                longitude: longitude,
                usedAt: usedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentDestinationsTable, RecentDestinationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RecentDestinationsTable,
                    RecentDestinationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentDestinationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentDestinationsTable,
      RecentDestinationRow,
      $$RecentDestinationsTableFilterComposer,
      $$RecentDestinationsTableOrderingComposer,
      $$RecentDestinationsTableAnnotationComposer,
      $$RecentDestinationsTableCreateCompanionBuilder,
      $$RecentDestinationsTableUpdateCompanionBuilder,
      (
        RecentDestinationRow,
        BaseReferences<
          _$AppDatabase,
          $RecentDestinationsTable,
          RecentDestinationRow
        >,
      ),
      RecentDestinationRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableTableCreateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      required int usualStayInMinutes,
      required bool usesParkAndRide,
      required ThemeChoice theme,
      Value<MapThemeChoice> mapTheme,
      Value<String?> language,
    });
typedef $$SettingsTableTableUpdateCompanionBuilder =
    SettingsTableCompanion Function({
      Value<int> id,
      Value<int> usualStayInMinutes,
      Value<bool> usesParkAndRide,
      Value<ThemeChoice> theme,
      Value<MapThemeChoice> mapTheme,
      Value<String?> language,
    });

class $$SettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableFilterComposer({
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

  ColumnFilters<int> get usualStayInMinutes => $composableBuilder(
    column: $table.usualStayInMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get usesParkAndRide => $composableBuilder(
    column: $table.usesParkAndRide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ThemeChoice, ThemeChoice, String> get theme =>
      $composableBuilder(
        column: $table.theme,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<MapThemeChoice, MapThemeChoice, String>
  get mapTheme => $composableBuilder(
    column: $table.mapTheme,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableOrderingComposer({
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

  ColumnOrderings<int> get usualStayInMinutes => $composableBuilder(
    column: $table.usualStayInMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get usesParkAndRide => $composableBuilder(
    column: $table.usesParkAndRide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mapTheme => $composableBuilder(
    column: $table.mapTheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTableTable> {
  $$SettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get usualStayInMinutes => $composableBuilder(
    column: $table.usualStayInMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get usesParkAndRide => $composableBuilder(
    column: $table.usesParkAndRide,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ThemeChoice, String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MapThemeChoice, String> get mapTheme =>
      $composableBuilder(column: $table.mapTheme, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);
}

class $$SettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTableTable,
          SettingsRow,
          $$SettingsTableTableFilterComposer,
          $$SettingsTableTableOrderingComposer,
          $$SettingsTableTableAnnotationComposer,
          $$SettingsTableTableCreateCompanionBuilder,
          $$SettingsTableTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableTableManager(_$AppDatabase db, $SettingsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usualStayInMinutes = const Value.absent(),
                Value<bool> usesParkAndRide = const Value.absent(),
                Value<ThemeChoice> theme = const Value.absent(),
                Value<MapThemeChoice> mapTheme = const Value.absent(),
                Value<String?> language = const Value.absent(),
              }) => SettingsTableCompanion(
                id: id,
                usualStayInMinutes: usualStayInMinutes,
                usesParkAndRide: usesParkAndRide,
                theme: theme,
                mapTheme: mapTheme,
                language: language,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usualStayInMinutes,
                required bool usesParkAndRide,
                required ThemeChoice theme,
                Value<MapThemeChoice> mapTheme = const Value.absent(),
                Value<String?> language = const Value.absent(),
              }) => SettingsTableCompanion.insert(
                id: id,
                usualStayInMinutes: usualStayInMinutes,
                usesParkAndRide: usesParkAndRide,
                theme: theme,
                mapTheme: mapTheme,
                language: language,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTableTable, SettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SettingsTableTable,
                    SettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTableTable,
      SettingsRow,
      $$SettingsTableTableFilterComposer,
      $$SettingsTableTableOrderingComposer,
      $$SettingsTableTableAnnotationComposer,
      $$SettingsTableTableCreateCompanionBuilder,
      $$SettingsTableTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $SettingsTableTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CarParksTableTableManager get carParks =>
      $$CarParksTableTableManager(_db, _db.carParks);
  $$RecentDestinationsTableTableManager get recentDestinations =>
      $$RecentDestinationsTableTableManager(_db, _db.recentDestinations);
  $$SettingsTableTableTableManager get settingsTable =>
      $$SettingsTableTableTableManager(_db, _db.settingsTable);
}
