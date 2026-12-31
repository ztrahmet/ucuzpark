// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CarParkRowsTable extends CarParkRows
    with TableInfo<$CarParkRowsTable, CarParkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CarParkRowsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _districtMeta = const VerificationMeta(
    'district',
  );
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
    'district',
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
      ).withConverter<CarParkType>($CarParkRowsTable.$convertertype);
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
  static const VerificationMeta _listedFreeSpacesMeta = const VerificationMeta(
    'listedFreeSpaces',
  );
  @override
  late final GeneratedColumn<int> listedFreeSpaces = GeneratedColumn<int>(
    'listed_free_spaces',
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
  static const VerificationMeta _freeMinutesMeta = const VerificationMeta(
    'freeMinutes',
  );
  @override
  late final GeneratedColumn<int> freeMinutes = GeneratedColumn<int>(
    'free_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadedAtMeta = const VerificationMeta(
    'loadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loadedAt = GeneratedColumn<DateTime>(
    'loaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    district,
    latitude,
    longitude,
    type,
    capacity,
    listedFreeSpaces,
    workHours,
    freeMinutes,
    loadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'car_park_rows';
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
    if (data.containsKey('district')) {
      context.handle(
        _districtMeta,
        district.isAcceptableOrUnknown(data['district']!, _districtMeta),
      );
    } else if (isInserting) {
      context.missing(_districtMeta);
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
    if (data.containsKey('listed_free_spaces')) {
      context.handle(
        _listedFreeSpacesMeta,
        listedFreeSpaces.isAcceptableOrUnknown(
          data['listed_free_spaces']!,
          _listedFreeSpacesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_listedFreeSpacesMeta);
    }
    if (data.containsKey('work_hours')) {
      context.handle(
        _workHoursMeta,
        workHours.isAcceptableOrUnknown(data['work_hours']!, _workHoursMeta),
      );
    } else if (isInserting) {
      context.missing(_workHoursMeta);
    }
    if (data.containsKey('free_minutes')) {
      context.handle(
        _freeMinutesMeta,
        freeMinutes.isAcceptableOrUnknown(
          data['free_minutes']!,
          _freeMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_freeMinutesMeta);
    }
    if (data.containsKey('loaded_at')) {
      context.handle(
        _loadedAtMeta,
        loadedAt.isAcceptableOrUnknown(data['loaded_at']!, _loadedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loadedAtMeta);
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
      district: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      type: $CarParkRowsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity'],
      )!,
      listedFreeSpaces: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listed_free_spaces'],
      )!,
      workHours: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_hours'],
      )!,
      freeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_minutes'],
      )!,
      loadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}loaded_at'],
      )!,
    );
  }

  @override
  $CarParkRowsTable createAlias(String alias) {
    return $CarParkRowsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CarParkType, String, String> $convertertype =
      const EnumNameConverter<CarParkType>(CarParkType.values);
}

class CarParkRow extends DataClass implements Insertable<CarParkRow> {
  final int id;
  final String name;
  final String district;
  final double latitude;
  final double longitude;
  final CarParkType type;
  final int capacity;
  final int listedFreeSpaces;
  final String workHours;
  final int freeMinutes;
  final DateTime loadedAt;
  const CarParkRow({
    required this.id,
    required this.name,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.capacity,
    required this.listedFreeSpaces,
    required this.workHours,
    required this.freeMinutes,
    required this.loadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['district'] = Variable<String>(district);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    {
      map['type'] = Variable<String>(
        $CarParkRowsTable.$convertertype.toSql(type),
      );
    }
    map['capacity'] = Variable<int>(capacity);
    map['listed_free_spaces'] = Variable<int>(listedFreeSpaces);
    map['work_hours'] = Variable<String>(workHours);
    map['free_minutes'] = Variable<int>(freeMinutes);
    map['loaded_at'] = Variable<DateTime>(loadedAt);
    return map;
  }

  CarParkRowsCompanion toCompanion(bool nullToAbsent) {
    return CarParkRowsCompanion(
      id: Value(id),
      name: Value(name),
      district: Value(district),
      latitude: Value(latitude),
      longitude: Value(longitude),
      type: Value(type),
      capacity: Value(capacity),
      listedFreeSpaces: Value(listedFreeSpaces),
      workHours: Value(workHours),
      freeMinutes: Value(freeMinutes),
      loadedAt: Value(loadedAt),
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
      district: serializer.fromJson<String>(json['district']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      type: $CarParkRowsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      capacity: serializer.fromJson<int>(json['capacity']),
      listedFreeSpaces: serializer.fromJson<int>(json['listedFreeSpaces']),
      workHours: serializer.fromJson<String>(json['workHours']),
      freeMinutes: serializer.fromJson<int>(json['freeMinutes']),
      loadedAt: serializer.fromJson<DateTime>(json['loadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'district': serializer.toJson<String>(district),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'type': serializer.toJson<String>(
        $CarParkRowsTable.$convertertype.toJson(type),
      ),
      'capacity': serializer.toJson<int>(capacity),
      'listedFreeSpaces': serializer.toJson<int>(listedFreeSpaces),
      'workHours': serializer.toJson<String>(workHours),
      'freeMinutes': serializer.toJson<int>(freeMinutes),
      'loadedAt': serializer.toJson<DateTime>(loadedAt),
    };
  }

  CarParkRow copyWith({
    int? id,
    String? name,
    String? district,
    double? latitude,
    double? longitude,
    CarParkType? type,
    int? capacity,
    int? listedFreeSpaces,
    String? workHours,
    int? freeMinutes,
    DateTime? loadedAt,
  }) => CarParkRow(
    id: id ?? this.id,
    name: name ?? this.name,
    district: district ?? this.district,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    type: type ?? this.type,
    capacity: capacity ?? this.capacity,
    listedFreeSpaces: listedFreeSpaces ?? this.listedFreeSpaces,
    workHours: workHours ?? this.workHours,
    freeMinutes: freeMinutes ?? this.freeMinutes,
    loadedAt: loadedAt ?? this.loadedAt,
  );
  CarParkRow copyWithCompanion(CarParkRowsCompanion data) {
    return CarParkRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      district: data.district.present ? data.district.value : this.district,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      type: data.type.present ? data.type.value : this.type,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      listedFreeSpaces: data.listedFreeSpaces.present
          ? data.listedFreeSpaces.value
          : this.listedFreeSpaces,
      workHours: data.workHours.present ? data.workHours.value : this.workHours,
      freeMinutes: data.freeMinutes.present
          ? data.freeMinutes.value
          : this.freeMinutes,
      loadedAt: data.loadedAt.present ? data.loadedAt.value : this.loadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CarParkRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('district: $district, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('type: $type, ')
          ..write('capacity: $capacity, ')
          ..write('listedFreeSpaces: $listedFreeSpaces, ')
          ..write('workHours: $workHours, ')
          ..write('freeMinutes: $freeMinutes, ')
          ..write('loadedAt: $loadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    district,
    latitude,
    longitude,
    type,
    capacity,
    listedFreeSpaces,
    workHours,
    freeMinutes,
    loadedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CarParkRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.district == this.district &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.type == this.type &&
          other.capacity == this.capacity &&
          other.listedFreeSpaces == this.listedFreeSpaces &&
          other.workHours == this.workHours &&
          other.freeMinutes == this.freeMinutes &&
          other.loadedAt == this.loadedAt);
}

class CarParkRowsCompanion extends UpdateCompanion<CarParkRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> district;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<CarParkType> type;
  final Value<int> capacity;
  final Value<int> listedFreeSpaces;
  final Value<String> workHours;
  final Value<int> freeMinutes;
  final Value<DateTime> loadedAt;
  const CarParkRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.district = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.type = const Value.absent(),
    this.capacity = const Value.absent(),
    this.listedFreeSpaces = const Value.absent(),
    this.workHours = const Value.absent(),
    this.freeMinutes = const Value.absent(),
    this.loadedAt = const Value.absent(),
  });
  CarParkRowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String district,
    required double latitude,
    required double longitude,
    required CarParkType type,
    required int capacity,
    required int listedFreeSpaces,
    required String workHours,
    required int freeMinutes,
    required DateTime loadedAt,
  }) : name = Value(name),
       district = Value(district),
       latitude = Value(latitude),
       longitude = Value(longitude),
       type = Value(type),
       capacity = Value(capacity),
       listedFreeSpaces = Value(listedFreeSpaces),
       workHours = Value(workHours),
       freeMinutes = Value(freeMinutes),
       loadedAt = Value(loadedAt);
  static Insertable<CarParkRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? district,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? type,
    Expression<int>? capacity,
    Expression<int>? listedFreeSpaces,
    Expression<String>? workHours,
    Expression<int>? freeMinutes,
    Expression<DateTime>? loadedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (district != null) 'district': district,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (type != null) 'type': type,
      if (capacity != null) 'capacity': capacity,
      if (listedFreeSpaces != null) 'listed_free_spaces': listedFreeSpaces,
      if (workHours != null) 'work_hours': workHours,
      if (freeMinutes != null) 'free_minutes': freeMinutes,
      if (loadedAt != null) 'loaded_at': loadedAt,
    });
  }

  CarParkRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? district,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<CarParkType>? type,
    Value<int>? capacity,
    Value<int>? listedFreeSpaces,
    Value<String>? workHours,
    Value<int>? freeMinutes,
    Value<DateTime>? loadedAt,
  }) {
    return CarParkRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      district: district ?? this.district,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      type: type ?? this.type,
      capacity: capacity ?? this.capacity,
      listedFreeSpaces: listedFreeSpaces ?? this.listedFreeSpaces,
      workHours: workHours ?? this.workHours,
      freeMinutes: freeMinutes ?? this.freeMinutes,
      loadedAt: loadedAt ?? this.loadedAt,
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
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $CarParkRowsTable.$convertertype.toSql(type.value),
      );
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (listedFreeSpaces.present) {
      map['listed_free_spaces'] = Variable<int>(listedFreeSpaces.value);
    }
    if (workHours.present) {
      map['work_hours'] = Variable<String>(workHours.value);
    }
    if (freeMinutes.present) {
      map['free_minutes'] = Variable<int>(freeMinutes.value);
    }
    if (loadedAt.present) {
      map['loaded_at'] = Variable<DateTime>(loadedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CarParkRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('district: $district, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('type: $type, ')
          ..write('capacity: $capacity, ')
          ..write('listedFreeSpaces: $listedFreeSpaces, ')
          ..write('workHours: $workHours, ')
          ..write('freeMinutes: $freeMinutes, ')
          ..write('loadedAt: $loadedAt')
          ..write(')'))
        .toString();
  }
}

class $DetailRowsTable extends DetailRows
    with TableInfo<$DetailRowsTable, DetailRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DetailRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _carParkIdMeta = const VerificationMeta(
    'carParkId',
  );
  @override
  late final GeneratedColumn<int> carParkId = GeneratedColumn<int>(
    'car_park_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tariffMeta = const VerificationMeta('tariff');
  @override
  late final GeneratedColumn<String> tariff = GeneratedColumn<String>(
    'tariff',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _loadedAtMeta = const VerificationMeta(
    'loadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loadedAt = GeneratedColumn<DateTime>(
    'loaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    carParkId,
    address,
    tariff,
    freeSpaces,
    updatedAt,
    loadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'detail_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DetailRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('car_park_id')) {
      context.handle(
        _carParkIdMeta,
        carParkId.isAcceptableOrUnknown(data['car_park_id']!, _carParkIdMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('tariff')) {
      context.handle(
        _tariffMeta,
        tariff.isAcceptableOrUnknown(data['tariff']!, _tariffMeta),
      );
    } else if (isInserting) {
      context.missing(_tariffMeta);
    }
    if (data.containsKey('free_spaces')) {
      context.handle(
        _freeSpacesMeta,
        freeSpaces.isAcceptableOrUnknown(data['free_spaces']!, _freeSpacesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('loaded_at')) {
      context.handle(
        _loadedAtMeta,
        loadedAt.isAcceptableOrUnknown(data['loaded_at']!, _loadedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {carParkId};
  @override
  DetailRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DetailRow(
      carParkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}car_park_id'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      tariff: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tariff'],
      )!,
      freeSpaces: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}free_spaces'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      loadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}loaded_at'],
      )!,
    );
  }

  @override
  $DetailRowsTable createAlias(String alias) {
    return $DetailRowsTable(attachedDatabase, alias);
  }
}

class DetailRow extends DataClass implements Insertable<DetailRow> {
  final int carParkId;
  final String address;
  final String tariff;
  final int? freeSpaces;
  final DateTime? updatedAt;
  final DateTime loadedAt;
  const DetailRow({
    required this.carParkId,
    required this.address,
    required this.tariff,
    this.freeSpaces,
    this.updatedAt,
    required this.loadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['car_park_id'] = Variable<int>(carParkId);
    map['address'] = Variable<String>(address);
    map['tariff'] = Variable<String>(tariff);
    if (!nullToAbsent || freeSpaces != null) {
      map['free_spaces'] = Variable<int>(freeSpaces);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['loaded_at'] = Variable<DateTime>(loadedAt);
    return map;
  }

  DetailRowsCompanion toCompanion(bool nullToAbsent) {
    return DetailRowsCompanion(
      carParkId: Value(carParkId),
      address: Value(address),
      tariff: Value(tariff),
      freeSpaces: freeSpaces == null && nullToAbsent
          ? const Value.absent()
          : Value(freeSpaces),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      loadedAt: Value(loadedAt),
    );
  }

  factory DetailRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DetailRow(
      carParkId: serializer.fromJson<int>(json['carParkId']),
      address: serializer.fromJson<String>(json['address']),
      tariff: serializer.fromJson<String>(json['tariff']),
      freeSpaces: serializer.fromJson<int?>(json['freeSpaces']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      loadedAt: serializer.fromJson<DateTime>(json['loadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'carParkId': serializer.toJson<int>(carParkId),
      'address': serializer.toJson<String>(address),
      'tariff': serializer.toJson<String>(tariff),
      'freeSpaces': serializer.toJson<int?>(freeSpaces),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'loadedAt': serializer.toJson<DateTime>(loadedAt),
    };
  }

  DetailRow copyWith({
    int? carParkId,
    String? address,
    String? tariff,
    Value<int?> freeSpaces = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    DateTime? loadedAt,
  }) => DetailRow(
    carParkId: carParkId ?? this.carParkId,
    address: address ?? this.address,
    tariff: tariff ?? this.tariff,
    freeSpaces: freeSpaces.present ? freeSpaces.value : this.freeSpaces,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    loadedAt: loadedAt ?? this.loadedAt,
  );
  DetailRow copyWithCompanion(DetailRowsCompanion data) {
    return DetailRow(
      carParkId: data.carParkId.present ? data.carParkId.value : this.carParkId,
      address: data.address.present ? data.address.value : this.address,
      tariff: data.tariff.present ? data.tariff.value : this.tariff,
      freeSpaces: data.freeSpaces.present
          ? data.freeSpaces.value
          : this.freeSpaces,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      loadedAt: data.loadedAt.present ? data.loadedAt.value : this.loadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DetailRow(')
          ..write('carParkId: $carParkId, ')
          ..write('address: $address, ')
          ..write('tariff: $tariff, ')
          ..write('freeSpaces: $freeSpaces, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('loadedAt: $loadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(carParkId, address, tariff, freeSpaces, updatedAt, loadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DetailRow &&
          other.carParkId == this.carParkId &&
          other.address == this.address &&
          other.tariff == this.tariff &&
          other.freeSpaces == this.freeSpaces &&
          other.updatedAt == this.updatedAt &&
          other.loadedAt == this.loadedAt);
}

class DetailRowsCompanion extends UpdateCompanion<DetailRow> {
  final Value<int> carParkId;
  final Value<String> address;
  final Value<String> tariff;
  final Value<int?> freeSpaces;
  final Value<DateTime?> updatedAt;
  final Value<DateTime> loadedAt;
  const DetailRowsCompanion({
    this.carParkId = const Value.absent(),
    this.address = const Value.absent(),
    this.tariff = const Value.absent(),
    this.freeSpaces = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.loadedAt = const Value.absent(),
  });
  DetailRowsCompanion.insert({
    this.carParkId = const Value.absent(),
    required String address,
    required String tariff,
    this.freeSpaces = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required DateTime loadedAt,
  }) : address = Value(address),
       tariff = Value(tariff),
       loadedAt = Value(loadedAt);
  static Insertable<DetailRow> custom({
    Expression<int>? carParkId,
    Expression<String>? address,
    Expression<String>? tariff,
    Expression<int>? freeSpaces,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? loadedAt,
  }) {
    return RawValuesInsertable({
      if (carParkId != null) 'car_park_id': carParkId,
      if (address != null) 'address': address,
      if (tariff != null) 'tariff': tariff,
      if (freeSpaces != null) 'free_spaces': freeSpaces,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (loadedAt != null) 'loaded_at': loadedAt,
    });
  }

  DetailRowsCompanion copyWith({
    Value<int>? carParkId,
    Value<String>? address,
    Value<String>? tariff,
    Value<int?>? freeSpaces,
    Value<DateTime?>? updatedAt,
    Value<DateTime>? loadedAt,
  }) {
    return DetailRowsCompanion(
      carParkId: carParkId ?? this.carParkId,
      address: address ?? this.address,
      tariff: tariff ?? this.tariff,
      freeSpaces: freeSpaces ?? this.freeSpaces,
      updatedAt: updatedAt ?? this.updatedAt,
      loadedAt: loadedAt ?? this.loadedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (carParkId.present) {
      map['car_park_id'] = Variable<int>(carParkId.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (tariff.present) {
      map['tariff'] = Variable<String>(tariff.value);
    }
    if (freeSpaces.present) {
      map['free_spaces'] = Variable<int>(freeSpaces.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (loadedAt.present) {
      map['loaded_at'] = Variable<DateTime>(loadedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DetailRowsCompanion(')
          ..write('carParkId: $carParkId, ')
          ..write('address: $address, ')
          ..write('tariff: $tariff, ')
          ..write('freeSpaces: $freeSpaces, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('loadedAt: $loadedAt')
          ..write(')'))
        .toString();
  }
}

class $PlaceSearchRowsTable extends PlaceSearchRows
    with TableInfo<$PlaceSearchRowsTable, PlaceSearchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaceSearchRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<Place>, String> places =
      GeneratedColumn<String>(
        'places',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<Place>>($PlaceSearchRowsTable.$converterplaces);
  static const VerificationMeta _loadedAtMeta = const VerificationMeta(
    'loadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loadedAt = GeneratedColumn<DateTime>(
    'loaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [searchText, places, loadedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'place_search_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaceSearchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    } else if (isInserting) {
      context.missing(_searchTextMeta);
    }
    if (data.containsKey('loaded_at')) {
      context.handle(
        _loadedAtMeta,
        loadedAt.isAcceptableOrUnknown(data['loaded_at']!, _loadedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {searchText};
  @override
  PlaceSearchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceSearchRow(
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      places: $PlaceSearchRowsTable.$converterplaces.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}places'],
        )!,
      ),
      loadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}loaded_at'],
      )!,
    );
  }

  @override
  $PlaceSearchRowsTable createAlias(String alias) {
    return $PlaceSearchRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<Place>, String> $converterplaces =
      const PlacesConverter();
}

class PlaceSearchRow extends DataClass implements Insertable<PlaceSearchRow> {
  final String searchText;
  final List<Place> places;
  final DateTime loadedAt;
  const PlaceSearchRow({
    required this.searchText,
    required this.places,
    required this.loadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['search_text'] = Variable<String>(searchText);
    {
      map['places'] = Variable<String>(
        $PlaceSearchRowsTable.$converterplaces.toSql(places),
      );
    }
    map['loaded_at'] = Variable<DateTime>(loadedAt);
    return map;
  }

  PlaceSearchRowsCompanion toCompanion(bool nullToAbsent) {
    return PlaceSearchRowsCompanion(
      searchText: Value(searchText),
      places: Value(places),
      loadedAt: Value(loadedAt),
    );
  }

  factory PlaceSearchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceSearchRow(
      searchText: serializer.fromJson<String>(json['searchText']),
      places: serializer.fromJson<List<Place>>(json['places']),
      loadedAt: serializer.fromJson<DateTime>(json['loadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'searchText': serializer.toJson<String>(searchText),
      'places': serializer.toJson<List<Place>>(places),
      'loadedAt': serializer.toJson<DateTime>(loadedAt),
    };
  }

  PlaceSearchRow copyWith({
    String? searchText,
    List<Place>? places,
    DateTime? loadedAt,
  }) => PlaceSearchRow(
    searchText: searchText ?? this.searchText,
    places: places ?? this.places,
    loadedAt: loadedAt ?? this.loadedAt,
  );
  PlaceSearchRow copyWithCompanion(PlaceSearchRowsCompanion data) {
    return PlaceSearchRow(
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      places: data.places.present ? data.places.value : this.places,
      loadedAt: data.loadedAt.present ? data.loadedAt.value : this.loadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceSearchRow(')
          ..write('searchText: $searchText, ')
          ..write('places: $places, ')
          ..write('loadedAt: $loadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(searchText, places, loadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceSearchRow &&
          other.searchText == this.searchText &&
          other.places == this.places &&
          other.loadedAt == this.loadedAt);
}

class PlaceSearchRowsCompanion extends UpdateCompanion<PlaceSearchRow> {
  final Value<String> searchText;
  final Value<List<Place>> places;
  final Value<DateTime> loadedAt;
  final Value<int> rowid;
  const PlaceSearchRowsCompanion({
    this.searchText = const Value.absent(),
    this.places = const Value.absent(),
    this.loadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaceSearchRowsCompanion.insert({
    required String searchText,
    required List<Place> places,
    required DateTime loadedAt,
    this.rowid = const Value.absent(),
  }) : searchText = Value(searchText),
       places = Value(places),
       loadedAt = Value(loadedAt);
  static Insertable<PlaceSearchRow> custom({
    Expression<String>? searchText,
    Expression<String>? places,
    Expression<DateTime>? loadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (searchText != null) 'search_text': searchText,
      if (places != null) 'places': places,
      if (loadedAt != null) 'loaded_at': loadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaceSearchRowsCompanion copyWith({
    Value<String>? searchText,
    Value<List<Place>>? places,
    Value<DateTime>? loadedAt,
    Value<int>? rowid,
  }) {
    return PlaceSearchRowsCompanion(
      searchText: searchText ?? this.searchText,
      places: places ?? this.places,
      loadedAt: loadedAt ?? this.loadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (places.present) {
      map['places'] = Variable<String>(
        $PlaceSearchRowsTable.$converterplaces.toSql(places.value),
      );
    }
    if (loadedAt.present) {
      map['loaded_at'] = Variable<DateTime>(loadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaceSearchRowsCompanion(')
          ..write('searchText: $searchText, ')
          ..write('places: $places, ')
          ..write('loadedAt: $loadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CarParkRowsTable carParkRows = $CarParkRowsTable(this);
  late final $DetailRowsTable detailRows = $DetailRowsTable(this);
  late final $PlaceSearchRowsTable placeSearchRows = $PlaceSearchRowsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    carParkRows,
    detailRows,
    placeSearchRows,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$CarParkRowsTableCreateCompanionBuilder =
    CarParkRowsCompanion Function({
      Value<int> id,
      required String name,
      required String district,
      required double latitude,
      required double longitude,
      required CarParkType type,
      required int capacity,
      required int listedFreeSpaces,
      required String workHours,
      required int freeMinutes,
      required DateTime loadedAt,
    });
typedef $$CarParkRowsTableUpdateCompanionBuilder =
    CarParkRowsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> district,
      Value<double> latitude,
      Value<double> longitude,
      Value<CarParkType> type,
      Value<int> capacity,
      Value<int> listedFreeSpaces,
      Value<String> workHours,
      Value<int> freeMinutes,
      Value<DateTime> loadedAt,
    });

class $$CarParkRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CarParkRowsTable> {
  $$CarParkRowsTableFilterComposer({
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

  ColumnFilters<String> get district => $composableBuilder(
    column: $table.district,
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

  ColumnFilters<int> get listedFreeSpaces => $composableBuilder(
    column: $table.listedFreeSpaces,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workHours => $composableBuilder(
    column: $table.workHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freeMinutes => $composableBuilder(
    column: $table.freeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CarParkRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CarParkRowsTable> {
  $$CarParkRowsTableOrderingComposer({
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

  ColumnOrderings<String> get district => $composableBuilder(
    column: $table.district,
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

  ColumnOrderings<int> get listedFreeSpaces => $composableBuilder(
    column: $table.listedFreeSpaces,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workHours => $composableBuilder(
    column: $table.workHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freeMinutes => $composableBuilder(
    column: $table.freeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CarParkRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CarParkRowsTable> {
  $$CarParkRowsTableAnnotationComposer({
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

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CarParkType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<int> get listedFreeSpaces => $composableBuilder(
    column: $table.listedFreeSpaces,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workHours =>
      $composableBuilder(column: $table.workHours, builder: (column) => column);

  GeneratedColumn<int> get freeMinutes => $composableBuilder(
    column: $table.freeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => column);
}

class $$CarParkRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CarParkRowsTable,
          CarParkRow,
          $$CarParkRowsTableFilterComposer,
          $$CarParkRowsTableOrderingComposer,
          $$CarParkRowsTableAnnotationComposer,
          $$CarParkRowsTableCreateCompanionBuilder,
          $$CarParkRowsTableUpdateCompanionBuilder,
          (
            CarParkRow,
            BaseReferences<_$AppDatabase, $CarParkRowsTable, CarParkRow>,
          ),
          CarParkRow,
          PrefetchHooks Function()
        > {
  $$CarParkRowsTableTableManager(_$AppDatabase db, $CarParkRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CarParkRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CarParkRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CarParkRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> district = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<CarParkType> type = const Value.absent(),
                Value<int> capacity = const Value.absent(),
                Value<int> listedFreeSpaces = const Value.absent(),
                Value<String> workHours = const Value.absent(),
                Value<int> freeMinutes = const Value.absent(),
                Value<DateTime> loadedAt = const Value.absent(),
              }) => CarParkRowsCompanion(
                id: id,
                name: name,
                district: district,
                latitude: latitude,
                longitude: longitude,
                type: type,
                capacity: capacity,
                listedFreeSpaces: listedFreeSpaces,
                workHours: workHours,
                freeMinutes: freeMinutes,
                loadedAt: loadedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String district,
                required double latitude,
                required double longitude,
                required CarParkType type,
                required int capacity,
                required int listedFreeSpaces,
                required String workHours,
                required int freeMinutes,
                required DateTime loadedAt,
              }) => CarParkRowsCompanion.insert(
                id: id,
                name: name,
                district: district,
                latitude: latitude,
                longitude: longitude,
                type: type,
                capacity: capacity,
                listedFreeSpaces: listedFreeSpaces,
                workHours: workHours,
                freeMinutes: freeMinutes,
                loadedAt: loadedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CarParkRowsTable, CarParkRow>(table),
                  BaseReferences<_$AppDatabase, $CarParkRowsTable, CarParkRow>(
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

typedef $$CarParkRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CarParkRowsTable,
      CarParkRow,
      $$CarParkRowsTableFilterComposer,
      $$CarParkRowsTableOrderingComposer,
      $$CarParkRowsTableAnnotationComposer,
      $$CarParkRowsTableCreateCompanionBuilder,
      $$CarParkRowsTableUpdateCompanionBuilder,
      (
        CarParkRow,
        BaseReferences<_$AppDatabase, $CarParkRowsTable, CarParkRow>,
      ),
      CarParkRow,
      PrefetchHooks Function()
    >;
typedef $$DetailRowsTableCreateCompanionBuilder = DetailRowsCompanion Function({
  Value<int> carParkId,
  required String address,
  required String tariff,
  Value<int?> freeSpaces,
  Value<DateTime?> updatedAt,
  required DateTime loadedAt,
});
typedef $$DetailRowsTableUpdateCompanionBuilder = DetailRowsCompanion Function({
  Value<int> carParkId,
  Value<String> address,
  Value<String> tariff,
  Value<int?> freeSpaces,
  Value<DateTime?> updatedAt,
  Value<DateTime> loadedAt,
});

class $$DetailRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DetailRowsTable> {
  $$DetailRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get carParkId => $composableBuilder(
    column: $table.carParkId,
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

  ColumnFilters<int> get freeSpaces => $composableBuilder(
    column: $table.freeSpaces,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DetailRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DetailRowsTable> {
  $$DetailRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get carParkId => $composableBuilder(
    column: $table.carParkId,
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

  ColumnOrderings<int> get freeSpaces => $composableBuilder(
    column: $table.freeSpaces,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DetailRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DetailRowsTable> {
  $$DetailRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get carParkId =>
      $composableBuilder(column: $table.carParkId, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get tariff =>
      $composableBuilder(column: $table.tariff, builder: (column) => column);

  GeneratedColumn<int> get freeSpaces => $composableBuilder(
    column: $table.freeSpaces,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => column);
}

class $$DetailRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DetailRowsTable,
          DetailRow,
          $$DetailRowsTableFilterComposer,
          $$DetailRowsTableOrderingComposer,
          $$DetailRowsTableAnnotationComposer,
          $$DetailRowsTableCreateCompanionBuilder,
          $$DetailRowsTableUpdateCompanionBuilder,
          (
            DetailRow,
            BaseReferences<_$AppDatabase, $DetailRowsTable, DetailRow>,
          ),
          DetailRow,
          PrefetchHooks Function()
        > {
  $$DetailRowsTableTableManager(_$AppDatabase db, $DetailRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DetailRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DetailRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DetailRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> carParkId = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<String> tariff = const Value.absent(),
                Value<int?> freeSpaces = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<DateTime> loadedAt = const Value.absent(),
              }) => DetailRowsCompanion(
                carParkId: carParkId,
                address: address,
                tariff: tariff,
                freeSpaces: freeSpaces,
                updatedAt: updatedAt,
                loadedAt: loadedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> carParkId = const Value.absent(),
                required String address,
                required String tariff,
                Value<int?> freeSpaces = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required DateTime loadedAt,
              }) => DetailRowsCompanion.insert(
                carParkId: carParkId,
                address: address,
                tariff: tariff,
                freeSpaces: freeSpaces,
                updatedAt: updatedAt,
                loadedAt: loadedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DetailRowsTable, DetailRow>(table),
                  BaseReferences<_$AppDatabase, $DetailRowsTable, DetailRow>(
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

typedef $$DetailRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DetailRowsTable,
      DetailRow,
      $$DetailRowsTableFilterComposer,
      $$DetailRowsTableOrderingComposer,
      $$DetailRowsTableAnnotationComposer,
      $$DetailRowsTableCreateCompanionBuilder,
      $$DetailRowsTableUpdateCompanionBuilder,
      (DetailRow, BaseReferences<_$AppDatabase, $DetailRowsTable, DetailRow>),
      DetailRow,
      PrefetchHooks Function()
    >;
typedef $$PlaceSearchRowsTableCreateCompanionBuilder =
    PlaceSearchRowsCompanion Function({
      required String searchText,
      required List<Place> places,
      required DateTime loadedAt,
      Value<int> rowid,
    });
typedef $$PlaceSearchRowsTableUpdateCompanionBuilder =
    PlaceSearchRowsCompanion Function({
      Value<String> searchText,
      Value<List<Place>> places,
      Value<DateTime> loadedAt,
      Value<int> rowid,
    });

class $$PlaceSearchRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaceSearchRowsTable> {
  $$PlaceSearchRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<Place>, List<Place>, String> get places =>
      $composableBuilder(
        column: $table.places,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaceSearchRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaceSearchRowsTable> {
  $$PlaceSearchRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get places => $composableBuilder(
    column: $table.places,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaceSearchRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaceSearchRowsTable> {
  $$PlaceSearchRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<Place>, String> get places =>
      $composableBuilder(column: $table.places, builder: (column) => column);

  GeneratedColumn<DateTime> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => column);
}

class $$PlaceSearchRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaceSearchRowsTable,
          PlaceSearchRow,
          $$PlaceSearchRowsTableFilterComposer,
          $$PlaceSearchRowsTableOrderingComposer,
          $$PlaceSearchRowsTableAnnotationComposer,
          $$PlaceSearchRowsTableCreateCompanionBuilder,
          $$PlaceSearchRowsTableUpdateCompanionBuilder,
          (
            PlaceSearchRow,
            BaseReferences<
              _$AppDatabase,
              $PlaceSearchRowsTable,
              PlaceSearchRow
            >,
          ),
          PlaceSearchRow,
          PrefetchHooks Function()
        > {
  $$PlaceSearchRowsTableTableManager(
    _$AppDatabase db,
    $PlaceSearchRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaceSearchRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaceSearchRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaceSearchRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> searchText = const Value.absent(),
                Value<List<Place>> places = const Value.absent(),
                Value<DateTime> loadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaceSearchRowsCompanion(
                searchText: searchText,
                places: places,
                loadedAt: loadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String searchText,
                required List<Place> places,
                required DateTime loadedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlaceSearchRowsCompanion.insert(
                searchText: searchText,
                places: places,
                loadedAt: loadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaceSearchRowsTable, PlaceSearchRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlaceSearchRowsTable,
                    PlaceSearchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaceSearchRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaceSearchRowsTable,
      PlaceSearchRow,
      $$PlaceSearchRowsTableFilterComposer,
      $$PlaceSearchRowsTableOrderingComposer,
      $$PlaceSearchRowsTableAnnotationComposer,
      $$PlaceSearchRowsTableCreateCompanionBuilder,
      $$PlaceSearchRowsTableUpdateCompanionBuilder,
      (
        PlaceSearchRow,
        BaseReferences<_$AppDatabase, $PlaceSearchRowsTable, PlaceSearchRow>,
      ),
      PlaceSearchRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CarParkRowsTableTableManager get carParkRows =>
      $$CarParkRowsTableTableManager(_db, _db.carParkRows);
  $$DetailRowsTableTableManager get detailRows =>
      $$DetailRowsTableTableManager(_db, _db.detailRows);
  $$PlaceSearchRowsTableTableManager get placeSearchRows =>
      $$PlaceSearchRowsTableTableManager(_db, _db.placeSearchRows);
}
